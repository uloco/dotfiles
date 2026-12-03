-- Review comments for the AI agent.
-- Comments are collected in memory (never written to the source files) and
-- sent to opencode as one prompt.

local M = {}

---@class review.Comment
---@field file string absolute path
---@field line? integer nil for a comment on the whole file
---@field end_line? integer
---@field code string[]
---@field text string

---@type review.Comment[]
M.comments = {}

-- lazygit only reports the selected line through its edit command, so the
-- comment key marks the next edit request as a comment instead of an edit.
local PENDING_MS = 1500
local pending_until = 0

local function now()
	return vim.uv.hrtime() / 1e6
end

local function changed()
	local ok, lualine = pcall(require, "lualine")
	if ok then
		lualine.refresh()
	end
end

---@param c review.Comment
local function label(c)
	local ret = vim.fn.fnamemodify(c.file, ":.")
	if c.line then
		ret = ret .. ":" .. c.line
		if c.end_line and c.end_line ~= c.line then
			ret = ret .. "-" .. c.end_line
		end
	end
	return ret
end

---@param path string
---@param first integer
---@param last integer
---@return string[]
local function read_lines(path, first, last)
	local buf = vim.fn.bufnr(path)
	if buf ~= -1 and vim.api.nvim_buf_is_loaded(buf) then
		return vim.api.nvim_buf_get_lines(buf, first - 1, last, false)
	end
	local ok, lines = pcall(vim.fn.readfile, path, "", last)
	return ok and vim.list_slice(lines, first, last) or {}
end

---@param file string
---@param root? string
local function resolve(file, root)
	if file:sub(1, 1) ~= "/" and root and root ~= "" then
		local path = root .. "/" .. file
		if vim.uv.fs_stat(path) then
			return path
		end
	end
	return vim.fn.fnamemodify(file, ":p")
end

--- Ask for a comment on a location and store it.
---@param loc {file: string, line?: integer, end_line?: integer}
---@param comment? review.Comment existing comment to edit
function M.add(loc, comment)
	local c = comment
		or {
			file = loc.file,
			line = loc.line,
			end_line = loc.end_line,
			code = loc.line and read_lines(loc.file, loc.line, loc.end_line or loc.line) or {},
		}
	vim.ui.input({ prompt = "Comment on " .. label(c), default = c.text }, function(text)
		text = text and vim.trim(text) or ""
		if text == "" then
			return
		end
		c.text = text
		if not comment then
			table.insert(M.comments, c)
		end
		changed()
		vim.notify(("%s (%d pending)"):format(label(c), #M.comments), vim.log.levels.INFO, { title = "Review comment" })
	end)
end

--- Comment on the cursor line or the visual selection of the current buffer.
function M.add_here()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" or vim.bo.buftype ~= "" then
		vim.notify("Not a file buffer", vim.log.levels.WARN, { title = "Review comment" })
		return
	end
	local first, last = vim.fn.line("."), vim.fn.line(".")
	if vim.fn.mode():match("^[vV\22]") then
		first, last = vim.fn.line("v"), vim.fn.line(".")
		if first > last then
			first, last = last, first
		end
		vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
	end
	M.add({ file = file, line = first, end_line = last })
end

--- Comment key inside the lazygit terminal.
function M.comment_in_lazygit()
	pending_until = now() + PENDING_MS
	vim.api.nvim_chan_send(vim.bo.channel, "e")
end

--- Called by lazygit's edit commands through `nvim --remote-expr`.
---@param file string
---@param line integer 0 when lazygit has no line
---@param root string lazygit's working directory
function M.from_lazygit(file, line, root)
	local commenting = now() < pending_until
	pending_until = 0
	file = resolve(file, root)
	line = tonumber(line) or 0
	local loc = { file = file, line = line > 0 and line or nil }
	vim.schedule(function()
		vim.cmd.stopinsert()
		if commenting then
			-- terminal mode has to be fully left first, otherwise the input float opens in normal mode
			vim.defer_fn(function()
				M.add(loc)
			end, 30)
			return
		end
		Snacks.lazygit() -- hides the float
		vim.schedule(function()
			vim.cmd("edit " .. (loc.line and ("+" .. loc.line .. " ") or "") .. vim.fn.fnameescape(file))
		end)
	end)
	return ""
end

---@return string[]
function M.format()
	local n = #M.comments
	local lines = {
		("I reviewed your changes and left %d comment%s. Please address each one."):format(n, n == 1 and "" or "s"),
	}
	for i, c in ipairs(M.comments) do
		lines[#lines + 1] = ""
		lines[#lines + 1] = ("%d. %s"):format(i, label(c))
		for _, code in ipairs(c.code) do
			lines[#lines + 1] = "   > " .. code
		end
		lines[#lines + 1] = "   " .. c.text
	end
	return lines
end

--- Put all comments into opencode's prompt (not submitted) and clear them.
function M.send()
	if #M.comments == 0 then
		vim.notify("No review comments", vim.log.levels.WARN, { title = "Review comment" })
		return
	end
	-- `text` instead of `msg`: sidekick would expand {placeholders} found in the code
	local text = vim.tbl_map(function(line)
		return { { line } }
	end, M.format())
	require("config.floats").open("sidekick", function()
		-- sidekick.cli.send() has no callback; comments must survive a cancelled send
		require("sidekick.cli.state").with(function(state)
			state.session:send(state.tool:format(text) .. "\n")
			M.comments = {}
			changed()
		end, { attach = true, filter = { name = "opencode" }, focus = true, show = true })
	end)
end

--- Pick a pending comment: <CR> jumps, <C-e> edits, <C-x> deletes.
function M.list()
	if #M.comments == 0 then
		vim.notify("No review comments", vim.log.levels.INFO, { title = "Review comment" })
		return
	end
	local items = {}
	for i, c in ipairs(M.comments) do
		items[i] = {
			idx = i,
			text = label(c) .. " " .. c.text,
			file = c.file,
			pos = c.line and { c.line, 0 } or nil,
			comment = c,
		}
	end
	Snacks.picker({
		title = "Review comments",
		items = items,
		format = function(item)
			return { { label(item.comment), "SnacksPickerFile" }, { "  " }, { item.comment.text } }
		end,
		actions = {
			review_delete = function(picker, item)
				if not item then
					return
				end
				table.remove(M.comments, item.idx)
				changed()
				picker:close()
				if #M.comments > 0 then
					vim.schedule(M.list)
				end
			end,
			review_edit = function(picker, item)
				if not item then
					return
				end
				picker:close()
				vim.schedule(function()
					M.add(item.comment, item.comment)
				end)
			end,
		},
		win = {
			input = {
				keys = {
					["<C-x>"] = { "review_delete", mode = { "n", "i" } },
					["<C-e>"] = { "review_edit", mode = { "n", "i" } },
				},
			},
		},
	})
end

--- Statusline component.
function M.status()
	return #M.comments > 0 and ("󰅺 " .. #M.comments) or ""
end

return M

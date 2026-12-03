return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	init = function()
		vim.g.disable_autoformat = true
	end,
	config = function(_, opts)
		require("snacks").setup(opts)

		Snacks.toggle({
			name = "Auto Format (Buffer)",
			get = function()
				return not vim.b.disable_autoformat
			end,
			set = function(state)
				vim.b.disable_autoformat = not state
			end,
		}):map("<leader>uf")

		Snacks.toggle({
			name = "Auto Format",
			get = function()
				return not vim.g.disable_autoformat
			end,
			set = function(state)
				vim.g.disable_autoformat = not state
			end,
		}):map("<leader>uF")

		Snacks.toggle({
			name = "Inline Diagnostics",
			get = function()
				return not vim.g.disable_inline_diagnostics
			end,
			set = function(state)
				vim.g.disable_inline_diagnostics = not state
				if state then
					require("tiny-inline-diagnostic").enable()
				else
					require("tiny-inline-diagnostic").disable()
				end
			end,
		}):map("<leader>ue")

		Snacks.toggle({
			name = "TS Context",
			get = function()
				return require("treesitter-context").enabled()
			end,
			set = function(state)
				if state then
					require("treesitter-context").enable()
				else
					require("treesitter-context").disable()
				end
			end,
		}):map("<leader>uc")
	end,
	---@type snacks.Config
	opts = {
		bigfile = { enabled = true },
		notifier = { enabled = true },
		bufdelete = { enabled = true },
		-- explorer = { enabled = true },
		image = { enabled = true },
		indent = { enabled = true },
		input = { enabled = true },
		lazygit = {
			enabled = true,
			args = {
				"--use-config-file=/Users/uloco/.config/lazygit/config.yml",
			},
			win = {
				position = "float",
				width = 0.85,
				height = 0.85,
			},
		},
		picker = {
			enabled = true,
			hidden = true,
			sources = {
				files = {
					hidden = true,
				},
				smart = {
					filter = {
						cwd = true,
						filter = function(item)
							-- Filter out files that no longer exist on disk
							if item.file then
								local path = item.file
								if not vim.startswith(path, "/") then
									path = vim.uv.cwd() .. "/" .. path
								end
								return vim.uv.fs_stat(path) ~= nil
							end
							return true
						end,
					},
				},
				lsp_symbols = {
					filter = {
						default = true, -- show all symbol kinds
					},
				},
				lsp_workspace_symbols = {
					filter = {
						default = true, -- show all symbol kinds
					},
				},
				-- 	explorer = {
				-- 		hidden = true,
				-- 		-- your explorer picker configuration comes here
				-- 		-- or leave it empty to use the default settings
				-- 	},
			},
			actions = {
				stopinsert = function(picker)
					picker.input:stopinsert()
				end,
			},
			win = {
				preview = {
					keys = {
						["<Esc>"] = { "focus_input", mode = { "n", "i" } },
						["q"] = "focus_input",
					},
				},
				input = {
					keys = {
						-- no way to enter normal mode
						["<Esc>"] = { "close", mode = { "n", "i" } },
						["<A-w>"] = { "cycle_win", mode = { "i", "n" } },
						["<A-e>"] = { "stopinsert", mode = { "i", "n" } },
						["<A-j>"] = { "history_forward", mode = { "i", "n" } },
						["<A-k>"] = { "history_back", mode = { "i", "n" } },
						["<A-q>"] = { "bufdelete", mode = { "i", "n" } },
						["<C-d>"] = { "preview_scroll_down", mode = { "i", "n" } },
						["<C-u>"] = { "preview_scroll_up", mode = { "i", "n" } },
						["<C-S-d>"] = { "list_scroll_down", mode = { "i", "n" } },
						["<C-S-u>"] = { "list_scroll_up", mode = { "i", "n" } },
					},
					list = {
						keys = {
							["<A-j>"] = { "history_forward", mode = { "i", "n" } },
							["<A-k>"] = { "history_back", mode = { "i", "n" } },
							["<A-q>"] = { "bufdelete", mode = { "i", "n" } },
						},
					},
				},
			},
		},
		quickfile = { enabled = true },
		statuscolumn = {
			enabled = true,
			folds = { open = true },
		},
		words = { enabled = false },
		styles = {
			notification = {
				-- wo = { wrap = true } -- Wrap notifications
			},
			input = {
				keys = { i_esc = { [2] = { "cmp_close", "<esc>" } } },
			},
			lazygit = {
				position = "float",
				border = "rounded",
				wo = {
					winhighlight = "Normal:Normal",
				},
				-- lazygit needs <esc>; leave terminal mode with <A-e> like everywhere else
				keys = {
					term_normal = false,
					review_comment = {
						"<A-c>",
						function()
							require("config.review").comment_in_lazygit()
						end,
						mode = "t",
						desc = "Review comment on selected line",
					},
				},
			},
		},
	},
	keys = {
		{
			"<A-q>",
			function()
				Snacks.bufdelete.delete()
			end,
			mode = { "n", "i", "x", "t" },
			desc = "Delete Buffer",
		},
		{
			"<A-S-q>",
			function()
				Snacks.bufdelete.all()
			end,
			mode = { "n", "i", "x", "t" },
			desc = "Delete All Buffers",
		},
		{
			"<C-A-S-q>",
			function()
				Snacks.bufdelete.other()
			end,
			mode = { "n", "i", "x", "t" },
			desc = "Delete Other Buffers",
		},
		-- {
		-- 	"<leader>b",
		-- 	function()
		-- 		Snacks.explorer.open()
		-- 	end,
		-- 	desc = "Toggle Explorer",
		-- },
		-- {
		-- 	"<leader>ff",
		-- 	function()
		-- 		Snacks.explorer.reveal()
		-- 	end,
		-- 	desc = "Find File in Explorer",
		-- },
		{
			"©", -- right option + g
			function()
				-- open lazygit, then hide the other overlays once it is on screen
				require("config.floats").open("lazygit", function()
					Snacks.lazygit()
				end)
			end,
			mode = { "n", "t" },
			desc = "Lazygit",
		},
		{
			"<leader><leader>l",
			function()
				Snacks.picker()
			end,
			desc = "Open File Picker",
		},
		{
			"<leader>ll",
			function()
				Snacks.picker.smart()
			end,
			desc = "Open File Picker",
		},
		{
			"<leader>lL",
			function()
				Snacks.picker.files()
			end,
			desc = "Open File Picker",
		},
		{
			"<leader>lb",
			function()
				Snacks.picker.buffers()
				-- Snacks.picker.buffers({ focus = "list" })
			end,
			desc = "Open Buffer Picker",
		},
		{
			"<leader>fb",
			function()
				Snacks.picker.buffers()
			end,
			desc = "Buffers",
		},
		{
			"<leader>lf",
			function()
				Snacks.picker.grep()
			end,
			desc = "Grep",
		},
		{
			"<leader>lF",
			function()
				Snacks.picker.grep_word()
			end,
			desc = "Visual selection or word",
			mode = { "n", "x" },
		},
		{
			"<leader>lp",
			function()
				Snacks.picker.projects()
			end,
			desc = "Projects",
		},
		{
			"<leader>lh",
			function()
				Snacks.picker.help()
			end,
			desc = "Help Pages",
		},
		{
			"<leader>lk",
			function()
				Snacks.picker.keymaps()
			end,
			desc = "Keymaps",
		},
		{
			"<leader>lH",
			function()
				Snacks.picker.highlights()
			end,
			desc = "Highlights",
		},

		{
			"<leader>ln",
			function()
				Snacks.picker.notifications()
			end,
			desc = "Notifications",
		},
		{
			"<leader>lR",
			function()
				Snacks.picker.resume()
			end,
			desc = "Resume",
		},
		{
			"<leader>ld",
			function()
				Snacks.picker.lsp_definitions()
			end,
			desc = "Goto Definition",
		},
		{
			"<leader>lD",
			function()
				Snacks.picker.lsp_declarations()
			end,
			desc = "Goto Declaration",
		},
		{
			"<leader>lr",
			function()
				Snacks.picker.lsp_references()
			end,
			nowait = true,
			desc = "References",
		},
		{
			"<leader>li",
			function()
				Snacks.picker.lsp_implementations()
			end,
			desc = "Goto Implementation",
		},
		{
			"<leader>lt",
			function()
				Snacks.picker.lsp_type_definitions()
			end,
			desc = "Goto Type Definition",
		},
		{
			"<leader>lo",
			function()
				Snacks.picker.lsp_symbols()
			end,
			desc = "LSP Symbols",
		},
		{
			"<leader>lO",
			function()
				Snacks.picker.lsp_workspace_symbols()
			end,
			desc = "LSP Workspace Symbols",
		},
		{
			"<leader>le",
			function()
				Snacks.picker.diagnostics_buffer()
			end,
			desc = "Diagnostics (Buffer)",
		},
		{
			"<leader>lE",
			function()
				Snacks.picker.diagnostics()
			end,
			desc = "Diagnostics (Project)",
		},
	},
}

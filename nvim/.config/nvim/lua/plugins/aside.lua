return {
	dir = "~/Source/neovim/aside.nvim",
	opts = {
		actions = {
			ask = { model = "claude-agent/haiku" },
			edit = { model = "claude-agent/sonnet" },
		},
		input = {
			-- the global insert <A-e> is taken by minuet
			win = { keys = { i_alt_e = { "<A-e>", "stopinsert", mode = "i" } } },
		},
		comments = {
			send = function(lines, done)
				require("config.floats").open("sidekick", function()
					require("aside.comments").send_sidekick(lines, done)
				end)
			end,
		},
	},
	keys = {
		{
			"<leader>ac",
			function()
				require("aside").comment()
			end,
			mode = { "n", "x" },
			desc = "Comment for the Agent (add / edit)",
		},
		{
			"<leader>ar",
			function()
				require("aside").send()
			end,
			desc = "Send Comments to CLI",
		},
		{
			"<leader>lc",
			function()
				require("aside").comments()
			end,
			desc = "List Comments",
		},
		{
			"<leader>aa",
			function()
				require("aside").ask()
			end,
			mode = { "n", "x" },
			desc = "Ask about Code (background)",
		},
		{
			"<leader>ae",
			function()
				require("aside").edit()
			end,
			mode = { "n", "x" },
			desc = "Edit Code (background)",
		},
		{
			"<leader>ay",
			function()
				require("aside").accept()
			end,
			desc = "Accept Suggestion",
		},
		{
			"<leader>aY",
			function()
				require("aside").accept_all()
			end,
			desc = "Accept All Suggestions in Buffer",
		},
		{
			"<leader>ax",
			function()
				require("aside").discard()
			end,
			desc = "Discard Task or Comment",
		},
		{
			"<leader>ao",
			function()
				require("aside").open()
			end,
			desc = "Open Task Details",
		},
		{
			"<leader>la",
			function()
				require("aside").tasks()
			end,
			desc = "List Tasks",
		},
		{
			"<leader>am",
			function()
				require("aside").select()
			end,
			desc = "Select Task Model",
		},
		{
			"]a",
			function()
				require("aside").jump(1)
			end,
			desc = "Next Comment or Task",
		},
		{
			"[a",
			function()
				require("aside").jump(-1)
			end,
			desc = "Previous Comment or Task",
		},
	},
}

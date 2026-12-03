return {
	"folke/sidekick.nvim",
	dependencies = {
		-- "zbirenbaum/copilot.lua",
	},
	lazy = false,
	opts = {
		nes = {
			enabled = false,
			debounce = 100,
			diff = {
				inline = "words",
			},
		},
		cli = {
			watch = true,
			win = {
				layout = "float",
				keys = {
					-- disable default <c-f> file picker
					files = false,
					buffers = false,
				},
			},
			mux = {
				enabled = false,
			},
			tools = {
				opencode = {
					cmd = { "opencode" },
					-- remap prompt to <a-p> so opencode's <c-p> commands menu works
					keys = { prompt = { "<a-p>", "prompt" } },
				},
			},
		},
	},
	keys = {
		{
			"<tab>",
			function()
				if not require("sidekick").nes_jump_or_apply() then
					return "<Tab>"
				end
			end,
			expr = true,
			desc = "Goto/Apply Next Edit Suggestion",
		},
		{
			"<leader>as",
			function()
				require("sidekick.cli").select()
			end,
			desc = "Select CLI",
		},
		{
			"å", -- Alt + a
			function()
				require("config.floats").open("sidekick", function()
					require("sidekick.cli").toggle({ name = "opencode", focus = true })
				end)
			end,
			mode = { "n", "t" },
			desc = "Toggle Opencode (Sidekick)",
		},
		{
			"<leader>ad",
			function()
				require("sidekick.cli").close()
			end,
			desc = "Detach CLI Session",
		},
		{
			"<leader>at",
			function()
				require("sidekick.cli").send({ msg = "{this}" })
			end,
			mode = { "x", "n" },
			desc = "Send This to CLI",
		},
		{
			"<leader>af",
			function()
				require("sidekick.cli").send({ msg = "{file}" })
			end,
			desc = "Send File to CLI",
		},
		{
			"<leader>av",
			function()
				require("sidekick.cli").send({ msg = "{selection}" })
			end,
			mode = { "x" },
			desc = "Send Visual Selection to CLI",
		},
		{
			"<leader>ap",
			function()
				require("sidekick.cli").prompt()
			end,
			mode = { "n", "x" },
			desc = "Sidekick Select Prompt",
		},
		{
			"<leader>ac",
			function()
				require("config.review").add_here()
			end,
			mode = { "n", "x" },
			desc = "Add Review Comment",
		},
		{
			"<leader>lc",
			function()
				require("config.review").list()
			end,
			desc = "List Review Comments",
		},
		{
			"<leader>ar",
			function()
				require("config.review").send()
			end,
			desc = "Send Review Comments to CLI",
		},
		{
			"<leader>an",
			function()
				require("sidekick.nes").toggle()
			end,
			desc = "Toggle NES",
		},
		{
			"<leader>ax",
			function()
				require("config.review").remove_here()
			end,
			desc = "Remove Review Comment",
		},
		{
			"<leader>aX",
			function()
				require("sidekick.nes").clear()
			end,
			desc = "Clear NES",
		},
	},
}

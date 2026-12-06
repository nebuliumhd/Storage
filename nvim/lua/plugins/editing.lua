-- Small editing helpers: auto-pairs, surround, TODO highlighting, sessions.
return {
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		config = function()
			require("nvim-autopairs").setup({})

			-- Accepting a function from the completion menu also inserts the ( )
			local ok, cmp = pcall(require, "cmp")
			if ok then
				cmp.event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
			end
		end,
	},

	-- ysiw"  surround word with "      cs"'  change " to '      ds"  delete "
	{
		"kylechui/nvim-surround",
		version = "*",
		event = "VeryLazy",
		opts = {},
	},

	-- Highlights TODO / FIXME / NOTE comments and lets you jump between them
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		event = "VeryLazy",
		opts = {},
		keys = {
			{
				"]t",
				function()
					require("todo-comments").jump_next()
				end,
				desc = "Next TODO",
			},
			{
				"[t",
				function()
					require("todo-comments").jump_prev()
				end,
				desc = "Previous TODO",
			},
			{ "<leader>ft", "<cmd>TodoTelescope<cr>", desc = "Find TODOs" },
			{ "<leader>xt", "<cmd>Trouble todo toggle<cr>", desc = "TODOs (Trouble)" },
		},
	},

	-- Per-project session restore
	{
		"folke/persistence.nvim",
		event = "BufReadPre",
		opts = {},
		keys = {
			{
				"<leader>qs",
				function()
					require("persistence").load()
				end,
				desc = "Restore session",
			},
			{
				"<leader>ql",
				function()
					require("persistence").load({ last = true })
				end,
				desc = "Restore last session",
			},
			{
				"<leader>qd",
				function()
					require("persistence").stop()
				end,
				desc = "Don't save this session",
			},
		},
	},
}

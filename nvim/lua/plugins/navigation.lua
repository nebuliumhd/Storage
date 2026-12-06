-- Moving around: fuzzy finder, file tree, jump-anywhere.

-- Small helper so the keys table below stays readable
local function pick(picker)
	return function()
		require("telescope.builtin")[picker]()
	end
end

return {
	{
		"nvim-telescope/telescope.nvim",
		tag = "0.1.8",
		lazy = false,
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-telescope/telescope-ui-select.nvim", -- makes vim.ui.select (code actions) use telescope
		},
		keys = {
			{ "<C-p>", pick("find_files"), desc = "Find files" },
			{ "<leader>ff", pick("find_files"), desc = "Find files" },
			{ "<leader>fg", pick("live_grep"), desc = "Live grep" },
			{ "<leader>/", pick("live_grep"), desc = "Live grep" },
			{ "<leader>fb", pick("buffers"), desc = "Buffers" },
			{ "<leader>fr", pick("oldfiles"), desc = "Recent files" },
			{ "<leader>fs", pick("lsp_document_symbols"), desc = "Document symbols" },
			{ "<leader>fd", pick("diagnostics"), desc = "Diagnostics" },
			{ "<leader>fh", pick("help_tags"), desc = "Help" },
			{ "<leader>fk", pick("keymaps"), desc = "Keymaps" },
		},
		config = function()
			local telescope = require("telescope")
			local actions = require("telescope.actions")

			telescope.setup({
				defaults = {
					mappings = {
						i = {
							["<C-j>"] = actions.move_selection_next,
							["<C-k>"] = actions.move_selection_previous,
						},
					},
				},
				extensions = {
					["ui-select"] = { require("telescope.themes").get_dropdown({}) },
				},
			})
			telescope.load_extension("ui-select")
		end,
	},

	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		lazy = false, -- so `nvim .` opens the tree instead of netrw
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-tree/nvim-web-devicons",
			"MunifTanjim/nui.nvim",
		},
		keys = {
			{ "<leader>e", "<cmd>Neotree toggle<cr>", desc = "File explorer" },
		},
		opts = {
			filesystem = { follow_current_file = { enabled = true } },
		},
	},

	-- Jump anywhere on screen: press s, type two characters, press the label shown
	{
		"folke/flash.nvim",
		event = "VeryLazy",
		opts = {},
		keys = {
			{
				"s",
				mode = { "n", "x", "o" },
				function()
					require("flash").jump()
				end,
				desc = "Flash jump",
			},
			{
				"S",
				mode = { "n", "o" },
				function()
					require("flash").treesitter()
				end,
				desc = "Flash select (Treesitter)",
			},
		},
	},
}

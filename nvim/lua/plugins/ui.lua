-- Look and feel: colorscheme, statusline, bufferline, dashboard, notifications,
-- key hints, smooth scrolling, and the diagnostics list.
return {
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000, -- load before everything else so other plugins pick up its colors
		opts = { style = "storm" },
		config = function(_, opts)
			require("tokyonight").setup(opts)
			vim.cmd.colorscheme("tokyonight")
		end,
	},

	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			options = {
				theme = "auto",
				-- Put your Powerline glyph separators back here if you had them
				section_separators = { left = "\u{e0b0}", right = "\u{e0b2}" }, -- solid triangles
				component_separators = { left = "\u{e0b1}", right = "\u{e0b3}" }, -- thin triangles
			},
		},
	},

	{
		"romgrk/barbar.nvim",
		lazy = false, -- the tabline must exist at startup, even though 'keys' is defined
		dependencies = { "lewis6991/gitsigns.nvim", "nvim-tree/nvim-web-devicons" },
		init = function()
			vim.g.barbar_auto_setup = false -- must be set before the plugin loads
		end,
		keys = {
			{ "<leader>bd", "<cmd>BufferClose<cr>", desc = "Close buffer" },
			{ "<leader>bo", "<cmd>BufferCloseAllButCurrentOrPinned<cr>", desc = "Close other buffers" },
			{ "<leader>bp", "<cmd>BufferPin<cr>", desc = "Pin buffer" },
		},
		opts = {
			-- Shift the tabline over when the file tree is open
			sidebar_filetypes = { ["neo-tree"] = { event = "BufWipeout" } },
		},
	},
	{
		"goolord/alpha-nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("alpha").setup(require("alpha.themes.startify").config)
		end,
	},
	{
		"rcarriga/nvim-notify",
		event = "VeryLazy",
		opts = { timeout = 3000 },
		config = function(_, opts)
			local notify = require("notify")
			notify.setup(opts)
			vim.notify = notify -- route all vim.notify messages through it
		end,
	},
	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		---@module "ibl"
		---@type ibl.config
		opts = {
			indent = {
				char = "│",
			},
			scope = {
				enabled = true,
				show_start = false,
				show_end = false,
			},
		},
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "modern",
			delay = 300,
			spec = {
				{ "<leader>b", group = "Buffers" },
				{ "<leader>c", group = "Code / LSP" },
				{ "<leader>d", group = "Debug" },
				{ "<leader>f", group = "Find / Files" },
				{ "<leader>g", group = "Git" },
				{ "<leader>gh", group = "Hunks" },
				{ "<leader>q", group = "Quit / Session" },
				{ "<leader>r", group = "Run / Build" },
				{ "<leader>u", group = "UI toggles" },
				{ "<leader>x", group = "Diagnostics / Lists" },
			},
		},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer-local keymaps",
			},
		},
	},

	-- Smooth scrolling. It maps <C-d>/<C-u>/<C-f>/<C-b> itself.
	{
		"karb94/neoscroll.nvim",
		opts = { hide_cursor = true },
	},

	{
		"folke/trouble.nvim",
		cmd = "Trouble",
		opts = {},
		keys = {
			{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
			{ "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics (Trouble)" },
			{ "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Location list (Trouble)" },
			{ "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list (Trouble)" },
			{ "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols outline (Trouble)" },
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP references/definitions (Trouble)",
			},
		},
	},
}

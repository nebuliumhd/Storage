-- Syntax highlighting, folding and the sticky function header.
-- Needs the `tree-sitter` CLI and a C compiler on PATH to build parsers (main branch).
return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- the main branch does not support lazy-loading
		build = ":TSUpdate",
		config = function()
			local parsers = {
				"lua",
				"c",
				"cpp",
				"cmake",
				"python",
				"java",
				"bash",
				"perl",
				"yaml",
				"json",
				"toml",
				"dockerfile",
				"markdown",
				"markdown_inline",
				"regex",
				"vim",
				"vimdoc",
			}

			local ts = require("nvim-treesitter")
			local installed = ts.get_installed()
			local missing = vim.tbl_filter(function(lang)
				return not vim.tbl_contains(installed, lang)
			end, parsers)
			if #missing > 0 then
				ts.install(missing)
			end

			-- Compound filetypes from autocmds.lua should reuse the YAML parser
			vim.treesitter.language.register("yaml", { "yaml.ansible", "yaml.docker-compose" })

			-- Highlight every buffer that has a parser; pcall skips the ones without
			vim.api.nvim_create_autocmd("FileType", {
				callback = function()
					pcall(vim.treesitter.start)
				end,
			})
		end,
	},

	-- Pins the current function/class signature to the top while you scroll long bodies
	{
		"nvim-treesitter/nvim-treesitter-context",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		event = "VeryLazy",
		opts = { max_lines = 3 },
	},
}

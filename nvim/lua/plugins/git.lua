-- Git signs in the gutter, hunk staging and blame.
-- (Lazygit lives in terminal.lua.)
return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		on_attach = function(bufnr)
			local gs = require("gitsigns")

			local function map(lhs, rhs, desc)
				vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
			end

			map("]h", function()
				gs.nav_hunk("next")
			end, "Next hunk")
			map("[h", function()
				gs.nav_hunk("prev")
			end, "Previous hunk")
			map("<leader>ghs", gs.stage_hunk, "Stage hunk")
			map("<leader>ghr", gs.reset_hunk, "Reset hunk")
			map("<leader>ghp", gs.preview_hunk, "Preview hunk")
			map("<leader>gb", gs.blame_line, "Blame line")
		end,
	},
}

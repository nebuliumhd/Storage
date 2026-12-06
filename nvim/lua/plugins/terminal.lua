-- Floating terminal (<C-\>) and lazygit (<leader>gg; needs `lazygit` on PATH).
return {
	"akinsho/toggleterm.nvim",
	version = "*",
	event = "VeryLazy",
	opts = {
		open_mapping = [[<C-\>]], -- works in normal and terminal mode
		direction = "float",
		float_opts = { border = "rounded" },
	},
	config = function(_, opts)
		require("toggleterm").setup(opts)

		local Terminal = require("toggleterm.terminal").Terminal
		local lazygit = Terminal:new({ cmd = "lazygit", direction = "float", hidden = true })
		vim.keymap.set("n", "<leader>gg", function()
			lazygit:toggle()
		end, { desc = "Lazygit" })
	end,
}

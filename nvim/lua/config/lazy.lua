-- Bootstraps lazy.nvim (installs it on first launch), then loads every spec
-- file in lua/plugins/. Loaded LAST from init.lua, after options.lua has set
-- the leader key.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })

	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	-- Every file under lua/plugins/ returns a spec (or a list of specs)
	spec = { { import = "plugins" } },

	-- Colorscheme used by the installer UI before your plugins have loaded
	install = { colorscheme = { "tokyonight", "habamax" } },

	checker = { enabled = false }, -- no background update checks; use :Lazy sync yourself
	change_detection = { notify = false }, -- reload on config change, without the popup
	rocks = { enabled = false }, -- none of your plugins need luarocks; silences a :checkhealth warning
	ui = { border = "rounded" },

	performance = {
		rtp = {
			-- Built-in plugins you will never use
			disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
		},
	},
})

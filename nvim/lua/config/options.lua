-- Core Neovim options. Loaded first from init.lua.

-- Leader keys must be set BEFORE lazy.nvim loads. Otherwise the `keys = {}`
-- entries in plugin specs get bound to the default leader (\).
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt

-- Line numbers and cursor ---------------------------------------------------
opt.number = true -- absolute number on the current line...
opt.relativenumber = true -- ...relative numbers elsewhere (good for 5j / 3k)
opt.cursorline = true
opt.signcolumn = "yes" -- always reserve space so the text doesn't jump when diagnostics appear
opt.scrolloff = 8 -- keep context lines above/below the cursor
opt.sidescrolloff = 8
opt.wrap = false

-- Indentation (4 spaces; 2-space languages are handled in autocmds.lua) ------
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.shiftround = true -- round > and < to a multiple of shiftwidth
opt.smartindent = true

-- Search --------------------------------------------------------------------
opt.ignorecase = true
opt.smartcase = true -- ...unless the pattern contains a capital letter
opt.inccommand = "split" -- live preview of :s substitutions

-- Windows -------------------------------------------------------------------
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen" -- stop text jumping when splits open or close

-- Files and persistence -----------------------------------------------------
opt.undofile = true -- undo history survives restarts
opt.confirm = true -- ask to save instead of erroring on :q with unsaved changes
opt.updatetime = 250 -- faster CursorHold (gitsigns, diagnostics float, etc.)
opt.timeoutlen = 400 -- how long to wait for the next key in a mapping (which-key uses this)

-- Appearance ----------------------------------------------------------------
opt.termguicolors = true
opt.showmode = false -- lualine already shows the mode
opt.pumheight = 10 -- max entries in the completion popup
opt.list = true -- show whitespace characters
opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" }
opt.mouse = "a"

-- Completion (what nvim-cmp and blink.cmp both expect) ----------------------
opt.completeopt = { "menu", "menuone", "noselect" }

-- Folding via Treesitter, with everything open by default -------------------
-- Use za to toggle a fold, zR to open all, zM to close all.
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldlevelstart = 99

-- System clipboard ----------------------------------------------------------
-- Scheduled because setting this at startup can slow Neovim down, as it probes
-- for a clipboard provider. Linux needs xclip or wl-clipboard installed.
vim.schedule(function()
	opt.clipboard = "unnamedplus"
end)

-- Global keymaps for built-in Neovim behaviour.
--
-- Where keymaps live:
--   * Plugin keymaps     -> `keys = {}` in that plugin's spec
--   * LSP keymaps        -> LspAttach autocmd in plugins/lsp.lua
--   * Everything else    -> this file
--
-- Neovim 0.11+ already provides: K (hover), grn (rename), gra (code action),
-- grr (references), gri (implementation), ]d / [d (diagnostics), gc / gcc (comment).

local function map(mode, lhs, rhs, desc, opts)
	opts = opts or {}
	opts.desc = desc
	vim.keymap.set(mode, lhs, rhs, opts)
end

-- Better up/down on wrapped lines (counts like 5j still work normally)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", "Down", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Up", { expr = true, silent = true })

-- Window navigation ----------------------------------------------------------
map("n", "<C-h>", "<C-w>h", "Go to left window")
map("n", "<C-j>", "<C-w>j", "Go to lower window")
map("n", "<C-k>", "<C-w>k", "Go to upper window")
map("n", "<C-l>", "<C-w>l", "Go to right window")

map("n", "<C-Up>", "<cmd>resize +2<cr>", "Increase window height")
map("n", "<C-Down>", "<cmd>resize -2<cr>", "Decrease window height")
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", "Decrease window width")
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", "Increase window width")

map("n", "<leader>-", "<C-w>s", "Split below")
map("n", "<leader>|", "<C-w>v", "Split right")

-- Buffers ---------------------------------------------------------------------
-- Closing/pinning buffers (<leader>bd, bo, bp) is owned by barbar's spec.
map("n", "<S-h>", "<cmd>bprevious<cr>", "Previous buffer")
map("n", "<S-l>", "<cmd>bnext<cr>", "Next buffer")
map("n", "<leader>bb", "<cmd>e #<cr>", "Switch to last buffer")

-- Save and quit ---------------------------------------------------------------
-- If <C-s> freezes your terminal, flow control is eating it: run `stty -ixon`
-- (add it to your shell rc on Linux).
map({ "n", "i", "x", "s" }, "<C-s>", "<cmd>w<cr><esc>", "Save file")
map("n", "<leader>qq", "<cmd>qa<cr>", "Quit all")

-- Search ----------------------------------------------------------------------
map({ "n", "i" }, "<Esc>", "<cmd>nohlsearch<cr><esc>", "Clear search highlight")
map("n", "n", "nzzzv", "Next match (centered)")
map("n", "N", "Nzzzv", "Previous match (centered)")

-- Editing ---------------------------------------------------------------------
-- Keep the visual selection after indenting
map("v", "<", "<gv", "Indent left")
map("v", ">", ">gv", "Indent right")

-- Move lines up and down with Alt+j / Alt+k
map("n", "<A-j>", "<cmd>m .+1<cr>==", "Move line down")
map("n", "<A-k>", "<cmd>m .-2<cr>==", "Move line up")
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", "Move line down")
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", "Move line up")
map("v", "<A-j>", ":m '>+1<cr>gv=gv", "Move selection down", { silent = true })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", "Move selection up", { silent = true })

-- Paste over a selection without losing what is in the register
map("x", "<leader>p", [["_dP]], "Paste without overwriting register")

-- Terminal --------------------------------------------------------------------
map("t", "<Esc><Esc>", "<C-\\><C-n>", "Exit terminal mode")
map("t", "<C-h>", "<cmd>wincmd h<cr>", "Go to left window")
map("t", "<C-j>", "<cmd>wincmd j<cr>", "Go to lower window")
map("t", "<C-k>", "<cmd>wincmd k<cr>", "Go to upper window")
map("t", "<C-l>", "<cmd>wincmd l<cr>", "Go to right window")

-- Toggles ---------------------------------------------------------------------
-- Add `{ "<leader>u", group = "UI toggles" }` to your which-key spec.
map("n", "<leader>ud", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, "Toggle diagnostics")

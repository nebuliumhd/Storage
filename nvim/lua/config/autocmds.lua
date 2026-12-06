-- Autocommands and filetype detection. Loaded from init.lua before lazy.nvim.

local autocmd = vim.api.nvim_create_autocmd

-- `clear = true` means re-sourcing this file doesn't stack duplicate autocmds
local function augroup(name)
	return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

-- Flash the text you just yanked ----------------------------------------------
autocmd("TextYankPost", {
	group = augroup("highlight_yank"),
	callback = function()
		(vim.hl or vim.highlight).on_yank()
	end,
})

-- Reopen a file at the last cursor position -----------------------------------
autocmd("BufReadPost", {
	group = augroup("restore_cursor"),
	callback = function(ev)
		local ft = vim.bo[ev.buf].filetype
		if ft == "gitcommit" or ft == "gitrebase" then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
		if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Reload files that changed on disk (e.g. after clang-format or a git checkout)
autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
	group = augroup("checktime"),
	callback = function()
		if vim.o.buftype ~= "nofile" then
			vim.cmd("checktime")
		end
	end,
})

-- Keep splits equal-sized when the terminal is resized ------------------------
autocmd("VimResized", {
	group = augroup("resize_splits"),
	callback = function()
		local tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. tab)
	end,
})

-- Press q to close help, quickfix, etc. ---------------------------------------
autocmd("FileType", {
	group = augroup("close_with_q"),
	pattern = { "help", "man", "qf", "notify", "checkhealth", "query", "startuptime", "dap-float" },
	callback = function(ev)
		vim.bo[ev.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close window" })
	end,
})

-- Neovim's bundled ftplugins force 2 spaces for these. This autocmd is registered
-- after them, so it overrides them and keeps everything at the 4 from options.lua.
autocmd("FileType", {
	group = augroup("four_space_indent"),
	pattern = { "lua", "yaml" },
	callback = function()
		vim.opt_local.tabstop = 4
		vim.opt_local.shiftwidth = 4
		vim.opt_local.softtabstop = 4
	end,
})

-- Prose-friendly settings for text-heavy filetypes ----------------------------
autocmd("FileType", {
	group = augroup("prose"),
	pattern = { "markdown", "gitcommit", "text" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- Terminal buffers don't need line numbers ------------------------------------
autocmd("TermOpen", {
	group = augroup("terminal_ui"),
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.opt_local.signcolumn = "no"
	end,
})

-- Create missing parent directories when saving (:w src/new/dir/file.cpp) ------
autocmd("BufWritePre", {
	group = augroup("auto_mkdir"),
	callback = function(ev)
		if ev.match:match("^%w%w+:[\\/][\\/]") then -- skip URLs like scp://
			return
		end
		vim.fn.mkdir(vim.fn.fnamemodify(ev.match, ":p:h"), "p")
	end,
})

-- Filetype detection ----------------------------------------------------------
-- ansiblels only attaches to the `yaml.ansible` filetype, and yamlls uses
-- `yaml.docker-compose` for compose schemas. Neither is detected by default,
-- so tell Neovim which paths they live in. Adjust to match your repo layout.
vim.filetype.add({
	filename = {
		["docker-compose.yml"] = "yaml.docker-compose",
		["docker-compose.yaml"] = "yaml.docker-compose",
		["compose.yml"] = "yaml.docker-compose",
		["compose.yaml"] = "yaml.docker-compose",
	},
	pattern = {
		-- These are Lua patterns, not globs: `%.` is a literal dot
		[".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
		[".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
		[".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
	},
})

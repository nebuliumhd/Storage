-- Diagnostics UI (errors, warnings, hints from LSPs and linters).
-- Neovim 0.11 turned inline virtual text OFF by default; this turns it back on.
-- Loaded from init.lua. Needs no plugins.

local severity = vim.diagnostic.severity

vim.diagnostic.config({
	-- Message at the end of the line
	virtual_text = {
		spacing = 4,
		prefix = "", -- no bullet, just the colored message
		source = "if_many",
	},

	signs = {
		text = {
			[severity.ERROR] = "E",
			[severity.WARN] = "W",
			[severity.INFO] = "I",
			[severity.HINT] = "H",
		},
		-- Also color the line number, so errors stand out even with plain signs
		numhl = {
			[severity.ERROR] = "DiagnosticError",
			[severity.WARN] = "DiagnosticWarn",
			[severity.INFO] = "DiagnosticInfo",
			[severity.HINT] = "DiagnosticHint",
		},
	},

	underline = true,
	update_in_insert = false, -- don't flash errors while you're mid-word
	severity_sort = true, -- errors are listed and jumped to before warnings

	-- ]d / [d open the float after jumping so you can read the full message
	jump = { float = true },

	float = {
		border = "rounded",
		source = true, -- always name the tool that reported it
		header = "",
		prefix = "",
	},
})

-- If you later add tiny-inline-diagnostic.nvim, set `virtual_text = false` above
-- so the two don't draw the same message twice.

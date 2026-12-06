-- Entry point. Only sets load order; everything real lives in lua/config/ and lua/plugins/.
require("config.options") -- sets mapleader, so it must come before lazy
require("config.keymaps")
require("config.autocmds")
require("config.diagnostics")
require("config.lazy") -- bootstraps lazy.nvim and imports lua/plugins/*

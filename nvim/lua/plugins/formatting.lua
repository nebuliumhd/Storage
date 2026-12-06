-- Formatting via conform.nvim.
--   * Filetypes listed in formatters_by_ft use those external tools.
--   * Everything else (C/C++ -> clangd, YAML -> yamlls, Java -> jdtls) falls back to the LSP.
-- Linting comes from the language servers, so there is no separate linter plugin.
return {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
        {
            "<leader>cf",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = { "n", "v" },
            desc = "Format buffer/selection",
        },
    },
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            python = { "ruff_organize_imports", "ruff_format" },
            cmake = { "cmake_format" },
        },
        default_format_opts = { lsp_format = "fallback" },
        -- Delete this line if you'd rather format manually with <leader>cf
        format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    },
}

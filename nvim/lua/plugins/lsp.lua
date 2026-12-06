-- Language servers: installation (Mason), configuration (vim.lsp.config), keymaps.
--
-- Flow: Mason downloads servers -> mason-lspconfig enables every installed server
-- -> nvim-lspconfig supplies the default config per server -> the vim.lsp.config()
-- calls below override only the parts we care about.

return {
    -- Lua API completion/types while editing this config (replaces the `vim` global hack)
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
        },
    },

    { "mason-org/mason.nvim", opts = {} },

    -- Installs non-LSP tools: debug adapters and formatters
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = { "mason-org/mason.nvim" },
        opts = {
            ensure_installed = {
                "codelldb", -- C/C++ debugger
                "debugpy", -- Python debugger
                "stylua", -- Lua formatter
                "cmakelang", -- provides cmake-format
            },
        },
    },

    -- The one list of language servers. Servers installed here are auto-enabled.
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
        opts = {
            ensure_installed = {
                "clangd", -- C/C++
                "neocmake", -- CMakeLists.txt
                "pyright", -- Python types/navigation
                "ruff", -- Python lint/format/imports
                "yamlls", -- YAML + schemas (Kubernetes, compose, ...)
                "ansiblels", -- Ansible (needs the yaml.ansible filetype)
                "docker_compose_language_service", -- compose/podman-compose files
                "jdtls", -- Java
                "bashls",
                "perlnavigator",
                "lua_ls",
            },
        },
    },

    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "b0o/schemastore.nvim", -- real JSON/YAML schemas for yamlls
        },
        config = function()
            -- Defaults applied to every server
            vim.lsp.config("*", {
                capabilities = require("cmp_nvim_lsp").default_capabilities(),
            })

            -- C/C++: needs compile_commands.json (cmake-tools links it into the project root)
            vim.lsp.config("clangd", {
                cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--header-insertion=iwyu",
                    "--completion-style=detailed",
                },
            })

            vim.lsp.config("lua_ls", {
                settings = { Lua = { completion = { callSnippet = "Replace" } } },
            })

            -- Pyright does types; ruff owns imports, lint and formatting
            vim.lsp.config("pyright", {
                settings = { pyright = { disableOrganizeImports = true } },
            })
            vim.lsp.config("ruff", {
                on_attach = function(client)
                    client.server_capabilities.hoverProvider = false -- let pyright answer hovers
                end,
            })

            -- YAML: schemastore for CI/compose/etc, plus the built-in Kubernetes schema.
            -- Adjust the globs to wherever your manifests live.
            vim.lsp.config("yamlls", {
                settings = {
                    redhat = { telemetry = { enabled = false } },
                    yaml = {
                        validate = true,
                        schemaStore = { enable = false, url = "" }, -- schemastore.nvim supplies them
                        schemas = vim.tbl_extend("force", require("schemastore").yaml.schemas(), {
                            kubernetes = { "k8s/**/*.yaml", "kubernetes/**/*.yaml", "manifests/**/*.yaml" },
                        }),
                    },
                },
            })

            -- Keymaps exist only in buffers where a server is attached.
            -- Already built in on 0.11+: K hover, grn rename, gra code action, grr references,
            -- gri implementation, ]d / [d diagnostics.
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("user_lsp_keymaps", { clear = true }),
                callback = function(ev)
                    local client = vim.lsp.get_client_by_id(ev.data.client_id)

                    local function map(mode, lhs, rhs, desc)
                        vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
                    end

                    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
                    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
                    map("n", "gy", vim.lsp.buf.type_definition, "Go to type definition")
                    map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
                    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
                    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
                    map("n", "<leader>cd", vim.diagnostic.open_float, "Line diagnostics")

                    if client and client.name == "clangd" then
                        map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", "Switch header/source")
                    end

                    if client and client:supports_method("textDocument/inlayHint") then
                        map("n", "<leader>ci", function()
                            local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
                            vim.lsp.inlay_hint.enable(not enabled, { bufnr = ev.buf })
                        end, "Toggle inlay hints")
                    end
                end,
            })
        end,
    },
}

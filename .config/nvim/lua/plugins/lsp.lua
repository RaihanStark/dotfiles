-- ============================================================================
-- LSP, AUTOCOMPLETION, AND FORMATTING (NATIVE NEOVIM 0.11/0.12+ API)
-- ============================================================================

--- Find a project-local Python virtualenv (e.g. .venv/bin/python) for Pyright
local function find_python_venv(root_dir)
    if not root_dir or root_dir == "" then
        return nil
    end
    local candidates = {
        root_dir .. "/.venv/bin/python",
        root_dir .. "/venv/bin/python",
        root_dir .. "/backend/.venv/bin/python",
    }
    for _, path in ipairs(candidates) do
        if vim.uv.fs_stat(path) then
            return path
        end
    end
    return nil
end

return {
    -- Mason (Manages LSPs, linters, and formatters; loaded early so Mason bin is in PATH)
    {
        "mason-org/mason.nvim",
        lazy = false,
        cmd = "Mason",
        opts = {
            ui = {
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗",
                },
            },
        },
    },

    -- Mason LSP Config (Ensures LSP servers are installed)
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = { "mason-org/mason.nvim" },
        opts = {
            ensure_installed = {
                "clangd",  -- C / C++
                "lua_ls",  -- Lua
                "ts_ls",   -- TypeScript / JavaScript / React
                "pyright", -- Python type checking
                "ruff",    -- Python fast linting & formatting
                "gopls",   -- Go
                "svelte",      -- Svelte 5
                "tailwindcss", -- Tailwind CSS
                "html",        -- HTML
                "cssls",   -- CSS
                "jsonls",  -- JSON
            },
            automatic_enable = false, -- We enable explicitly below via vim.lsp.enable
        },
    },

    -- Auto-install formatters (Prettier, Stylua, etc.) via Mason
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = { "mason-org/mason.nvim" },
        opts = {
            ensure_installed = {
                "prettier",
                "stylua",
                "ruff",
            },
            run_on_start = true,
        },
    },

    -- Native LSP Configuration (Modern vim.lsp.config & vim.lsp.enable)
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "mason-org/mason.nvim",
            "mason-org/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            -- Clean diagnostic presentation
            vim.diagnostic.config({
                virtual_text = { spacing = 2, prefix = "●" },
                severity_sort = true,
                float = { border = "rounded", source = true },
            })

            local capabilities = vim.tbl_deep_extend(
                "force",
                vim.lsp.protocol.make_client_capabilities(),
                require("cmp_nvim_lsp").default_capabilities()
            )

            capabilities.workspace = capabilities.workspace or {}
            capabilities.workspace.didChangeWatchedFiles = {
                dynamicRegistration = true,
            }

            -- Global defaults for all LSP servers
            vim.lsp.config("*", {
                capabilities = capabilities,
            })

            -- Python (pyright) with automatic .venv discovery
            vim.lsp.config("pyright", {
                before_init = function(_, config)
                    local venv_python = find_python_venv(config.root_dir)
                    if venv_python then
                        config.settings = config.settings or {}
                        config.settings.python = config.settings.python or {}
                        config.settings.python.pythonPath = venv_python
                    end
                end,
                settings = {
                    python = {
                        analysis = {
                            autoSearchPaths = true,
                            useLibraryCodeForTypes = true,
                            diagnosticMode = "openFilesOnly",
                        },
                    },
                },
            })

            -- Python (ruff) — let pyright handle hover so they don't clash
            vim.lsp.config("ruff", {
                on_attach = function(client)
                    client.server_capabilities.hoverProvider = false
                end,
            })

            -- Lua (lua_ls) — recognize Neovim `vim` global
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        runtime = { version = "LuaJIT" },
                        diagnostics = { globals = { "vim" } },
                        workspace = { checkThirdParty = false },
                        telemetry = { enable = false },
                    },
                },
            })

            -- Svelte 5 (notify svelteserver when TS/JS files change)
            vim.lsp.config("svelte", {
                on_attach = function(client)
                    vim.api.nvim_create_autocmd("BufWritePost", {
                        pattern = { "*.js", "*.ts" },
                        callback = function(ctx)
                            client:notify("$/onDidChangeTsOrJsFile", { uri = ctx.match })
                        end,
                    })
                end,
            })

            -- Go (gopls)
            vim.lsp.config("gopls", {
                settings = {
                    gopls = {
                        analyses = { unusedparams = true },
                        staticcheck = true,
                        completeUnimported = true,
                        usePlaceholders = true,
                        directoryFilters = { "-.git", "-.vscode", "-.idea", "-node_modules" },
                    },
                },
            })

            -- C / C++ (clangd)
            vim.lsp.config("clangd", {
                cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--header-insertion=iwyu",
                    "--completion-style=detailed",
                    "--function-arg-placeholders",
                    "--fallback-style=llvm",
                },
            })

            local servers = {
                "clangd",
                "lua_ls",
                "ts_ls",
                "pyright",
                "ruff",
                "gopls",
                "svelte",
                "tailwindcss",
                "html",
                "cssls",
                "jsonls",
            }

            for _, server in ipairs(servers) do
                vim.lsp.enable(server)
            end

            -- Convenience command & keymap to restart LSP without exiting Neovim
            vim.api.nvim_create_user_command("LspRestart", function()
                vim.cmd("lsp restart")
            end, { desc = "Restart LSP servers" })
            vim.keymap.set("n", "<leader>lr", "<cmd>lsp restart<CR>", { desc = "Restart LSP" })
            vim.keymap.set("n", "<leader>ld", vim.diagnostic.open_float, { desc = "Line Diagnostics" })

            -- Global LSP Keymaps (triggered when an LSP attaches to a buffer)
            vim.api.nvim_create_autocmd("LspAttach", {
                callback = function(ev)
                    local opts = { buffer = ev.buf }
                    vim.keymap.set("n", "gD", vim.lsp.buf.declaration,
                        vim.tbl_extend("force", opts, { desc = "Go to declaration" }))
                    vim.keymap.set("n", "gd", vim.lsp.buf.definition,
                        vim.tbl_extend("force", opts, { desc = "Go to definition" }))
                    vim.keymap.set("n", "K", vim.lsp.buf.hover,
                        vim.tbl_extend("force", opts, { desc = "Show documentation hover" }))
                    vim.keymap.set("n", "gi", vim.lsp.buf.implementation,
                        vim.tbl_extend("force", opts, { desc = "Go to implementation" }))
                    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename,
                        vim.tbl_extend("force", opts, { desc = "Smart rename variable" }))
                    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action,
                        vim.tbl_extend("force", opts, { desc = "Code actions" }))
                    vim.keymap.set("n", "gr", vim.lsp.buf.references,
                        vim.tbl_extend("force", opts, { desc = "Show references" }))
                    vim.keymap.set("n", "<leader>ch", "<cmd>ClangdSwitchSourceHeader<CR>",
                        vim.tbl_extend("force", opts, { desc = "Switch between C/C++ Header and Source" }))
                end,
            })
        end,
    },

    -- Autocompletion Engine (nvim-cmp)
    {
        "hrsh7th/nvim-cmp",
        event = "InsertEnter",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },
                window = {
                    completion = cmp.config.window.bordered(),
                    documentation = cmp.config.window.bordered(),
                },
                mapping = cmp.mapping.preset.insert({
                    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                    ["<C-f>"] = cmp.mapping.scroll_docs(4),
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<C-e>"] = cmp.mapping.abort(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_jumpable() then
                            luasnip.expand_or_jump()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "buffer" },
                    { name = "path" },
                }),
            })
        end,
    },

    -- Formatting Engine (conform.nvim)
    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        cmd = { "ConformInfo" },
        keys = {
            {
                "<leader>cf",
                function()
                    require("conform").format({ async = true, lsp_format = "fallback" })
                end,
                desc = "Format buffer",
            },
        },
        opts = {
            formatters_by_ft = {
                c = { "clang-format" },
                cpp = { "clang-format" },
                lua = { "stylua" },
                javascript = { "prettier" },
                typescript = { "prettier" },
                javascriptreact = { "prettier" },
                typescriptreact = { "prettier" },
                svelte = { "prettier" },
                python = { "ruff_organize_imports", "ruff_format" },
                go = { "gofmt" },
                html = { "prettier" },
                css = { "prettier" },
                json = { "prettier" },
            },
            format_on_save = {
                timeout_ms = 1000,
                lsp_format = "fallback",
            },
        },
    },
}

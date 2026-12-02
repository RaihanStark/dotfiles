-- ============================================================================
-- Treesitter (Neovim 0.12 Native `main` branch), Markdown Preview & Images
-- ============================================================================

local ts_parsers = {
    "bash",
    "c",
    "cpp",
    "css",
    "go",
    "html",
    "javascript",
    "json",
    "lua",
    "markdown",
    "markdown_inline",
    "python",
    "sql",
    "svelte",
    "toml",
    "tsx",
    "typescript",
    "vim",
    "vimdoc",
}

return {
    -- 1. Treesitter (Neovim 0.12 compatible `main` branch)
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            ts.setup({})

            -- Install missing parsers in background
            local installed = {}
            for _, lang in ipairs(ts.get_installed()) do
                installed[lang] = true
            end
            local missing = vim.tbl_filter(function(lang)
                return not installed[lang]
            end, ts_parsers)
            if #missing > 0 then
                ts.install(missing)
            end

            -- Enable native Neovim 0.12 Treesitter highlighting & indentation
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("RehearseTreesitter", { clear = true }),
                callback = function(args)
                    pcall(vim.treesitter.start, args.buf)
                end,
            })
        end,
    },

    -- 2. Image.nvim (Renders inline images in markdown buffers via terminal protocol)
    {
        "3rd/image.nvim",
        build = false, -- Use system ImageMagick CLI directly (no Luarocks compile needed)
        ft = { "markdown" },
        opts = {
            processor = "magick_cli",
            backend = (function()
                local term = vim.env.TERM or ""
                if vim.env.KITTY_PID or term:find("kitty") or vim.env.GHOSTTY_RESOURCES_DIR or term:find("ghostty") then
                    return "kitty"
                end
                return "sixel"
            end)(),
            integrations = {
                markdown = {
                    enabled = true,
                    clear_in_insert_mode = false,
                    download_remote_images = true,
                    only_render_image_at_cursor = false,
                    filetypes = { "markdown", "vimwiki" },
                },
            },
            max_width = 100,
            max_height = 16,
            max_width_window_percentage = math.huge,
            max_height_window_percentage = math.huge,
            window_overlap_clear_enabled = false,
            editor_only_render_when_focused = true,
        },
    },

    -- 3. Render-markdown.nvim (In-buffer preview for headings, tables, callouts, checkboxes, code)
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        ft = { "markdown" },
        keys = {
            { "<leader>mp", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle Markdown Preview" },
        },
        opts = {
            file_types = { "markdown" },
            anti_conceal = {
                enabled = true,
            },
        },
    },
}

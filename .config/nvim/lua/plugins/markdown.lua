-- ============================================================================
-- Markdown Preview & In-Buffer Image Rendering
-- ============================================================================

return {
    -- 1. Treesitter (Required for parsing Markdown structure & code blocks)
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
        event = { "BufReadPost", "BufNewFile" },
        cmd = { "TSUpdateSync", "TSUpdate", "TSInstall" },
        opts = {
            ensure_installed = { "c", "cpp", "markdown", "markdown_inline", "lua", "vim", "vimdoc" },
            highlight = { enable = true },
        },
        config = function(_, opts)
            require("nvim-treesitter.configs").setup(opts)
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
                -- foot terminal natively supports Sixel graphics protocol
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

-- ============================================================================
-- Git Integration (Neogit + Diffview + Gitsigns)
-- ============================================================================

return {
    {
        "NeogitOrg/neogit",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "sindrets/diffview.nvim",
            "nvim-telescope/telescope.nvim",
        },
        cmd = "Neogit",
        keys = {
            { "<leader>gs", "<cmd>Neogit<CR>", desc = "Open Magit/Neogit status" },
        },
        opts = {
            kind = "tab",
            integrations = {
                telescope = true,
                diffview = true,
            },
        },
    },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            signs = {
                add = { text = "▎" },
                change = { text = "▎" },
                delete = { text = "" },
                topdelete = { text = "" },
                changedelete = { text = "▎" },
            },
        },
        keys = {
            { "<leader>gp", "<cmd>Gitsigns preview_hunk<CR>", desc = "Preview git hunk" },
            { "<leader>gb", "<cmd>Gitsigns blame_line<CR>", desc = "Git blame line" },
            { "<leader>gr", "<cmd>Gitsigns reset_hunk<CR>", desc = "Reset git hunk" },
        },
    },
}

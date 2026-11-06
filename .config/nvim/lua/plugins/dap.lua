-- ============================================================================
-- DEBUG ADAPTER PROTOCOL (DAP) - C, C++, AND GENERAL DEBUGGING
-- ============================================================================

return {
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            -- Beautiful UI for nvim-dap
            {
                "rcarriga/nvim-dap-ui",
                dependencies = { "nvim-neotest/nvim-nio" },
                config = function()
                    local dap = require("dap")
                    local dapui = require("dapui")

                    dapui.setup()

                    -- Automatically open UI when debugging starts, close when done
                    dap.listeners.after.event_initialized["dapui_config"] = function()
                        dapui.open()
                    end
                    dap.listeners.before.event_terminated["dapui_config"] = function()
                        dapui.close()
                    end
                    dap.listeners.before.event_exited["dapui_config"] = function()
                        dapui.close()
                    end
                end,
            },

            -- Mason integration for DAP adapters (e.g. codelldb)
            {
                "jay-babu/mason-nvim-dap.nvim",
                dependencies = { "williamboman/mason.nvim" },
                opts = {
                    ensure_installed = { "codelldb" },
                    automatic_installation = true,
                    handlers = {},
                },
            },
        },
        keys = {
            { "<F5>", function() require("dap").continue() end, desc = "Debug: Start/Continue" },
            { "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
            { "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
            { "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
            { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Debug: Toggle Breakpoint" },
            {
                "<leader>dB",
                function()
                    require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
                end,
                desc = "Debug: Set Conditional Breakpoint",
            },
            { "<leader>du", function() require("dapui").toggle() end, desc = "Debug: Toggle DAP UI" },
            { "<leader>dr", function() require("dap").repl.open() end, desc = "Debug: Open REPL" },
            { "<leader>dl", function() require("dap").run_last() end, desc = "Debug: Run Last" },
        },
        config = function()
            local dap = require("dap")

            -- Configure native system GDB (GDB 14+ supports DAP directly)
            dap.adapters.gdb = {
                type = "executable",
                command = "gdb",
                args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
            }

            local c_cpp_config = {
                {
                    name = "Launch executable (GDB)",
                    type = "gdb",
                    request = "launch",
                    program = function()
                        return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                    end,
                    cwd = "${workspaceFolder}",
                    stopAtBeginningOfMainSubprogram = false,
                },
                {
                    name = "Launch executable with arguments (GDB)",
                    type = "gdb",
                    request = "launch",
                    program = function()
                        return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                    end,
                    args = function()
                        local args_str = vim.fn.input("Arguments: ")
                        return vim.split(args_str, " +")
                    end,
                    cwd = "${workspaceFolder}",
                    stopAtBeginningOfMainSubprogram = false,
                },
                {
                    name = "Attach to process (GDB)",
                    type = "gdb",
                    request = "attach",
                    pid = function()
                        return require("dap.utils").pick_process()
                    end,
                    cwd = "${workspaceFolder}",
                },
            }

            dap.configurations.c = c_cpp_config
            dap.configurations.cpp = c_cpp_config

            -- Customize breakpoint signs and colors
            vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#ff5555" })
            vim.api.nvim_set_hl(0, "DapStopped", { fg = "#50fa7b" })
            vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
            vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DapStopped", linehl = "CursorLine", numhl = "" })
        end,
    },
}

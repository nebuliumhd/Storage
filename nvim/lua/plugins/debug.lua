-- Debugging: nvim-dap + UI. C/C++ via codelldb, Python via debugpy.
-- F-keys follow VS Code; <leader>d* versions exist because terminals often mangle Shift-F keys.
-- For CMake projects, start debugging with <leader>rd (build.lua); it reuses the adapter below.
return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text", -- shows variable values inline
			"mfussenegger/nvim-dap-python",
		},
		keys = {
			{
				"<F5>",
				function()
					require("dap").continue()
				end,
				desc = "Debug: Continue",
			},
			{
				"<F9>",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Debug: Toggle breakpoint",
			},
			{
				"<F10>",
				function()
					require("dap").step_over()
				end,
				desc = "Debug: Step over",
			},
			{
				"<F11>",
				function()
					require("dap").step_into()
				end,
				desc = "Debug: Step into",
			},
			{
				"<S-F11>",
				function()
					require("dap").step_out()
				end,
				desc = "Debug: Step out",
			},

			{
				"<leader>db",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Toggle breakpoint",
			},
			{
				"<leader>dB",
				function()
					require("dap").set_breakpoint(vim.fn.input("Condition: "))
				end,
				desc = "Conditional breakpoint",
			},
			{
				"<leader>dc",
				function()
					require("dap").continue()
				end,
				desc = "Continue",
			},
			{
				"<leader>dO",
				function()
					require("dap").step_over()
				end,
				desc = "Step over",
			},
			{
				"<leader>di",
				function()
					require("dap").step_into()
				end,
				desc = "Step into",
			},
			{
				"<leader>do",
				function()
					require("dap").step_out()
				end,
				desc = "Step out",
			},
			{
				"<leader>dC",
				function()
					require("dap").run_to_cursor()
				end,
				desc = "Run to cursor",
			},
			{
				"<leader>dl",
				function()
					require("dap").run_last()
				end,
				desc = "Run last",
			},
			{
				"<leader>dt",
				function()
					require("dap").terminate()
				end,
				desc = "Terminate",
			},
			{
				"<leader>du",
				function()
					require("dapui").toggle()
				end,
				desc = "Toggle debug UI",
			},
			{
				"<leader>de",
				function()
					require("dapui").eval()
				end,
				mode = { "n", "v" },
				desc = "Evaluate",
			},
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			dapui.setup()
			require("nvim-dap-virtual-text").setup({})
			require("dap-python").setup("debugpy-adapter") -- the shim Mason installs with debugpy

			-- Gutter signs
			vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
			vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
			vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })

			-- Your game is a TUI, so the debuggee needs a real terminal. nvim-dap opens one
			-- using this command. Wide and short suits a terminal UI; adjust to taste.
			dap.defaults.fallback.terminal_win_cmd = "belowright 25new"

			-- codelldb. A function, so the path is resolved when you start debugging
			-- (Mason may not have finished installing it yet at startup).
			dap.adapters.codelldb = function(callback)
				callback({
					type = "server",
					port = "${port}",
					executable = {
						command = vim.fn.exepath("codelldb"), -- Mason puts its bin dir on PATH
						args = { "--port", "${port}" },
						detached = vim.fn.has("win32") == 0, -- must be false on Windows
					},
				})
			end

			-- Manual launch for non-CMake projects (CMake projects use <leader>rd)
			dap.configurations.cpp = {
				{
					name = "Launch executable",
					type = "codelldb",
					request = "launch",
					program = function()
						return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
					-- Run inside a terminal buffer so FTXUI gets a real tty.
					-- If game output lands in the dap-repl instead, try `terminal = "integrated"`.
					runInTerminal = true,
					console = "integratedTerminal",
				},
			}
			dap.configurations.c = dap.configurations.cpp

			-- Open the UI when a session starts, close it when it ends
			dap.listeners.before.attach.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.launch.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated.dapui_config = function()
				dapui.close()
			end
			dap.listeners.before.event_exited.dapui_config = function()
				dapui.close()
			end
		end,
	},
}

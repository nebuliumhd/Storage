-- Build / run / task running.
--   cmake-tools: configure, build, run and debug CMake targets
--   overseer:    run any other command as a task (pytest, ansible-playbook --check, ...)
--
-- MSVC on Windows: launch Neovim from a "Developer PowerShell" (or run vcvars64.bat first)
-- so cl.exe and ninja are on PATH, and use the Ninja generator (or a CMakePresets.json).
-- Visual Studio generators do not produce compile_commands.json, which clangd needs.
return {
	{
		"Civitasv/cmake-tools.nvim",
		lazy = true,
		dependencies = { "nvim-lua/plenary.nvim" },
		-- Load only when the working directory is a CMake project, so it can link
		-- compile_commands.json for clangd right away.
		init = function()
			local function loadIfCMakeProject()
				if vim.fn.filereadable(vim.fn.getcwd() .. "/CMakeLists.txt") == 1 then
					require("lazy").load({ plugins = { "cmake-tools.nvim" } })
				end
			end
			loadIfCMakeProject()
			vim.api.nvim_create_autocmd("DirChanged", { callback = loadIfCMakeProject })
		end,
		keys = {
			{ "<leader>rg", "<cmd>CMakeGenerate<cr>", desc = "CMake: Generate" },
			{ "<leader>rb", "<cmd>CMakeBuild<cr>", desc = "CMake: Build" },
			{ "<leader>rr", "<cmd>CMakeRun<cr>", desc = "CMake: Run" },
			{ "<leader>rd", "<cmd>CMakeDebug<cr>", desc = "CMake: Debug" },
			{ "<leader>rt", "<cmd>CMakeSelectLaunchTarget<cr>", desc = "CMake: Select launch target" },
			{ "<leader>rv", "<cmd>CMakeSelectBuildType<cr>", desc = "CMake: Select build type" },
			{ "<leader>rp", "<cmd>CMakeSelectConfigurePreset<cr>", desc = "CMake: Select preset" },
			{ "<leader>rx", "<cmd>CMakeStopRunner<cr>", desc = "CMake: Stop running target" },
		},
		-- Defaults already export compile_commands.json and debug with codelldb.
		opts = {
			-- Build output goes to quickfix; it only pops open when the build fails
			cmake_executor = {
				name = "quickfix",
				opts = { show = "only_on_error", position = "belowright", size = 12 },
			},
			-- Run the game in a terminal split, tall enough for a TUI
			cmake_runner = {
				name = "terminal",
				opts = { split_direction = "horizontal", split_size = 25, start_insert = true, focus = true },
			},
		},
	},

	{
		"stevearc/overseer.nvim",
		cmd = { "OverseerRun", "OverseerToggle" },
		keys = {
			{ "<leader>rs", "<cmd>OverseerRun<cr>", desc = "Run task (Overseer)" },
			{ "<leader>ro", "<cmd>OverseerToggle<cr>", desc = "Task list (Overseer)" },
		},
		opts = {},
	},
}

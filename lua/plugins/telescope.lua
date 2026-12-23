return {
-- Telescope
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-file-browser.nvim",
				dependencies = { "nvim-tree/nvim-web-devicons" },
			},
		},
		config = function()
			local builtin = require("telescope.builtin")
			vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = "Find files" })
			vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = "Search in files" })
			vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = "Open buffers" })

			require("telescope").setup({
				extensions = {
					file_browser = {
						previewer = false,
					},
				},
			})
			require("telescope").load_extension("file_browser")

			-- open the file browser in the current file's directory
			vim.keymap.set('n', '<leader>fe', function()
				require("telescope").extensions.file_browser.file_browser({
					path = vim.fn.expand('%:p:h'),
					select_buffer = true,
				})
			end, { desc = "File browser" })
		end,
	},
}

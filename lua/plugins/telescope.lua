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

			local icons = require("cuteheart.icons")
			require("telescope").setup({
				defaults = {
					sorting_strategy = "ascending", -- the best match next to the prompt
					layout_config = { prompt_position = "top" },
					results_title = false,
					dynamic_preview_title = true, -- name of the file
					prompt_prefix = " " .. icons.heart .. " ",
					selection_caret = icons.heart .. " ",
					multi_icon = icons.heart_plus,
				},
				extensions = {
					file_browser = {
						previewer = false,
						dir_icon = icons.folder,
						dir_icon_hl = "NvimTreeFolderIcon",
					},
				},
			})
			require("cuteheart.telescope").setup()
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

return {
-- Lazygit
	{
		"kdheepak/lazygit.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			vim.keymap.set('n', '<leader>git', '<cmd>LazyGit<CR>', { desc = "Lazygit" })
		end,
	},
}

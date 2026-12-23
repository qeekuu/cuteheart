return {
-- Colored bars next to the lines changed since the last commit
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = function()
      local bars = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "▁" }, -- lines are missing below
        topdelete = { text = "▔" }, -- lines are missing above
        changedelete = { text = "▎" },
      }
      return { signs = bars, signs_staged = vim.deepcopy(bars) } -- staged ones are gray
    end,
  },
-- Lazygit
	{
		"kdheepak/lazygit.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			require("cuteheart.lazygit").setup()
			vim.keymap.set('n', '<leader>git', '<cmd>LazyGit<CR>', { desc = "Lazygit" })
		end,
	},
}

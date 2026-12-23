return {
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },

    config = function()
      require("nvim-tree").setup({
        sort_by = "case_sensitive",
	view = {
          width = 43,
	  side = "left",
	},
	renderer = {
	  group_empty = true, -- groups empty folders in one line
	  highlight_opened_files = "all", -- lights open files
	  highlight_git = "name", -- colors names by git status (ignored are dimmed)
	},
	filters = {
	  dotfiles = false, -- show hidden files
	  git_ignored = false, -- show files ignored by .gitignore
	}
      })
	vim.keymap.set("n", "<C-f>", ":NvimTreeToggle<CR>", { silent = true })
    end,
  },
	-- Treesitter for better syntax highlighting and indentation
	{
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  config = function()
    -- Try to load the module safely
    local ok, configs = pcall(require, "nvim-treesitter.configs")
    if ok then
      configs.setup({
        ensure_installed = { "javascript", "typescript", "tsx", "html", "css", "lua", "json", "rust", "toml", "c_sharp" },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end
  end,
},
  {
	"m4xshen/autoclose.nvim",
	config = function()
	  require("autoclose").setup()
	end,
  },
  {
	"mhartington/oceanic-next",
	lazy = false,
	priority = 1000,
	config = function()
	  vim.cmd("colorscheme OceanicNext")
	end,
  },
  {
    "nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
	  require("lualine").setup({
		options = {
		  theme = "auto",
		  icons_enabled = true,
		  section_separators = "",
		  component_separators = "",
		},
	  })
	end,
  },
-- Trouble
	{
		"folke/trouble.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("trouble").setup()
			vim.keymap.set('n', '<leader>t', '<cmd>Trouble diagnostics toggle<CR>')
		end,
	},
-- Undotree
	{
		"jiaoshijie/undotree",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			require("undotree").setup()
			vim.keymap.set('n', '<leader>u', "<cmd>lua require('undotree').toggle()<CR>")
		end,
	},
-- TODO comments
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			require("todo-comments").setup()
			vim.keymap.set('n', '<leader>td', '<cmd>TodoTrouble<CR>') -- all TODO list
		end,
	},
}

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
	-- Treesitter for better syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false, -- the plugin does not support lazy loading
    build = ":TSUpdate",
    config = function()
      -- Installing needs the tree-sitter CLI (0.26.1 or newer) and a C compiler
      if vim.fn.executable("tree-sitter") == 1 then
        require("nvim-treesitter").install({
          "javascript", "typescript", "tsx", "html", "css", "json", "toml",
          "rust", "java", "scala", "c", "cpp", "c_sharp", "lua", "python",
        }, { max_jobs = 2 }) -- big parsers need a lot of memory to compile
      else
        vim.notify("tree-sitter CLI not found, no new parsers will be installed", vim.log.levels.WARN)
      end

      -- Neovim does not start Treesitter by itself for most languages.
      -- pcall: filetypes without a parser keep the regular syntax highlighting.
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("cuteheart-treesitter", { clear = true }),
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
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

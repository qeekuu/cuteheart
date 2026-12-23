return {
-- File icons
  {
    "nvim-tree/nvim-web-devicons",
    config = function()
      require("cuteheart.file_icons").setup()
    end,
  },
-- File tree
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
	  root_folder_label = ":~",
	  icons = {
	    show = { git = false }, -- the color of the name says it already
	    glyphs = { folder = { arrow_closed = "▸", arrow_open = "▾" } },
	  },
	},
	filters = {
	  dotfiles = false, -- show hidden files
	  git_ignored = false, -- show files ignored by .gitignore
	}
      })
	vim.keymap.set("n", "<C-f>", ":NvimTreeToggle<CR>", { silent = true, desc = "File tree" })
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
    "nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
	  require("lualine").setup(require("cuteheart.statusline").lualine())
	  -- Show or hide the names above the windows as soon as a split opens or closes
	  vim.api.nvim_create_autocmd("WinResized", {
	    group = vim.api.nvim_create_augroup("cuteheart-winbar", { clear = true }),
	    callback = function()
	      require("lualine").refresh({ scope = "tabpage", place = { "winbar" } })
	    end,
	  })
	end,
  },
-- Trouble
	{
		"folke/trouble.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("cuteheart.trouble").setup()
			vim.keymap.set('n', '<leader>t', '<cmd>Trouble diagnostics toggle<CR>', { desc = "Problems" })
		end,
	},
-- Undotree
	{
		"jiaoshijie/undotree",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			-- The changes below the history, both on the left
			require("undotree").setup({ float_diff = false, layout = "left_left_bottom", window = { height = 0.5 } })
			require("cuteheart.undo_history").setup()
			vim.keymap.set('n', '<leader>u', "<cmd>lua require('undotree').toggle()<CR>", { desc = "Undo history" })
		end,
	},
-- TODO comments
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			require("todo-comments").setup({ signs = false }) -- the sign column is for git
			vim.keymap.set('n', '<leader>T', '<cmd>TodoTrouble<CR>', { desc = "TODO list" })
		end,
	},
-- Add, change and delete surrounding pairs: ysiw", cs"', ds"
  {
    "kylechui/nvim-surround",
    version = "^4.0.0",
    event = "VeryLazy",
  },
-- Popup with the keys that can follow, for example after <leader>
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      win = { border = "rounded" },
      expand = 1, -- show a group with a single keymap as that keymap
      spec = {
        { "<leader>f", group = "Find" },
      },
    },
  },
}

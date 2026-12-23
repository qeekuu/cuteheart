--General Settings
local opt = vim.opt
opt.number = true           -- Show line numbers
-- opt.relativenumber = true-- Show relative line numbers
opt.cursorline = true	    -- Light the cursor line
opt.mouse = "a"             -- Enable mouse support
opt.clipboard = "unnamedplus" -- copy to system storage

opt.autoindent = true       -- Enable automatic indentation
opt.smarttab = true         -- Smart tabbing
opt.tabstop = 2             -- Number of spaces a <Tab> counts for
opt.shiftwidth = 2          -- Number of spaces for autoindent
opt.softtabstop = 2         -- Number of spaces for <Tab> when editing
opt.backspace = "indent,eol,start"

opt.ignorecase = true 	    -- Case insensitive search
opt.smartcase = true        -- Upper case if written
opt.wildmenu = true         -- Command-line completion menu
opt.wildmode = "full"       -- Full menu on completion
opt.completeopt:remove("preview")

-- Recognise .goose files
vim.filetype.add({ extension = { goose = "goose" } })

-- Plugin Managment (Lazy.nvim)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
      "git", "clone", "--filter=blob:none",
      "https://github.com/folke/lazy.nvim.git",
      "--branch=stable", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath) -- Adds the downloaded manager to Neovim's runtimepath

require("lazy").setup({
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
	  group_empty = true, -- groups epty folders in one line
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
-- Mason - LSP servers Installer
  {
    "williamboman/mason.nvim",
	config = function()
	  require("mason").setup()
	end,
  },
-- Bridge between Mason and lspconfig
  {
    "williamboman/mason-lspconfig.nvim",
	config = function()
	  require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "clangd", "ts_ls", "texlab", "html", "cssls", "tailwindcss", "eslint", "jdtls", "csharp_ls" },
		automatic_installation = true,
	  })
	end,
  },
-- LSP configuration
  {
    "neovim/nvim-lspconfig",
	config = function()
	  vim.lsp.config("lua_ls", {
	    settings = {
		  Lua = {
		    diagnostics = {
			  globals = { "vim" },
			},
		  },
		},
	  })
	  vim.lsp.enable("lua_ls")

	  vim.lsp.config("rust_analyzer", {
	    -- rust-analyzer from rustup (not Mason), so its version matches the toolchain
	    cmd = { vim.fn.expand("~/.cargo/bin/rust-analyzer") },
	    settings = {
		  ["rust-analyzer"] = {
		    check = { command = "clippy" },
			cargo = { allFeatures = true },
		  },
		},
	  })
	  vim.lsp.enable("rust_analyzer")

	  -- Goose (https://aardappel.github.io/goose/), full path, so it works regardless of PATH
	  vim.lsp.config("goose", {
	    cmd = { vim.fn.expand("~/.local/opt/goose-v2026.6-linux-x64/goose"), "lsp" },
	    filetypes = { "goose" },
	    root_markers = { ".git" },
	  })
	  vim.lsp.enable("goose")

		local other_servers = { "clangd", "ts_ls", "texlab", "html", "cssls", "tailwindcss", "eslint", "csharp_ls" }
		for _, server in ipairs(other_servers) do
		  vim.lsp.config(server, {})
		  vim.lsp.enable(server)
		end
	end,
  },
-- Java LSP
	-- {
		-- "mfussenegger/nvim-jdtls",
		-- ft = { "java" }, -- Load olny for .java files
		-- config = function()	
			-- local config = {
				-- cmd = { vim.fn.stdpath("data") .. "/mason/bin/jdtls" },
				-- root_dir = vim.fs.dirname(
					-- vim.fs.find({ "gradlew", "mvnw", "pom.xml", "build.gradle", ".git" }, { upward = true })[1]
				-- ),
			-- }
			-- require("jdtls").start_or_attach(config)
		-- end,
	-- },
{
  "mfussenegger/nvim-jdtls",
  ft = { "java" },
  config = function()
    local lombok_path = vim.fn.expand("~/.local/share/nvim/lombok/lombok.jar")
    
    local config = {
      cmd = {
        "java",
        "-Declipse.application=org.eclipse.jdt.ls.core.id1",
        "-Dosgi.bundles.defaultStartLevel=4",
        "-Declipse.product=org.eclipse.jdt.ls.core.product",
        "-Dlog.protocol=true",
        "-Dlog.level=ALL",
        "-Xmx1g",
        "--add-modules=ALL-SYSTEM",
        "--add-opens", "java.base/java.util=ALL-UNNAMED",
        "--add-opens", "java.base/java.lang=ALL-UNNAMED",
        
        "-javaagent:" .. lombok_path,
        
        "-jar", vim.fn.glob(vim.fn.stdpath("data") .. "/mason/packages/jdtls/plugins/org.eclipse.equinox.launcher_*.jar"),
        
        "-configuration", vim.fn.stdpath("data") .. "/mason/packages/jdtls/config_linux",
        
        "-data", vim.fn.expand("~/.cache/jdtls-workspace")
      },
      root_dir = require("jdtls.setup").find_root({ "gradlew", "mvnw", "pom.xml", "build.gradle", ".git" }),
    }
    require("jdtls").start_or_attach(config)
  end,
},
-- Scala LSP
	{
		"scalameta/nvim-metals",
		dependencies = { "nvim-lua/plenary.nvim", "hrsh7th/cmp-nvim-lsp" },
		ft = { "scala", "sbt" },
		config = function()
			local metals = require("metals")
			local metals_config = metals.bare_config()

			metals_config.capabilities = require("cmp_nvim_lsp").default_capabilities()

			metals_config.on_attach = function(client, bufnr) -- hints
			end

			local nvim_metals_group = vim.api.nvim_create_augroup("nvim-metals", { clear = true })
			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "scala", "sbt" },
				callback = function()
					metals.initialize_or_attach(metals_config)
				end,
				group = nvim_metals_group,
			})
		end,
	},
-- Autocompletion
  {
    "hrsh7th/nvim-cmp",
	dependencies = {
	  "hrsh7th/cmp-nvim-lsp",
	  "hrsh7th/cmp-buffer",
	  "hrsh7th/cmp-path",
	  "L3MON4D3/LuaSnip",
	  "saadparwaiz1/cmp_luasnip",
	},
	config = function()
	  local cmp = require("cmp")
	  cmp.setup({
		snippet = {
		  expand = function(args)
			require("luasnip").lsp_expand(args.body)
		  end,
		},
        mapping = cmp.mapping.preset.insert({
          ["<Tab>"] = cmp.mapping.confirm({ select = true}),
		  ["<C-Space>"] = cmp.mapping.complete(),
		}),
		sources = {
          { name = "nvim_lsp" },
		  { name = "luasnip" },
		  { name = "buffer" },
		  { name = "path" },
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
			vim.keymap.set('n', '<leader>ff', builtin.find_files)		-- serach for files
			vim.keymap.set('n', '<leader>fg', builtin.live_grep)		-- search for text
			vim.keymap.set('n', '<leader>fb', builtin.buffers)			-- buffers list

			require("telescope").setup({
				extensions = {
					file_browser = {
						hijack_netrw = true,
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
			end)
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
-- Lazygit
	{
		"kdheepak/lazygit.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			vim.keymap.set('n', '<leader>git', '<cmd>LazyGit<CR>')
		end,
	},
-- GithubCopilot
	{
		"github/copilot.vim",
		lazy = false,
		config = function()
			vim.g.copilot_no_tab_map = true -- off default TAB
			vim.keymap.set('i', '<C-l>', 'copilot#Accept("\\<CR>")', {
				expr = true,
				replace_keycodes = false,
				silent = true,
			})
			vim.keymap.set('i', '<M-n>', '<Plug>(copilot-suggest-next)')
			vim.keymap.set('i', '<M-p>', '<Plug>(copilot-suggest-previous)')
			vim.keymap.set('i', '<M-d>', "<Plug>(copilot-dismiss)")
		end,
	}
})

-- General Keymappings
local map = vim.keymap.set

-- Move between windows (Alt + hjkl)
map('n', '<A-h>', '<C-w>h')
map('n', '<A-j>', '<C-w>j')
map('n', '<A-k>', '<C-w>k')
map('n', '<A-l>', '<C-w>l')

-- Move lines (Alt + Up/Down), like in VS Code
map('n', '<A-Up>', '<cmd>m .-2<CR>==', { silent = true })
map('n', '<A-Down>', '<cmd>m .+1<CR>==', { silent = true })
map('i', '<A-Up>', '<Esc><cmd>m .-2<CR>==gi', { silent = true })
map('i', '<A-Down>', '<Esc><cmd>m .+1<CR>==gi', { silent = true })
map('v', '<A-Up>', ":m '<-2<CR>gv=gv", { silent = true })
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", { silent = true })

-- LSP hoover docs
map('n', 'gh', "<cmd>lua vim.lsp.buf.hover()<CR>")

-- Go to definition
map('n', "gd", "<cmd>lua vim.lsp.buf.definition()<CR>")

-- Show errors
map('n', "ge", "<cmd>lua vim.diagnostic.open_float()<CR>")



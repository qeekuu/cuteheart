return {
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
		automatic_enable = { exclude = { "jdtls" } }, -- nvim-jdtls starts it, see ftplugin/java.lua
	  })
	end,
  },
-- LSP configuration
  {
    "neovim/nvim-lspconfig",
	dependencies = { "hrsh7th/cmp-nvim-lsp" },
	config = function()
	  -- Tell every server what nvim-cmp can do. Neovim merges this with its defaults.
	  vim.lsp.config("*", {
	    capabilities = require("cmp_nvim_lsp").default_capabilities(),
	  })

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
-- Java LSP, started from ftplugin/java.lua
  {
    "mfussenegger/nvim-jdtls",
    ft = { "java" },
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
}

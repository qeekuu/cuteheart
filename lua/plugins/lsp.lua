-- First of the given programs that exists here, or nil
local function find_program(...)
  for _, name in ipairs({ ... }) do
    local path = vim.fn.exepath(vim.fn.expand(name))
    if path ~= "" then
      return path
    end
  end
end

return {
-- Mason - LSP servers Installer
  {
    "williamboman/mason.nvim",
	config = function()
	  local icons = require("cuteheart.icons")
	  require("mason").setup({
		registries = { "lua:cuteheart.mason", "github:mason-org/mason-registry" },
		ui = {
		  border = "rounded",
		  backdrop = 100, -- off, see cuteheart.backdrop
		  height = 0.8,
		  icons = {
			package_installed = icons.heart,
			package_pending = icons.heart_half,
			package_uninstalled = icons.heart_outline,
		  },
		},
	  })
	end,
  },
-- Bridge between Mason and lspconfig
  {
    "williamboman/mason-lspconfig.nvim",
	config = function()
	  require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls", "clangd", "ts_ls", "texlab", "html", "cssls", "tailwindcss", "eslint", "jdtls", "pyright",
          "csharp_ls@0.28.0", -- the last version for .NET 10, newer ones need .NET 11
        },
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

	  -- rust-analyzer from rustup (not Mason), so its version matches the toolchain
	  local rust_analyzer = find_program("~/.cargo/bin/rust-analyzer", "rust-analyzer")
	  vim.lsp.config("rust_analyzer", {
	    cmd = rust_analyzer and { rust_analyzer },
	    settings = {
		  ["rust-analyzer"] = {
		    check = { command = "clippy" },
			cargo = { allFeatures = true },
		  },
		},
	  })
	  if rust_analyzer then
	    vim.lsp.enable("rust_analyzer")
	  end

	  -- Goose (https://aardappel.github.io/goose/), from PATH or unpacked in ~/.local/opt
	  local goose = find_program("goose", "~/.local/opt/goose-v2026.6-linux-x64/goose")
	  if goose then
	    vim.lsp.config("goose", {
	      cmd = { goose, "lsp" },
	      filetypes = { "goose" },
	      root_markers = { ".git" },
	    })
	    vim.lsp.enable("goose")
	  end

		local other_servers = { "clangd", "ts_ls", "texlab", "html", "cssls", "tailwindcss", "eslint", "csharp_ls", "pyright" }
		for _, server in ipairs(other_servers) do
		  vim.lsp.config(server, {})
		  vim.lsp.enable(server)
		end
	end,
  },
-- LaTeX: compile with \ll, open the PDF with \lv. It also highlights .tex files.
  {
    "lervag/vimtex",
    lazy = false, -- it loads itself only for LaTeX files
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

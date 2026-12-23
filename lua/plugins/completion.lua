return {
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
		window = {
		  completion = cmp.config.window.bordered({
			winhighlight = "Normal:Pmenu,FloatBorder:PmenuBorder,CursorLine:PmenuSel,Search:None",
		  }),
		  documentation = cmp.config.window.bordered({
			winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,Search:None",
		  }),
		},
		sources = {
          { name = "nvim_lsp" },
		  { name = "luasnip" },
		  { name = "buffer" },
		  { name = "path" },
		},
	  })
	  require("cuteheart.completion").setup()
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
				desc = "Accept Copilot suggestion",
			})
			vim.keymap.set('i', '<M-n>', '<Plug>(copilot-suggest-next)', { desc = "Next Copilot suggestion" })
			vim.keymap.set('i', '<M-p>', '<Plug>(copilot-suggest-previous)', { desc = "Previous Copilot suggestion" })
			vim.keymap.set('i', '<M-d>', "<Plug>(copilot-dismiss)", { desc = "Dismiss Copilot suggestion" })
		end,
	},
}

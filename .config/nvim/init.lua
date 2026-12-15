--------------
-- OPTIONS
--------------
vim.wo.number = false
vim.o.relativenumber = false

vim.opt.cursorline = true
vim.opt.cursorlineopt = 'number'
vim.opt.clipboard = 'unnamedplus'

vim.o.wrap = false
vim.o.linebreak = true
vim.o.autoindent = true
vim.o.showmode = false
vim.o.cmdheight = 1
vim.o.laststatus=0
vim.opt.guicursor:append("i-ci-ve:block")

vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

vim.o.inccommand = 'split'

vim.o.termguicolors = true
vim.o.background = "dark"
vim.cmd('colorscheme habamax')
vim.api.nvim_set_hl(0, "Normal", { bg = "NONE", ctermbg = "NONE" })

--------------
-- KEYMAPS
--------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "
local map = vim.keymap.set

map('n', ';',  ':' )
map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('n', '-',  ':Ex<CR>' )
map('n', ':', ':<C-f>i')
map('n', '<leader>q', vim.diagnostic.setqflist, { desc = 'Open diagnostics list' })
map('n', '<leader>sq', '<cmd>lua vim.diagnostic.setloclist()<cr>', { desc = 'Open diagnostic [Q]uickfix list' })
map('n', '<leader>ss',  '<cmd>LspClangdSwitchSourceHeader<CR>' )

-- nvim term
map('n', '<leader>th', ':split | terminal<CR>i')
map('n', '<leader>tv', ':vsplit | terminal<CR>i')
map('t', '<Esc>', '<C-\\><C-n>')

-- vim grep
vim.o.grepprg = "grep -HRIn $* ."
vim.o.grepformat = "%f:%l:%m"
vim.keymap.set('n', "<leader>gg", ":silent grep ")
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  pattern = "grep",
  command = "cwindow",
})

vim.keymap.set('n', "]q", ":cnext<CR>")
vim.keymap.set('n', "[q", ":cprev<CR>")

----------
--MACROS--
----------
vim.keymap.set("v", "<leader>a", function()
  local sep = vim.fn.input("align: ")
  if sep == "" then return end

  local safe_sep = sep:gsub("'", "'\\''")
  local cmd = string.format(":!column -t -s '%s' -o ' %s'", safe_sep, safe_sep)

  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(cmd .. "<CR>", true, false, true), "n", false)
end, { desc = "Align selection by character" })

-- syntax for unknown file types
vim.filetype.add({
  extension = {
    inc = "asm",
    ssa = "dosini",
    vs = "glsl",
    fs = "glsl",
    c3 = "odin",
  },
})

--------------
-- PLUGINS
--------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- lspinstall
local lsp_ITS = {
  "clangd",
}

require("lazy").setup({

  -- LSP setup
  {
    "saghen/blink.cmp",
    version = "*",
    dependencies = "rafamadriz/friendly-snippets",
    opts = {
      keymap = { preset = 'default' },

      appearance = {
        use_nvim_cmp_as_default = true,
        nerd_font_variant = 'mono'
      },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
      },
    },
  },

  {
    "williamboman/mason.nvim",
    opts = {
      automatic_installation = true,
    },
    config = function(_, opts)
      require("mason").setup(opts)
    end
  },

  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = lsp_ITS,
      automatic_installation = true,
    },
    config = function(_, opts)
      require("mason-lspconfig").setup(opts)
    end
  },

  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },

    config = function()
      local capabilities = require('blink.cmp').get_lsp_capabilities()

      for _, server in ipairs(lsp_ITS) do
        vim.lsp.config(server, { capabilities = capabilities })
        vim.lsp.enable(server)
      end

      vim.diagnostic.config({
        signs = false,
        virtual_text = false,
        underline = false,
     })
    end,
  },

  -- scratch buffer for eval shell/lua
  {
    "mousammm/billa.nvim",
    config = function()
      require("billa").setup({
        splash_screen = false,
      })
    end
  },

  -- fuzzy finder
  {
    'dmtrKovalenko/fff',
    build = function()
      require("fff.download").download_or_build_binary()
    end,
    opts = { debug = { enabled = true, show_scores = true, }, },
    lazy = false,
    keys = {
      { "<leader>ff", function() require('fff').find_files() end, desc = 'FFFind files' },
      { "<leader>fg", function() require('fff').live_grep() end, desc = 'LiFFFe grep' },
      { "<leader>fz",
        function() require('fff').live_grep({ grep = { modes = { 'fuzzy', 'plain' } } }) end,
        desc = 'Live fffuzy grep',
      },
      { "<leader>fw",
        function() require('fff').live_grep_under_cursor() end,
        mode = { 'n', 'x' },
        desc = 'Search current word / selection',
      },
    },
    config = function()
      require('fff').setup({
        prompt = '> ',
        title = 'findInFiles',
        prompt_vim_mode = true,
        follow_symlinks = true,
        layout = {
          border = none,
          show_scrollbar = false,
        }, 
      })
    end,
  },

  -- NEXT PLUGIN HERE

  }, {
  defaults = {
    lazy = false,
  },
})

-- FFF colors
vim.api.nvim_set_hl(0, 'Pmenu', { bg = 'NONE', fg = 'NONE' })
vim.api.nvim_set_hl(0, 'NormalFloat', { bg = 'NONE', fg = 'NONE' })
vim.api.nvim_set_hl(0, 'FloatBorder', { bg = 'NONE', fg = 'NONE' })

hl = {
  winhl = {
    prompt  = 'Normal:Pmenu,FloatBorder:FloatBorder',
    list    = 'Normal:NormalFloat,FloatBorder:FloatBorder',
    preview = 'Normal:NormalFloat,FloatBorder:FloatBorder',
  },
}

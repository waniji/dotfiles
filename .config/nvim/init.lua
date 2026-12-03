-- -----------------------------------------------------------------------------
-- Bootstrap lazy.nvim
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

-- -----------------------------------------------------------------------------
-- plugins

require("lazy").setup({
  -- lsp
  {
    "neovim/nvim-lspconfig",
  },

  -- completion
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
  },

  -- display
  "lukas-reineke/indent-blankline.nvim",
  "nvim-lualine/lualine.nvim",

  -- explorer
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
  },

  -- colorscheme
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("catppuccin-mocha")
    end,
  },

  -- git
  "tpope/vim-fugitive",
  "tpope/vim-rhubarb",

  {
    "lewis6991/gitsigns.nvim",
    opts = {
      current_line_blame = true,
      current_line_blame_opts = {
        delay = 300,
        virt_text_pos = "eol",
      },
    },
  },

  -- telescope
  "nvim-lua/plenary.nvim",
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
  },
  {
    "nvim-telescope/telescope-fzf-native.nvim",
    build = "make",
  },

  "hashivim/vim-terraform",
  "vim-ruby/vim-ruby",
  "tpope/vim-rails",
  "slim-template/vim-slim",
  "chr4/nginx.vim",
  "itkq/fluentd-vim",
  "elzr/vim-json",
  "google/vim-jsonnet",
  "jparise/vim-graphql",
  "glidenote/memolist.vim",
})

-- -----------------------------------------------------------------------------
-- basic options

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.scrolloff = 5
vim.opt.textwidth = 0
vim.opt.backup = false
vim.opt.swapfile = false
vim.opt.hidden = true
vim.opt.visualbell = true
vim.opt.whichwrap = "b,s,h,l,<,>,[,]"
vim.opt.showcmd = true
vim.opt.showmatch = true
vim.opt.number = true
vim.opt.list = true
vim.opt.listchars = {
  tab = "¦ ",
  trail = "_",
  extends = ">",
  precedes = "<",
}
vim.opt.display = "uhex"
vim.opt.visualbell = false
vim.opt.clipboard = "unnamed"
vim.opt.showtabline = 2
vim.opt.synmaxcol = 300
vim.opt.smartindent = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.history = 1000
vim.opt.complete:append("k")
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.fileformats = "unix,dos"

-- -----------------------------------------------------------------------------
-- nvim tree

local function toggle_nvim_tree()
  local api = require("nvim-tree.api")
  local view = require("nvim-tree.view")

  if view.is_visible() then
    api.tree.close()
  else
    api.tree.open()
  end
end

require("nvim-tree").setup({
  view = {
    width = 35,
  },
  filters = {
    dotfiles = false,
  },
  update_focused_file = {
    enable = true,
    update_root = false,
  },
  on_attach = function(bufnr)
    local api = require("nvim-tree.api")

    api.config.mappings.default_on_attach(bufnr)

    local opts = {
      buffer = bufnr,
      noremap = true,
      silent = true,
      nowait = true,
    }

    vim.keymap.set("n", "l", api.node.open.edit, opts)
    vim.keymap.set("n", "h", api.node.navigate.parent_close, opts)

    -- nvim-tree 上でも <C-e> で必ず閉じる
    vim.keymap.set("n", "<C-e>", toggle_nvim_tree, opts)
  end,
})

vim.keymap.set("n", "<C-e>", toggle_nvim_tree, { silent = true })

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    require("nvim-tree.api").tree.open()
  end,
})

-- -----------------------------------------------------------------------------
-- LSP

local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config("solargraph", {
  cmd = { "solargraph", "stdio" },
  capabilities = capabilities,
  settings = {
    solargraph = {
      diagnostics = false,
    },
  },
})

vim.lsp.config("terraformls", {
  cmd = { "terraform-ls", "serve" },
  capabilities = capabilities,
})

vim.lsp.config("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  capabilities = capabilities,
})

vim.lsp.enable({
  "solargraph",
  "terraformls",
  "ts_ls",
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local opts = { buffer = event.buf, silent = true }

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "<leader>f", function()
      vim.lsp.buf.format({ async = true })
    end, opts)
  end,
})

-- -----------------------------------------------------------------------------
-- completion

local cmp = require("cmp")
local luasnip = require("luasnip")

cmp.setup({
  window = {
    documentation = cmp.config.disable,
  },

  -- 以下は今の設定のまま
  enabled = true,

  completion = {
    autocomplete = {
      cmp.TriggerEvent.TextChanged,
    },
    completeopt = "menu,menuone,noinsert",
  },

  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },

  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),

    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      else
        fallback()
      end
    end, { "i", "s" }),

    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      else
        fallback()
      end
    end, { "i", "s" }),
  }),

  sources = cmp.config.sources({
    { name = "nvim_lsp", keyword_length = 1 },
    { name = "buffer", keyword_length = 2 },
    { name = "path" },
  }),
})

-- -----------------------------------------------------------------------------
-- etc

vim.g.terraform_fmt_on_save = 1
vim.g.vim_json_syntax_conceal = 0

-- -----------------------------------------------------------------------------
-- invisible full-width space highlight

vim.cmd([[
if has("syntax")
  syntax on

  function! ActivateInvisibleIndicator()
    syntax match InvisibleJISX0208Space "　" display containedin=ALL
    highlight InvisibleJISX0208Space term=underline ctermbg=Cyan guibg=Cyan
  endf

  augroup invisible
    autocmd! invisible
    autocmd BufNew,BufRead * call ActivateInvisibleIndicator()
  augroup END
endif
]])

-- -----------------------------------------------------------------------------
-- indent

local indent_group = vim.api.nvim_create_augroup("my-indent", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = indent_group,
  pattern = {
    "ruby",
    "html",
    "eruby",
    "slim",
    "yaml",
    "yml",
    "typescript",
    "javascript",
    "markdown",
  },
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
  end,
})

-- -----------------------------------------------------------------------------
-- filetype

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*.md",
  command = "set filetype=markdown",
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*.psgi", "*.t", "cpanfile" },
  command = "set filetype=perl",
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  command = "hi! def link markdownItalic Normal",
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "json", "markdown" },
  command = "setlocal conceallevel=0",
})

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*.dig",
  command = "set filetype=yaml",
})

vim.api.nvim_create_autocmd("Syntax", {
  pattern = "yaml",
  command = "setlocal indentkeys-=<:> indentkeys-=0#",
})

-- -----------------------------------------------------------------------------
-- keymaps

vim.keymap.set("n", "<Space>.", ":<C-u>edit $MYVIMRC<CR>", { silent = true })
vim.keymap.set("n", "<Space>,", ":<C-u>source $MYVIMRC<CR>", { silent = true })
vim.keymap.set("n", "g/", ":%s/<C-R><C-w>//gc<Left><Left><Left>", { silent = false })
vim.keymap.set("", "<Esc><Esc>", ":nohlsearch<CR><Esc>", { silent = true })
vim.keymap.set("n", "Y", "y$")
vim.keymap.set("n", "<S-l>", ":bnext<CR>", { silent = true })
vim.keymap.set("n", "<S-h>", ":bprevious<CR>", { silent = true })
vim.keymap.set("n", "<C-n>", ":tabe<CR>", { silent = true })
vim.keymap.set("n", "<C-l>", ":tabn<CR>", { silent = true })
vim.keymap.set("n", "<C-h>", ":tabN<CR>", { silent = true })

vim.keymap.set("n", "n", "nzz")
vim.keymap.set("n", "N", "Nzz")
vim.keymap.set("n", "*", "*zz")
vim.keymap.set("n", "#", "#zz")
vim.keymap.set("n", "g*", "g*zz")
vim.keymap.set("n", "g#", "g#zz")
vim.keymap.set("n", "G", "Gzz")

vim.keymap.set("i", "<C-j>", "<C-[>")

-- Telescope
vim.keymap.set("n", "<D-p>", "<cmd>Telescope find_files<CR>")
vim.keymap.set("n", "<D-F>", "<cmd>Telescope live_grep<CR>")
vim.keymap.set("n", "fb", "<cmd>Telescope buffers<CR>")
vim.keymap.set("n", "fh", "<cmd>Telescope help_tags<CR>")

-- -----------------------------------------------------------------------------
-- lualine / telescope / indent-blankline

require("lualine").setup()

local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")

local function open_in_tab_drop(prompt_bufnr)
  local entry = action_state.get_selected_entry()
  if not entry then
    return
  end
  local filename = entry.path or entry.filename or entry.value
  if not filename then
    actions.select_tab(prompt_bufnr)
    return
  end
  local lnum = entry.lnum
  local col = entry.col
  actions.close(prompt_bufnr)
  vim.cmd("tab drop " .. vim.fn.fnameescape(filename))
  if lnum then
    pcall(vim.api.nvim_win_set_cursor, 0, { lnum, (col or 1) - 1 })
  end
end

require("telescope").setup({
  defaults = {
    file_ignore_patterns = { "^node_modules/" },
    mappings = {
      i = {
        ["<esc>"] = actions.close,
      },
    },
  },
  pickers = {
    find_files = {
      mappings = {
        i = { ["<CR>"] = open_in_tab_drop },
        n = { ["<CR>"] = open_in_tab_drop },
      },
    },
    live_grep = {
      mappings = {
        i = { ["<CR>"] = open_in_tab_drop },
        n = { ["<CR>"] = open_in_tab_drop },
      },
    },
  },
})

pcall(function()
  require("telescope").load_extension("fzf")
end)

require("ibl").setup()

-- -----------------------------------------------------------------------------
-- memolist

vim.g.memolist_path = "~/.memolist/01_zatsu"
vim.g.memolist_memo_suffix = "md"
vim.g.memolist_template_dir_path = "~/.memolist/99_template"

vim.keymap.set("n", "<Space>m", ":MemoNew<CR>", { silent = true })


vim.keymap.set("n", "<leader>gh", "<cmd>GBrowse<CR>", { silent = true })
vim.keymap.set("v", "<leader>gh", ":GBrowse<CR>", { silent = true })

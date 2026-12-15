vim.pack.add({ 'https://github.com/nvim-mini/mini.nvim' })

--
-- [[ options ]]
-- 
vim.g.mapleader         = ' '
vim.o.undofile          = true
vim.o.mouse             = 'a'

vim.o.number            = true
vim.o.relativenumber    = true
vim.o.splitbelow        = true    -- Horizontal splits will be below
vim.o.splitright        = true    -- Vertical splits will be to the right
vim.o.showmode          = false   -- Don't show mode in command line
vim.o.wrap              = false   -- Display long lines as just one line
vim.o.signcolumn        = 'yes'

vim.o.tabstop           = 2       -- Show tab as this number of spaces
vim.o.shiftwidth        = 2       -- Use this number of spaces for indentation
vim.o.autoindent        = true    -- Use auto indent
vim.o.expandtab         = true    -- Convert tabs to spaces
vim.o.shiftround        = true    -- make > and < round indentation

vim.o.ignorecase        = true    -- Ignore case when searching
vim.o.incsearch         = true    -- Show search results while typing
vim.o.smartcase         = true    -- Don't ignore case when search pattern has uppercase

vim.o.completeopt       = 'menuone,noselect' -- Customize completions
vim.o.virtualedit       = 'block'            -- Allow going past the end of line in visual block mode
vim.o.formatoptions     = 'qjl1'             -- Don't autoformat comments

vim.o.splitkeep         = 'screen'    -- Reduce scroll during window split

vim.o.pumblend          = 10 -- Make builtin completion menus slightly transparent
vim.o.pumheight         = 10 -- Make popup menu smaller
vim.o.winblend          = 10 -- Make floating windows slightly transparent
vim.o.listchars         = 'tab:> ,extends:…,precedes:…,nbsp:␣' -- Define which helper symbols to show
vim.o.list              = true                                 -- Show some helper symbols

vim.opt.shortmess:append('W')         -- Reduce command line messages (No "written" message)
vim.cmd('filetype plugin indent on')  -- Enable all filetype plugins
vim.diagnostic.config({
  virtual_text = true,
})

--
-- [[ keymaps ]]
--
local map = vim.keymap.set

-- visual line j/k navigation when no [count] is given
map({ 'n', 'x' }, 'j', [[v:count == 0 ? 'gj' : 'j']], { expr = true })
map({ 'n', 'x' }, 'k', [[v:count == 0 ? 'gk' : 'k']], { expr = true })

-- powerful escape
map({ 'i', 's', 'n' }, '<esc>', function()
  -- clear multicursors, exit snippets, and stop search highlights
  local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  if vim.snippet.active() then vim.snippet.stop() end
  vim.cmd('noh')
  return '<esc>'
end, { desc = 'Escape, clear hlsearch, and stop snippets', expr = true })

map('t', '<esc><esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- stay in visual mode when indenting
map('v', '>', '>gv')
map('v', '<', '<gv')

-- leader yank/paste for working with system clipboard
map({ 'n', 'x' }, '<leader>y', '"+y', { desc = 'Yank to system clipboard' })
map('n', '<leader>Y', '"+y$', { desc = 'Yank line to system clipboard' })
map('n', '<leader>p', '"+p', { desc = 'Paste from system clipboard after cursor' })
map('n', '<leader>P', '"+P', { desc = 'Paste from system clipboard before cursor' })

-- paste in visual mode from system clipboard without overwriting
map('x', '<leader>p', '"+P', { desc = 'Paste from system clipboard into selection' })
map('x', '<leader>P', '"+P', { desc = 'Paste from system clipboard into selection' })

-- easier window navigation keymaps
map('n', '<C-h>', '<C-w>h', { desc = 'Focus on left window' })
map('n', '<C-j>', '<C-w>j', { desc = 'Focus on below window' })
map('n', '<C-k>', '<C-w>k', { desc = 'Focus on above window' })
map('n', '<C-l>', '<C-w>l', { desc = 'Focus on right window' })

-- find symbols
map('n', 'gs', '<Cmd>Pick lsp scope="document_symbol"<CR>',  { desc = 'Document Symbols' })
map('n', 'gS', '<Cmd>Pick lsp scope="workspace_symbol"<CR>', { desc = 'Workspace Symbols' })

-- various MiniPick keymaps
local toggle_explorer = function ()
  if not MiniFiles.close() then MiniFiles.open(vim.api.nvim_buf_get_name(0)) end
end
local explore_quickfix = function()
  vim.cmd(vim.fn.getqflist({ winid = true }).winid ~= 0 and 'cclose' or 'copen')
end
map('n','<Leader>e', toggle_explorer,                               { desc = 'file [E]xplorer' })
map('n','<Leader>q', explore_quickfix,                              { desc = '[Q]uickfix list' })
map('n','<Leader>fa', '<Cmd>Pick git_hunks scope="staged"<CR>',     { desc = 'Added hunks (all)' })
map('n','<Leader>fc', '<Cmd>Pick git_commits<CR>',                  { desc = 'Commits (all)' })
map('n','<Leader>fd', '<Cmd>Pick diagnostic scope="all"<CR>',       { desc = 'Diagnostic workspace' })
map('n','<Leader>fD', '<Cmd>Pick diagnostic scope="current"<CR>',   { desc = 'Diagnostic buffer' })
map('n','<Leader>ff', '<Cmd>Pick files<CR>',                        { desc = 'Files' })
map('n','<Leader>fg', '<Cmd>Pick grep_live<CR>',                    { desc = 'Grep live' })
map('n','<Leader>fr', '<Cmd>Pick resume<CR>',                       { desc = 'Resume' })

--
-- [[ autocommands ]]
--
local augroup = vim.api.nvim_create_augroup('MyAutocmds', {})
local autocmd = vim.api.nvim_create_autocmd

-- highlight text on yank
autocmd('TextYankPost', {
  group = augroup,
  pattern = '*',
  callback = function() vim.hl.hl_op() end,
  desc = 'Highlight yanked text'
})

-- switch between relative/absolute line numbers when in normal/insert mode (credit https://github.com/sitiom/nvim-numbertoggle for the code)
autocmd({ "BufEnter", "FocusGained", "InsertLeave", "CmdlineLeave", "WinEnter" }, {
  group = augroup,
  callback = function()
    if vim.o.nu and vim.api.nvim_get_mode().mode ~= "i" then
      vim.opt.relativenumber = true
    end
  end,
})
autocmd({ "BufLeave", "FocusLost", "InsertEnter", "CmdlineEnter", "WinLeave" }, {
  group = augroup,
  callback = function()
    if vim.o.nu then
      vim.opt.relativenumber = false
    end
  end,
})

--
-- [[ plugins ]]
--
local misc = require('mini.misc')
local now = function(f) misc.safely('now', f) end
local later = function(f) misc.safely('later', f) end
local now_if_args = vim.fn.argc(-1) > 0 and now or later
local languages = { 'odin', 'python', 'rust' }

vim.pack.add({
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
})

now(function()
  vim.cmd.colorscheme('catppuccin-nvim')
  require('mini.icons').setup()
  require('mini.notify').setup()
  require('mini.statusline').setup()
  require('mini.statuscolumn').setup()
end)

now_if_args(function()
  misc.setup_auto_root()
  misc.setup_restore_cursor()
  misc.setup_termbg_sync()
end)

now_if_args(function()
  require('mini.files').setup({ windows = { preview = true } })
  autocmd('User', {
    pattern = 'MiniFilesExplorerOpen',
    desc = 'Add bookmarks',
    callback = function()
      MiniFiles.set_bookmark('c', vim.fn.stdpath('config'), { desc = 'Config' })
      MiniFiles.set_bookmark('p', vim.fn.stdpath('data') .. '/site/pack/core/opt', { desc = 'Plugins' })
      MiniFiles.set_bookmark('w', vim.fn.getcwd, { desc = 'Working directory' })
    end,
  })
end)

now_if_args(function()
  -- enable lsp and set up tree-sitter autocmd
  vim.lsp.enable({ 'lua_ls', 'ty', 'ols' })
  autocmd('FileType', {
    pattern = languages,
    callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
  })
end)

later(function()
  MiniIcons.tweak_lsp_kind()
  require('mini.ai').setup()
  require('mini.bracketed').setup()
  require('mini.diff').setup()
  require('mini.extra').setup()
  require('mini.pick').setup()
  require('blink.cmp').setup()
  require('nvim-treesitter').install(languages)
end)

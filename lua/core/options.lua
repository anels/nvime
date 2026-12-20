local opt = vim.opt

-- General Settings
opt.history = 10000
opt.hidden = true
opt.timeoutlen = 500
opt.updatetime = 300
opt.virtualedit = "block"

-- File handling
opt.autoread = true
opt.autowrite = false
opt.viewoptions:append("slash,unix")

-- Backup, swap and undo
opt.backup = false
opt.writebackup = false
opt.undofile = true
opt.undolevels = 1000
-- Neovim handles undodir automatically in stdpath('data')/undo

-- Input and clipboard
if vim.fn.has("win32") == 1 or vim.fn.has("clipboard") == 1 then
  opt.clipboard:append("unnamedplus") -- Use system clipboard
end
opt.mouse = "a"
opt.whichwrap:append("<,>,[,],b,s")

-- User Interface
opt.title = true
opt.shortmess:append("atI")
opt.number = true
opt.numberwidth = 3
opt.cursorline = true
opt.signcolumn = "yes"
opt.colorcolumn = "+1"

-- Visual Indicators
opt.showmatch = true
opt.matchtime = 2
opt.matchpairs:append("<:>")
opt.list = true
opt.listchars = {
  tab = "│ ",
  trail = "·",
  extends = "❯",
  precedes = "❮",
}
opt.showbreak = "↪"

-- Completion and Menu
opt.pumheight = 10
opt.wildmode = "longest:full,full"
opt.complete = ".,w,b,k,t,i"
opt.completeopt = { "menu", "menuone", "noselect" }

-- Text Editing & Indentation
opt.autoindent = true
opt.shiftwidth = 4
opt.shiftround = true
opt.expandtab = true
opt.softtabstop = 4
opt.tabstop = 4
opt.smarttab = true

-- Text formatting
opt.wrap = true
opt.linebreak = true
opt.textwidth = 80
opt.formatoptions:append("jn")
opt.formatoptions:remove("t")
opt.scrolloff = 3
opt.sidescrolloff = 10
opt.sidescroll = 1

-- Search
opt.ignorecase = true
opt.smartcase = true

-- Folding (treesitter when a parser is available)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldcolumn = "2"

-- Diff mode
opt.diffopt:append("algorithm:histogram")
opt.diffopt:append("indent-heuristic")

-- Encoding
opt.fileencodings = "utf-8,gbk,chinese,latin1"

-- Autocommands
local augroup = vim.api.nvim_create_augroup("vimrc_general", { clear = true })

-- Cursor line only in active window and not in insert mode
vim.api.nvim_create_autocmd({ "WinLeave", "InsertEnter" }, {
  group = augroup,
  callback = function()
    vim.opt_local.cursorline = false
  end,
})

vim.api.nvim_create_autocmd({ "WinEnter", "InsertLeave" }, {
  group = augroup,
  callback = function()
    vim.opt_local.cursorline = true
  end,
})

-- Only show trailing whitespace when not in insert mode
vim.api.nvim_create_autocmd("InsertEnter", {
  group = augroup,
  callback = function()
    local listchars = vim.opt_local.listchars:get()
    listchars.trail = nil
    vim.opt_local.listchars = listchars
  end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = augroup,
  callback = function()
    local listchars = vim.opt_local.listchars:get()
    listchars.trail = "·"
    vim.opt_local.listchars = listchars
  end,
})

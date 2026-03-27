-- Key mappings migrated from vime-shortcut.vim
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Navigation and Movement
-- Make j and k work with wrapped lines
map({"n", "v"}, "j", "gj", opts)
map({"n", "v"}, "k", "gk", opts)

-- Beginning and end of line
map("n", "B", "^", opts)
map("n", "E", "$", opts)
map("n", "$", "<nop>", opts)
map("n", "^", "<nop>", opts)

-- Keep cursor position when joining lines
map("n", "J", "mzJ`z", opts)
-- Join lines and remove extra space
map("n", "K", "Jx", opts)

-- Select just pasted text
map("n", "gV", "`[v`]", opts)

-- Space to toggle folds
map("n", "<Space>", function()
  return vim.fn.foldlevel('.') > 0 and 'za' or '<Space>'
end, { expr = true, silent = true })
map("v", "<Space>", "zf", opts)

-- Same when jumping in jumplist
map("n", "g;", "g;zz", opts)
map("n", "g,", "g,zz", opts)

-- Use Tab instead of % for bracket matching
map({"n", "v"}, "<Tab>", "%", opts)

-- Editing and Text Manipulation
map("n", "<C-a>", "ggvG$", opts)

-- Quick escape from insert mode
map("i", "jk", "<esc>", opts)

-- Keep visual block highlighted when indenting
map("v", ">>", ">gv", opts)
map("v", "<<", "<gv", opts)

-- Repeat last substitution, including flags
map({"n", "x"}, "&", ":&&<CR>", opts)

-- Custom functions integrated
map("n", "<Leader>q", function()
  require("core.functions").CleanupBuffer(1)
  vim.cmd("let @/=''")
end, opts)

map("n", "<F4>", function()
  vim.cmd("w")
  require("core.functions").CleanupBuffer(1)
  vim.cmd("noh")
end, opts)

map("n", "<leader><space>", ":noh<CR>", opts)

-- Visual search
map("v", "*", function()
  require("core.functions").VSetSearch()
  vim.cmd("normal! //\\<CR>")
end, opts)

map("v", "#", function()
  require("core.functions").VSetSearch()
  vim.cmd("normal! ??\\<CR>")
end, opts)

-- Leader Key operations
map("n", "<Leader>ea", function()
  vim.cmd("NvimTreeOpen " .. vim.fn.stdpath("config"))
end, opts)
map("n", "<Leader>ev", ":vsp $MYVIMRC<CR>", opts)
map("n", "<Leader>ee", ":tabedit " .. vim.fn.stdpath("config") .. "/init.lua<CR>", opts)
map("n", "<Leader>ep", ":tabedit " .. vim.fn.stdpath("config") .. "/lua/plugins/init.lua<CR>", opts)
map("n", "<Leader>eg", ":tabedit " .. vim.fn.stdpath("config") .. "/lua/core/options.lua<CR>", opts)
map("n", "<Leader>es", ":tabedit " .. vim.fn.stdpath("config") .. "/lua/core/keymaps.lua<CR>", opts)
map("n", "<Leader>ef", ":tabedit " .. vim.fn.stdpath("config") .. "/lua/core/functions.lua<CR>", opts)


map("n", "<leader>m", ":silent make|redraw!|cw<CR>", opts)

-- Yank to system clipboard
map("v", "<leader>y", '"+y', opts)

-- Quick exit (save and quit)
map("n", "Q", ":x<cr>", opts)

-- Tab Management
map("n", "<C-t>", ":tabnew<cr>", opts)
map("n", "<C-w>", ":tabclose<cr>", opts)
map("n", "<C-Tab>", ":tabnext<cr>", opts)
map("n", "<C-S-Tab>", ":tabprevious<cr>", opts)

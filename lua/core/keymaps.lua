-- Key mappings migrated from vime-shortcut.vim
local map = vim.keymap.set
local opts = { silent = true }

-- Navigation and Movement
-- Make j and k work with wrapped lines
map({ "n", "v" }, "j", "gj", opts)
map({ "n", "v" }, "k", "gk", opts)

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

-- Space toggles a fold when on one, otherwise inserts a space
map("n", "<Space>", function()
  local lnum = vim.fn.line(".")
  local on_fold = vim.fn.foldclosed(lnum) ~= -1 or vim.fn.foldlevel(lnum) > vim.fn.foldlevel(lnum - 1)
  return on_fold and "za" or "<Space>"
end, { expr = true, silent = true, desc = "Toggle fold or insert space" })
map("v", "<Space>", "zf", opts)

-- Same when jumping in jumplist
map("n", "g;", "g;zz", opts)
map("n", "g,", "g,zz", opts)

-- Use Tab instead of % for bracket matching
map({ "n", "v" }, "<Tab>", "%", opts)

-- Editing and Text Manipulation
-- Select the whole buffer (<C-a> stays the increment command)
map("n", "<leader>a", "ggvG$", { silent = true, desc = "Select all" })

-- Keep visual block highlighted when indenting
map("v", ">>", ">gv", opts)
map("v", "<<", "<gv", opts)

-- Repeat last substitution, including flags
map({ "n", "x" }, "&", ":&&<CR>", opts)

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
map("n", "<Leader>ev", ":vsp $MYVIMRC<CR>", opts)
map("n", "<Leader>ee", ":tabedit " .. vim.fn.stdpath("config") .. "/init.lua<CR>", opts)
map("n", "<Leader>eg", ":tabedit " .. vim.fn.stdpath("config") .. "/lua/core/options.lua<CR>", opts)
map("n", "<Leader>es", ":tabedit " .. vim.fn.stdpath("config") .. "/lua/core/keymaps.lua<CR>", opts)
map("n", "<Leader>ef", ":tabedit " .. vim.fn.stdpath("config") .. "/lua/core/functions.lua<CR>", opts)
map("n", "<Leader>ep", function()
  require("oil").open(vim.fn.stdpath("config") .. "/lua/plugins")
end, { silent = true, desc = "Edit plugin specs" })

-- Reload the configuration
map("n", "<leader>sv", ":source $MYVIMRC<CR>", { silent = true, desc = "Source config" })

map("n", "<leader>m", function()
  if vim.fn.expand("%") ~= "" then
    vim.cmd("write")
  end
  pcall(vim.cmd, "silent make")
  vim.cmd("redraw!")
  pcall(vim.cmd, "cw")
end, opts)

-- Yank to system clipboard
map("v", "<leader>y", '"+y', opts)

-- Quick exit (save and quit)
map("n", "Q", ":x<cr>", opts)

-- Tab Management
map("n", "<leader>t", ":tabnew<cr>", { silent = true, desc = "New tab" })
map("n", "<leader>x", ":tabclose<cr>", { silent = true, desc = "Close tab" })
map("n", "<C-Tab>", ":tabnext<cr>", opts)
map("n", "<C-S-Tab>", ":tabprevious<cr>", opts)

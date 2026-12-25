-- Key mappings migrated from vime-shortcut.vim
local map = vim.keymap.set
local opts = { silent = true }

-- Navigation and Movement
-- Make j and k work with wrapped lines
map({ "n", "v" }, "j", "gj", opts)
map({ "n", "v" }, "k", "gk", opts)

-- Beginning and end of line (^ and $ work too)
map("n", "B", "^", opts)
map("n", "E", "$", opts)

-- Keep cursor position when joining lines
map("n", "J", "mzJ`z", opts)
-- Join lines and remove extra space
map("n", "K", "Jx", opts)

-- Select just pasted text
map("n", "gV", "`[v`]", { silent = true, desc = "Select pasted text" })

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
local function save_file()
  -- "acwrite" is a buffer that a plugin writes, such as an Oil listing
  if vim.bo.buftype ~= "" and vim.bo.buftype ~= "acwrite" then
    return
  end
  if vim.fn.expand("%") ~= "" then
    vim.cmd("write")
  elseif vim.bo.modified then
    vim.notify("Not saved: this buffer has no file name", vim.log.levels.WARN)
  end
end

map("n", "<Leader>q", function()
  require("core.functions").CleanupBuffer(1)
  vim.cmd("let @/=''")
end, { silent = true, desc = "Strip trailing whitespace" })

map("n", "<F4>", function()
  require("core.functions").CleanupBuffer(1)
  save_file()
  vim.cmd("noh")
end, opts)

map("n", "<leader><space>", ":noh<CR>", { silent = true, desc = "Clear search highlight" })

-- Visual * and # are Neovim's own defaults (:help v_star-default). Do not remap them.

-- Leader Key operations
map("n", "<Leader>ev", ":vsp $MYVIMRC<CR>", { silent = true, desc = "init.lua in a split" })
for key, file in pairs({
  ee = { "/init.lua", "init.lua" },
  eg = { "/lua/core/options.lua", "Options" },
  es = { "/lua/core/keymaps.lua", "Key mappings" },
  ef = { "/lua/core/functions.lua", "Functions" },
}) do
  map("n", "<Leader>" .. key, ":tabedit " .. vim.fn.stdpath("config") .. file[1] .. "<CR>", {
    silent = true,
    desc = file[2],
  })
end
map("n", "<Leader>ep", function()
  require("oil").open(vim.fn.stdpath("config") .. "/lua/plugins")
end, { silent = true, desc = "Edit plugin specs" })

map("n", "<leader>m", function()
  save_file()
  pcall(vim.cmd, "silent make")
  vim.cmd("redraw!")
  pcall(vim.cmd, "cw")
end, { silent = true, desc = "Save and run make" })

-- Yank to system clipboard
map("v", "<leader>y", '"+y', { silent = true, desc = "Copy to system clipboard" })

-- Quick exit (save and quit)
map("n", "Q", ":x<cr>", opts)

-- Tab Management
map("n", "<leader>t", ":tabnew<cr>", { silent = true, desc = "New tab" })
map("n", "<leader>x", function()
  if vim.fn.tabpagenr("$") == 1 then
    vim.notify("This is the only tab")
  else
    vim.cmd.tabclose()
  end
end, { silent = true, desc = "Close tab" })
map("n", "<C-Tab>", ":tabnext<cr>", opts)
map("n", "<C-S-Tab>", ":tabprevious<cr>", opts)

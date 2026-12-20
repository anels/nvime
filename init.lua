-- init.lua
-- Main entry point for the nvime configuration

-- Ensure mapleader is set before lazy.nvim and keymaps
vim.g.mapleader = ","
vim.g.maplocalleader = ","

-- Let oil.nvim own directory buffers and stop netrw from loading
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("core.options")
require("core.functions")
require("core.keymaps")

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to install lazy.nvim:\n" .. output, vim.log.levels.ERROR)
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

-- Native LSP wiring (Neovim 0.11+); server configs live in lsp/.
-- Must run before buffers are loaded so vim.lsp.enable can hook FileType.
require("core.lsp")

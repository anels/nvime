-- init.lua
-- Main entry point for the new nvime configuration

-- Ensure mapleader is set before lazy.nvim and keymaps
vim.g.mapleader = ","
vim.g.maplocalleader = ","

require("core.options")
require("core.functions")
require("core.keymaps")

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

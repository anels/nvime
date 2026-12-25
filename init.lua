-- init.lua
-- Main entry point for the nvime configuration

-- Neovim 0.13 is the floor (README, CI pin). It also ships the default visual * and # that keymaps.lua relies on.
if vim.fn.has("nvim-0.13") == 0 then
  vim.notify("nvime needs Neovim 0.13 or newer", vim.log.levels.ERROR)
  return
end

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

  -- Move to the locked version: the first install writes lazy.nvim's own commit back to the lockfile
  local read, lock = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json"), "\n"))
  end)
  local commit = read and vim.tbl_get(lock, "lazy.nvim", "commit")
  if commit then
    output = vim.fn.system({ "git", "-C", lazypath, "checkout", "--quiet", commit })
    if vim.v.shell_error ~= 0 then
      vim.notify("Using the latest lazy.nvim, not the locked one:\n" .. output, vim.log.levels.WARN)
    end
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

-- Native LSP wiring (Neovim 0.11+); server configs live in lsp/.
-- Must run before buffers are loaded so vim.lsp.enable can hook FileType.
require("core.lsp")

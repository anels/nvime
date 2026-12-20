-- Shared indentation helpers for after/ftplugin files
local M = {}

function M.spaces(n)
  vim.opt_local.expandtab = true
  vim.opt_local.shiftwidth = n
  vim.opt_local.softtabstop = n
end

function M.tabs(n)
  vim.opt_local.expandtab = false
  vim.opt_local.shiftwidth = n or 4
  vim.opt_local.softtabstop = 0
end

return M

-- Custom functions migrated from vime-function.vim
local M = {}

-- CleanupBuffer: Removes trailing whitespace and excess blank lines
function M.CleanupBuffer(keep)
  keep = keep or 1
  if vim.bo.binary or not vim.bo.modifiable then
    return
  end

  -- Save cursor position
  local cursor = vim.api.nvim_win_get_cursor(0)

  -- Remove trailing whitespace
  vim.cmd([[%s/\s\+$//ge]])

  -- Remove excess blank lines at the end of the file
  local lastline = vim.api.nvim_buf_line_count(0)
  local default_lastline = lastline
  while default_lastline > 0 do
    local line = vim.fn.getline(default_lastline)
    if line ~= "" then
      break
    end
    default_lastline = default_lastline - 1
  end

  local start_del = default_lastline + 1 + keep
  if start_del <= lastline then
    vim.cmd(tostring(start_del) .. "," .. tostring(lastline) .. "d")
  end

  -- Restore cursor position (ensure it doesn't exceed new buffer length)
  local new_max = vim.api.nvim_buf_line_count(0)
  if cursor[1] > new_max then
    cursor[1] = new_max
  end
  vim.api.nvim_win_set_cursor(0, cursor)
end

-- Global references if needed
return M

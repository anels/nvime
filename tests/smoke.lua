-- Headless smoke test, run inside the config:
--   nvim --headless "+luafile tests/smoke.lua"
-- Exits non-zero when any check fails.
local failures = {}

local function check(name, ok, detail)
  if ok then
    io.write("ok   " .. name .. "\n")
  else
    io.write("FAIL " .. name .. (detail ~= nil and (": " .. tostring(detail)) or "") .. "\n")
    table.insert(failures, name)
  end
end

-- Every Lua file in the repo parses
for _, file in ipairs(vim.fn.glob("**/*.lua", false, true)) do
  local chunk, err = loadfile(file)
  check("parses " .. file, chunk ~= nil, err)
end

-- lazy.nvim loads and the plugin budget holds
local ok, lazy = pcall(require, "lazy")
check("lazy.nvim loads", ok)
if ok then
  local count = #lazy.plugins()
  check("plugin count <= 18", count <= 18, count)
end

-- Vim defaults are restored
for _, key in ipairs({ "<C-w>", "<C-a>", "<C-t>" }) do
  check("default restored " .. key, vim.fn.maparg(key, "n") == "")
end

-- Custom mappings exist
for _, key in ipairs({ ",a", ",k", ",t", ",x", ",sv", ",w", ",f" }) do
  check("mapped " .. key, vim.fn.maparg(key, "n") ~= "")
end

-- Core options
check("foldmethod is expr", vim.o.foldmethod == "expr")
check("autowrite is off", vim.o.autowrite == false)
check("hidden is on", vim.o.hidden == true)
check("swapfile is on", vim.bo.swapfile == true)

-- mini.nvim loads lazily on BufReadPre
local tmp = vim.fn.tempname() .. ".txt"
vim.fn.writefile({ "hello" }, tmp)
vim.cmd.edit(tmp)
check("mini loads on BufReadPre", package.loaded["mini.indentscope"] ~= nil)
vim.fn.delete(tmp)

-- LSP configs are discovered from lsp/
for _, name in ipairs({ "lua_ls", "pyright", "ts_ls" }) do
  check("lsp config " .. name, vim.lsp.config[name] ~= nil)
end
check("LspAttach handler registered", #vim.api.nvim_get_autocmds({ event = "LspAttach" }) > 0)

-- Per-language indentation from after/ftplugin
local expected = {
  go = { expandtab = false, shiftwidth = 4 },
  make = { expandtab = false, shiftwidth = 4 },
  lua = { expandtab = true, shiftwidth = 2 },
  javascript = { expandtab = true, shiftwidth = 2 },
  json = { expandtab = true, shiftwidth = 2 },
  yaml = { expandtab = true, shiftwidth = 2 },
  python = { expandtab = true, shiftwidth = 4 },
  text = { expandtab = true, shiftwidth = 4 },
}
for ft, want in pairs(expected) do
  vim.cmd("enew")
  vim.bo.filetype = ft
  check(("indent %s expandtab"):format(ft), vim.bo.expandtab == want.expandtab, vim.bo.expandtab)
  check(("indent %s shiftwidth"):format(ft), vim.bo.shiftwidth == want.shiftwidth, vim.bo.shiftwidth)
end
vim.cmd("enew")

if #failures > 0 then
  io.write(("\n%d failure(s)\n"):format(#failures))
  vim.cmd("cq")
else
  io.write("\nall checks passed\n")
  vim.cmd("qa")
end

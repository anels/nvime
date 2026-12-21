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

local function run()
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
  for _, key in ipairs({ ",a", ",k", ",t", ",x", ",w", ",o" }) do
    check("mapped " .. key, vim.fn.maparg(key, "n") ~= "")
  end

  -- The mapping removed on purpose stays gone (lazy.nvim cannot re-source init.lua)
  check("removed ,sv stays unmapped", vim.fn.maparg(",sv", "n") == "")

  -- No leader mapping is a prefix of another one, or the shorter key stalls for 'timeoutlen'
  local leader_keys = {}
  for _, mode in ipairs({ "n", "x" }) do
    for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
      if vim.startswith(map.lhs, vim.g.mapleader) and #map.lhs > #vim.g.mapleader then
        table.insert(leader_keys, { mode = mode, lhs = map.lhs })
      end
    end
  end
  check("leader mappings are found", #leader_keys > 0, #leader_keys)
  local clashes = {}
  for _, short in ipairs(leader_keys) do
    for _, long in ipairs(leader_keys) do
      if short.mode == long.mode and short.lhs ~= long.lhs and vim.startswith(long.lhs, short.lhs) then
        table.insert(clashes, ("%s: %s / %s"):format(short.mode, short.lhs, long.lhs))
      end
    end
  end
  check("no leader mapping is a prefix of another", #clashes == 0, table.concat(clashes, ", "))

  -- Visual * and # are Neovim's own defaults, not a config override
  for _, key in ipairs({ "*", "#" }) do
    local desc = vim.fn.maparg(key, "x", false, true).desc or ""
    check(
      "visual " .. key .. " is the Neovim default",
      vim.startswith(desc, ":help v_") and vim.endswith(desc, "-default"),
      desc
    )
  end

  -- ... and they search the selection literally, in the right direction, and n/N follow that direction
  vim.cmd("enew")
  vim.bo.buftype = "nofile"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "foo a", "x", "foo b", "foo c", "foo d" })
  local function cursor_is(want)
    return vim.deep_equal(vim.api.nvim_win_get_cursor(0), want)
  end
  vim.api.nvim_win_set_cursor(0, { 5, 0 })
  vim.cmd("silent normal viw#")
  check("visual # jumps to the previous match", cursor_is({ 4, 0 }), vim.inspect(vim.api.nvim_win_get_cursor(0)))
  check("visual # makes n go backward", vim.v.searchforward == 0, vim.v.searchforward)
  vim.cmd("silent normal n")
  check("n after visual # continues backward", cursor_is({ 3, 0 }), vim.inspect(vim.api.nvim_win_get_cursor(0)))
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  vim.cmd("silent normal viw*")
  check("visual * jumps to the next match", cursor_is({ 3, 0 }), vim.inspect(vim.api.nvim_win_get_cursor(0)))
  check("visual * makes n go forward", vim.v.searchforward == 1, vim.v.searchforward)
  vim.cmd("silent normal n")
  check("n after visual * continues forward", cursor_is({ 4, 0 }), vim.inspect(vim.api.nvim_win_get_cursor(0)))
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "a.b", "axb", "a.b" })
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  vim.cmd("silent normal viW*")
  check("visual * treats '.' literally", cursor_is({ 3, 0 }), vim.inspect(vim.api.nvim_win_get_cursor(0)))

  -- init.lua refuses to run on a Neovim older than 0.13: fake an old version and run it again.
  -- Exactly one error message must come out, and nothing may run after the guard.
  local real_has, real_notify = vim.fn.has, vim.notify
  local notices = {}
  vim.fn.has = function(feature)
    if feature == "nvim-0.13" then
      return 0
    end
    return real_has(feature)
  end
  vim.notify = function(msg)
    table.insert(notices, msg)
  end
  local guard_ok, guard_err = pcall(dofile, "init.lua")
  vim.fn.has, vim.notify = real_has, real_notify
  check("init.lua runs on the fake old version", guard_ok, guard_err)
  check(
    "version guard prints one message",
    #notices == 1 and tostring(notices[1]):find("0.13", 1, true) ~= nil,
    vim.inspect(notices)
  )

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
end

-- An uncaught Lua error would leave headless Neovim waiting forever, so turn it into a failure.
local ran, run_err = xpcall(run, debug.traceback)
if not ran then
  check("smoke test runs to the end", false, run_err)
end

if #failures > 0 then
  io.write(("\n%d failure(s): %s\n"):format(#failures, table.concat(failures, ", ")))
  vim.cmd("cq")
else
  io.write("\nall checks passed\n")
  -- qa! so a modified scratch buffer left behind cannot block the exit
  vim.cmd("qa!")
end

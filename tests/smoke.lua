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

  -- Every start screen entry runs a command that exists before any key has loaded a plugin
  local actions = 0
  for _, item in ipairs(vim.tbl_get(package.loaded, "mini.starter", "config", "items") or {}) do
    if type(item) == "table" and type(item.action) == "string" then
      actions = actions + 1
      local command = item.action:match("^%a+")
      check("start screen command :" .. command, vim.fn.exists(":" .. command) > 0)
    end
  end
  check("the start screen has entries", actions > 0, actions)

  -- Vim defaults are restored
  for _, key in ipairs({ "<C-w>", "<C-a>", "<C-t>", "$", "^" }) do
    check("default restored " .. key, vim.fn.maparg(key, "n") == "")
  end

  -- Custom mappings exist
  for _, key in ipairs({ ",a", ",k", ",t", ",x", ",w", ",o", ",ff", ",fr", ",fc" }) do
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
        check(("menu name for %s %s"):format(mode, map.lhs), (map.desc or "") ~= "")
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

  local function press(key)
    return pcall(function()
      vim.fn.maparg(key, "n", false, true).callback()
    end)
  end

  -- Closing the only tab says so instead of raising E784
  local tab_ok, tab_err = press(",x")
  check(",x on the only tab raises no error", tab_ok, tab_err)
  check(",x keeps the only tab", vim.fn.tabpagenr("$") == 1)
  vim.cmd("tabnew")
  press(",x")
  check(",x closes a second tab", vim.fn.tabpagenr("$") == 1)

  -- <C-p> finds files on the start screen too
  vim.cmd("enew")
  local starter_ok, starter_err = pcall(function()
    require("mini.starter").open()
  end)
  check("the start screen opens", starter_ok and vim.bo.filetype == "ministarter", starter_err)
  check("<C-p> is not taken by the start screen", vim.fn.maparg("<C-p>", "n", false, true).buffer ~= 1)

  -- A folder opens in Oil, and ,w never drops unsaved edits of the listing
  vim.cmd("enew")
  vim.cmd.edit(".")
  vim.wait(2000, function()
    return vim.bo.filetype == "oil" and vim.bo.modifiable
  end)
  check("a folder opens in Oil", vim.bo.filetype == "oil", vim.bo.filetype)
  vim.api.nvim_buf_set_lines(0, -1, -1, false, { "pending.txt" })
  press(",w")
  check(",w keeps a listing with unsaved edits", vim.bo.filetype == "oil" and vim.bo.modified)
  vim.bo.modified = false
  press(",w")
  check(",w closes a listing without edits", vim.bo.filetype ~= "oil", vim.bo.filetype)

  -- <F4> cleans up first, so the saved file is clean and nothing is left unsaved
  local saved = vim.fn.tempname() .. ".txt"
  vim.cmd.edit(saved)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "text   " })
  press("<F4>")
  check("<F4> leaves nothing unsaved", not vim.bo.modified)
  check("<F4> saves the cleaned text", vim.deep_equal(vim.fn.readfile(saved), { "text" }))
  vim.fn.delete(saved)

  -- ... it says so when there is no file name to save to
  local said, notify = {}, vim.notify
  vim.notify = function(msg)
    table.insert(said, msg)
  end
  vim.cmd("enew")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "text" })
  press("<F4>")
  vim.notify = notify
  check("<F4> reports a buffer without a name", #said == 1, vim.inspect(said))
  vim.bo.modified = false

  -- ... and it still saves buffers that a plugin writes, such as an Oil listing
  vim.cmd("enew")
  vim.api.nvim_buf_set_name(0, "smoke://listing")
  vim.bo.buftype = "acwrite"
  local writes = 0
  vim.api.nvim_create_autocmd("BufWriteCmd", {
    buffer = 0,
    callback = function()
      writes = writes + 1
    end,
  })
  press("<F4>")
  check("<F4> saves a buffer that a plugin writes", writes == 1, writes)
  vim.bo.modified = false

  -- These keys raise no error in a read-only screen such as the start screen (,m still runs make)
  vim.cmd("enew")
  vim.api.nvim_buf_set_name(0, "smoke://screen")
  vim.bo.buftype = "nofile"
  vim.bo.modifiable = false
  for _, key in ipairs({ ",q", ",m", "<F4>" }) do
    local key_ok, key_err = press(key)
    check(key .. " raises no error in a read-only screen", key_ok, key_err)
  end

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

  -- mini.nvim loads at startup, because the start screen opens on VimEnter
  check("the start screen is set up", package.loaded["mini.starter"] ~= nil)
  check("indent guides are set up", package.loaded["mini.indentscope"] ~= nil)

  -- LSP configs are discovered from lsp/
  for _, name in ipairs({ "lua_ls", "pyright", "ts_ls" }) do
    check("lsp config " .. name, vim.lsp.config[name] ~= nil)
  end
  check("LspAttach handler registered", #vim.api.nvim_get_autocmds({ event = "LspAttach" }) > 0)

  -- A missing language server is reported once, with the command that installs it
  local real_executable = vim.fn.executable
  local missing = {}
  vim.fn.executable = function()
    return 0
  end
  vim.notify = function(msg)
    table.insert(missing, msg)
  end
  local lsp_ok, lsp_err = pcall(dofile, "lua/core/lsp.lua")
  press(",k")
  check(",k says that no server is running", #missing == 1, vim.inspect(missing))
  missing = {}
  vim.cmd("enew")
  vim.bo.buftype = "nofile" -- a preview window is not a file
  vim.bo.filetype = "python"
  local preview_autocmds = #vim.api.nvim_get_autocmds({ group = "nvime_lsp_missing", event = "User" })
  check("a preview does not use up the reminder", preview_autocmds == 0, preview_autocmds)
  for _ = 1, 2 do
    vim.cmd("enew")
    vim.bo.filetype = "python"
  end
  -- This runs before VimEnter, so the report waits for VeryLazy, which a headless Neovim never sends
  vim.wait(50)
  check("the reminder waits for VeryLazy", #missing == 0, vim.inspect(missing))
  vim.api.nvim_exec_autocmds("User", { group = "nvime_lsp_missing", pattern = "VeryLazy" })
  vim.wait(200, function()
    return #missing > 1
  end)
  vim.fn.executable, vim.notify = real_executable, real_notify
  check("lsp.lua runs without any server", lsp_ok, lsp_err)
  check(
    "a missing server is reported once",
    #missing == 1 and tostring(missing[1]):find(":MasonInstall pyright", 1, true) ~= nil,
    vim.inspect(missing)
  )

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

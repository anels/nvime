-- Native LSP wiring: server configs are auto-discovered from lsp/<name>.lua
-- Only enable servers whose executable is actually installed (see :Mason).
local servers = {
  lua_ls = { exe = "lua-language-server", package = "lua-language-server" },
  pyright = { exe = "pyright-langserver", package = "pyright" },
  ts_ls = { exe = "typescript-language-server", package = "typescript-language-server" },
}

-- Without its server a file gets no diagnostics or hover, so name the fix on the first such file.
local missing_group = vim.api.nvim_create_augroup("nvime_lsp_missing", { clear = true })
local function report_missing(name, package)
  vim.api.nvim_create_autocmd("FileType", {
    group = missing_group,
    pattern = vim.lsp.config[name].filetypes,
    callback = function(args)
      if vim.bo[args.buf].buftype ~= "" then
        return -- a preview or another plugin's window: wait for a real file
      end
      local report = vim.schedule_wrap(function()
        local message = "No diagnostics or hover for %s yet. Run :MasonInstall %s, then restart Neovim."
        vim.notify(message:format(args.match, package), vim.log.levels.WARN)
      end)
      if vim.v.vim_did_enter == 1 then
        report()
      else
        -- `nvim file.py`: noice loads on VeryLazy, and a message sent before that is never shown
        vim.api.nvim_create_autocmd("User", {
          group = missing_group,
          pattern = "VeryLazy",
          once = true,
          callback = function()
            report()
          end,
        })
      end
      return true -- once per session
    end,
  })
end

local enabled = {}
for name, server in pairs(servers) do
  if vim.fn.executable(server.exe) == 1 then
    table.insert(enabled, name)
  else
    report_missing(name, server.package)
  end
end
vim.lsp.enable(enabled)

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  update_in_insert = false,
})

-- Neovim's built-in LSP completion (no completion plugin needed)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end
  end,
})

-- K is mapped to "Jx" in core/keymaps.lua, so hover gets a leader key.
vim.keymap.set("n", "<leader>k", function()
  if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/hover" }) > 0 then
    vim.lsp.buf.hover()
  else
    vim.notify("No language server is running for this file (see :Mason)", vim.log.levels.WARN)
  end
end, { desc = "Hover" })

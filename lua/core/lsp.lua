-- Native LSP wiring: server configs are auto-discovered from lsp/<name>.lua
-- Only enable servers whose executable is actually installed (see :Mason).
local servers = {
  lua_ls = "lua-language-server",
  pyright = "pyright-langserver",
  ts_ls = "typescript-language-server",
}
local enabled = {}
for name, exe in pairs(servers) do
  if vim.fn.executable(exe) == 1 then
    table.insert(enabled, name)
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
vim.keymap.set("n", "<leader>k", vim.lsp.buf.hover, { desc = "Hover" })

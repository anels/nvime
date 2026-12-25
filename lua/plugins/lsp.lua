return {
  -- Installs language servers and tools; servers are enabled in lua/core/lsp.lua
  {
    "mason-org/mason.nvim",
    opts = {},
  },

  -- Parsers and queries. The main branch does not support lazy-loading.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = function()
      if vim.fn.executable("tree-sitter") == 1 then
        -- lazy.nvim runs a build function before the plugin is loaded, so :TSUpdate does not exist yet
        require("lazy").load({ plugins = { "nvim-treesitter" } })
        vim.cmd("TSUpdate")
      end
    end,
    config = function()
      require("nvim-treesitter").setup({})
      local wanted = {
        "c",
        "lua",
        "vim",
        "vimdoc",
        "query",
        "python",
        "javascript",
        "typescript",
        "tsx",
        "html",
        "css",
      }
      local installed = require("nvim-treesitter.config").get_installed()
      local missing = vim.tbl_filter(function(lang)
        return not vim.tbl_contains(installed, lang)
      end, wanted)
      if #missing > 0 and vim.fn.executable("tree-sitter") == 1 then
        require("nvim-treesitter").install(missing)
      end
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("nvime_treesitter", { clear = true }),
        callback = function(args)
          local ft = vim.bo[args.buf].filetype
          if pcall(vim.treesitter.language.add, ft) then
            pcall(vim.treesitter.start, args.buf)
          end
        end,
      })
    end,
  },
}

return {
  -- Fuzzy finder
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<C-p>", "<cmd>FzfLua files<CR>", desc = "Find Files" },
      { "<C-j>", "<cmd>FzfLua tags<CR>", desc = "Find Tags" },
      { "<leader>ff", "<cmd>FzfLua files<CR>", desc = "Files (Ctrl+P)" },
      { "<leader>fr", "<cmd>FzfLua oldfiles<CR>", desc = "Recent files" },
      { "<leader>fc", "<cmd>FzfLua git_status<CR>", desc = "Changed files (git)" },
      { "<leader>fg", "<cmd>FzfLua live_grep<CR>", desc = "Live Grep" },
      { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "Buffers" },
    },
  },

  -- File manager as a buffer
  {
    "stevearc/oil.nvim",
    lazy = false, -- otherwise `nvim .` and :Oil do not reach it
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      {
        "<leader>w",
        function()
          local oil = require("oil")
          if vim.bo.filetype == "oil" then
            -- Outside a float, oil.close() can delete the buffer together with unsaved edits
            if vim.bo.modified and not vim.w.is_oil_win then
              vim.notify("This listing has unsaved edits: :w applies them, :e! drops them", vim.log.levels.WARN)
              return
            end
            oil.close()
          else
            oil.open_float(vim.bo.filetype == "ministarter" and vim.fn.getcwd() or nil)
          end
        end,
        desc = "Toggle file browser",
      },
      {
        "<leader>o",
        function()
          local dir = vim.fn.expand("%:p:h")
          local no_file = dir == "" or vim.bo.filetype == "ministarter"
          require("oil").open(no_file and vim.fn.getcwd() or dir)
        end,
        desc = "Browse this file's folder",
      },
      {
        "<leader>ea",
        function()
          require("oil").open(vim.fn.stdpath("config"))
        end,
        desc = "Edit config directory",
      },
    },
    -- One prompt is enough to create or rename a file; deletes still show the full list first
    opts = { skip_confirm_for_simple_edits = true },
  },

  -- Git
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
  { "tpope/vim-fugitive", cmd = { "Git", "G", "Gdiffsplit", "Gwrite", "Gread" } },

  -- Window maximizer
  {
    "szw/vim-maximizer",
    keys = {
      { "<F3>", "<cmd>MaximizerToggle<CR>", mode = { "n", "v", "i" }, desc = "Maximize window" },
    },
  },
}

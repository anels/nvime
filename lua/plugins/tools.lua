return {
  -- Fuzzy finder
  {
    "ibhagwan/fzf-lua",
    keys = {
      { "<C-p>", "<cmd>FzfLua files<CR>", desc = "Find Files" },
      { "<C-j>", "<cmd>FzfLua tags<CR>", desc = "Find Tags" },
      { "<leader>fg", "<cmd>FzfLua live_grep<CR>", desc = "Live Grep" },
      { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "Buffers" },
    },
  },

  -- File manager as a buffer
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      {
        "<leader>w",
        function()
          require("oil").toggle_float()
        end,
        desc = "Toggle Oil",
      },
      {
        "<leader>o",
        function()
          local dir = vim.fn.expand("%:p:h")
          require("oil").open(dir == "" and vim.fn.getcwd() or dir)
        end,
        desc = "Open current file's directory in Oil",
      },
      {
        "<leader>ea",
        function()
          require("oil").open(vim.fn.stdpath("config"))
        end,
        desc = "Edit config directory",
      },
    },
    opts = {},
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

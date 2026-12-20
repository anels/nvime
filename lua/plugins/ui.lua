return {
  -- Colorscheme
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "tokyonight",
        globalstatus = true, -- Use one global statusline across all splits
        component_separators = { left = "\238\130\181", right = "\238\130\183" },
        section_separators = { left = "\238\130\180", right = "\238\130\182" },
      },
      sections = {
        lualine_c = { "filename" },
        lualine_x = { "diagnostics", "encoding", "fileformat", "filetype" },
      },
    },
  },

  -- Keymap discovery
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>f", group = "Find" },
        { "<leader>e", group = "Edit config" },
        { "<leader>s", group = "Source" },
      },
    },
  },

  -- Visual niceties: animation and indent guides
  {
    "echasnovski/mini.nvim",
    version = "*",
    event = "BufReadPre",
    config = function()
      require("mini.animate").setup()
      require("mini.indentscope").setup({
        symbol = "│",
        options = { try_as_border = true },
      })
    end,
  },

  -- Messages, cmdline and popupmenu UI
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      presets = {
        command_palette = true, -- command line as a floating palette
        long_message_to_split = true, -- split for long messages
      },
      notify = { enabled = true }, -- route vim.notify through noice
    },
  },
}

-- Start screen: names the leader key and leads back to recent and changed files
local function setup_start_screen()
  local starter = require("mini.starter")
  starter.setup({
    header = "nvime - press , for the menu",
    items = {
      starter.sections.recent_files(5, true),
      { section = "Start", name = "Find file", action = "FzfLua files" },
      { section = "Start", name = "Search text", action = "FzfLua live_grep" },
      { section = "Start", name = "Changed files (git)", action = "FzfLua git_status" },
      { section = "Start", name = "Browse folder", action = "Oil ." },
      { section = "Start", name = "Quit", action = "qa" },
    },
    footer = "",
  })

  local group = vim.api.nvim_create_augroup("nvime_start_screen", { clear = true })

  -- <C-p> finds files everywhere else, so do not let the start screen take it
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "MiniStarterOpened",
    callback = function()
      pcall(vim.keymap.del, "n", "<C-p>", { buffer = true })
    end,
  })

  -- On the first launch the install panel is in front, so mini.starter does not open by itself
  vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    once = true,
    callback = function()
      if vim.fn.argc() > 0 or vim.bo.filetype ~= "lazy" then
        return
      end
      vim.api.nvim_create_autocmd("WinClosed", {
        group = group,
        pattern = tostring(vim.api.nvim_get_current_win()),
        once = true,
        callback = vim.schedule_wrap(function()
          local empty = vim.api.nvim_buf_line_count(0) == 1 and vim.fn.getline(1) == ""
          if empty and vim.api.nvim_buf_get_name(0) == "" and vim.bo.buftype == "" then
            starter.open()
          end
        end),
      })
    end,
  })
end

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
        { "gO", desc = "List symbols in this file" },
      },
    },
  },

  -- Start screen, animation and indent guides
  {
    "echasnovski/mini.nvim",
    version = "*",
    lazy = false, -- the start screen opens on VimEnter
    config = function()
      setup_start_screen()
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
      routes = {
        -- noice has no default route for these kinds, so saving and undoing showed nothing.
        -- A write sends two messages; only the second one has the size, as in "12L, 340B".
        { view = "mini", filter = { event = "msg_show", kind = "bufwrite", find = "%d+B" } },
        { view = "mini", filter = { event = "msg_show", kind = "undo" } },
      },
    },
  },
}

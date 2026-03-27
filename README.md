# nvime

Opinionated Neovim configuration built with Lua and `lazy.nvim`, beautifully migrated from [vime](https://github.com/Anels/vime).

## Features
- Blazing fast startup via `lazy.nvim`.
- Native Neovim plugins replacements for old tools:
  - `nvim-tree` replaces `nerdtree`.
  - `telescope.nvim` replaces `fzf.vim`.
  - `lualine.nvim` replaces `lightline`.
  - Native LSP and `nvim-treesitter` for code editing.

## Requirements
- **Neovim** >= 0.8.0
- **Git**
- A C compiler (for `nvim-treesitter`) like `gcc` or `clang`
- Ripgrep (`rg`) for Telescope live grep
- A Nerd Font for icons (e.g., JetBrains Mono Nerd Font)

## Installation

### Windows (PowerShell)
Open PowerShell as Administrator and run:
```powershell
.\install.ps1
```

### Mac / Linux
Open a terminal and run:
```bash
./install.sh
```

## Core Plugins

Management and UI:
- **[lazy.nvim](https://github.com/folke/lazy.nvim)**: Modern, incredibly fast plugin manager.
  - **Command**: `:Lazy`
- **[tokyonight.nvim](https://github.com/folke/tokyonight.nvim)**: A clean, dark Neovim theme.
  - **Command**: `:colorscheme tokyonight`
- **[alpha-nvim](https://github.com/goolord/alpha-nvim)**: A fast and highly customizable greeter (Startify equivalent).
  - **Command**: `:Alpha`
- **[lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)**: A blazing fast and easy to configure Neovim statusline.
- **[bufferline.nvim](https://github.com/akinsho/bufferline.nvim)**: A snazzy bufferline/tabline to visualize your tabs like a modern browser.
- **[noice.nvim](https://github.com/folke/noice.nvim)**: Completely replaces the UI for messages, cmdline and the popupmenu with a floating UI. 
- **[nvim-notify](https://github.com/rcarriga/nvim-notify)**: A fancy, animated notification manager for Neovim. _Command: `:Notifications` to see history._
- **[nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua)**: A file explorer for Neovim.
  - **Hotkey**: `,w` (Toggle File Tree)
  - **Hotkey**: `,f` (Find Current File in Tree & **Focus Tree**)
  - **Switching Focus**: Use `Ctrl+w` then `h` (or double tap `Ctrl+w`) to manually jump into the left file tree window.
  - **Tree Actions**: When focused in the tree, press `Enter` to open a file, `a` to add a new file/folder, `d` to delete, and `r` to rename.

Visual Feedback & Animations:
- **[mini.animate](https://github.com/echasnovski/mini.animate)**: Adds buttery-smooth GUI-like animations when scrolling (`Ctrl+d`/`Ctrl+u`), jumping windows, and moving the cursor long distances.
- **[mini.indentscope](https://github.com/echasnovski/mini.indentscope)**: Draws an animated, beautiful vertical line on the active indent level of your cursor chunk.
- **[nvim-hlslens](https://github.com/kevinhwang91/nvim-hlslens)**: Supercharges Neovim search (`/`). When navigating `n`/`N`, it explicitly highlights your target matches and renders `[Index/Total]` virtual text annotations right next to the code.

Coding Tools:
- **[telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)**: Highly extendable fuzzy finder.
  - **Hotkey**: `<C-p>` (Find files)
  - **Hotkey**: `<C-j>` (Find Tags)
  - **Hotkey**: `,fg` (Live Grep against all files)
  - **Hotkey**: `,fb` (Find Open Buffers)
- **[nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)**: Abstraction layer for code highlighting.
  - **Command**: `:TSUpdate` (Update parsers)
- **[gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)**: Git integration for buffers (git gutter marker). 
- **[Comment.nvim](https://github.com/numToStr/Comment.nvim)**: Smart and powerful comment plugin.
  - **Hotkey**: `gcc` (Current line comment)
  - **Hotkey**: `gc` in visual mode (Block comment selected text)
- **[nvim-autopairs](https://github.com/windwp/nvim-autopairs)**: Autopairs for Neovim (auto-closing braces).
- **[nvim-surround](https://github.com/kylechui/nvim-surround)**: Add/change/delete surrounding delimiter pairs with ease.
  - **Hotkey**: `ysiw"` (Add `"` around word)
  - **Hotkey**: `cs"'` (Change `"` to `'`)
  - **Hotkey**: `ds"` (Delete `"` around word)

## Customization

### Changing the Theme
By default, this config uses `tokyonight`. To change the theme:
1. Open `,ep` (`lua/plugins/init.lua`).
2. Replace `tokyonight.nvim` with your desired theme plugin (e.g., `"navarasu/onedark.nvim"` or `"catppuccin/nvim"`).
3. Update the `colorscheme` command in the `config` block.
4. Update `lualine` theme in the same file to match your new theme if necessary.

### Configuring Fonts
Unlike old GUI Vim (like MacVim or Gvim) where you set `guifont` in `.vimrc`, modern Neovim relies on your terminal emulator's font.
1. Download a "Nerd Font" (e.g., **JetBrainsMono Nerd Font** or **Hack Nerd Font**).
2. Install the font on your OS.
3. Open your terminal emulator settings (e.g., Windows Terminal, iTerm2, Alacritty, or VS Code terminal).
4. Set the terminal font to the Nerd Font you just installed. This will instantly enable all the fancy icons in `nvim-tree` and `lualine`!

## Key Mappings

The `<Leader>` key is set to `,` (comma).

### Configuration Hotkeys
- `,ea` - Go to Neovim config directory
- `,ee` - Edit `init.lua`
- `,eg` - Edit `options.lua`
- `,es` - Edit `keymaps.lua`
- `,ep` - Edit `plugins/init.lua`
- `,ef` - Edit `functions.lua`
- `,sv` - Source (Reload) the current configuration

### Navigation & Buffer
- `<C-t>` - Open a new tab
- `<C-w>` - Close the current tab
- `<C-Tab>` - Next tab
- `<C-S-Tab>` - Previous tab
- `<C-p>` - Find files (Telescope)
- `,w`  - Toggle File Explorer (`nvim-tree`)
- `,f`  - Find current file in Explorer (`nvim-tree`)
- `,fb` - Find Open Buffers (Telescope)
- `,fg` - Live Grep (Telescope)

### Editing
- `,q` - Strip trailing whitespaces in the current buffer
- `<F4>` - Save, cleanup buffer whitespace, and clear highlights
- `<Space>` - Toggle code folding
- `,m` - Run `make` silently and open quickfix list
- `<leader><space>` - Clear search highlight

### Visual Selection
- `*` - Search forward for currently selected text
- `#` - Search backward for currently selected text
- `>>` / `<<` - Keep selection highlighted while changing indentation 
- `&` - Repeat last substitution, including flags

## First Run
After running the installation script, simply open Neovim:
```bash
nvim
```
`lazy.nvim` will automatically bootstrap itself and begin downloading all the plugins. Wait for it to finish, and restart Neovim if prompted.

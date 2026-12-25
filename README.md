# nvime

English | [简体中文](README.zh-CN.md)

A small, opinionated Neovim setup: native LSP, `fzf-lua`, `oil.nvim`,
`mini.nvim`, `which-key` and Treesitter, managed by `lazy.nvim` (15 plugins).
Migrated from [vime](https://github.com/Anels/vime).

## Quick start

```powershell
git clone https://github.com/anels/nvime.git
cd nvime
.\install.ps1          # Windows; no admin rights needed
# ./install.sh         # macOS / Linux instead
nvim                   # first launch downloads the plugins
```

`nvim` without a file opens a start screen with this folder's recent files and
shortcuts to find files, search text and see what changed in git. Press `,` for
the menu.

Then install the language servers once, inside Neovim:

```vim
:MasonInstall lua-language-server pyright typescript-language-server
```

Restart Neovim. You should get completion, diagnostics and hover
in Lua, Python and TypeScript/JavaScript files. While a server is missing, the
first file that needs it shows a reminder.

## What you need

| Tool | Why | Install (Windows) |
|---|---|---|
| Neovim >= 0.13 | Editor | `scoop install neovim` |
| Git | Plugins and this repo | `scoop install git` |
| ripgrep | Live grep | `scoop install ripgrep` |
| fzf | `fzf-lua` picker | `scoop install fzf` |
| universal-ctags | `:FzfLua tags` | `scoop install universal-ctags` |
| tree-sitter-cli + C compiler | Build Treesitter parsers | `scoop install tree-sitter` + MSVC/mingw |
| stylua + selene | Lua formatting and lint (repo and CI) | `scoop install stylua` + selene release |
| A Nerd Font | Icons | e.g. JetBrainsMono Nerd Font |

Language servers are installed by Mason (see Quick start); mason also serves as
the single place to update them.

## How this config is organized

```
init.lua            entry point: leader, netrw off, lazy bootstrap, LSP wiring
lua/core/           options.lua, keymaps.lua, functions.lua, lsp.lua, indent.lua
lua/plugins/        plugin specs: ui.lua, lsp.lua, tools.lua
lsp/                one file per language server (lua_ls, pyright, ts_ls)
install.ps1/.sh     link this repo into your Neovim config directory
```

Where to change what:

| I want to change... | Edit |
|---|---|
| Leader key, basic options | `lua/core/options.lua` |
| Shortcuts | `lua/core/keymaps.lua` |
| Add/remove a plugin | `lua/plugins/*.lua` |
| Language server settings | `lsp/<server>.lua` |
| Which servers are enabled | `lua/core/lsp.lua` |
| Per-language indentation | `after/ftplugin/<ft>.lua` |
| Theme | `lua/plugins/ui.lua` |

## Everyday commands

| Command | What it does |
|---|---|
| `:Lazy` | Plugin dashboard (install, update, remove) |
| `:Lazy restore` / `:Lazy update` | Check out the locked versions / update all plugins and the lockfile |
| `:Lazy profile` | Startup time per plugin |
| `:Mason` | Installed language servers and tools |
| `:TSUpdate` | Update Treesitter parsers |
| `:checkhealth` | Diagnose LSP, Treesitter, clipboard, providers |
| `:Oil` | File manager for the current directory |
| `:FzfLua` | All picker commands |
| `:messages` | Recent messages and errors |

Run the checks yourself:

```bash
nvim --headless "+luafile tests/smoke.lua"   # config smoke test
stylua --check .                            # Lua formatting
selene .                                    # Lua lint
```

## Key mappings

Leader is `,`.

| Key | Action |
|---|---|
| `,w` / `,o` | Toggle Oil / open the current file's directory |
| `,ea` / `,ep` | Open the config / plugin-spec directory |
| `,ee` `,eg` `,es` `,ef` `,ev` | Edit `init.lua`, `options.lua`, `keymaps.lua`, `functions.lua`, `$MYVIMRC` |
| `<C-p>` / `<C-j>` | Find files / tags |
| `,ff` / `,fr` / `,fc` | Find files / recent files / files changed in git |
| `,fg` / `,fb` | Live grep / buffers |
| `,t` / `,x` | New tab / close tab |
| `<C-Tab>` / `<C-S-Tab>` | Next / previous tab |
| `,a` | Select the whole buffer |
| `,k` | LSP hover (`K` is reserved for joining lines) |
| `,m` | Write, run `make`, open the quickfix list |
| `,q` / `<F4>` | Strip trailing whitespace / clean up, save, clear highlights |
| `, ` | Clear search highlight |
| `<F3>` | Maximize the current window |
| `B` / `E` | Beginning / end of line (same as `^` / `$`) |
| `<Tab>` | Bracket matching (`%`) |
| `<Space>` | Toggle a fold when on one, otherwise insert a space |
| `>>` / `<<` (visual) | Indent and keep the selection |
| `,y` (visual) | Yank to the system clipboard |

`,sv` is gone (lazy.nvim cannot re-source `init.lua`, restart instead) and the
Oil "current directory" key moved from `,f` to `,o`.

`<C-w>`, `<C-a>` and `<C-t>` keep their Vim defaults (window prefix, increment,
tag jump). `K` and `<Tab>` are deliberately remapped (join lines, bracket match);
use `,k` for hover and `grn`/`gra`/`grr`/`gri` for LSP actions.

## Tips

- Run `:FzfLua` to list every picker, or `:h map` for the mapping system.
- Hover is `,k`, not `K`. `K` joins the current line with the next one.
- `nvim .` opens the current directory; Oil handles directory buffers.
- In Oil: `<CR>` enters, `-` goes up, and the buffer is just text - `dd` a line
  to delete, `cw` a name to rename, then `:w` applies the changes. Deletes ask
  for confirmation, a simple create or rename does not.
- `grn`, `gra`, `grr`, `gri` are the LSP defaults (rename, code action,
  references, implementation); `gd` is not mapped, use `grn` or the picker.
- `:Lazy profile` shows what is slowing startup before you remove plugins.
- The config is the live one: edits take effect on the next Neovim start.
  Re-sourcing `init.lua` is not supported by lazy.nvim, so restart instead.

## Troubleshooting

| Symptom | Fix |
|---|---|
| No icons or boxes | Install a Nerd Font and set it in your terminal |
| No completion or diagnostics | `:Mason` shows the server? `:checkhealth lsp`, then `:messages` |
| No Treesitter highlight | `:TSInstall <lang>`; needs `tree-sitter-cli` and a C compiler |
| Clipboard not working | `:checkhealth` -> clipboard provider |
| Slow startup | `:Lazy profile`, then trim or lazy-load the slow plugin |
| Plugin errors after pulling | `:Lazy restore`, then restart |

## Customization

### Change the theme
1. Replace `tokyonight.nvim` in `lua/plugins/ui.lua`.
2. Update the `colorscheme` call and the `lualine` theme.

### Add a plugin
Drop a spec into the matching `lua/plugins/*.lua` file:

```lua
{ "author/plugin.nvim", event = "VeryLazy", opts = {} }
```

Then run `:Lazy install`, which also records the new plugin in `lazy-lock.json`.
Commit the lockfile; CI fails when it changes during a run.

### Fonts
Neovim uses your terminal's font. Install a Nerd Font and set it in Windows
Terminal, iTerm2, Alacritty, ...

## License

MIT, see [LICENSE](LICENSE).

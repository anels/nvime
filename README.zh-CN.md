# nvime

一个轻量、有主见的 Neovim 配置：原生 LSP、`fzf-lua`、`oil.nvim`、
`mini.nvim`、`which-key` 和 Treesitter，由 `lazy.nvim` 管理（15 个插件）。
从 [vime](https://github.com/Anels/vime) 迁移而来。

[English](README.md) | 简体中文

## 快速开始

```powershell
git clone https://github.com/anels/nvime.git
cd nvime
.\install.ps1          # Windows；不需要管理员权限
# ./install.sh         # macOS / Linux 用这个
nvim                   # 首次启动会自动下载插件
```

不带文件启动 `nvim` 会打开首屏，列出当前目录的最近文件，并提供查找文件、
搜索文本、查看 git 改动的入口。按 `,` 打开菜单。

然后（只需一次）在 Neovim 里安装语言服务器：

```vim
:MasonInstall lua-language-server pyright typescript-language-server
```

重启 Neovim。之后在 Lua、Python 和 TypeScript/JavaScript 文件里就应该有补全、
诊断和悬停。缺少某个语言服务器时，第一次打开对应的文件会有提醒。

## 你需要什么

| 工具 | 用途 | 安装（Windows） |
|---|---|---|
| Neovim >= 0.13 | 编辑器 | `scoop install neovim` |
| Git | 下载插件和本仓库 | `scoop install git` |
| ripgrep | 全文搜索 | `scoop install ripgrep` |
| fzf | `fzf-lua` 选择器 | `scoop install fzf` |
| universal-ctags | `:FzfLua tags` | `scoop install universal-ctags` |
| tree-sitter-cli + C 编译器 | 编译 Treesitter parser | `scoop install tree-sitter` + MSVC/mingw |
| stylua + selene | Lua 格式化与 lint（仓库与 CI） | `scoop install stylua` + selene release |
| 一款 Nerd Font | 图标 | 例如 JetBrainsMono Nerd Font |

语言服务器由 Mason 安装（见快速开始）；升级和卸载也都在 Mason 里完成。

## 配置结构

```
init.lua            入口：leader、关闭 netrw、lazy 引导、LSP 接线
lua/core/           options.lua、keymaps.lua、functions.lua、lsp.lua、indent.lua
lua/plugins/        插件 spec：ui.lua、lsp.lua、tools.lua
lsp/                每个语言服务器一个文件（lua_ls、pyright、ts_ls）
install.ps1/.sh     把本仓库链接到 Neovim 配置目录
```

想改什么，去哪个文件：

| 我想改…… | 编辑 |
|---|---|
| Leader 键、基础选项 | `lua/core/options.lua` |
| 快捷键 | `lua/core/keymaps.lua` |
| 增加/删除插件 | `lua/plugins/*.lua` |
| 语言服务器设置 | `lsp/<server>.lua` |
| 启用哪些服务器 | `lua/core/lsp.lua` |
| 按语言缩进 | `after/ftplugin/<ft>.lua` |
| 主题 | `lua/plugins/ui.lua` |

## 常用命令

| 命令 | 作用 |
|---|---|
| `:Lazy` | 插件面板（安装、更新、删除） |
| `:Lazy restore` / `:Lazy update` | 检出 lockfile 锁定的版本 / 更新全部插件和 lockfile |
| `:Lazy profile` | 查看每个插件的启动耗时 |
| `:Mason` | 已安装的语言服务器和工具 |
| `:TSUpdate` | 更新 Treesitter parser |
| `:checkhealth` | 检查 LSP、Treesitter、剪贴板、provider |
| `:Oil` | 用文件管理器打开当前目录 |
| `:FzfLua` | 列出所有 picker 命令 |
| `:messages` | 最近的消息和错误 |

自己跑检查：

```bash
nvim --headless "+luafile tests/smoke.lua"   # 配置冒烟测试
stylua --check .                            # Lua 格式检查
selene .                                    # Lua lint
```

## 键位

Leader 是 `,`。

| 按键 | 动作 |
|---|---|
| `,w` / `,o` | 开关 Oil / 打开当前文件所在目录 |
| `,ea` / `,ep` | 打开配置目录 / 插件 spec 目录 |
| `,ee` `,eg` `,es` `,ef` `,ev` | 编辑 `init.lua`、`options.lua`、`keymaps.lua`、`functions.lua`、`$MYVIMRC` |
| `<C-p>` / `<C-j>` | 查找文件 / 标签 |
| `,ff` / `,fr` / `,fc` | 查找文件 / 最近文件 / git 改动的文件 |
| `,fg` / `,fb` | 全文搜索 / buffer 列表 |
| `,t` / `,x` | 新建标签页 / 关闭标签页 |
| `<C-Tab>` / `<C-S-Tab>` | 下一个 / 上一个标签页 |
| `,a` | 全选当前 buffer |
| `,k` | LSP 悬停（`K` 保留给合并行） |
| `,m` | 保存、运行 `make`、打开 quickfix |
| `,q` / `<F4>` | 去行尾空格 / 清理、保存、清除高亮 |
| `, ` | 清除搜索高亮 |
| `<F3>` | 最大化当前窗口 |
| `B` / `E` | 行首 / 行尾（等同 `^` / `$`） |
| `<Tab>` | 括号匹配（`%`） |
| `<Space>` | 在 fold 上切换折叠，否则插入空格 |
| `>>` / `<<`（可视模式） | 缩进并保持选中 |
| `,y`（可视模式） | 复制到系统剪贴板 |

`,sv` 已移除（lazy.nvim 无法重新 source `init.lua`，请直接重启）；Oil 的
"打开当前目录"键从 `,f` 改成了 `,o`。

`<C-w>`、`<C-a>`、`<C-t>` 保持 Vim 默认（窗口前缀、数字自增、标签跳回）。
`K` 和 `<Tab>` 是有意重映射的（合并行、括号匹配）；悬停用 `,k`，LSP 操作用
`grn`/`gra`/`grr`/`gri`。

## 小技巧

- 运行 `:FzfLua` 可以看到所有 picker；`:h map` 可以了解映射机制。
- 悬停是 `,k`，不是 `K`。`K` 在这里是把当前行和下一行合并。
- `nvim .` 打开当前目录；目录 buffer 由 Oil 处理。
- Oil 里：`<CR>` 进入，`-` 返回上级；buffer 本身就是文本，`dd` 删一行、
  `cw` 改名，最后 `:w` 才会真正生效。删除会要求确认，简单的新建和改名不会。
- `grn`、`gra`、`grr`、`gri` 是 LSP 默认键（重命名、code action、引用、实现）；
  `gd` 没有映射，请用 `grn` 或 picker。
- `:Lazy profile` 能先告诉你是谁拖慢了启动，再决定删谁。
- 这是"活"配置：改动在下次启动 Neovim 时生效。lazy.nvim 不支持重新 source
  `init.lua`，所以请直接重启。

## 排错

| 症状 | 处理 |
|---|---|
| 图标变成方块 | 安装 Nerd Font，并在终端里设置 |
| 没有补全或诊断 | `:Mason` 里能看到服务器吗？`:checkhealth lsp`，再看 `:messages` |
| 没有 Treesitter 高亮 | `:TSInstall <lang>`；需要 `tree-sitter-cli` 和 C 编译器 |
| 剪贴板不工作 | `:checkhealth` -> 查看 clipboard provider |
| 启动慢 | `:Lazy profile`，再裁剪或懒加载慢的插件 |
| 拉取代码后插件报错 | `:Lazy restore`，然后重启 |

## 自定义

### 换主题
1. 在 `lua/plugins/ui.lua` 里替换 `tokyonight.nvim`。
2. 更新 `colorscheme` 调用和 `lualine` 主题。

### 添加插件
把 spec 放进对应的 `lua/plugins/*.lua`：

```lua
{ "author/plugin.nvim", event = "VeryLazy", opts = {} }
```

然后运行 `:Lazy install`，它也会把新插件记进 `lazy-lock.json`。
请把 lockfile 一起提交；CI 运行期间如果它发生变化就会失败。

### 字体
Neovim 使用终端的字体。安装 Nerd Font 后在 Windows Terminal、iTerm2、
Alacritty 等终端里设置即可。

## 许可证

MIT，见 [LICENSE](LICENSE)。

# dotfile

![dotfile 预览](preview.jpg)

基于 [GNU Stow](https://www.gnu.org/software/stow/) 管理的 macOS 个人配置，整合 **AeroSpace**、**SketchyBar**、**Rex**、**Neovim**、**Zed** 与 **Zsh**，统一采用 **Eldritch Dark / Light** 双色板并支持零轮询跟随 macOS 外观自动切换。每个顶层目录都是一个与 `$HOME` 结构一致的 Stow 包。

[English](README.md)

## 目录结构

```text
dotfile/
├── install.sh      macOS 一键初始化脚本
├── Brewfile        Homebrew 依赖清单
├── justfile        日常维护命令（`just --list`）
├── KEYMAP.md       Neovim / Zed 完整键位对照
├── zsh/            ~/.zshrc、~/.zprofile、~/.zshenv、~/.config/zsh、~/.local/bin/theme-switch
├── git/            ~/.gitconfig、~/.config/delta（深浅双主题）
├── bat/            ~/.config/bat/themes（bat 与 delta 共用的语法主题）
├── lazygit/        ~/.config/lazygit
├── sheldon/        ~/.config/sheldon
├── nvim/           ~/.config/nvim
├── starship/       ~/.config/starship
├── opencode/       ~/.config/opencode
├── agy/            ~/.local/share/agy-themes（由 theme-switch 同步到 ~/.gemini/antigravity-cli/themes）
├── rime/           ~/Library/Rime（鼠须管与雾凇拼音配置）
├── rex/            ~/.config/rex（键位配置与可导入主题）
├── aerospace/      ~/.config/aerospace
├── karabiner/      ~/.config/karabiner
├── sketchybar/     ~/.config/sketchybar
├── borders/        ~/.config/borders
├── zed/            ~/.config/zed
├── fastfetch/      ~/.config/fastfetch
├── cliamp/         ~/.config/cliamp
├── yazi/           ~/.config/yazi
├── mactop/         ~/.mactop
└── theme/          （非 stow 包；调色板源、生成器与外观监听服务）
```

## 安装

```bash
git clone https://github.com/kd1214/dotfile.git ~/dotfile
chmod +x ~/dotfile/install.sh
/bin/bash ~/dotfile/install.sh
exec zsh
```

`install.sh` 会在需要时安装 Xcode 命令行工具和 Homebrew，然后执行 `brew bundle`、以 `--no-folding` 方式 stow 全部包、锁定 Sheldon 插件、编译 SketchyBar helper、安装零轮询 `appearance-watch` 登录服务、链接 lazygit 的 macOS Application Support 配置、重建 `bat` 主题缓存，并写入 macOS 默认设置。

仅重新链接配置：

```bash
cd ~/dotfile
just stow
```

## 主题

色板定义在 `theme/palettes/eldritch-dark.toml` 与 `eldritch-light.toml`。修改调色板后执行：

```bash
just theme
```

即可一键重新生成全部工具的深浅主题。日常按 `Alt+Shift+t` 或运行 `theme-switch [toggle|auto|dark|light|status]` 切换深浅模式；在 `auto` 模式下，`appearance-watch` 会零轮询监听 macOS 外观变化，并实时热更新 Neovim（`SIGUSR1`）、Zsh、Starship、Delta、Lazygit、SketchyBar、JankyBorders、mactop 与 Antigravity CLI。Zed 会自动跟随系统外观；Rex 主题文件生成在 `rex/.config/rex/themes/`，可在 Rex 设置中导入。

## 常用键位

Neovim 和 Zed 的 leader 都是 `Space`。`Space f f` 表示依次按空格、`f`、`f`；写成 `Alt+h` 表示同时按住。

### 窗口（AeroSpace）

应用会自动分配工作区：Zed 在 `0`，浏览器在 `1`，笔记在 `2`，聊天在 `3`，会议/播客/镜像在 `4`，Rex 在 `9`。

| 动作 | 按键 |
|------|------|
| 焦点 左/下/上/右 | `Alt+h` `j` `k` `l` |
| 移动窗口 | `Alt+Shift+h` `j` `k` `l` |
| 去工作区 1–9、0 | `Alt+1` … `Alt+9`、`Alt+0` |
| 把窗口送去工作区 | 上面再加 `Shift` |
| 回到上一个工作区 | `Alt+Tab` |
| 将工作区移到另一块屏幕 | `Alt+Shift+Tab` |
| 平铺 / 手风琴 / 浮动切换 | `Alt+/`、`Alt+,`、`Alt+f` |
| 切换深浅主题 | `Alt+Shift+t` |
| 调整大小模式 | `Alt+Shift+r`，然后 `h` `j` `k` `l`、`-`/`=`、`b` 均分，`Esc`/`Enter` 退出 |
| Service 模式 | `Alt+Shift+;`，然后 `r` 拍平、`f` 浮动、`Backspace` 关其他窗口、`Alt+Shift+hjkl` 编组、`Esc` 重载并退出 |

修改配置后执行 `aerospace reload-config`（或 `Alt+Shift+;` 后按 `Esc`）。

### 计时器（SketchyBar）

点击菜单栏秒表图标可打开完整菜单，也可按 `Alt+t` 进入纯键盘模式（`Esc` 或 `Enter` 退出）：

| 动作 | 按键 |
|------|------|
| 🍅 番茄循环（25+5） | `p` |
| 🧠 深度工作循环（52+17） | `d` |
| 🧍 久坐循环（30+10，20 点后自动停） | `w` |
| 单次计时：1 / 5 / 10 / 25 / 30 / 60 分钟 | `1`–`6` |
| 秒表 | `s` |
| 停止 | `x` |
| 退出该模式 | `Esc` 或 `Enter` |

工作流会自动切换阶段并配合图标与提示音：最后 1 分钟倒计时变品红，最后 10 秒聚焦窗口边框切为品红光晕并闪烁图标，结束后由 `sync-border.sh` 恢复当前深浅边框色（单窗口自动隐藏）。

终端命令：`python3 ~/.config/sketchybar/plugins/timer.py timer <秒数>` 或 `... workflow pomodoro`。

### Rex

Rex 是终端并自带多路复用（配置见 `rex/.config/rex/init.lua`）。前缀为 `Cmd+a`（保留终端原生 `Ctrl+a` 给 readline），全选移至 `Cmd+Shift+a`。

| 动作 | 按键 |
|------|------|
| 全选 | `Cmd+Shift+a` |
| 快速终端 | `Cmd+s`，或前缀后按 `,` |
| 快捷键提示 / 重载配置 | 前缀后按 `?`、`Shift+r` |
| 新建 / 下一个 / 上一个 / 第 n 个标签 | 前缀后按 `c`、`n`、`p`、`1`–`9` |
| 新窗口 / 切换会话 / 关闭 | 前缀后按 `w`、`s`、`x` |
| 左右 / 上下分屏 | 前缀后按 `\`、`-` |
| 放大当前分屏 / 均分 | 前缀后按 `z`、`b` |
| 焦点 / 移动分屏 | 前缀后按 `h` `j` `k` `l` / `Shift+h` `j` `k` `l` |
| 复制模式 / 粘贴 / 翻页 | 前缀后按 `[`、`]`、`Ctrl+u`、`Ctrl+d` |
| 调整大小模式 | 前缀后按 `r`，然后 `hjkl`（加 `Shift` 大步长）、`b` 均分、`Enter`/`Esc` 退出 |

改完键位后运行 `rex config reload`（或前缀后按 `Shift+r`）。

### Karabiner

| 动作 | 按键 |
|------|------|
| Escape / Hyper（`Cmd+Ctrl+Opt+Shift`） | 单击 `Caps Lock` / 长按 `Caps Lock` |
| Vim 方向键 / 行尾 | `Hyper+h` `j` `k` `l` / `Hyper+;` |

### Neovim 和 Zed

均默认处于普通模式。Neovim 里按 `Space s k` 可搜索全部键位，完整键位见 `KEYMAP.md`，日常用法见 `nvim/.config/nvim/USAGE.md`。两端按下前缀停顿 `400ms` 后都会弹出 which-key 提示。

| 动作 | Neovim | Zed |
|------|--------|-----|
| 找文件 | `Space Space` 或 `Space f f` | 同样 |
| 全文搜索 | `Space /` 或 `Space s g` | 同样 |
| 最近文件 / 项目 | `Space f r` / `Space f p` | `Space f r` 已打开标签 / `Space f p` |
| 文件树 | `Space e` | `Space e` 开关右侧栏 |
| 悬浮文档 | `K` | `K` |
| 函数签名 | 插入模式 `Ctrl+s` | 插入模式 `Ctrl+s` 或 `Ctrl+h` |
| 定义 / 引用 | `g d` / `g r r` | 同样 |
| 重命名 / 代码动作 | `Space c r` / `Space c a` | 同样 |
| 格式化 | `Space c f` | `Space c f` |
| 诊断 | `]d` `[d`、`]e` `[e`、`Space x x` / `x X` / `c d` | 同样 |
| 折叠切换 / 折起 / 展开 | `za` / `zc` / `zo` | `z a` / `z c` / `z o` |
| 全折 / 全开 | `zM` / `zR` | `z Shift+m` / `z Shift+r` |
| 半页下/上 | `Ctrl+d` / `Ctrl+u` | |
| 跳转后退 / 前进 | `Ctrl+o` / `Ctrl+i` | 同样 |
| 清除搜索高亮 / 取消 | `Esc` 或 `Ctrl+c` | `Ctrl+c` |
| 窗格 左/下/上/右 | `Ctrl+h` `j` `k` `l` | 同样 |
| 左右分 / 上下分 | `Space w \|` / `Space w -` | 同样 |
| 关闭分屏 / 最大化 | `Space w d` / `Space w m` | `Space w d` 关当前标签，`Space w m` 最大化 |
| 终端 | `Space f t` | `Space f t` |
| 行移动 | `Alt+j` / `Alt+k` | 同样 |
| 标签 1–9 | | `Space 1`–`9` |
| 跳转 | `s`（两字符）、`S`（语法节点） | |
| Lazygit | `Space g g` | 右侧 Git 面板 |

Zed 项目面板里：`a` 新建文件、`A` 新建目录、`r` 改名、`d` 删除、`x`/`c`/`p` 剪切/复制/粘贴、`q` 关闭。Neovim 通过 `snacks.image` 支持在 Markdown 中内联显示图片及直接查看图片文件（依托 Rex 的 Kitty 图形协议，以及 `magick`、`gs`、`tectonic`、`mmdc`）。

### Shell

| 动作 | 命令或按键 |
|------|------------|
| 历史搜索 | `Ctrl+R`（Atuin） |
| 仓库内挑文件 / 分支 / 提交 | `Ctrl+G`（`fzf-git`） |
| 跳转目录 / 上次目录 | `z 名字`（或 `cd 名字`）、`cdd` |
| 列表 / 隐藏文件 / 目录树 | `ls`、`la`、`tree` |
| 查看文件 | `cat`，分页用 `catt` |
| Git 状态 / 暂存 / 提交 / 推 / 拉 | `gs`、`ga`、`gc "说明"`、`gp`、`gl` |
| 对比 / 暂存对比 / 提交图 | `gd`、`gds`、`glog` |
| Lazygit / 清屏 | `lg`、`c` |

## 常用工具

- **fastfetch**：按需运行 `fastfetch` 打印系统概览，不随 shell 自动启动。
- **cliamp**：已收录在 `Brewfile`（`bjarneo/cliamp/cliamp`）。运行 `cliamp ~/Music` 播放本地目录，`q` 退出，`?` 看键位。令牌类敏感配置请保存在 `~/.zshrc.local` 中以 `${VAR}` 引用。
- **Yazi**：终端文件管理器（`yazi`），默认显示隐藏文件，按 `.` 临时切换。
- **mactop**：Apple Silicon 资源监控（`mactop`），深浅色由 `~/.mactop/theme-{dark,light}.json` → `~/.mactop/theme.json` 管理。
- **SketchyBar**：建议通过 LaunchAgent 后台运行，不要挂在前台终端里：

```bash
ln -sf /opt/homebrew/opt/sketchybar/homebrew.mxcl.sketchybar.plist ~/Library/LaunchAgents/
launchctl bootout gui/$(id -u)/homebrew.mxcl.sketchybar 2>/dev/null || true
killall sketchybar 2>/dev/null || true
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/homebrew.mxcl.sketchybar.plist
```

## 本机覆盖

- `~/.zshrc.local`：本机 PATH 与 shell 私有配置
- `~/.gitconfig.local`：本机 Git 身份与密钥覆盖

## 依赖

由 [Brewfile](Brewfile) 统一管理：

| 类别 | 工具 |
|------|------|
| 基础 | git, lazygit, stow, fzf, fd, ripgrep, git-delta |
| Shell | starship, sheldon, eza, bat, zoxide, atuin, direnv, fastfetch, mactop |
| 编辑器 | neovim, zed, tree-sitter-cli, imagemagick, ghostscript, tectonic, mermaid-cli |
| 智能体与 CLI | opencode, cliamp, yazi, tldr, jq, just, dust, switchaudio-osx, cargo-binstall |
| 桌面环境 | aerospace, karabiner-elements, sketchybar, borders, alt-tab, localsend, squirrel-app |

Rex 不在 Homebrew 上，前往 <https://superlogical.com/rex/download> 下载。

## 卸载

```bash
cd ~/dotfile
stow -D -t ~ zsh git sheldon nvim starship opencode agy lazygit \
  rex aerospace karabiner sketchybar borders zed \
  fastfetch bat cliamp yazi mactop rime
```

## License

MIT

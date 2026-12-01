# Haku Shell 主题 | Haku Shell Theme

一个简洁的 shell 提示符主题，支持 zsh、bash 和 PowerShell，外加一份终端里用的 Emacs 配置。新服务器上一条命令装好。  
A clean shell prompt for zsh, bash and PowerShell, plus an Emacs configuration for the terminal. One command sets up a new server.

```text
haku@server:~/project [UTC 19:25:11 | CST 13:25:11] -1042-
■ "main(1a2b3c4d)" >
```

- 第一行：用户和主机、路径、**UTC 时间和芝加哥时间**、历史编号。  
  Line one: user and host, path, **the time in UTC and in Chicago**, history number.
- 第二行：上一条命令成功是绿色方块，失败是红色 `error`；后面是 Git 分支和提交号。  
  Line two: a green square after a command that succeeded, a red `error` after one that failed; then the Git branch and commit.
- 芝加哥时间的标签随季节是 `CST` 或 `CDT`。想换成别的时区，在主题加载前设置 `HAKU_THEME_TZ`，例如 `export HAKU_THEME_TZ=Asia/Shanghai`。  
  The Chicago clock is labelled `CST` or `CDT` by season. For another second zone, set `HAKU_THEME_TZ` before the theme loads, e.g. `export HAKU_THEME_TZ=Asia/Shanghai`.

## 一键安装 | One-step install

Linux 或 macOS：  
On Linux or macOS:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Haku247/haku-shell-theme/main/install.sh)"
```

或者先克隆再运行：  
Or from a clone:

```bash
git clone https://github.com/Haku247/haku-shell-theme.git && cd haku-shell-theme && ./install.sh
```

它会做这些事 | What it does:

| 部分 Part | 内容 What |
|---|---|
| 软件包 packages | 缺什么装什么：zsh、git、curl、Emacs、时区数据（需要 root 或 sudo） <br> Installs what is missing: zsh, git, curl, Emacs, time zone data (needs root or sudo) |
| zsh | Oh My Zsh、两个插件、`~/.zshrc`，并把 zsh 设为登录 shell <br> Oh My Zsh, two plugins, `~/.zshrc`, and zsh as the login shell |
| bash | 在 `~/.bashrc` 里加一段带标记的代码，bash 下是同一个提示符 <br> The same prompt, added to `~/.bashrc` between two marker lines |
| Emacs | `~/.emacs.d/init.el` 和它用到的包 <br> `~/.emacs.d/init.el` and the packages it uses |

- 被替换的文件会先备份成 `<文件名>.bak-<日期>-<时间>`。  
  A file that is replaced is first copied to `<name>.bak-<date>-<time>`.
- 可以重复运行，第二次运行就是更新。  
  It is safe to run again; a second run is an update.
- 每台机器自己的设置放在 `~/.zshrc.local`，安装脚本不会动它。  
  Machine-specific settings go in `~/.zshrc.local`, which the installer never touches.

选项 | Options: `--no-packages`、`--no-zsh`、`--no-bash`、`--no-emacs`、`--no-chsh`。

## Emacs 配置 | Emacs configuration

为通过 SSH 在终端里使用而写（Emacs 27 及以上）：左边文件树，右边代码，下半屏是带标签页的终端。  
Written for use in a terminal over SSH (Emacs 27 or newer): a file tree on the left, code on the right, and tabbed terminals in the lower half.

| 按键 Key | 作用 What it does |
|---|---|
| `F8` | 开关文件树 Toggle the file tree |
| `F9` | 开关下半屏终端，会话保留 Toggle the terminal panel; sessions are kept |
| `F10` 或 `C-x t n` | 新建终端标签页：选一个 AI agent，或输入名字开普通 shell <br> New terminal tab: pick an AI agent, or type a name for a plain shell |
| `M-1` … `M-9` | 跳到第 N 个标签页 Go to tab N |
| `M-0` | 光标跳到文件树 Move to the file tree |
| 鼠标 Mouse | 点标签切换，点 `x` 关闭，点 `+` 新建 Click a tab to switch, `x` to close, `+` for a new one |

预置的标签页有 `shell`、`claude`、`codex`、`antigravity`（运行 `agy`）和 `gemini`。要加别的，在 `init.el` 的 `my/term-agents` 里加一行。  
The preset tabs are `shell`, `claude`, `codex`, `antigravity` (runs `agy`) and `gemini`. To add another, add a line to `my/term-agents` in `init.el`.

文件在外部被修改时，打开着的缓冲区会自动刷新。  
Buffers refresh by themselves when their file changes on disk.

## PowerShell

```powershell
.\install_theme.ps1
```

把 `haku-shell-theme.ps1` 追加到 `$PROFILE`。  
Appends `haku-shell-theme.ps1` to `$PROFILE`.

## 文件 | Files

| 文件 File | 内容 What |
|---|---|
| `install.sh` | 一键安装 One-step installer |
| `haku-shell-theme.zsh` / `.bash` / `.ps1` | 三种 shell 的提示符 The prompt for each shell |
| `zshrc` | 安装到 `~/.zshrc` 的配置 Installed as `~/.zshrc` |
| `login-info.sh` | bash 登录时的系统概况（tmux 会话、内存、CPU、GPU） <br> System summary shown when bash starts (tmux sessions, memory, CPU, GPU) |
| `emacs/init.el` | Emacs 配置 Emacs configuration |
| `install_theme.bash` | 旧入口，只装 shell 部分 Older entry point, shell part only |

## 预览 | Preview

截图是旧版本，时间一栏现在显示两个时区。  
The screenshots show an older version; the time field now shows two zones.

![bash-theme-preview](haku-theme-bash.jpg)

![powershell-theme-preview](haku-theme-powershell.jpg)

## 贡献 | Contribution

如果你有任何建议或问题，请通过 Issue 告诉我们。欢迎 Pull Requests!  
If you have any suggestions or issues, please let us know via issues. Pull requests are welcome!

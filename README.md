# Dotfiles

Personal macOS dotfiles managed with GNU Stow, built around a unified **Colemak `hnei`** navigation scheme (`h` = Left, `n` = Down, `e` = Up, `i` = Right) across window management, terminal multiplexing, shell editing, file management, and Neovim.

## Contents

- [AeroSpace (Window Manager)](#aerospace-window-manager)
- [WezTerm (Terminal & Multiplexer)](#wezterm-terminal--multiplexer)
- [Zsh (Shell, Keybindings & Aliases)](#zsh-shell-keybindings--aliases)
- [Neovim (Editor & Plugins)](#neovim-editor--plugins)
- [Yazi (Terminal File Manager)](#yazi-terminal-file-manager)
- [Other Included Configs](#other-included-configs)

---

## AeroSpace (Window Manager)

Config: [`aerospace/.config/aerospace/aerospace.toml`](aerospace/.config/aerospace/aerospace.toml)
Uses the `colemak` key-mapping preset. WezTerm is automatically assigned to Workspace `1`.

| Keybinding | Action |
| :--- | :--- |
| `Alt + h / n / e / i` | Focus window Left / Down / Up / Right |
| `Alt + Shift + h / n / e / i` | Move window Left / Down / Up / Right |
| `Alt + -` / `Alt + =` | Resize window (`-50` / `+50`) |
| `Alt + /` | Toggle tiles layout (horizontal / vertical) |
| `Alt + ,` | Toggle accordion layout (horizontal / vertical) |
| `Alt + f` | Toggle fullscreen |
| `Alt + Space` | Toggle floating / tiling |
| `Alt + 1..5` | Switch to workspace `1`–`5` |
| `Alt + Shift + 1..5` | Move focused window to workspace `1`–`5` |
| `Alt + Shift + r` | Reload AeroSpace config |

---

## WezTerm (Terminal & Multiplexer)

Config: [`wezterm/.config/wezterm/wezterm.lua`](wezterm/.config/wezterm/wezterm.lua)
**Leader key:** `Ctrl + a` (1000ms timeout). Tab bar is hidden; multiplexing is handled via Leader bindings.

### Panes & Splits

| Keybinding | Action |
| :--- | :--- |
| `Leader, r` | Split horizontally (right), keeping CWD |
| `Leader, d` | Split vertically (down), keeping CWD |
| `Leader, h / n / e / i` | Focus pane Left / Down / Up / Right |
| `Leader, s` | Enter **Resize Mode** (`h / n / e / i` to resize by 2; `Esc` or `Enter` to exit) |
| `Leader, z` | Toggle pane zoom |
| `Leader, x` | Close current pane (with confirmation) |

### Tabs, Workspaces & Modes

| Keybinding | Action |
| :--- | :--- |
| `Leader, c` | Spawn new tab in CWD |
| `Leader, p` / `Leader, f` | Previous / Next tab |
| `Leader, w` | Fuzzy workspace switcher |
| `Leader, [` | Enter Vim-style Copy Mode |
| `Leader, Shift + R` | Reload WezTerm config |

---

## Zsh (Shell, Keybindings & Aliases)

Configs: [`zsh/.config/zsh/.zshrc`](zsh/.config/zsh/.zshrc), [`bindings.zsh`](zsh/.config/zsh/bindings.zsh), [`aliases.zsh`](zsh/.config/zsh/aliases.zsh), [`fzf.zsh`](zsh/.config/zsh/fzf.zsh)

### Keybindings

Vi mode (`bindkey -v`, `KEYTIMEOUT=1`) is enabled with a block cursor in Normal mode and a beam cursor in Insert mode.

#### Global / Insert Mode

| Keybinding | Action |
| :--- | :--- |
| `Ctrl + Space` | Accept `zsh-autosuggestions` |
| `Alt + f` | Move forward one word |
| `Ctrl + l` | Clear screen |
| `Alt + r` | Reload shell (`exec zsh`) |
| `Ctrl + f` | Fuzzy-find files excluding hidden files (`fzf` + `bat` preview) |
| `Ctrl + t` | `fzf` file picker (includes hidden files, `bat` preview) |
| `Ctrl + r` | `fzf` command history search |
| `Alt + c` | `fzf` fuzzy `cd` into subdirectory |
| `Ctrl + h` / `Backspace` | Delete character before cursor (Insert mode) |

#### Normal (`vicmd`) & Visual Mode (Colemak)

| Keybinding | Action |
| :--- | :--- |
| `h / n / e / i` | Left / Down (history) / Up (history) / Right (Normal & Visual) |
| `u` / `U` | Enter Insert mode / Insert at beginning of line |
| `l` | Undo (`vi-undo-change`) |
| `f` | Move to end of word (`vi-forward-word-end`) |
| `Ctrl + l` | Clear screen |
| `Alt + r` | Reload shell (`exec zsh`) |
| `Ctrl + f` | Fuzzy-find files excluding hidden files |

### Aliases & Shell Functions

#### File Listing & Viewing (`eza` / `bat`)

| Alias | Command | Description |
| :--- | :--- | :--- |
| `ll` | `eza --hyperlink -l -h --icons --group-directories-first -b -F --git --sort=age` | Long listing with icons, git status, sorted by age |
| `lu` | `ll -a` | Long listing including hidden files |
| `ly` | `eza --tree --icons --group-directories-first --sort=age` | Tree view sorted by age |
| `cat` | `bat` | Syntax-highlighted file viewer (when `bat` is installed) |

#### Core & Editor

| Alias | Command | Description |
| :--- | :--- | :--- |
| `cls` | `clear` | Clear terminal |
| `grep` | `rg --color=auto` | Ripgrep |
| `diff` | `diff --color=auto` | Colorized diff |
| `df` | `df -h` | Human-readable disk usage |
| `vi` | `nvim` | Launch Neovim |

#### Git

| Alias | Command | Description |
| :--- | :--- | :--- |
| `g` | `git` | Git shorthand |
| `ga` | `git add` | Stage files |
| `gcm` | `git commit -m` | Commit with message |
| `gp` | `git push origin` | Push to origin |
| `gcr` | `git clone` | Clone repository |

#### Homebrew

| Alias | Command | Description |
| :--- | :--- | :--- |
| `install` | `brew install` | Install package |
| `uninstall` | `brew uninstall` | Uninstall package |
| `update` | `brew update && brew upgrade` | Update & upgrade packages |
| `installed` | `brew list` | List installed packages |

#### Functions

| Command | Description |
| :--- | :--- |
| `y [args]` | Launch Yazi and `cd` into the directory you quit from |
| `x <file>` / `extract <file>` | Extract archives (`.tar.*`, `.zip`, `.7z`, `.rar`, `.bz2`, `.gz`, `.xz`, `.zst`) |
| `web-search <query>` | Search DuckDuckGo Lite in `w3m` |

---

## Neovim (Editor & Plugins)

Configs: [`nvim/.config/nvim/init.lua`](nvim/.config/nvim/init.lua), [`keymaps.lua`](nvim/.config/nvim/lua/config/keymaps.lua), [`lua/plugins/`](nvim/.config/nvim/lua/plugins)
**Leader / LocalLeader:** `Space`

### Core Colemak & Navigation (`n`, `x`, `o` modes)

| Keybinding | Action |
| :--- | :--- |
| `h / n / e / i` | Left / Down / Up / Right |
| `H / I` | Start of line (`^`) / End of line (`$`) |
| `N / E` | Jump 5 lines down / 5 lines up |
| `j / l` | Start of previous word (`b`) / Start of next word (`w`) |
| `J / L` | End of word (`e`) / End of WORD (`E`) |
| `gj / gJ` | End of previous word (`ge`) / End of previous WORD (`gE`) |
| `k / K` | Insert mode (`i`) / Insert at start of line (`I`) |
| `m / M` | Next / Previous search match (`n` / `N`) |
| `<leader>m` | Set mark (`m`) |
| `<leader>j` | Join lines (`J`) |

### Windows, Buffers & Editing

| Keybinding | Mode | Action |
| :--- | :--- | :--- |
| `Ctrl + h / n / e / i` | `n` | Move to Left / Lower / Upper / Right window |
| `]b` / `[b` | `n` | Next / Previous buffer |
| `<leader>bd` | `n` | Close current buffer |
| `Ctrl + d` / `Ctrl + u` | `n` | Half-page scroll down / up (centered) |
| `Esc` | `n` | Clear search highlight |
| `<` / `>` | `x` | Unindent / Indent and keep visual selection |
| `p` | `x` | Paste over selection without overwriting clipboard |
| `tn` | `i`, `x` | Quick exit to Normal mode (`<Esc>`) |

### Plugins

| Plugin | Keybinding | Action |
| :--- | :--- | :--- |
| **fzf-lua** | `<leader>ff` | Find files |
| | `<leader>fg` | Live grep (search text) |
| | `<leader>fb` | Find open buffers |
| | `<leader>fh` | Search Neovim help tags |
| **yazi.nvim** | `<leader>y` | Open Yazi at current file (`n`, `v`) |
| | `<leader>Y` | Open Yazi in project root |
| **neo-tree.nvim** | `<leader>e` | Toggle Neo-tree sidebar (`h` closes node, `i` opens) |
| **lazygit.nvim** | `<leader>gg` | Open LazyGit |
| **conform.nvim** | `<leader>cf` | Format buffer (also formats on save) |
| **vim-dadbod-ui** | `<leader>db` | Toggle Database UI |
| **LSP** (on attach) | `<leader>k` | Hover documentation |
| | `gd` / `gr` | Go to definition / Go to references |
| | `<leader>rn` | Rename symbol |
| | `<leader>ca` | Code action |
| | `<leader>d` | Show line diagnostic float |
| **molten-nvim** | `<leader>mi` | Init kernel |
| | `<leader>ml` / `<leader>mv` | Run line / Run visual selection (`v`) |
| | `<leader>mc` | Re-run cell |
| | `<leader>mo` / `<leader>mh` | Show / Hide output |
| | `<leader>md` | Delete cell output |
| **snacks.nvim** (Dashboard) | `f / n / g / r / c / s / l / q` | Find file / New file / Grep / Recent / Config / Session / Lazy / Quit |
| **blink.cmp** | `default` preset | Completion menu navigation & accept |

---

## Yazi (Terminal File Manager)

Config: [`yazi/.config/yazi/keymap.toml`](yazi/.config/yazi/keymap.toml)

### File Manager (`[mgr]`)

#### Navigation & Search

| Keybinding | Action |
| :--- | :--- |
| `n / e` | Previous / Next file (also `Up` / `Down`) |
| `h / i` | Leave to parent / Enter child directory (also `Left` / `Right`) |
| `H / I` | Back / Forward in directory history |
| `E / N` | Seek preview up / down 5 units |
| `gg` / `G` | Go to top / bottom |
| `Ctrl + u` / `Ctrl + d` | Move up / down half page |
| `Ctrl + b` / `Ctrl + f` | Move up / down full page |
| `/` / `?` | Find next / previous file |
| `k / K` | Next / Previous found match |
| `f` | Filter files (smart) |
| `s` / `S` | Search by filename (`fd`) / file content (`rg`) |
| `Ctrl + s` | Cancel ongoing search |
| `z` / `Z` | Jump via `fzf` / `zoxide` |
| `gh / gc / gd / gt` | Go to `~` / `~/.config` / `~/Downloads` / Trash |
| `g Space` / `gf` | `cd` interactively / Follow hovered symlink |

#### Selection & File Operations

| Keybinding | Action |
| :--- | :--- |
| `Space` | Toggle selection & move down |
| `Ctrl + a` / `Ctrl + r` | Select all / Invert selection |
| `v` / `V` | Visual mode / Visual unset mode |
| `Tab` | Spot hovered file (`h/i` swipe prev/next, `n/e` scroll, `cc` copy cell) |
| `o` / `O` (or `Enter` / `Shift+Enter`) | Open / Open interactively |
| `y` / `x` | Yank (copy) / Yank (cut) |
| `p` / `P` | Paste / Paste (overwrite) |
| `Y` / `X` | Cancel yank status |
| `-` / `_` / `Ctrl + -` | Symlink absolute / Symlink relative / Hardlink |
| `d` / `D` | Trash / Permanently delete |
| `a` / `A` | Create file (end with `/` for dir) / Bulk create |
| `r` | Rename (cursor before extension) |
| `;` / `:` | Run shell command / Run blocking shell command |
| `.` | Toggle hidden files |

#### Copy, Linemode, Sort, Tabs & Help

| Keybinding | Action |
| :--- | :--- |
| `cc / cC / cd / cD / cf / cn` | Copy path / URL / dirpath / dirURL / filename / name without ext |
| `ms / mp / mb / mm / mo / mn` | Linemode: size / permissions / btime / mtime / owner / none |
| `,m ,M / ,b ,B / ,e ,E / ,a ,A / ,n ,N / ,s ,S / ,r` | Sort by mtime / btime / ext / alphabetical / natural / size / random (uppercase = reverse) |
| `tt` / `tr` | New tab in CWD / Rename tab |
| `1..9` / `[` `]` / `{` `}` | Switch to tab 1–9 / Prev & Next tab / Swap tab left & right |
| `w` | Show task manager (`Enter` inspect, `x` cancel) |
| `q` / `Q` | Quit / Quit without writing cwd-file |
| `~` / `F1` | Open help |

### Modal Overrides (Colemak)

- **`[input]`**: `h/i` move char, `k/K` enter insert mode (at cursor / BOL), `j/J` end of word/WORD, `n/e` recall history.
- **`[confirm]`**: `y` confirm, `l` cancel, `n/e` up/down.
- **`[cmp]`**: `Alt+n` / `Alt+e` (or `Ctrl+p` / `Ctrl+n`) prev/next completion, `Tab` accept, `Enter` complete & submit.
- **`[tasks]`, `[pick]`, `[help]`**: `n/e` for up/down navigation.

---

## Other Included Configs

- **SketchyBar** ([`sketchybar/.config/sketchybar/sketchybarrc`](sketchybar/.config/sketchybar/sketchybarrc)): Top status bar integrated with AeroSpace workspace events.
- **Starship** ([`zsh/.config/zsh/starship.toml`](zsh/.config/zsh/starship.toml)): Shell prompt configuration.
- **Homebrew** ([`Brewfile`](Brewfile)): Full list of CLI tools, casks (including Karabiner-Elements, Raycast, Shottr), and VS Code extensions.

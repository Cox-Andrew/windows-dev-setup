# Windows Development Setup Tips

This is my ([@cox-andrew](https://github.com/cox-andrew)) assortment of tips (**not a complete guide**) for consideration when setting up Windows for a range of development activities. Enjoy the nerd shit :)

---

You will probably need to restart your terminal (or sign out/in) after installing new tools so `PATH` updates take effect.

---

## Package Manager (`winget`)

- [winget](https://learn.microsoft.com/en-us/windows/package-manager/winget/) is Microsoft's built-in package manager for Windows (ships with Windows 11, or via **App Installer** on the Microsoft Store).
- Useful commands:
  - `winget search <name>` — find package IDs
  - `winget install <id>` — install a package
  - `winget upgrade --all` — update installed packages

## PowerShell 7

- Modern cross-platform PowerShell (much nicer than legacy Windows PowerShell 5.1)
- `winget install Microsoft.PowerShell`
- Install `posh-git` for git tab completion:
  - `Install-Module posh-git -Scope CurrentUser`
- Allow local profile/scripts to run if needed:
  - `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`
- Customise your startup script `$PROFILE` using [Microsoft.PowerShell_profile.ps1](Microsoft.PowerShell_profile.ps1):
  - Copy it to `$PROFILE`, or symlink it from this repo (requires Developer Mode or an elevated shell):
    ```powershell
    New-Item -ItemType SymbolicLink -Path $PROFILE -Target "$PWD\Microsoft.PowerShell_profile.ps1"
    ```
  - **What's included in the profile:**
    - **Custom prompt:** displays last-command execution time, red/green username for admin vs. standard shells, and emits OSC `9;9` so Windows Terminal tracks the current directory (enabling duplicate-pane in the same folder)
    - **Integrations:** `posh-git` tab completion, `fnm` auto-switching on `cd`, SSH host autocomplete from `~\.ssh\config`, and `Ctrl+D` to exit
    - **Helpers & aliases:**
      - `cwd` (`Copy-Path`) — copy current working directory to clipboard
      - `rmrf` (`Remove-Force`) — recursive force delete
      - `prune` (`Prune-LocalBranches`) — fetches, prunes, and interactively deletes local branches whose remote is gone
      - `New-Link <target> <link>` — quick symlink helper
      - `nano` — exposes Git for Windows' bundled `nano.exe`
      - `Move-ScreenshotToPhone` — pushes your latest Windows screenshot to an Android device over ADB
    - **Roaming / network-drive Documents workaround:** automatically redirects `PSModulePath` to `%LOCALAPPDATA%\PowerShell\Modules` if a UNC path (`\\*`) is detected, avoiding slow module loads on network-backed profiles

## Windows Terminal & Nerd Fonts

- Best Windows terminal emulator imo
- `winget install Microsoft.WindowsTerminal`
- Set **PowerShell** (PowerShell 7) as your default profile in Settings
- Git Bash is auto-detected once Git for Windows is installed
- Useful keybindings in `settings.json`:
  - `Ctrl+C` / `Ctrl+V` for copy/paste
  - `Alt+Shift+D` bound to `splitPane` with `"splitMode": "duplicate"` (opens in the same directory thanks to the OSC `9;9` prompt sequence in `$PROFILE`)
- **Nerd Fonts:** install [JetBrainsMono Nerd Font](https://www.nerdfonts.com/font-downloads) and/or [CaskaydiaCove Nerd Font](https://www.nerdfonts.com/font-downloads) for glyph support and programming ligatures in both Windows Terminal and VS Code

## PowerToys

- `winget install Microsoft.PowerToys`
- Essential set of utilities from the Windows team — has largely replaced AutoHotKey for day-to-day tweaks:
  - **PowerToys Run:** macOS Spotlight-style launcher (`Alt+Space`)
  - **Always On Top:** pin any window above others (`Win+Ctrl+T`)
  - **Awake:** keep your machine awake on demand without changing power plans
  - **Environment Variables:** clean UI for inspecting and editing user/system env vars and `PATH`
  - **File Explorer add-ons:** preview pane and thumbnails for Markdown, SVG, PDF, source code, etc.
  - **File Locksmith:** right-click context menu to see which process is locking a file
  - **Image Resizer:** quick right-click batch image resizing
  - **PowerRename:** regex-powered bulk file renaming
  - **FancyZones:** custom window snapping layouts (especially useful on vertical or ultrawide monitors)

## VS Code

- `winget install Microsoft.VisualStudioCode`
- General / non-language-specific extensions worth installing:
  - **Remote:**
    - [ms-vscode-remote.remote-ssh](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-ssh)
    - [ms-vscode-remote.remote-ssh-edit](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-ssh-edit)
    - [ms-vscode-remote.remote-wsl](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-wsl)
    - [ms-vscode.remote-explorer](https://marketplace.visualstudio.com/items?itemName=ms-vscode.remote-explorer)
    - [github.remotehub](https://marketplace.visualstudio.com/items?itemName=github.remotehub)
  - **Git & CI:**
    - [eamodio.gitlens](https://marketplace.visualstudio.com/items?itemName=eamodio.gitlens)
    - [mhutchie.git-graph](https://marketplace.visualstudio.com/items?itemName=mhutchie.git-graph)
    - [github.vscode-github-actions](https://marketplace.visualstudio.com/items?itemName=github.vscode-github-actions)
  - **Editing & Productivity:**
    - [esbenp.prettier-vscode](https://marketplace.visualstudio.com/items?itemName=esbenp.prettier-vscode)
    - [editorconfig.editorconfig](https://marketplace.visualstudio.com/items?itemName=editorconfig.editorconfig)
    - [tyriar.sort-lines](https://marketplace.visualstudio.com/items?itemName=tyriar.sort-lines)
    - [aaron-bond.better-comments](https://marketplace.visualstudio.com/items?itemName=aaron-bond.better-comments)
    - [gruntfuggly.todo-tree](https://marketplace.visualstudio.com/items?itemName=gruntfuggly.todo-tree)
    - [elijah-potter.harper](https://marketplace.visualstudio.com/items?itemName=elijah-potter.harper) (offline grammar/spell checker)
    - [moshfeu.compare-folders](https://marketplace.visualstudio.com/items?itemName=moshfeu.compare-folders)
    - [vscodevim.vim](https://marketplace.visualstudio.com/items?itemName=vscodevim.vim)
    - [adpyke.codesnap](https://marketplace.visualstudio.com/items?itemName=adpyke.codesnap)
    - [ms-vscode.hexeditor](https://marketplace.visualstudio.com/items?itemName=ms-vscode.hexeditor)
    - [mechatroner.rainbow-csv](https://marketplace.visualstudio.com/items?itemName=mechatroner.rainbow-csv)
    - [mikestead.dotenv](https://marketplace.visualstudio.com/items?itemName=mikestead.dotenv)
    - [hoolby.vscode-tree-file-size](https://marketplace.visualstudio.com/items?itemName=hoolby.vscode-tree-file-size)
- **Appearance:**
  - Theme: [SynthWave '84](https://marketplace.visualstudio.com/items?itemName=robbowen.synthwave-vscode) (`robbowen.synthwave-vscode`)
  - Icons: [Material Icon Theme](https://marketplace.visualstudio.com/items?itemName=pkief.material-icon-theme) (`pkief.material-icon-theme`)
- **Notable `settings.json` tweaks:**

```json
{
  "workbench.colorTheme": "SynthWave '84",
  "editor.fontFamily": "JetBrainsMono NF, CaskaydiaCove NF, Consolas, 'Courier New', monospace",
  "editor.fontLigatures": true,
  "terminal.integrated.fontLigatures.enabled": true,
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "editor.linkedEditing": true,
  "editor.renderWhitespace": "all",
  "editor.rulers": [80],
  "files.autoSave": "onFocusChange",
  "diffEditor.hideUnchangedRegions.enabled": true,
  "git.enableSmartCommit": true,
  "vim.smartRelativeLine": true,
  "vim.normalModeKeyBindingsNonRecursive": [
    {
      "before": ["K"],
      "commands": ["editor.action.showHover"]
    }
  ],
  "vim.handleKeys": {
    "<C-d>": true,
    "<C-s>": false,
    "<C-z>": false,
    "<C-p>": false
  }
}
```

## Setup OpenSSH

- [Install OpenSSH client/server](https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_install_firstuse?tabs=powershell)
- [Generate private/public keys](https://learn.microsoft.com/en-us/windows-server/administration/openssh/openssh_keymanagement)
- Enable and start `ssh-agent` so your keys stay loaded across sessions (run in an elevated PowerShell):
  ```powershell
  Set-Service -Name ssh-agent -StartupType Automatic
  Start-Service ssh-agent
  ssh-add ~\.ssh\id_ed25519
  ```
- Configure host aliases in `~\.ssh\config`
- If running the OpenSSH server (`sshd`):
  - Comment out / remove the `administrators_authorized_keys` block at the bottom of `%PROGRAMDATA%\ssh\sshd_config` if you want admin users to use their own `~\.ssh\authorized_keys`
  - Set PowerShell 7 as the default SSH shell:
    ```powershell
    New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell -Value "C:\Program Files\PowerShell\7\pwsh.exe" -PropertyType String -Force
    ```

## Git

- `winget install Git.Git` (ships with Git Credential Manager and `nano`)
- Recommended global configuration:
  ```powershell
  git config --global core.editor "code --wait"
  git config --global core.sshCommand "C:/Windows/System32/OpenSSH/ssh.exe"
  git config --global push.autoSetupRemote true
  git config --global fetch.prune true
  ```
- Somebody (hey, not saying it's you) commit and push credentials? Scrub them from history using [BFG Repo-Cleaner](https://rtyley.github.io/bfg-repo-cleaner/)

## WSL2

- [Install WSL2](https://learn.microsoft.com/en-us/windows/wsl/install) (`wsl --install`)

## Language Specifics

### Python (`uv` + `ruff`)

- Manage Python versions, virtual environments, and dependencies with [uv](https://docs.astral.sh/uv/) (replaces `pyenv`, `venv`, `pip`, and `pipx`):
  - `winget install astral-sh.uv`
  - Install a Python version: `uv python install 3.12`
  - Start a project: `uv init` / `uv add <package>` / `uv run <script>`
  - Install global CLI tools: `uv tool install <tool>`
- In VS Code, pair with [Ruff](https://marketplace.visualstudio.com/items?itemName=charliermarsh.ruff) (`charliermarsh.ruff`) for fast linting and formatting, plus `ms-python.python` and Pylance (`"python.analysis.typeCheckingMode": "strict"`).
- **Caution:** Windows still ships Microsoft Store stub aliases for `python` / `python3` in `%LOCALAPPDATA%\Microsoft\WindowsApps\` by default. Disable them under **Settings → Apps → Advanced app settings → App execution aliases** if they shadow your real Python install.

### Node.js (`fnm` + `pnpm`)

- Manage Node.js versions with [fnm](https://github.com/Schniz/fnm) (Fast Node Manager — much faster than `nvm`):
  - `winget install Schniz.fnm`
  - `fnm install --lts`
  - `fnm default lts-latest`
  - Auto-switching via `.nvmrc` / `.node-version` is wired up in [Microsoft.PowerShell_profile.ps1](Microsoft.PowerShell_profile.ps1) (`fnm env --use-on-cd --shell powershell`)
- Use [pnpm](https://pnpm.io/) for faster, disk-efficient installs:
  - `winget install pnpm.pnpm`

## Useful CLI & Dev Tools

### CLI Utilities

| Tool               | Purpose                                                                   | Install                                  |
| ------------------ | ------------------------------------------------------------------------- | ---------------------------------------- |
| **ripgrep** (`rg`) | Blazing-fast recursive text search                                        | `winget install BurntSushi.ripgrep.MSVC` |
| **fd**             | Fast, user-friendly alternative to `find`                                 | `winget install sharkdp.fd`              |
| **sd**             | Fast, user-friendly alternative to `sed`                                  | `winget install chmln.sd`                |
| **FFmpeg**         | Audio/video conversion & compression (required by `scripts/compress.ps1`) | `winget install Gyan.FFmpeg`             |
| **ImageMagick**    | CLI image manipulation & conversion                                       | `winget install ImageMagick.ImageMagick` |
| **mkcert**         | Locally-trusted TLS certificates for dev                                  | `winget install FiloSottile.mkcert`      |
| **Pandoc**         | Universal document converter                                              | `winget install JohnMacFarlane.Pandoc`   |
| **scrcpy**         | Mirror and control Android devices over USB/TCP                           | `winget install Genymobile.scrcpy`       |

### Desktop & Dev Apps

| App              | Purpose                                      | Install                                   |
| ---------------- | -------------------------------------------- | ----------------------------------------- |
| **Bruno**        | Fast, open-source, Git-friendly API client   | `winget install Bruno.Bruno`              |
| **HTTP Toolkit** | Intercept, inspect, and mock HTTP(S) traffic | `winget install HTTPToolKit.HTTPToolKit`  |
| **WizTree**      | Instant disk space analyzer                  | `winget install AntibodySoftware.WizTree` |
| **WinMerge**     | Visual file and folder diff/merge tool       | `winget install WinMerge.WinMerge`        |
| **7-Zip**        | Lightweight archive manager                  | `winget install 7zip.7zip`                |
| **Obsidian**     | Local-first Markdown knowledge base          | `winget install Obsidian.Obsidian`        |
| **OBS Studio**   | Screen recording and streaming               | `winget install OBSProject.OBSStudio`     |

## Utilities & Scripts

### Video Compression (`scripts/compress.ps1`)

Automates video compression using single-pass CRF encoding (H.265/HEVC via FFmpeg) with real-time PowerShell progress reporting.

```powershell
# Compress with default high quality
.\scripts\compress.ps1 -Path "input.mp4"

# See other parameters
.\scripts\compress.ps1 -Help
```

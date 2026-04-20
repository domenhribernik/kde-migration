# KDE Migration — brihy's Setup

KDE neon (Ubuntu 24.04 Noble) full desktop configuration backup and restore kit.

## Desktop Overview

| Category | Value |
|---|---|
| **OS** | KDE neon (Ubuntu 24.04 Noble) |
| **Global Theme** | Sweet (dark purple/blue) |
| **Icons** | BeautyLineSimple, candy-icons |
| **Window Decorations** | Sweet-Dark (Aurorae) |
| **Kvantum Theme** | Fluent-purpleDark |
| **Color Scheme** | Sweet / SweetAmbarBlue |
| **Terminal** | Kitty + Zsh + Oh My Zsh + Powerlevel10k + pywal |
| **Launcher** | Rofi (bound to Meta key) |
| **Tiling** | Krohnkite (KWin script) |
| **Fonts** | FiraCode Nerd Font, Geist Mono |
| **Audio Visualizer** | Cava (blue-purple gradient) |
| **Gestures** | libinput-gestures (4-finger media controls) |
| **Virtual Desktops** | Web, Code, Main, Chat, Media |
| **Keyboard Layouts** | Slovenian + US English |
| **Night Color** | 5000K day / 3500K night |
| **Effects** | Wobbly windows, Magic Lamp minimize |

## Repository Structure

```
kde-migration/
  restore.sh                    # Automated restore script (run this first)
  packages-manual.txt           # APT packages to install
  packages-flatpak.txt          # Flatpak apps
  packages-pipx.txt             # pipx packages (pywal)
  apt-sources/                  # APT repository .list / .sources files
  kde-config/                   # KDE config files → ~/.config/
  plasma-themes/                # Plasma look-and-feel and desktop themes
  aurorae-themes/               # Window decoration themes
  color-schemes/                # KDE color scheme .colors files
  icons/                        # Icon themes (BeautyLineSimple, candy-icons)
  fonts/                        # FiraCode Nerd Font, Geist Mono
  wallpapers/                   # Wallpaper packs (Fluent, Layan, Sweet)
  kwin-scripts/                 # KWin scripts (Krohnkite tiling)
  plasmoids/                    # Plasma widgets
  kvantum/                      # Kvantum Qt theme configs → ~/.config/Kvantum/
  gtk/                          # GTK 3/4 settings
  rofi/                         # Rofi launcher config and theme
  kitty/                        # Kitty terminal config
  cava/                         # Cava audio visualizer config
  shell/                        # .zshrc, .p10k.zsh, .gitconfig
  neofetch/                     # Neofetch config
  autostart/                    # Autostart .desktop entries
  desktop-entries/              # Custom application .desktop files
  bin/                          # Scripts (rofi-launcher.sh)
```

---

## Automated Restore

```bash
git clone https://github.com/domenhribernik/kde-migration ~/kde-migration
cd ~/kde-migration
chmod +x restore.sh
./restore.sh
```

Then follow the **Post-Install Manual Steps** at the bottom.

---

## Step-by-Step Instructions (for manual or agent-driven restore)

### Prerequisites

- Fresh KDE neon installation (Ubuntu 24.04 Noble base)
- Internet connection
- `sudo` access
- `git` installed: `sudo apt install -y git`

### 1. Clone the repository

```bash
git clone https://github.com/domenhribernik/kde-migration ~/kde-migration
cd ~/kde-migration
```

### 2. APT Repositories

Copy third-party APT source files and update the package index.

```bash
for f in ~/kde-migration/apt-sources/*.list ~/kde-migration/apt-sources/*.sources; do
    [ -f "$f" ] || continue
    base=$(basename "$f")
    [[ "$base" == "neon.list" || "$base" == "neon.sources" || "$base" == "preinstalled-pool.sources" ]] && continue
    sudo cp "$f" /etc/apt/sources.list.d/
done
sudo apt update
```

**Sources included** (add GPG keys if apt update reports NO_PUBKEY errors):

| File | Repo | GPG key command |
|---|---|---|
| `vscode.sources` | Visual Studio Code | `wget -qO- https://packages.microsoft.com/keys/microsoft.asc \| gpg --dearmor \| sudo tee /etc/apt/keyrings/microsoft.gpg > /dev/null` |
| `cursor.sources` | Cursor editor | Key embedded in .sources file |
| `google-chrome.sources` | Google Chrome | `wget -qO- https://dl.google.com/linux/linux_signing_key.pub \| gpg --dearmor \| sudo tee /etc/apt/keyrings/google-chrome.gpg > /dev/null` |
| `spotify.list` | Spotify | `curl -sS https://download.spotify.com/debian/pubkey_6224F9941A8AA6D1.gpg \| sudo gpg --dearmor -o /etc/apt/keyrings/spotify.gpg` |
| `steam-stable.list` | Steam | Key installed automatically by steam-launcher package |
| `openvpn3.list` | OpenVPN 3 | `curl -fsSL https://packages.openvpn.net/packages-repo.gpg \| sudo tee /etc/apt/keyrings/openvpn.asc` |
| `org.kde.neon.packages.mozilla.org.sources` | KDE Neon Mozilla | Key managed by KDE neon |
| `papirus-ubuntu-papirus-noble.sources` | Papirus icon theme PPA | Managed by Launchpad |

### 3. Install APT Packages

```bash
sudo apt install -y $(cat ~/kde-migration/packages-manual.txt | tr '\n' ' ')
```

This installs 112 packages including NVIDIA drivers, Steam, Wine, dev toolchains, KDE extras, and all app dependencies. Takes 5–20 minutes depending on connection speed.

### 4. Install Flatpak Apps

```bash
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
while IFS= read -r app; do
    [ -z "$app" ] && continue
    flatpak install -y flathub "$app"
done < ~/kde-migration/packages-flatpak.txt
```

Apps: `org.ferdium.Ferdium`, `org.sugarlabs.MusicBlocks`

### 5. Install pipx Packages

```bash
pipx install pywal
```

### 6. Install Fonts

```bash
mkdir -p ~/.local/share/fonts
cp -r ~/kde-migration/fonts/*.ttf ~/kde-migration/fonts/*.otf ~/.local/share/fonts/
fc-cache -f
```

Installs: FiraCode Nerd Font (all weights), Geist Mono (all weights).

### 7. KDE Themes, Icons, Wallpapers, Plasmoids

```bash
mkdir -p \
    ~/.local/share/plasma/desktoptheme \
    ~/.local/share/plasma/look-and-feel \
    ~/.local/share/aurorae/themes \
    ~/.local/share/color-schemes \
    ~/.local/share/icons \
    ~/.local/share/wallpapers \
    ~/.local/share/kwin/scripts \
    ~/.local/share/plasma/plasmoids

# Plasma look-and-feel themes (Sweet, Fluent, Layan variants)
cp -r ~/kde-migration/plasma-themes/* ~/.local/share/plasma/look-and-feel/

# Aurorae window decorations (Sweet-Dark, Fluent, Layan variants)
cp -r ~/kde-migration/aurorae-themes/* ~/.local/share/aurorae/themes/

# Color schemes
cp -r ~/kde-migration/color-schemes/* ~/.local/share/color-schemes/

# Icon themes (BeautyLineSimple, candy-icons)
cp -r ~/kde-migration/icons/* ~/.local/share/icons/

# Wallpapers (Fluent, Layan, Sweet packs)
cp -r ~/kde-migration/wallpapers/* ~/.local/share/wallpapers/

# KWin scripts (Krohnkite tiling)
cp -r ~/kde-migration/kwin-scripts/* ~/.local/share/kwin/scripts/

# Plasma widgets (AndromedaLauncher, KdeControlStation, splitdigitalclock, win7showdesktop)
cp -r ~/kde-migration/plasmoids/* ~/.local/share/plasma/plasmoids/
```

### 8. KDE Configuration Files

```bash
# Core KDE configs (shortcuts, theme, panels, input, display)
cp ~/kde-migration/kde-config/* ~/.config/

# Kvantum Qt theme
mkdir -p ~/.config/Kvantum
cp -r ~/kde-migration/kvantum/* ~/.config/Kvantum/

# GTK theming
mkdir -p ~/.config/gtk-3.0 ~/.config/gtk-4.0
cp -r ~/kde-migration/gtk/gtk-3.0/* ~/.config/gtk-3.0/ 2>/dev/null || true
cp -r ~/kde-migration/gtk/gtk-4.0/* ~/.config/gtk-4.0/ 2>/dev/null || true
```

Config files applied:

| File | Purpose |
|---|---|
| `kdeglobals` | Global theme, colors, fonts |
| `kwinrc` | Window manager rules, effects, tiling |
| `kglobalshortcutsrc` | Keyboard shortcuts |
| `plasma-org.kde.plasma.desktop-appletsrc` | Panel and plasmoid layout |
| `kxkbrc` | Keyboard layouts (Slovenian + US) |
| `kscreenlockerrc` | Lock screen settings |
| `kwinoutputconfig.json` | Monitor/display configuration |
| `libinput-gestures.conf` | 4-finger gesture bindings |
| `mimeapps.list` | Default application associations |
| `dolphinrc` | Dolphin file manager settings |
| `konsolerc` | Konsole terminal settings |
| `krusaderrc` | Krusader file manager settings |

### 9. Application Configs

```bash
# Rofi launcher
mkdir -p ~/.config/rofi/themes
cp -r ~/kde-migration/rofi/* ~/.config/rofi/

# Kitty terminal
mkdir -p ~/.config/kitty
cp ~/kde-migration/kitty/kitty.conf ~/.config/kitty/

# Cava audio visualizer
mkdir -p ~/.config/cava
cp ~/kde-migration/cava/config ~/.config/cava/

# Neofetch
mkdir -p ~/.config/neofetch
cp -r ~/kde-migration/neofetch/* ~/.config/neofetch/

# Autostart entries
mkdir -p ~/.config/autostart
cp ~/kde-migration/autostart/* ~/.config/autostart/

# Custom .desktop entries
mkdir -p ~/.local/share/applications
cp ~/kde-migration/desktop-entries/* ~/.local/share/applications/

# rofi-launcher script
mkdir -p ~/bin
cp ~/kde-migration/bin/rofi-launcher.sh ~/bin/
chmod +x ~/bin/rofi-launcher.sh
```

### 10. Shell — Zsh + Oh My Zsh + Powerlevel10k

```bash
# Install Oh My Zsh (unattended)
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# Install Powerlevel10k theme
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
    "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"

# Install zsh plugins
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
    "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
git clone https://github.com/zsh-users/zsh-autosuggestions.git \
    "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"

# Restore shell config
cp ~/kde-migration/shell/.zshrc ~/
cp ~/kde-migration/shell/.p10k.zsh ~/
cp ~/kde-migration/shell/.gitconfig ~/

# Set zsh as default shell
chsh -s "$(which zsh)"
```

---

## Post-Install Manual Steps

These cannot be automated and must be done manually in System Settings after reboot:

1. **Reboot** (or log out/in) to apply all KDE config changes
2. **Global Theme** → System Settings > Colors & Themes > Global Theme → select **Sweet**
3. **Icons** → System Settings > Colors & Themes > Icons → select **BeautyLineSimple**
4. **Window Decorations** → System Settings > Colors & Themes > Window Decorations → select **Sweet-Dark**
5. **Kvantum** → open Kvantum Manager → select **KvFluentDark** or **Fluent-purpleDark**
6. **Application Style** → System Settings > Colors & Themes > Application Style → set to **kvantum**
7. **KWin Scripts** → System Settings > Window Management > KWin Scripts → enable **Krohnkite**
8. **Plasmoids** → right-click panel/desktop → Add Widgets to place AndromedaLauncher, KdeControlStation, etc.
9. **pywal** → run `wal -i /path/to/wallpaper.jpg` to generate a color scheme from your wallpaper
10. **Powerlevel10k** → if prompt looks wrong, run `p10k configure`
11. **GPG keys** → if `sudo apt update` reports `NO_PUBKEY` errors, add the missing keys from the table in Step 2
12. **NVIDIA** → after first boot verify driver loaded: `nvidia-smi`

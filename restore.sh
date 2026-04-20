#!/bin/bash
# KDE Plasma Migration Restore Script
# For KDE neon / Ubuntu-based systems
# Run this on your new PC to restore your full setup

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$SCRIPT_DIR"

echo "=== KDE Plasma Migration Restore ==="
echo "Source: $BACKUP_DIR"
echo ""

# ── 1. APT Repositories ──────────────────────────────────────────────
echo "[1/10] Restoring APT repositories..."
if [ -d "$BACKUP_DIR/apt-sources" ]; then
    echo "  NOTE: APT sources contain signing keys specific to this machine."
    echo "  Copying source list files (you may need to re-add GPG keys manually)."
    for f in "$BACKUP_DIR"/apt-sources/*.list "$BACKUP_DIR"/apt-sources/*.sources; do
        [ -f "$f" ] || continue
        base=$(basename "$f")
        # Skip neon.list (comes with the OS), skip preinstalled-pool
        [[ "$base" == "neon.list" || "$base" == "neon.sources" || "$base" == "preinstalled-pool.sources" ]] && continue
        echo "  -> $base"
        sudo cp "$f" /etc/apt/sources.list.d/
    done
    sudo apt update 2>/dev/null || echo "  Warning: apt update had errors (likely missing GPG keys - add them manually)"
fi

# ── 2. Install packages ──────────────────────────────────────────────
echo ""
echo "[2/10] Installing manually installed packages..."
if [ -f "$BACKUP_DIR/packages-manual.txt" ]; then
    echo "  Installing $(wc -l < "$BACKUP_DIR/packages-manual.txt") packages (this may take a while)..."
    sudo apt install -y $(cat "$BACKUP_DIR/packages-manual.txt" | tr '\n' ' ') 2>/dev/null || \
        echo "  Warning: Some packages may have failed. Review packages-manual.txt manually."
fi

# ── 3. Flatpak packages ──────────────────────────────────────────────
echo ""
echo "[3/10] Installing Flatpak packages..."
if [ -f "$BACKUP_DIR/packages-flatpak.txt" ]; then
    while IFS= read -r app; do
        [ -z "$app" ] && continue
        echo "  -> $app"
        flatpak install -y flathub "$app" 2>/dev/null || echo "  Warning: Failed to install $app"
    done < "$BACKUP_DIR/packages-flatpak.txt"
fi

# ── 4. Pipx packages ─────────────────────────────────────────────────
echo ""
echo "[4/10] Installing pipx packages..."
if command -v pipx &>/dev/null && [ -f "$BACKUP_DIR/packages-pipx.txt" ]; then
    while IFS= read -r line; do
        pkg=$(echo "$line" | awk '{print $1}')
        [ -z "$pkg" ] && continue
        echo "  -> $pkg"
        pipx install "$pkg" 2>/dev/null || echo "  Warning: Failed to install $pkg"
    done < "$BACKUP_DIR/packages-pipx.txt"
fi

# ── 5. Fonts ──────────────────────────────────────────────────────────
echo ""
echo "[5/10] Installing fonts..."
mkdir -p ~/.local/share/fonts
cp -r "$BACKUP_DIR"/fonts/* ~/.local/share/fonts/ 2>/dev/null
fc-cache -f 2>/dev/null
echo "  Fonts installed (FiraCode Nerd Font, Geist Mono)"

# ── 6. KDE Plasma themes, icons, wallpapers, plasmoids ────────────────
echo ""
echo "[6/10] Restoring Plasma themes, icons, wallpapers..."
mkdir -p ~/.local/share/plasma/desktoptheme
mkdir -p ~/.local/share/plasma/look-and-feel
mkdir -p ~/.local/share/aurorae/themes
mkdir -p ~/.local/share/color-schemes
mkdir -p ~/.local/share/icons
mkdir -p ~/.local/share/wallpapers
mkdir -p ~/.local/share/kwin/scripts
mkdir -p ~/.local/share/plasma/plasmoids

# Copy look-and-feel themes (they contain metadata.json/desktop)
for d in "$BACKUP_DIR"/plasma-themes/*/; do
    name=$(basename "$d")
    # Detect if it's a look-and-feel (has metadata.desktop or metadata.json) or desktoptheme
    if [ -f "$d/metadata.desktop" ] || [ -f "$d/metadata.json" ] && [ -d "$d/contents/splash" -o -d "$d/contents/defaults" ]; then
        cp -r "$d" ~/.local/share/plasma/look-and-feel/
    else
        cp -r "$d" ~/.local/share/plasma/desktoptheme/
    fi
done

cp -r "$BACKUP_DIR"/aurorae-themes/* ~/.local/share/aurorae/themes/ 2>/dev/null
cp -r "$BACKUP_DIR"/color-schemes/* ~/.local/share/color-schemes/ 2>/dev/null
cp -r "$BACKUP_DIR"/icons/* ~/.local/share/icons/ 2>/dev/null
cp -r "$BACKUP_DIR"/wallpapers/* ~/.local/share/wallpapers/ 2>/dev/null
cp -r "$BACKUP_DIR"/kwin-scripts/* ~/.local/share/kwin/scripts/ 2>/dev/null
cp -r "$BACKUP_DIR"/plasmoids/* ~/.local/share/plasma/plasmoids/ 2>/dev/null
echo "  Themes, icons, wallpapers, plasmoids restored"

# ── 7. KDE config files ──────────────────────────────────────────────
echo ""
echo "[7/10] Restoring KDE configuration files..."
for f in "$BACKUP_DIR"/kde-config/*; do
    [ -f "$f" ] || continue
    base=$(basename "$f")
    echo "  -> $base"
    cp "$f" ~/.config/
done

# Kvantum
mkdir -p ~/.config/Kvantum
cp -r "$BACKUP_DIR"/kvantum/* ~/.config/Kvantum/ 2>/dev/null

# GTK
mkdir -p ~/.config/gtk-3.0 ~/.config/gtk-4.0
[ -d "$BACKUP_DIR/gtk/gtk-3.0" ] && cp -r "$BACKUP_DIR"/gtk/gtk-3.0/* ~/.config/gtk-3.0/ 2>/dev/null
[ -d "$BACKUP_DIR/gtk/gtk-4.0" ] && cp -r "$BACKUP_DIR"/gtk/gtk-4.0/* ~/.config/gtk-4.0/ 2>/dev/null
[ -f "$BACKUP_DIR/gtk/gtkrc" ] && cp "$BACKUP_DIR/gtk/gtkrc" ~/.config/
[ -f "$BACKUP_DIR/gtk/gtkrc-2.0" ] && cp "$BACKUP_DIR/gtk/gtkrc-2.0" ~/.config/
echo "  KDE + Kvantum + GTK configs restored"

# ── 8. Application configs ───────────────────────────────────────────
echo ""
echo "[8/10] Restoring application configs..."

# Rofi
mkdir -p ~/.config/rofi/themes
cp -r "$BACKUP_DIR"/rofi/* ~/.config/rofi/ 2>/dev/null
echo "  -> Rofi"

# Kitty
mkdir -p ~/.config/kitty
cp "$BACKUP_DIR"/kitty/kitty.conf ~/.config/kitty/ 2>/dev/null
echo "  -> Kitty"

# Cava
mkdir -p ~/.config/cava
cp "$BACKUP_DIR"/cava/config ~/.config/cava/ 2>/dev/null
echo "  -> Cava"

# Neofetch
mkdir -p ~/.config/neofetch
cp -r "$BACKUP_DIR"/neofetch/* ~/.config/neofetch/ 2>/dev/null
echo "  -> Neofetch"

# Autostart
mkdir -p ~/.config/autostart
cp "$BACKUP_DIR"/autostart/* ~/.config/autostart/ 2>/dev/null
echo "  -> Autostart entries"

# Custom .desktop entries
mkdir -p ~/.local/share/applications
cp "$BACKUP_DIR"/desktop-entries/* ~/.local/share/applications/ 2>/dev/null
echo "  -> Desktop entries"

# ── 9. Shell setup ────────────────────────────────────────────────────
echo ""
echo "[9/10] Restoring shell configuration..."

# Rofi launcher script
mkdir -p ~/bin
cp "$BACKUP_DIR"/bin/rofi-launcher.sh ~/bin/ 2>/dev/null
chmod +x ~/bin/rofi-launcher.sh 2>/dev/null
echo "  -> rofi-launcher.sh"

# Git config
cp "$BACKUP_DIR"/shell/.gitconfig ~/ 2>/dev/null
echo "  -> .gitconfig"

# ZSH + Oh My Zsh + Powerlevel10k
if [ ! -d ~/.oh-my-zsh ]; then
    echo "  Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended 2>/dev/null || true
fi

cp "$BACKUP_DIR"/shell/.zshrc ~/ 2>/dev/null
cp "$BACKUP_DIR"/shell/.p10k.zsh ~/ 2>/dev/null
echo "  -> .zshrc + .p10k.zsh"

# Install zsh plugins and p10k (the .zshrc has auto-install logic, but let's be proactive)
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    echo "  Installing Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k" 2>/dev/null || true
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    echo "  Installing zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" 2>/dev/null || true
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    echo "  Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions" 2>/dev/null || true
fi

# Install pywal
if command -v pipx &>/dev/null; then
    pipx install pywal 2>/dev/null || true
fi

# ── 10. Set default shell to zsh ──────────────────────────────────────
echo ""
echo "[10/10] Final setup..."
if command -v zsh &>/dev/null; then
    if [ "$SHELL" != "$(which zsh)" ]; then
        echo "  Setting zsh as default shell..."
        chsh -s "$(which zsh)" 2>/dev/null || echo "  Run manually: chsh -s $(which zsh)"
    fi
fi

echo ""
echo "=== Restore Complete ==="
echo ""
echo "MANUAL STEPS REMAINING:"
echo "  1. Log out and back in (or reboot) to apply KDE theme changes"
echo "  2. In System Settings > Appearance > Global Theme, select 'Sweet'"
echo "  3. In System Settings > Appearance > Icons, verify 'BeautyLineSimple' is set"
echo "  4. In System Settings > Appearance > Application Style > Kvantum, verify theme"
echo "  5. Re-add GPG keys for any APT repos that failed (check apt-sources/ folder)"
echo "  6. Run 'p10k configure' if the terminal prompt doesn't look right"
echo "  7. Set a wallpaper with pywal: wal -i /path/to/wallpaper.jpg"
echo ""
echo "Your setup:"
echo "  Theme: Sweet (dark purple/blue)"
echo "  Icons: BeautyLineSimple + candy-icons"
echo "  Window decorations: Sweet-Dark (Aurorae)"
echo "  Kvantum: Fluent-purpleDark"
echo "  Terminal: Kitty + Zsh + Powerlevel10k + pywal"
echo "  Launcher: Rofi (Meta key)"
echo "  Tiling: Krohnkite"
echo "  Gestures: libinput-gestures (media controls)"
echo "  Audio viz: Cava (blue-purple gradient)"
echo "  Desktops: Web, Code, Main, Chat, Media"
echo "  Keyboard: Slovenian + US English"

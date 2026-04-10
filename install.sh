#!/bin/bash

# --- 1. SETTINGS & PACKAGES ---
# Add any packages you want to install via yay/pacman
PACKAGES=(
    "firefox"
    "bibata-cursor-theme-bin"
    "nwg-look"
    "stow"
)

# Add your stow folder names here
STOW_FOLDERS=("hypr-user" "waybar-user" "nvim")

DOTFILES_DIR="$HOME/dotfiles"

# --- 2. INSTALL SOFTWARE ---
echo "Updating system and installing packages..."
# --needed ensures we don't reinstall what's already there
# --noconfirm skips the 'Y/n' prompts for automation
yay -S --needed --noconfirm "${PACKAGES[@]}"

# --- 3. BACKUP & STOW ---
echo "Starting backup and symlinking..."

for folder in "${STOW_FOLDERS[@]}"; do
    if [ ! -d "$DOTFILES_DIR/$folder" ]; then
        echo "Warning: Folder $folder not found in $DOTFILES_DIR. Skipping..."
        continue
    fi

    echo "Processing package: $folder"

    # Enter the package folder to identify files
    cd "$DOTFILES_DIR/$folder" || exit

    # Find every file in the package and check its target location
    find . -type f | cut -c 3- | while read -r file; do
        target="$HOME/$file"
        target_dir="$(dirname "$target")"

        # Ensure the target directory exists (for brand new apps)
        if [ ! -d "$target_dir" ]; then
            mkdir -p "$target_dir"
        fi

        # If a physical file exists and it's NOT a symlink, back it up
        if [ -f "$target" ] && [ ! -L "$target" ]; then
            if [ -e "${target}.bak" ]; then
                echo "   [Skip] Backup already exists for $target"
            else
                echo "   [Backup] Moving $target to ${target}.bak"
                mv "$target" "${target}.bak"
            fi
        fi
    done

    # Run Stow to create the symlinks
    # -R (restow) helps if running the script multiple times
    cd "$DOTFILES_DIR"
    stow -R "$folder"
    echo "   [Done] $folder stowed successfully."
done

# --- 4. SYSTEM DEFAULTS ---
echo "Finalising system settings..."
xdg-settings set default-web-browser firefox.desktop

echo "--------------------------------------------------"
echo "Dotfiles are now symlinked."
echo "Original Omarchy files were renamed to .bak where conflicts occurred."
echo "Restart Hyprland to see changes."

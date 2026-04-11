i#!/bin/bash

# --- 1. SETTINGS & PACKAGES ---
# Add any packages you want to install via yay/pacman
PACKAGES=(
    "firefox"
    "bibata-cursor-theme-bin"
    "nwg-look"
    "bitwarden"
    "stow"
)

# List of Omarchy defaults packages to remove permanently
UNWANTED_PACKAGES=(
    "spotify"
    "1password-beta"
    "1password-cli"
)

# List of stow folder names for symlinking
STOW_FOLDERS=("gtk" "hypr" "waybar" "bash" "starship")

DOTFILES_DIR="$HOME/dotfiles"

# --- 2. CLEANUP UNWANTED OMARCHY DEFAULTS ---
echo "Checking for unwanted Omarchy defaults..."
for pkg in "${UNWANTED_PACKAGES[@]}"; do
    if pacman -Qi "$pkg" &> /dev/null; then
        echo "  [Removing] $pkg..."
        # Using omarchy-pkg-drop is cleaner than pacman -R for Omarchy apps
        omarchy-pkg-drop "$pkg"
    else
        echo "  [Skip] $pkg is not installed."
    fi
done

# --- 3. INSTALL SOFTWARE ---
echo "Updating system and installing packages..."
# --needed ensures we don't reinstall what's already there
# --noconfirm skips the 'Y/n' prompts for automation
yay -S --needed --noconfirm "${PACKAGES[@]}"

# --- 4. BACKUP & STOW ---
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

# --- 5. SYSTEM DEFAULTS ---
echo "Finalising system settings..."
xdg-settings set default-web-browser firefox.desktop

echo "--------------------------------------------------"
echo "Dotfiles are now symlinked."
echo "Original Omarchy files were renamed to .bak where conflicts occurred."
echo "*** ALL DONE : now run 'reload' then restart Hyprland to apply changes ***"

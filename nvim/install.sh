#!/usr/bin/env bash
# install.sh: set up nvim on this machine. Safe to run again.
set -euo pipefail

# The folder this script is in, then one up = ~/dotfiles
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE/.."

echo "==> Linking nvim and clang-format into ~"
stow nvim clang-format

echo "==> Installing packages from packages.txt"
grep -Ev '^\s*(#|$)' nvim/packages.txt | sudo pacman -S --needed -

if command -v ya >/dev/null; then
    echo "==> Installing yazi plugins"
    ya pkg install
else
    echo "==> Skipping yazi plugins (ya not found)"
fi

echo "==> nv alias"
grep -q 'alias nv=' ~/.zshrc || echo 'alias nv="nvim"' >>~/.zshrc

echo ""
echo "Done. Now:"
echo "  1. Open a terminal (or source ~/.zshrc) so the nv alias exists"
echo "  2. Start nvim (or nv): it downloads the plugins and builds parsers, then restart it once"
echo "  3. Check with :checkhealth"

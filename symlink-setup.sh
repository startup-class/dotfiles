#!/usr/bin/env bash
#
# Symlinks the dotfiles into ~ with GNU Stow (`brew install stow`).
#
# Every top-level directory except init/ is a stow package whose contents
# mirror ~, e.g. zellij/.config/zellij/config.kdl → ~/.config/zellij/config.kdl.
# Stow's options (target, no folding) live in .stowrc.
#
#   ./symlink-setup.sh              link every package; safe to re-run
#   ./symlink-setup.sh -n           dry run: show what would change
#   ./symlink-setup.sh --adopt      move conflicting files from ~ into the repo, then link them
#   ./symlink-setup.sh -D vim       unlink a package
#
# Options and package names are passed to stow; with no package names, every package is used.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v stow >/dev/null 2>&1; then
    echo "stow is not installed: brew install stow" >&2
    exit 1
fi

options=()
packages=()
simulate=false
for arg in "$@"; do
    case "$arg" in
        -n|--no|--simulate) options+=("$arg"); simulate=true ;;
        -*) options+=("$arg") ;;
        *)  packages+=("${arg%/}") ;;
    esac
done

# The pre-stow version of this script made absolute links from ~ into the repo
# root (~/.bashrc → dotfiles/.bashrc). Stow won't replace links it didn't make,
# so remove them, keeping the ones to untracked local files like .extrarc.
for link in "$HOME"/.[!.]* "$HOME"/*; do
    [ -L "$link" ] || continue
    target="$(readlink "$link")"
    case "$target" in "$PWD"/*) ;; *) continue ;; esac
    git check-ignore -q "$target" 2>/dev/null && continue
    if $simulate; then
        echo "would remove old link $link → $target"
    else
        rm "$link"
        echo "removed old link $link → $target"
    fi
done

if [ ${#packages[@]} -eq 0 ]; then
    for dir in */; do
        dir="${dir%/}"
        [ "$dir" = init ] && continue
        packages+=("$dir")
    done
fi

if ! stow --restow ${options[@]+"${options[@]}"} "${packages[@]}"; then
    echo >&2
    echo "Nothing was linked. To resolve conflicts with real files in ~, either move them" >&2
    echo "aside, or re-run with --adopt to move them into the repo and review with git diff." >&2
    exit 1
fi

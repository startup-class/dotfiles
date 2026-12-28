# Neovim

A [LazyVim](https://www.lazyvim.org) setup, kept close to the
[starter template](https://github.com/LazyVim/starter). LazyVim's defaults do most of the
work, and this directory holds only the changes.

## Install

```bash
brew install neovim ripgrep fd lazygit   # ripgrep/fd power search, lazygit backs <leader>gg
./symlink-setup.sh nvim                  # from the repo root: links into ~/.config/nvim
nvim                                     # first launch installs lazy.nvim and every plugin
```

The icons need a [Nerd Font](https://www.nerdfonts.com) in the terminal. If you already
have a `~/.config/nvim`, move it aside first, or run `./symlink-setup.sh --adopt nvim` to
pull it into the repo and then review the diff.

The files Neovim writes here on first run, `lazy-lock.json` (pinned plugin versions) and
`lazyvim.json` (enabled extras), aren't committed yet. Commit them to pin the same plugin
versions on every machine.

## Layout

```
init.lua                bootstraps lua/config/lazy.lua
lua/config/lazy.lua     lazy.nvim setup: LazyVim + everything in lua/plugins/
lua/config/options.lua  vim options, loaded before plugins
lua/config/keymaps.lua  extra keymaps, loaded on VeryLazy
lua/config/autocmds.lua extra autocmds, loaded on VeryLazy
lua/plugins/*.lua       plugin specs; each file returns a spec table
lua/plugins/example.lua LazyVim's reference spec, disabled (returns {} on its first line)
```

## Using it

- **`<space>`** is the leader key. Press it and wait, and which-key lists every mapping.
- **`:Lazy`** shows and updates plugins. It checks for updates in the background without
  notifying you.
- **`:LazyExtras`** turns on LazyVim's language and tool bundles, such as `lang.python` or
  `lang.markdown`.
- **`:Mason`** installs LSP servers, formatters and linters.
- **`:checkhealth`** is the first thing to run when something is missing.

The [LazyVim keymaps reference](https://www.lazyvim.org/keymaps) lists the defaults.

## Customizing

- Change an option, keymap or autocmd in the matching `lua/config/*.lua` file. Each one
  links to LazyVim's defaults at the top.
- Add or override a plugin by creating a new file in `lua/plugins/`. Copy the pattern you
  need from `example.lua` rather than enabling that file.

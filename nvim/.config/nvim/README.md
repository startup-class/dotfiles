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

## Week planner

`lua/config/week.lua` turns the weekly note into a task spine. Each `#agent` task in the
note can be handed to its own Claude pane, and the note updates as the agents report back.

### How it fits together

- **The note:** `<vault>/Areas/Weekly/YYYY-Www.md`, for example `2026-W52.md`. The keymaps
  below exist only in buffers whose path matches.
- **The `week` CLI:** does the actual work (dispatching, status, focus). It lives in the
  vault at `.claude/week-agents/week` and must be linked as `~/.local/bin/week`. It isn't in
  this repo. Run `week --help` for every subcommand.
- **Rex:** the agent panes open in the Rex window that runs nvim. The Rex config in this
  repo (`rex/`) adds a `ctrl+b a` agents mode for driving them from the terminal side.

### Task lifecycle

Tag a task in the note with `#agent`. Dispatching it gives it an ID, and the agent moves it
through these states:

```markdown
- [ ] Draft the Q1 hiring plan #agent                              queued
- [ ] Draft the Q1 hiring plan #agent/running ^ag-3f9c1a           agent working
- [ ] Draft the Q1 hiring plan #agent/review ^ag-3f9c1a            done: check its result
- [ ] Draft the Q1 hiring plan #agent/blocked ^ag-3f9c1a           needs you
- [x] Draft the Q1 hiring plan #agent/review ^ag-3f9c1a            you ticked it off
```

Agents write their result as an indented line under the task.

### Keymaps (weekly notes only)

| Key | Does |
|---|---|
| `<leader>ad` | Dispatch the task under the cursor. An untagged task gets tagged `#agent` first. |
| `<leader>aD` | Dispatch every queued `#agent` task in the note. |
| `<leader>as` | Show the status of this week's `#agent` tasks and whether their panes are still alive. |
| `<leader>ao` | Jump to the agent pane for the task under the cursor. This also works from any line indented under the task. |
| `<leader>aw` | Open this week's note, from any buffer that's already a weekly note. |

Every key saves the buffer before calling `week`. Errors show up as notifications.

### Behaviour in weekly notes

- **Live reload:** every 2 seconds in normal mode, nvim re-reads any weekly note that
  has no unsaved changes, so agent updates appear on their own. A note with unsaved edits
  isn't reloaded until you save it.
- **Narrow pane:** in a window under 70 columns (the spine at the side of the Rex window),
  line numbers, the sign column and the fold column are hidden, and lines soft-wrap.

### Shell alias removed

The `week` alias in `bash/.aliases` (`date +%V`) shadowed the CLI, so it's gone. Use
`date +%V` for the ISO week number.

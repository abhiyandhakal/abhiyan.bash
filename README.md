# abhiyan.bash - A Bash Prompt Theme

A lightweight Bash prompt theme with the same two-line layout and Git and virtualenv context as [abhiyan.zsh](https://github.com/abhiyandhakal/abhiyan.zsh).

## Features

- Two-line prompt with user, host, and current directory
- Git work-tree info: branch, staged, unstaged, and untracked counts
- Bare-repo indicator with worktree count
- Python virtualenv name when active
- Right side shows the last exit status on error and the current time
- Vi editing mode with an outline circle in insert mode and a filled circle in command mode
- Optional live command-line syntax highlighting through [ble.sh](https://github.com/akinomyoga/ble.sh)

## Requirements

Your terminal should support a Nerd Font or Powerline-compatible font for the prompt glyphs.

## Installation

Clone the repo and source the plugin file from your `~/.bashrc`:

```sh
git clone https://github.com/abhiyandhakal/abhiyan.bash.git ~/bash-theme
echo 'source ~/bash-theme/bash-theme.plugin.bash' >> ~/.bashrc
```

## Optional syntax highlighting

Install [ble.sh](https://github.com/akinomyoga/ble.sh), source it with `--attach=none` before this theme, and call `ble-attach` at the end of `.bashrc`. For example:

```sh
source -- ~/.local/share/blesh/ble.sh --attach=none
source ~/bash-theme/bash-theme.plugin.bash
ble-attach
```

In `~/.blerc`, enable highlighting and inline suggestions from shell completions and command history:

```sh
bleopt highlight_syntax=1
bleopt complete_auto_complete=1
bleopt complete_auto_history=1
bleopt keymap_vi_mode_show:=
bleopt prompt_eol_mark=''
bleopt exec_exit_mark=
bleopt exec_errexit_mark=
bleopt exec_elapsed_mark=
```

The theme styles syntax with foreground colors, bold, italics, and underlines; it does not use background fills for syntax errors. Inline suggestions appear in muted gray italics and can be accepted with Right at the end of the line or Shift+Enter. Completion suggestions appear only when there is one clear match; Tab and Shift+Tab can cycle through ambiguous matches. In vi insert mode, Tab opens and cycles completion candidates, Shift+Tab cycles backward, and completion matching ignores case. History suggestions remain active before and after completion; they pause only while the Tab completion menu is open. Visual and select modes use the command-mode block cursor and marker. Ctrl+C cancels the current command line from insert or normal mode, as in plain Bash.

With ble.sh, the exit status and clock are drawn with ble.sh's right prompt and the divider line is resized with the terminal. Pasted multi-line text is inserted into the command line and runs only when you press Enter; Enter inserts a newline while the command is still incomplete (open quotes, `\`, `do … done`, heredocs).

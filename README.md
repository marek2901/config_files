[![committers.top badge](https://user-badge.committers.top/malta_private/marek2901.svg)](https://user-badge.committers.top/malta_private/marek2901)

# 🗃️ dotfiles

> My dotfiles, versioned with [yadm](https://github.com/yadm-dev/yadm) — one repo, every machine.

Everything tracked here lives in `$HOME` and is managed by [YADM](https://github.com/yadm-dev/yadm)
("yet another dotfiles manager"), so the same setup can be cloned onto a fresh box in one command.

## 🚀 New machine

```bash
yadm clone git@github.com:marek2901/config_files.git
```

## 📦 What's in here

| Area | File(s) | Notes |
| --- | --- | --- |
| 🐚 Shell | `.zshrc`, `.zshenv`, `.zlogin`, `.zimrc`, `.zsh-completions/` | zsh + [zimfw](https://github.com/zimfw/zimfw) (git, completions, syntax highlighting, history substring search, `z`) |
| 🔗 Shared shell | `.shellrc-common.sh`, `.bashrc` | aliases and env used by zsh *and* bash |
| 🖥 Terminal | `.config/kitty/` | kitty + light/dark/auto themes, tab bar, smart URL opener (mosh-friendly) |
| ♻️ Multiplexer | `.tmux.conf` | prefix `C-a`, vim pane keys (`h j k l`), `v`/`s` splits, OSC 52 clipboard |
| ✍️ Editor | `.config/nvim/`, `.vimrc`, `.ideavimrc` | [LazyVim](https://www.lazyvim.org) + agentic plugins; IdeaVim for JetBrains |
| 🧰 Toolchains | `.config/mise/config.toml` | [mise](https://mise.jdx.dev) pins node, python, ruby, terraform… |
| 🌱 Git | `.gitconfig` | aliases (`g` = git, `gco` = checkout, …) |
| 🏃 Scripts | `.bin/` | helper scripts on `$PATH` (`update-all`, `clide`, `rpbcopy`, …) |

## 🔁 Daily use

```bash
yadm status                        # what changed?
yadm add .zshrc                    # track a new file
yadm commit -am "tweak zsh"
yadm push origin master
```

`yadm diff`, `yadm log` and `yadm edit` work like their git equivalents, just without `cd`-ing into the repo.

## 🙈 Not tracked

Machine-specific and secret bits stay out of git — they're sourced only if present:

- `~/.zshrc.local` — machine-specific setup
- `~/.zshrc.secret` — env vars / tokens
- anything else not explicitly `yadm add`ed

## 📜 License

[MIT](https://opensource.org/license/mit/) © 2025 Marek Dziewit

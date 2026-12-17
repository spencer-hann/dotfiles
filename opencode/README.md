# opencode

## Setup

```sh
rustup toolchain install nightly && ./link-skills.rs
```

This symlinks each skill in `skills/` into `~/.config/opencode/skills/`.
Run it again after adding or removing skills.

`link-skills.rs` is a [cargo script](https://doc.rust-lang.org/cargo/reference/unstable.html#script),
which needs nightly until it's stabilized.

## Plugins

`plugins/open-menu` opens the recent sessions and projects menu on startup
when launched by the Ctrl+O shell binding in `dotfiles/bash/bashrc`. Link it with:

```sh
mkdir -p ~/.config/opencode/plugins
ln -s ~/dotfiles/opencode/plugins/open-menu ~/.config/opencode/plugins/
```

## Skills

- [hqhq1025/skill-optimizer](https://github.com/hqhq1025/skill-optimizer) (MIT).

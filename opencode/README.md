# opencode

Skills for [opencode](https://opencode.ai). The skills in `skills/` come from
[hqhq1025/skill-optimizer](https://github.com/hqhq1025/skill-optimizer) (MIT).

## Setup

```sh
rustup toolchain install nightly && ./link-skills.rs
```

This symlinks each skill in `skills/` into `~/.config/opencode/skills/`.
Run it again after adding or removing skills.

`link-skills.rs` is a [cargo script](https://doc.rust-lang.org/cargo/reference/unstable.html#script),
which needs nightly until it's stabilized.

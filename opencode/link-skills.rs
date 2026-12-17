#!/usr/bin/env -S cargo +nightly -Zscript
---
[package]
edition = "2024"
---
//! Symlink every skill in the `skills/` folder next to this script into
//! `$HOME/.config/opencode/skills`.

use std::env;
use std::fs;
use std::io;
use std::os::unix::fs::symlink;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

fn main() -> ExitCode {
    match run() {
        Ok(0) => ExitCode::SUCCESS,
        Ok(_) => ExitCode::FAILURE,
        Err(err) => {
            eprintln!("error: {err}");
            ExitCode::FAILURE
        }
    }
}

/// Returns the number of skills that could not be linked.
fn run() -> io::Result<usize> {
    // For cargo scripts this is the directory containing the script itself.
    let source = Path::new(env!("CARGO_MANIFEST_DIR")).join("skills").canonicalize()?;
    let home = env::var_os("HOME").ok_or_else(|| io::Error::other("HOME is not set"))?;
    let target = PathBuf::from(home).join(".config/opencode/skills");
    fs::create_dir_all(&target)?;

    let mut skills = fs::read_dir(&source)?
        .map(|entry| entry.map(|e| e.path()))
        .collect::<io::Result<Vec<_>>>()?;
    skills.retain(|path| path.join("SKILL.md").is_file());
    skills.sort();

    let mut conflicts = 0;
    for skill in &skills {
        let link = target.join(skill.file_name().unwrap());
        match fs::symlink_metadata(&link) {
            Err(err) if err.kind() == io::ErrorKind::NotFound => {}
            Err(err) => return Err(err),
            Ok(meta) if meta.file_type().is_symlink() => {
                if fs::read_link(&link)? == *skill {
                    println!("already linked  {}", link.display());
                    continue;
                }
                fs::remove_file(&link)?;
            }
            Ok(_) => {
                eprintln!("skipped  {} (exists and is not a symlink)", link.display());
                conflicts += 1;
                continue;
            }
        }
        symlink(skill, &link)?;
        println!("linked   {} -> {}", link.display(), skill.display());
    }

    // Remove links to skills that have since been deleted from `skills/`.
    for entry in fs::read_dir(&target)? {
        let link = entry?.path();
        if let Ok(dest) = fs::read_link(&link)
            && dest.starts_with(&source)
            && !link.exists()
        {
            fs::remove_file(&link)?;
            println!("removed  {} (stale)", link.display());
        }
    }

    Ok(conflicts)
}

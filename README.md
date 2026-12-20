# Zenity Archive Manager (Bash)

A graphical archive manager written in **Bash** with **Zenity** dialogs. Made in 2024 for the Operating Systems course at Gdańsk University of Technology (2nd semester). The user interface is in Polish.

## Features

- **Pack and compress:** create `.tar` archives, `.tar.gz` (gzip) archives, or `.zip` archives with a compression level from 0 to 9 chosen on a slider.
- **Extract:** unpack `.tar`, `.tar.gz` and `.zip` archives into a chosen folder, optionally deleting the archive afterwards.
- **List contents:** show the files inside an archive (`tar -tvf`, `zip -sf`).
- **Search inside archives:** find a phrase in compressed files without unpacking them (`zgrep`, `zipgrep`), with optional file names (`-H`), line numbers (`-n`) and case-insensitive search (`-i`).
- **Paths:** type a path by hand or pick files and folders in a file-selection dialog.
- **Command-line options:** `-h` shows help, `-v` shows the version and author.

## Requirements

Linux with `bash`, `zenity`, `tar`, `gzip`, `zip`, `unzip` and `zgrep`/`zipgrep`.

On Fedora:

```bash
sudo dnf install zenity zip unzip
```

## Usage

```bash
chmod +x sc.sh
./sc.sh
```

The main menu offers four actions: pack, extract, list contents, and search. Each action has its own menu that shows the current paths and settings.

## Structure

`sc.sh` is split into groups of functions, one group per action. Each group has a menu function and a loop that handles the menu (`Compress_files`, `Extract_files`, `Displays_files_in_archived`, `Search_in_compress_file`). The main loop at the end of the file shows the start menu.

## Known limitations

This is a student project and has not been hardened:
- Commands are built as strings and run with `eval`, and paths are not quoted, so paths with spaces or special characters are not handled safely.
- `.tar` packing and `.tar.gz` compression accept folders only.

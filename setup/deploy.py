"""Merge the staged tree without writing through existing user symlinks."""
import filecmp
import os
from pathlib import Path
import shutil
import sys
import tempfile

home = Path.home()
stage = Path(sys.argv[1])
backup = Path(tempfile.mkdtemp(prefix=".dotfiles-backup-", dir=home))
print(f"Backups of replaced files: {backup}", flush=True)


def merge(source):
    relative = source.relative_to(stage)
    dest = home / relative
    directory = not source.is_symlink() and source.is_dir()
    if dest.is_symlink() and source.is_symlink() and os.readlink(dest) == os.readlink(source):
        return
    if not dest.is_symlink() and not source.is_symlink():
        if (not directory and dest.is_file() and
                source.stat().st_mode == dest.stat().st_mode and
                filecmp.cmp(source, dest, shallow=False)):
            return
    if dest.is_symlink() or (dest.exists() and not (directory and dest.is_dir())):
        saved = backup / relative
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(dest, saved)
    if directory:
        dest.mkdir(exist_ok=True)
        for item in source.iterdir():
            merge(item)
    else:
        shutil.move(source, dest)


for entry in stage.iterdir():
    merge(entry)

#!/usr/bin/env python3
"""Restore the two large source archives and verify the pinned upstream inputs."""

import gzip
import hashlib
import os
from pathlib import Path
import re
import sys
import tempfile
from urllib.request import urlopen
from zipfile import BadZipFile, ZipFile


ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / "source"
BASE = "upstream/openwrt-base-4b370c5097d6.tar"
KERNEL = "upstream/linux-6.18.36.tar.xz"
KERNEL_URL = "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.18.36.tar.xz"


def stream_hash(stream, output=None):
    digest = hashlib.sha256()
    while True:
        chunk = stream.read(1024 * 1024)
        if not chunk:
            return digest.hexdigest()
        digest.update(chunk)
        if output is not None:
            output.write(chunk)


def verify(path, expected):
    with path.open("rb") as stream:
        actual = stream_hash(stream)
    if actual != expected:
        raise ValueError(f"SHA-256 mismatch for {path}: expected {expected}, got {actual}")


def write_archive(name, output):
    if name == BASE:
        with gzip.open(ROOT / "vendor" / (Path(BASE).name + ".gz"), "rb") as stream:
            return stream_hash(stream, output)
    release = ROOT / "release-assets" / "RB4011-OpenWrt-clean-source.zip"
    if release.exists():
        with ZipFile(release) as archive, archive.open(KERNEL) as stream:
            return stream_hash(stream, output)
    print(f"Downloading {KERNEL_URL}", flush=True)
    with urlopen(KERNEL_URL, timeout=60) as stream:
        return stream_hash(stream, output)


def restore(name, expected):
    target = SOURCE / name
    target.parent.mkdir(parents=True, exist_ok=True)
    output = tempfile.NamedTemporaryFile(dir=target.parent, prefix=".restore-", delete=False)
    temp = Path(output.name)
    try:
        with output:
            actual = write_archive(name, output)
        if actual != expected:
            raise ValueError(f"SHA-256 mismatch while restoring {name}: expected {expected}, got {actual}")
        try:
            # Publish complete bytes atomically without overwriting a concurrent file.
            if os.name == "nt":
                os.rename(temp, target)
            else:
                os.link(temp, target)
        except FileExistsError:
            verify(target, expected)
    finally:
        if temp.exists():
            temp.unlink()
    print(f"Restored {name}")


def main():
    manifest = SOURCE / "SHA256SUMS"
    entries = {}
    for line in manifest.read_text(encoding="utf-8").splitlines():
        row = re.fullmatch(r"([0-9a-fA-F]{64}) [ *](upstream/[^\s]+)", line)
        if row:
            digest, name = row.groups()
            if ".." in Path(name).parts or name in entries:
                raise ValueError(f"Invalid or duplicate upstream path in {manifest}: {name}")
            entries[name] = digest.lower()
    for name in (BASE, KERNEL):
        if name not in entries:
            raise ValueError(f"Missing checksum for {name} in {manifest}")
    missing = []
    for name, digest in entries.items():
        path = SOURCE / name
        if name in (BASE, KERNEL) and not path.exists() and not path.is_symlink():
            missing.append(name)
        else:
            verify(path, digest)
    for name in missing:
        restore(name, entries[name])
    print(f"Verified {len(entries)} upstream files against source/SHA256SUMS.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, EOFError, ValueError, KeyError, BadZipFile) as exc:
        sys.exit(f"restore_upstream: {exc}")

#!/usr/bin/env python3
"""Rewrite Formula/*.rb from the latest GitHub release of each tool.

For every tool this asks GitHub for the latest release, takes the version from its tag,
downloads each binary and checks it against the release's SHA256SUMS file. From each
binary it builds a bottle, the file Homebrew installs without building anything: a tar
file that holds the binary at <name>/<version>/bin/<name>. Then it writes the formula.

    python3 scripts/update-formulas.py                 write the formulas
    python3 scripts/update-formulas.py --bottles DIR   also save the bottles under DIR

A formula that is already right is left alone, so a second run changes nothing. A bottle
is built the same way on every machine, byte for byte, so anyone can rebuild one and
compare its checksum with the formula. If any release cannot be read cleanly (a file is
missing, or its bytes do not match SHA256SUMS), nothing is written at all and the exit
status is 1.

It uses only the standard library. GITHUB_TOKEN, when set, is sent with the API requests,
which raises the rate limit; the release data is public and needs no token.
"""

import hashlib
import json
import os
import re
import struct
import sys
import time
import urllib.error
import urllib.request
import zlib
from pathlib import Path

OWNER = "gallowforge"
TAP = "homebrew-tap"
ROOT = Path(__file__).resolve().parent.parent

# desc: at most 80 characters, no leading article, no full stop (brew audit checks this).
# macos: False makes the formula Linux only.
TOOLS = [
    {
        "name": "seaward",
        "desc": "Which ports on a Linux server can be reached, and the rule that decides each",
        "macos": True,
    },
    {
        "name": "holdfast",
        "desc": "Memory for coding agents in which every fact carries a check that proves it",
        "macos": True,
    },
    {
        "name": "vesper",
        "desc": "Read-only dashboard for a Linux home server: services, backups and alerts",
        "macos": False,
    },
]

# (system and CPU in a release file's name, Homebrew's CPU block, Homebrew's bottle tag),
# in the order Homebrew wants bottles listed. A macOS bottle is used on its own version
# of macOS and on every later one, so the oldest version Homebrew knows covers them all.
TARGETS = [
    ("darwin", "arm64", "arm", "arm64_big_sur"),
    ("darwin", "amd64", "intel", "big_sur"),
    ("linux", "arm64", "arm", "arm64_linux"),
    ("linux", "amd64", "intel", "x86_64_linux"),
]


class ReleaseError(Exception):
    pass


def fetch(url, token=None):
    headers = {"User-Agent": "homebrew-tap-update", "Accept": "application/vnd.github+json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    request = urllib.request.Request(url, headers=headers)
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                return response.read()
        except urllib.error.HTTPError as error:
            if error.code < 500 or attempt == 3:
                raise
        except OSError:
            if attempt == 3:
                raise
        time.sleep(2 ** attempt)


def latest_release(tool):
    """Return (version, [(target, url, sha256, binary)]) for the tool's latest release."""
    name = tool["name"]
    token = os.environ.get("GITHUB_TOKEN")
    release = json.loads(fetch(f"https://api.github.com/repos/{OWNER}/{name}/releases/latest", token))

    tag = release["tag_name"]
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise ReleaseError(f"{name}: the latest release is tagged {tag!r}, not vMAJOR.MINOR.PATCH")

    assets = {asset["name"]: asset["browser_download_url"] for asset in release["assets"]}
    if "SHA256SUMS" not in assets:
        raise ReleaseError(f"{name} {tag}: the release has no SHA256SUMS file")

    # The token is for the API only. Release files are public, and their download
    # redirects to another host that has no business seeing it.
    sums = {}
    for line in fetch(assets["SHA256SUMS"]).decode().splitlines():
        match = re.fullmatch(r"([0-9a-f]{64}) [ *](\S+)", line.strip())
        if match:
            sums[match.group(2)] = match.group(1)

    files = []
    for target in TARGETS:
        system, cpu = target[0], target[1]
        if system == "darwin" and not tool["macos"]:
            continue
        file = f"{name}-{system}-{cpu}"
        if file not in assets:
            raise ReleaseError(f"{name} {tag}: the release has no file {file}")
        if file not in sums:
            raise ReleaseError(f"{name} {tag}: SHA256SUMS has no line for {file}")
        binary = fetch(assets[file])
        found = hashlib.sha256(binary).hexdigest()
        if found != sums[file]:
            raise ReleaseError(f"{name} {tag}: SHA256SUMS says {sums[file]} for {file}, but the file is {found}")
        files.append((target, assets[file], sums[file], binary))
    return tag[1:], files


def tar_entry(path, mode, kind, data=b""):
    """One file or directory in a tar file, with no owner names and the time set to zero."""
    header = struct.pack(
        "100s8s8s8s12s12s8sc100s6s2s32s32s8s8s155s12x",
        path.encode(), b"%07o" % mode, b"0000000", b"0000000", b"%011o" % len(data),
        b"00000000000", b" " * 8, kind, b"", b"ustar", b"00", b"", b"", b"", b"", b"",
    )
    header = header[:148] + b"%06o\0 " % sum(header) + header[156:]
    return header + data + b"\0" * (-len(data) % 512)


def gzip_stored(data):
    """Wrap data as a gzip file without compressing it.

    Compressed output depends on the zlib a machine happens to have, and a bottle has
    to come out the same everywhere, because its checksum is written into the formula.
    """
    parts = [b"\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff"]
    for start in range(0, len(data), 65535):
        chunk = data[start:start + 65535]
        last = start + 65535 >= len(data)
        parts.append(struct.pack("<BHH", last, len(chunk), len(chunk) ^ 0xFFFF) + chunk)
    parts.append(struct.pack("<II", zlib.crc32(data), len(data) & 0xFFFFFFFF))
    return b"".join(parts)


def bottle(name, version, binary):
    keg = f"{name}/{version}"
    tar = (
        tar_entry(f"{name}/", 0o755, b"5")
        + tar_entry(f"{keg}/", 0o755, b"5")
        + tar_entry(f"{keg}/bin/", 0o755, b"5")
        + tar_entry(f"{keg}/bin/{name}", 0o555, b"0", binary)
        + b"\0" * 1024
    )
    return gzip_stored(tar)


def download(url, sha256, indent):
    pad = " " * indent
    return f'{pad}url "{url}"\n{pad}sha256 "{sha256}"\n'


def render(tool, version, files, bottles):
    """The formula. It states no version: Homebrew reads it from the download URL."""
    name = tool["name"]
    by_target = {(target[0], target[2]): download(url, sha256, 6) for target, url, sha256, _ in files}

    width = max(len(tag) for tag, _ in bottles) + 1
    bottle_block = (
        "  bottle do\n"
        f'    root_url "https://github.com/{OWNER}/{TAP}/releases/download/{name}-{version}"\n'
        + "".join(
            f'    sha256 cellar: :any_skip_relocation, {tag + ":":<{width}} "{sha256}"\n'
            for tag, sha256 in bottles
        )
        + "  end\n"
    )

    head = (
        "# Written by scripts/update-formulas.py from the tool's latest release.\n"
        "# To change this file, change the script.\n"
        f"class {name.capitalize()} < Formula\n"
        f'  desc "{tool["desc"]}"\n'
        f'  homepage "https://gallowforge.dev/{name}/"\n'
    )
    if tool["macos"]:
        body = '  license "MIT"\n\n' + bottle_block
        for system, block in (("darwin", "on_macos"), ("linux", "on_linux")):
            body += (
                f"\n  {block} do\n"
                f"    on_arm do\n{by_target[system, 'arm']}    end\n"
                f"    on_intel do\n{by_target[system, 'intel']}    end\n"
                "  end\n"
            )
    else:
        # A formula with no URL outside on_linux cannot be loaded on macOS at all. With
        # the amd64 file as the default it loads there too, and depends_on :linux gives
        # the plain answer: "Linux is required for this software."
        amd64 = next(download(url, sha256, 2) for target, url, sha256, _ in files if target[1] == "amd64")
        body = (
            amd64
            + '  license "MIT"\n\n'
            + bottle_block
            + "\n  depends_on :linux\n"
            "\n  on_linux do\n"
            f"    on_arm do\n{by_target['linux', 'arm']}    end\n"
            "  end\n"
        )
    return (
        head + body + "\n"
        "  def install\n"
        f'    bin.install Dir["{name}-*"].first => "{name}"\n'
        "  end\n"
        "\n"
        "  test do\n"
        f'    assert_match version.to_s, shell_output("#{{bin}}/{name} --version")\n'
        "  end\n"
        "end\n"
    )


def main():
    bottles_dir = None
    if len(sys.argv) == 3 and sys.argv[1] == "--bottles":
        bottles_dir = Path(sys.argv[2])
    elif len(sys.argv) != 1:
        print(__doc__, file=sys.stderr)
        return 2

    planned = []
    try:
        for tool in TOOLS:
            name = tool["name"]
            version, files = latest_release(tool)
            built = [(target[3], bottle(name, version, binary)) for target, _, _, binary in files]
            sums = [(tag, hashlib.sha256(data).hexdigest()) for tag, data in built]
            planned.append((tool, version, render(tool, version, files, sums), built))
    except (ReleaseError, OSError, KeyError, ValueError) as error:
        print(f"nothing written: {error}", file=sys.stderr)
        return 1

    changed = []
    for tool, version, text, built in planned:
        name = tool["name"]
        if bottles_dir:
            folder = bottles_dir / f"{name}-{version}"
            folder.mkdir(parents=True, exist_ok=True)
            for tag, data in built:
                (folder / f"{name}-{version}.{tag}.bottle.tar.gz").write_bytes(data)

        path = ROOT / "Formula" / f"{name}.rb"
        old = path.read_text() if path.exists() else ""
        if old == text:
            print(f"{name} {version}: already current")
            continue
        was = re.search(rf"/{name}/releases/download/v([\d.]+)/", old)
        path.write_text(text)
        if not was:
            print(f"{name} {version}: formula written")
            changed.append(f"{name} {version}")
        elif was.group(1) == version:
            print(f"{name} {version}: formula rewritten, same version")
            changed.append(f"{name} {version} (formula rewritten)")
        else:
            print(f"{name} {was.group(1)} -> {version}")
            changed.append(f"{name} {version}")

    # In GitHub Actions, tell the workflow whether to commit and what to call the commit.
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a") as out:
            out.write(f"changed={'true' if changed else 'false'}\n")
            out.write(f"message={', '.join(changed)}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())

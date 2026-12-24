#!/usr/bin/env python3
"""Rewrite Formula/*.rb from the latest GitHub release of each tool.

For every tool this asks GitHub for the latest release, takes the version from its tag
and the checksums from its SHA256SUMS file, and writes the formula. A formula that is
already right is left alone, so a second run changes nothing. If any release cannot be
read cleanly (a binary is missing, or a checksum in SHA256SUMS differs from the one
GitHub computed for the uploaded file), nothing is written at all and the exit status
is 1.

    python3 scripts/update-formulas.py

It uses only the standard library. GITHUB_TOKEN, when set, is sent with the API requests,
which raises the rate limit; the release data is public and needs no token.
"""

import json
import os
import re
import sys
import urllib.request
from pathlib import Path

OWNER = "gallowforge"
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

# Homebrew's name for a CPU family, and the name the release files use.
CPUS = [("arm", "arm64"), ("intel", "amd64")]


class ReleaseError(Exception):
    pass


def fetch(url, token=None):
    headers = {"User-Agent": "homebrew-tap-update", "Accept": "application/vnd.github+json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=30) as response:
        return response.read().decode()


def latest_release(tool):
    """Return (version, {file name: (url, sha256)}) for the tool's latest release."""
    name = tool["name"]
    token = os.environ.get("GITHUB_TOKEN")
    release = json.loads(fetch(f"https://api.github.com/repos/{OWNER}/{name}/releases/latest", token))

    tag = release["tag_name"]
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise ReleaseError(f"{name}: the latest release is tagged {tag!r}, not vMAJOR.MINOR.PATCH")

    assets = {asset["name"]: asset for asset in release["assets"]}
    if "SHA256SUMS" not in assets:
        raise ReleaseError(f"{name} {tag}: the release has no SHA256SUMS file")

    # The token is for the API only. Release files are public, and their download
    # redirects to another host that has no business seeing it.
    sums = {}
    for line in fetch(assets["SHA256SUMS"]["browser_download_url"]).splitlines():
        match = re.fullmatch(r"([0-9a-f]{64}) [ *](\S+)", line.strip())
        if match:
            sums[match.group(2)] = match.group(1)

    systems = (["darwin"] if tool["macos"] else []) + ["linux"]
    files = {}
    for system in systems:
        for _, cpu in CPUS:
            file = f"{name}-{system}-{cpu}"
            if file not in assets:
                raise ReleaseError(f"{name} {tag}: the release has no file {file}")
            if file not in sums:
                raise ReleaseError(f"{name} {tag}: SHA256SUMS has no line for {file}")
            digest = assets[file].get("digest") or ""
            if digest.startswith("sha256:") and digest != f"sha256:{sums[file]}":
                raise ReleaseError(
                    f"{name} {tag}: SHA256SUMS says {sums[file]} for {file}, "
                    f"but the uploaded file is {digest[7:]}"
                )
            files[file] = (assets[file]["browser_download_url"], sums[file])
    return tag[1:], files


def downloads(name, system, files, indent):
    """The on_arm and on_intel blocks for one operating system."""
    pad = " " * indent
    blocks = []
    for brew_cpu, cpu in CPUS:
        url, sha256 = files[f"{name}-{system}-{cpu}"]
        blocks.append(
            f"{pad}on_{brew_cpu} do\n"
            f'{pad}  url "{url}"\n'
            f'{pad}  sha256 "{sha256}"\n'
            f"{pad}end\n"
        )
    return "".join(blocks)


def render(tool, files):
    """The formula. It states no version: Homebrew reads it from the download URL."""
    name = tool["name"]
    head = (
        "# Written by scripts/update-formulas.py from the tool's latest release.\n"
        "# To change this file, change the script.\n"
        f"class {name.capitalize()} < Formula\n"
        f'  desc "{tool["desc"]}"\n'
        f'  homepage "https://gallowforge.dev/{name}/"\n'
    )
    if tool["macos"]:
        body = (
            '  license "MIT"\n'
            "\n"
            "  on_macos do\n" + downloads(name, "darwin", files, 4) + "  end\n"
            "\n"
            "  on_linux do\n" + downloads(name, "linux", files, 4) + "  end\n"
        )
    else:
        # A formula with no URL outside on_linux cannot be loaded on macOS at all. With
        # the amd64 file as the default it loads there too, and depends_on :linux gives
        # the plain answer: "Linux is required for this software."
        url, sha256 = files[f"{name}-linux-amd64"]
        arm_url, arm_sha256 = files[f"{name}-linux-arm64"]
        body = (
            f'  url "{url}"\n'
            f'  sha256 "{sha256}"\n'
            '  license "MIT"\n'
            "\n"
            "  depends_on :linux\n"
            "\n"
            "  on_linux do\n"
            "    on_arm do\n"
            f'      url "{arm_url}"\n'
            f'      sha256 "{arm_sha256}"\n'
            "    end\n"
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
    planned = []
    try:
        for tool in TOOLS:
            version, files = latest_release(tool)
            planned.append((tool, version, render(tool, files)))
    except (ReleaseError, OSError, KeyError, ValueError) as error:
        print(f"nothing written: {error}", file=sys.stderr)
        return 1

    changed = []
    for tool, version, text in planned:
        path = ROOT / "Formula" / f"{tool['name']}.rb"
        old = path.read_text() if path.exists() else ""
        if old == text:
            print(f"{tool['name']} {version}: already current")
            continue
        was = re.search(r"/releases/download/v([\d.]+)/", old)
        path.write_text(text)
        if not was:
            print(f"{tool['name']} {version}: formula written")
            changed.append(f"{tool['name']} {version}")
        elif was.group(1) == version:
            print(f"{tool['name']} {version}: formula rewritten, same version")
            changed.append(f"{tool['name']} {version} (formula rewritten)")
        else:
            print(f"{tool['name']} {was.group(1)} -> {version}")
            changed.append(f"{tool['name']} {version}")

    # In GitHub Actions, tell the workflow whether to commit and what to call the commit.
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a") as out:
            out.write(f"changed={'true' if changed else 'false'}\n")
            out.write(f"message={', '.join(changed)}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())

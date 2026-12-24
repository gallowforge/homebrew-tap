# Gallowforge tap

Homebrew formulas for Seaward, Holdfast and Vesper. Each one installs the binary from the tool's own release, checked against the checksums that release publishes. Nothing is built on your machine.

[![test](https://github.com/gallowforge/homebrew-tap/actions/workflows/test.yml/badge.svg)](https://github.com/gallowforge/homebrew-tap/actions/workflows/test.yml)
[![update](https://github.com/gallowforge/homebrew-tap/actions/workflows/update.yml/badge.svg)](https://github.com/gallowforge/homebrew-tap/actions/workflows/update.yml)
[![Licence](https://img.shields.io/github/license/gallowforge/homebrew-tap)](LICENSE)

## Install

```bash
brew install gallowforge/tap/seaward
brew install gallowforge/tap/holdfast
brew install gallowforge/tap/vesper      # Linux only
```

One line installs one tool. Homebrew adds the tap on the way, and a full name like these trusts that one formula and nothing else in the tap. A newer release arrives with `brew upgrade`, as for any other formula.

## What is in it

| Formula | What it is | Runs on |
| --- | --- | --- |
| [`seaward`](https://gallowforge.dev/seaward/) | One read-only command for a Linux server: it reads the firewall rules the kernel has really loaded, follows a packet through them, and shows which ports can be reached from outside and which rule decides each one. | Linux and macOS, amd64 and arm64. A scan runs on Linux; macOS reads a snapshot taken on the server. |
| [`holdfast`](https://gallowforge.dev/holdfast/) | A memory for coding agents in which every fact carries a check that proves it: a command line, an MCP server and a ledger to read in a browser. | Linux and macOS, amd64 and arm64. |
| [`vesper`](https://gallowforge.dev/vesper/) | Services, backups and alerts of a Linux home server on one read-only page that says in plain words what needs attention, and why. | Linux, amd64 and arm64. On macOS Homebrew answers that Linux is required. |

The source of each tool is in its own repository: [seaward](https://github.com/gallowforge/seaward), [holdfast](https://github.com/gallowforge/holdfast), [vesper](https://github.com/gallowforge/vesper). The binaries are static, so a formula has no dependencies.

## What Homebrew downloads

A formula here names two things, and both are the same binary:

- **The bottle**, which `brew install` takes. It is the release binary in a tar file, laid out the way Homebrew keeps an installed program, so Homebrew unpacks it and is done. It needs no compiler and no Command Line Tools on a Mac. The bottles are in this tap's [releases](https://github.com/gallowforge/homebrew-tap/releases).
- **The file in the tool's own release**, which `brew install --build-from-source` takes. Nothing is compiled then either: the formula copies the file into place.

Every bottle is built the same way on any machine, byte for byte: fixed times, no owner names, no compression. So the checksum in a formula can be checked by anyone. `python3 scripts/update-formulas.py --bottles DIR` downloads the release binaries, checks each against the release's `SHA256SUMS`, and writes the bottles to `DIR`; `sha256sum` on them gives the checksums the formulas name.

## How it stays current

Nobody edits the formulas by hand. [`scripts/update-formulas.py`](scripts/update-formulas.py) asks GitHub for each tool's latest release, takes the version from the tag, downloads every binary and checks it against the release's `SHA256SUMS` file, builds the bottles, and writes the formula. If a binary does not match its checksum, it writes nothing. A formula that is already right is left alone, so a second run changes nothing.

The [update workflow](.github/workflows/update.yml) runs the script every six hours:

1. It compares the formulas with the latest releases. When nothing is behind, the run ends there.
2. When a formula is behind, it writes it and publishes the bottles, then runs `brew style`, `brew audit --strict --online`, and a real `brew install` and `brew test` on Linux, once from the bottle and once from the release file.
3. It commits only if all of that passes. A release that fails there never reaches the formula, which stays on the last version that worked.

The [test workflow](.github/workflows/test.yml) runs the same checks on every push and pull request, and after every commit the update workflow makes. Its Linux jobs decide, one on amd64 and one on arm64. Another job repeats the installs on macOS, and the last one proves that the script settles and that it builds the bottles with the checksums the formulas name.

## Check it yourself

```bash
brew tap gallowforge/tap
brew trust gallowforge/tap                # lets Homebrew load every formula here
cd "$(brew --repo gallowforge/tap)"
python3 scripts/update-formulas.py        # each formula answers "already current"
scripts/check.sh                          # style, audit, install and test, as CI runs them
```

The first script needs Python 3 and nothing else. The second installs each tool both ways, so on a Mac it needs current Command Line Tools for the `--build-from-source` half.

## Remove

```bash
brew uninstall seaward holdfast vesper
brew untap gallowforge/tap
```

## Licence

The formulas and scripts are under the [MIT](LICENSE) licence, and so is each tool.

Made by Ali Husain: [gallowforge.dev](https://gallowforge.dev)

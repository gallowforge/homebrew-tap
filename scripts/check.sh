#!/usr/bin/env bash
# What CI runs, from a checkout that Homebrew uses as the tap (cd "$(brew --repo gallowforge/tap)").
#
#   scripts/check.sh           style and audit, then install and test every formula
#   scripts/check.sh install   install and test only
#
# Every formula is installed twice: first from its bottle, as "brew install" does, then
# from the file in the tool's own release, as "brew install --build-from-source" does.
# A formula that is Linux only is skipped on macOS.
set -euo pipefail

tap="gallowforge/tap"
cd "$(dirname "$0")/.."
system="$(uname -s)"
prefix="$(brew --prefix)"

if [[ "${1:-}" != "install" ]]
then
  brew style "${tap}"
  brew audit --strict --online --tap "${tap}"
fi

for file in Formula/*.rb
do
  name="$(basename "${file}" .rb)"
  if [[ "${system}" != "Linux" ]] && grep -q "depends_on :linux" "${file}"
  then
    echo "${name}: Linux only, skipped on ${system}"
    continue
  fi
  receipt="${prefix}/opt/${name}/INSTALL_RECEIPT.json"

  brew install "${tap}/${name}"
  grep -Eq '"poured_from_bottle": *true' "${receipt}"
  brew test "${tap}/${name}"

  brew reinstall --build-from-source "${tap}/${name}"
  grep -Eq '"poured_from_bottle": *false' "${receipt}"
  brew test "${tap}/${name}"

  "${prefix}/bin/${name}" --version
done

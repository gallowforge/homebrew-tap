#!/usr/bin/env bash
# Publish bottles as releases of this tap, one release for each version of a tool:
# the release seaward-0.1.2 holds seaward-0.1.2.*.bottle.tar.gz.
#
#   scripts/publish-bottles.sh DIR    DIR is what "update-formulas.py --bottles DIR" wrote
#
# A bottle that is already published is left alone when its checksum is the same, and is
# an error when it differs: a published bottle never changes under a formula that names it.
# It needs gh with write access to the tap (in CI: GH_TOKEN).
set -euo pipefail

repo="${GITHUB_REPOSITORY:-gallowforge/homebrew-tap}"

for folder in "${1:?usage: publish-bottles.sh DIR}"/*/
do
  tag="$(basename "${folder}")"
  name="${tag%-*}"
  version="${tag##*-}"

  if ! published="$(gh api "repos/${repo}/releases/tags/${tag}" --jq '.assets[] | "\(.digest)  \(.name)"' 2>/dev/null)"
  then
    gh release create "${tag}" "${folder}"*.bottle.tar.gz --repo "${repo}" \
      --title "${name} ${version} bottles" \
      --notes "Bottles for the \`${name}\` formula: the binaries of [${name} v${version}](https://github.com/gallowforge/${name}/releases/tag/v${version}), each in a tar file that Homebrew installs without building anything. \`python3 scripts/update-formulas.py --bottles DIR\` builds the same files, byte for byte."
    echo "${tag}: published"
    continue
  fi

  for file in "${folder}"*.bottle.tar.gz
  do
    base="$(basename "${file}")"
    sum="$(sha256sum "${file}")"
    if grep -qxF "sha256:${sum%% *}  ${base}" <<<"${published}"
    then
      continue
    fi
    if grep -qF "  ${base}" <<<"${published}"
    then
      echo "::error::${base} is already published with other contents"
      exit 1
    fi
    gh release upload "${tag}" "${file}" --repo "${repo}"
  done
  echo "${tag}: already published"
done

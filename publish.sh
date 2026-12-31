#!/usr/bin/env bash
# Publish each model in models.json that has no release yet. The workflow "Publish models" runs this.
# Try it without publishing: DRY_RUN=1 ./publish.sh
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for id in $(jq -r '.[] | "\(.name)-\(.version)"' models.json); do
  if [ -z "${DRY_RUN:-}" ] && gh release view "$id" >/dev/null 2>&1; then
    echo "$id: already published"
    continue
  fi
  model=$(jq --arg id "$id" '.[] | select("\(.name)-\(.version)" == $id)' models.json)
  source=$(jq -r .source <<<"$model")
  # Only a full commit always means the same file. A branch or a tag can move.
  [[ $source =~ /[0-9a-f]{40}/ ]] || { echo "$id: the source has no full commit" >&2; exit 1; }
  file=$work/$id.tzf.gz
  curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 -o "$file" "$source"
  size=$(stat -c %s "$file")
  [ "$size" = "$(jq -r .size <<<"$model")" ] || { echo "$id: the size is $size" >&2; exit 1; }
  sha=$(sha256sum "$file" | cut -d' ' -f1)
  [ "$sha" = "$(jq -r .sha256 <<<"$model")" ] || { echo "$id: the checksum is $sha" >&2; exit 1; }
  if [ -n "${DRY_RUN:-}" ]; then
    echo "$id: ready to publish"
    continue
  fi
  notes=$(jq -r '"Languages: \(.langs | join(", "))\n\nSHA-256: `\(.sha256)`\n\nUnchanged copy of \(.source)\n\nLicense and credits: see README.md."' <<<"$model")
  gh release create "$id" "$file" LICENSE README.md --target "$GITHUB_SHA" --title "$id" --notes "$notes"
  echo "$id: published"
done

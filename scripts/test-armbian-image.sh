#!/usr/bin/env bash
set -euo pipefail

artifact_dir="${1:?Usage: test-armbian-image.sh ARTIFACT_DIRECTORY}"
if [[ ! -d "$artifact_dir" ]]; then
  printf 'Artifact directory does not exist: %s\n' "$artifact_dir" >&2
  exit 1
fi

shopt -s nullglob
images=("$artifact_dir"/*.img.xz)
if [[ "${#images[@]}" -eq 0 ]]; then
  printf 'No compressed Armbian images found in %s\n' "$artifact_dir" >&2
  exit 1
fi

for image in "${images[@]}"; do
  image_name="$(basename "$image")"
  checksum_file="${image}.sha256"
  if [[ ! -s "$image" || ! -s "$checksum_file" ]]; then
    printf 'Missing or empty image/checksum: %s\n' "$image" >&2
    exit 1
  fi

  printf 'Checking checksum and XZ stream: %s\n' "$image_name"
  (cd "$artifact_dir" && sha256sum --check "$(basename "$checksum_file")")
  xz --test -- "$image"

  raw_image="$(mktemp)"
  trap 'rm -f "$raw_image"' EXIT
  xz --decompress --stdout -- "$image" > "$raw_image"
  sfdisk --json "$raw_image" | python3 -c '
import json
import sys

table = json.load(sys.stdin)["partitiontable"]
label = table.get("label")
if label != "gpt":
    raise SystemExit(f"Expected a GPT image, got {label!r}")

partitions = table.get("partitions", [])
if not partitions:
    raise SystemExit("Image has no partitions")
if any(int(part.get("size", 0)) <= 0 for part in partitions):
    raise SystemExit("Image contains an empty partition")

print(f"Valid GPT with {len(partitions)} non-empty partition(s)")
'
  rm -f "$raw_image"
  trap - EXIT
done

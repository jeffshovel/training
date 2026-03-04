#!/bin/bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
output_file="${script_dir}/folder-summary.txt"

total_bytes=0
file_count=0
extensions=()

while IFS= read -r -d '' file_path; do
  file_name="$(basename "$file_path")"
  file_size="$(stat -f%z "$file_path")"

  total_bytes=$((total_bytes + file_size))
  file_count=$((file_count + 1))

  if [[ "$file_name" == *.* ]]; then
    base_no_dot="${file_name#.}"
    if [[ "$base_no_dot" == *.* ]]; then
      ext=".${file_name##*.}"
      extensions+=("$ext")
    fi
  fi
done < <(find "$script_dir" -maxdepth 1 -type f ! -name ".DS_Store" ! -name "folder-summary.txt" -print0)

if (( total_bytes >= 1073741824 )); then
  total_size="$(awk "BEGIN {printf \"%.2f GB\", ${total_bytes}/1073741824}")"
elif (( total_bytes >= 1048576 )); then
  total_size="$(awk "BEGIN {printf \"%.2f MB\", ${total_bytes}/1048576}")"
else
  total_size="$(awk "BEGIN {printf \"%.2f KB\", ${total_bytes}/1024}")"
fi

if ((${#extensions[@]} > 0)); then
  extension_list="$(
    printf '%s\n' "${extensions[@]}" \
      | sort -u \
      | awk 'BEGIN{first=1} {if (!first) printf ", "; printf "%s", $0; first=0}'
  )"
else
  extension_list="(none)"
fi

{
  echo "Folder path: $script_dir"
  echo "Non-directory file count (excluding .DS_Store): $file_count"
  echo "Total file size: $total_size"
  echo "File extensions: $extension_list"
} > "$output_file"

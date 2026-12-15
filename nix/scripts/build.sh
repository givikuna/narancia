set -euo pipefail

mkdir -p dist
lsc -c --no-header -o dist main.ls

while IFS= read -r file; do
  out_dir="dist/$(dirname "$file")"
  mkdir -p "$out_dir"
  lsc -c --no-header -o "$out_dir" "$file"
done < <(find lib src -type f -name '*.ls')

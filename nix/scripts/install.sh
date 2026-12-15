set -eo pipefail

mkdir -p "$out/lib/narancia" "$out/bin"
cp -r dist/* "$out/lib/narancia/"
if [ -d node_modules ]; then
  cp -r node_modules "$out/lib/narancia/"
fi

makeWrapper "$NODEJS_BIN" "$out/bin/narancia" \
  --add-flags "$out/lib/narancia/main.js" \
  --suffix PATH : "$GIT_BIN_PATH"

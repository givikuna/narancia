set -euo pipefail

cat > tree.json << 'EOF'
{
  ".acrithis": {
    "acrithis.db": null,
    "store": {
      "<aa>": {
        "<hash>": {
          "source.lean": null,
          "doc.md": null,
          "meta.json": null
        }
      },
      "...": null
    },
    "cache": {
      "olean": {
        "<hash>.olean": null
      }
    }
  }
}
EOF

"$NARANCIA_BIN" --from-json tree.json > out.txt
grep -q "├── acrithis.db" out.txt
grep -q "└── <hash>.olean" out.txt

mkdir -p repo/sub
cd repo
touch tracked.txt untracked.txt sub/nested.txt
git init -q
git config user.email "test@example.com"
git config user.name "Test"
git add tracked.txt sub/nested.txt
git commit -qm "init"

"$NARANCIA_BIN" --git > git.txt
grep -qE "(├──|└──) tracked\.txt$" git.txt
! grep -qE "(├──|└──) untracked\.txt$" git.txt
! grep -qE "(├──|└──) \.git/?$" git.txt

"$NARANCIA_BIN" --git --file
test -f narancia.txt
grep -qE "(├──|└──) tracked\.txt$" narancia.txt

printf '{"ignoreFiles":["tracked.txt"]}\n' > .narancia.json
"$NARANCIA_BIN" > cfg.txt
! grep -qE "(├──|└──) tracked\.txt$" cfg.txt

"$NARANCIA_BIN" --override > override.txt
grep -qE "(├──|└──) tracked\.txt$" override.txt

touch "$out"

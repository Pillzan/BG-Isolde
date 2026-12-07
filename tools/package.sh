#!/bin/sh
# Build a distributable zip in dist/: the mod folder, README and a macOS
# setup-IS_Isolde launcher (a copy of the WeiDU binary in tools/weidu/).
#
# Windows/Linux players replace setup-IS_Isolde with their platform's WeiDU
# binary, renamed to setup-IS_Isolde(.exe). See README.md.
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "$(git -C "$REPO_DIR" status --porcelain --untracked-files=no)" ]; then
  echo "package.sh: commit your changes first (the zip is built from HEAD)" >&2
  exit 1
fi
VERSION=$(sed -n 's/^VERSION ~\(.*\)~/\1/p' "$REPO_DIR/IS_Isolde/IS_Isolde.tp2")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

# Committed files only (git archive), so nothing untracked such as .DS_Store
# ships. Commit before packaging.
(cd "$REPO_DIR" && git archive --format=tar HEAD IS_Isolde README.md WALKTHROUGH.md Isolde.png) | tar -x -C "$STAGE"
mv "$STAGE/README.md" "$STAGE/WALKTHROUGH.md" "$STAGE/Isolde.png" "$STAGE/IS_Isolde/"
cp "$REPO_DIR/tools/weidu/weidu" "$STAGE/setup-IS_Isolde"
cp "$REPO_DIR/tools/weidu/COPYING" "$STAGE/WeiDU-COPYING"
cat > "$STAGE/setup-IS_Isolde.command" <<'EOF'
#!/bin/sh
cd "$(dirname "$0")"
./setup-IS_Isolde
EOF
chmod +x "$STAGE/setup-IS_Isolde" "$STAGE/setup-IS_Isolde.command"

mkdir -p "$REPO_DIR/dist"
OUT="$REPO_DIR/dist/IS_Isolde-$VERSION.zip"
rm -f "$OUT"
(cd "$STAGE" && zip -qr -X "$OUT" IS_Isolde setup-IS_Isolde setup-IS_Isolde.command WeiDU-COPYING)
echo "$OUT"

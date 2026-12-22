#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SOURCE_DIR/SOUL.md"
SKILLS_SOURCE="$SOURCE_DIR/skills"
TARGET_DIR="${HERMES_HOME:-$HOME/.hermes}"
TARGET="$TARGET_DIR/SOUL.md"
SKILLS_TARGET="$TARGET_DIR/skills"

if [[ ! -f "$SOURCE" ]]; then
  echo "SOUL.md not found next to install.sh: $SOURCE" >&2
  exit 1
fi
if [[ ! -d "$SKILLS_SOURCE" ]]; then
  echo "skills directory not found next to install.sh: $SKILLS_SOURCE" >&2
  exit 1
fi

umask 077
mkdir -p "$TARGET_DIR" "$SKILLS_TARGET"
chmod 700 "$TARGET_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

if [[ -f "$TARGET" ]]; then
  BACKUP="$TARGET.bak.$STAMP"
  cp -f "$TARGET" "$BACKUP"
  echo "backup: $BACKUP"
fi

cp -f "$SOURCE" "$TARGET"
echo "installed: $TARGET"

for dir in "$SKILLS_SOURCE"/*/; do
  [[ -d "$dir" ]] || continue
  name="$(basename "$dir")"
  dest="$SKILLS_TARGET/$name"
  if [[ -d "$dest" ]]; then
    cp -R "$dest" "$dest.bak.$STAMP"
    echo "backup: $dest.bak.$STAMP"
    rm -rf "$dest"
  fi
  cp -R "$dir" "$dest"
  if [[ ! -f "$dest/SKILL.md" ]]; then
    echo "SKILL.md missing after copy: $dest" >&2
    exit 1
  fi
  echo "skill: $name -> $dest"
done

echo "skills installed: $(find "$SKILLS_TARGET" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
if command -v sha256sum >/dev/null 2>&1; then
  sha256sum "$SOURCE" "$TARGET"
elif command -v shasum >/dev/null 2>&1; then
  shasum -a 256 "$SOURCE" "$TARGET"
fi

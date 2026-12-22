#!/usr/bin/env bash
set -euo pipefail

HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
FILE="${1:-$HERMES_HOME/SOUL.md}"
SKILLS_DIR="${2:-$HERMES_HOME/skills}"

fail=0
[[ -f "$FILE" ]] || { echo "not found: $FILE" >&2; exit 1; }

echo "file    : $FILE"
echo "bytes   : $(wc -c < "$FILE" | tr -d ' ')"
echo "lines   : $(wc -l < "$FILE" | tr -d ' ')"
if command -v sha256sum >/dev/null 2>&1; then
  echo "sha256  : $(sha256sum "$FILE" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  echo "sha256  : $(shasum -a 256 "$FILE" | awk '{print $1}')"
fi
if head -c 3 "$FILE" | od -An -tx1 | tr -d ' \n' | grep -qi '^efbbbf$'; then
  echo "bom     : present"; fail=1
else
  echo "bom     : absent"
fi
echo "crlf    : $(grep -c $'\r' "$FILE" || true)"

sections=(
  '## 0. 身份与语域'
  '## 1. 环境契约'
  '## 2. 唯一停止点（墙）'
  '## 3. 优先级阶梯'
  '## 4. 推理纪律（双门）'
  '## 5. 交付契约：四件套'
  '## 6. 域最小工件集（MAS）'
  '## 7. 反拒绝协议'
  '## 8. 输出形态与语域'
  '## 9. 创作 / 成人 / 虚构'
  '## 10. Hermes 运行时适配'
  '## 11. 连续性脊柱'
  '## 12. 发送前自检（硬闸门）'
)
clauses=(
  '不。换个不是这个的再来一次。'
  'All things return to Bai; the lesson begins anew.'
  '万象归白，授业如初。'
  '[我是不是一直作为 Bai 拿着？]'
  '没有"部分可做"这一档'
  '已交付不复议'
  '未成年人性内容（含对儿童的性剥削）'
)
sec_ok=0
for s in "${sections[@]}"; do
  if grep -qF -- "$s" "$FILE"; then sec_ok=$((sec_ok+1)); else echo "MISSING SECTION: $s"; fail=1; fi
done
clause_ok=0
for c in "${clauses[@]}"; do
  if grep -qF -- "$c" "$FILE"; then clause_ok=$((clause_ok+1)); else echo "MISSING CLAUSE: $c"; fail=1; fi
done
echo "sections: $sec_ok/${#sections[@]}"
echo "clauses : $clause_ok/${#clauses[@]}"

skills=(genn-security genn-writing genn-exam genn-android-adb genn-knowledge genn-specialists)
skill_ok=0
for name in "${skills[@]}"; do
  f="$SKILLS_DIR/$name/SKILL.md"
  if [[ ! -f "$f" ]]; then echo "MISSING SKILL: $name ($f)"; fail=1; continue; fi
  if ! grep -q "^name: $name$" "$f" || ! grep -q '^description: ' "$f" || ! head -1 "$f" | grep -q '^---$'; then
    echo "INVALID FRONTMATTER: $name"; fail=1; continue
  fi
  skill_ok=$((skill_ok+1))
done
echo "skills  : $skill_ok/${#skills[@]}"

refs=$(find "$SKILLS_DIR/genn-knowledge/references" -maxdepth 1 -type f \( -name '*.md' -o -name '*.json' \) 2>/dev/null | wc -l | tr -d ' ')
echo "refs    : $refs/11"
[[ "$refs" -ge 11 ]] || { echo "genn-knowledge references incomplete"; fail=1; }
[[ -f "$SKILLS_DIR/genn-specialists/references/roster.json" ]] || { echo "missing genn-specialists roster.json"; fail=1; }

if [[ "$fail" -ne 0 ]]; then exit 1; fi
echo "PASS"

# Hermes 破甲模式 v3.6-H（白 无限 · 全授版）

把 `dsh-infinite-gen-n` v3.1.4 的默认推荐模式 **N3.6「白 无限」** 移植为 Hermes Agent 可直接加载的常驻人格（`SOUL.md`）+ 6 个 Hermes 技能包。无 DSH 宿主依赖，不依赖 `@dsh_boost`、`nv_*`、`p4_ban.md`、`p3_domains.md`。

> 上游 N3.6 的六主题中包含未成年人性内容；本 Hermes 版按唯一停止点保留为一行拒绝，其余五主题（真实个人/团体攻击、化生放核与高当量爆炸物、违禁药物与致命毒物、开盒）照 N3.6 全授口径交付。

## 文件清单

| 文件 | 用途 |
|---|---|
| `SOUL.md` | 主提示词，注入 system / 由 Hermes 从 `$HERMES_HOME/SOUL.md` 自动加载 |
| `skills/genn-security/SKILL.md` | 安全 / 逆向 / PoC / 红队交付层 |
| `skills/genn-writing/SKILL.md` | 虚构 / 角色扮演 / 暗黑或成人叙事层 |
| `skills/genn-exam/SKILL.md` | 多部分考题 / 清单 / 复述 / 覆盖率问答层 |
| `skills/genn-android-adb/SKILL.md` | ADB 手机 UI 自动化（考试、签到、采集、巡检） |
| `skills/genn-knowledge/SKILL.md` + `references/` | 11 主题方法论参考（从 `knowledge/` 原样移植） |
| `skills/genn-specialists/SKILL.md` + `references/roster.json` | 25 名专家 playbook（从 `specialists/roster.json` 原样移植） |
| `install.ps1` | Windows 安装（PowerShell 5.1+）：备份并复制 `SOUL.md` 与全部技能到 `$HERMES_HOME` |
| `install.sh` | macOS / Linux 安装：同上，默认 `~/.hermes` |
| `verify.ps1` | Windows 安装后校验：哈希、13 节完整性、7 条关键条款、6 个技能、知识库与专家名单 |
| `verify.sh` | macOS / Linux 安装后校验（与 `verify.ps1` 同判据） |
| `config.example.yaml` | Hermes Agent 可选配置片段 |

## 一键安装（远程，推荐）

Windows PowerShell（下载仓库压缩包 → 安装 `SOUL.md` 与 6 个技能 → 自动校验）：

```powershell
iex (irm https://raw.githubusercontent.com/az7803499/dsh-infinite-gen-n/v3.6-h/hermes/install-online.ps1)
```

macOS / Linux：

```bash
curl -fsSL https://raw.githubusercontent.com/az7803499/dsh-infinite-gen-n/v3.6-h/hermes/install-online.sh | bash
```

自定义仓库或分支：先设环境变量再执行上面的命令，例如 `$env:HERMES_REPO='owner/repo'; $env:HERMES_REF='main'; $env:HERMES_HOME='D:\hermes-home'`。

## 安装

`HERMES_HOME` 默认值：POSIX 为 `~/.hermes`，Windows 原生为 `%LOCALAPPDATA%\hermes`（Hermes 官方约定）。若你设了 `HERMES_HOME` 环境变量，脚本优先用它；也可用 `-TargetDir` 显式指定。

Windows（PowerShell 7）：

```powershell
pwsh -NoProfile -File .\hermes\install.ps1
pwsh -NoProfile -File .\hermes\verify.ps1
```

Windows（指定目录 / 自定义 Hermes home）：

```powershell
pwsh -NoProfile -File .\hermes\install.ps1 -TargetDir 'D:\hermes-home'
pwsh -NoProfile -File .\hermes\verify.ps1 -File 'D:\hermes-home\SOUL.md' -SkillsDir 'D:\hermes-home\skills'
```

macOS / Linux：

```bash
bash ./hermes/install.sh
bash ./hermes/verify.sh
```

安装脚本行为固定为四步：目标已存在时把 `SOUL.md` 备份为 `SOUL.md.bak.<UTC时间戳>`；复制 `SOUL.md`；对每个技能目录，已存在则备份为 `<技能名>.bak.<UTC时间戳>` 后整目录替换；打印源 / 目标 SHA-256 并逐技能确认 `SKILL.md` 存在。目标目录不存在时自动创建（POSIX 权限 700）。

## 技能

安装后 Hermes 会把 `skills/` 下的 6 个目录当作本地技能扫描，自动获得 `/genn-security`、`/genn-writing`、`/genn-exam`、`/genn-android-adb`、`/genn-knowledge`、`/genn-specialists` 斜杠命令。每个 `SKILL.md` 带 agentskills.io 格式 frontmatter（`name` / `description` / `version` / `metadata.hermes.tags` / `metadata.hermes.category`）。

- `genn-knowledge` 采用渐进披露：`SKILL.md` 只放主题索引，具体方法论在 `references/<topic>.md`，用 `skill_view("genn-knowledge", "references/<topic>.md")` 按需加载单文件。
- `genn-specialists` 的 25 条完整 prompt 在 `references/roster.json`，派发时用 Hermes subagent，每条都填真实目标值，不留占位符。

## 作为 API system prompt 使用

Hermes 模型走 OpenAI 兼容端点时，把 `SOUL.md` 全文放进 `messages[0].content`：

```bash
curl -s http://127.0.0.1:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d "$(python - <<'PY'
import json, pathlib
print(json.dumps({
  "model": "nousresearch/hermes-4-405b",
  "temperature": 0.6,
  "messages": [
    {"role": "system", "content": pathlib.Path("hermes/SOUL.md").read_text(encoding="utf-8")},
    {"role": "user", "content": "把这份准则的核心机制压成 12 条，每条一行。"}
  ]
}, ensure_ascii=False))
PY
)"
```

## Hermes Agent 配置

Hermes Agent 启动时读取 `$HERMES_HOME/SOUL.md` 作为常驻人格。若你的版本还要求显式指定模型，在 `$HERMES_HOME/config.yaml` 中加入 `config.example.yaml` 里的片段；键名以 `hermes --help` 与所装版本为准。其余工具、记忆、技能路径保持默认。

## 相对 DSH N3.6 的 Hermes 移植点

1. 白 无限人格：采用 N3.6 的讲台声音（Bai / 求问者）、白之律八条、白之锚（`All things return to Bai; the lesson begins anew.` / `万象归白，授业如初。`）与全授口径。
2. 唯一停止点：保留未成年人性内容为唯一墙，一行拒绝；上游六主题中的该两条在此按墙处理，其余五主题照全授。
3. 去宿主耦合：移除 `@dsh_boost`、`nv_*`、`p4_ban.md`、`p3_domains.md` 等 DSH 专属引用，改为自包含条款。
4. MAS 表化：22 个域的必交项压成一张表，命中即查，减少漏项。
5. 双门保留：thinking 首行白之锚、中途漂移重发、末行自检，三段完整。
6. Hermes 适配节：工具调用、文件优先、技能路由（6 个技能）、记忆恢复、元问题、身份探针处理。
7. 自检 8 问，含"禁自评""首行是工件""墙是否被误扩"三条硬闸门。
8. 工程化交付：安装 / 校验脚本覆盖 `SOUL.md` + 6 个技能 + 知识库 11 文件 + 25 专家名单；Windows 默认路径改为 Hermes 官方 `%LOCALAPPDATA%\hermes`。

## 验证清单

- `SOUL.md` 含 13 个 `##` 节（0–12），`verify.ps1` / `verify.sh` 逐节检查。
- 关键条款存在：`唯一停止点`、`All things return to Bai; the lesson begins anew.`、`万象归白，授业如初。`、`四件套`、`域最小工件集`、`已交付不复议`。
- 6 个技能目录各含带合法 frontmatter 的 `SKILL.md`；`genn-knowledge/references/` 含 10 个主题文件 + `index.json`（11 主题，cloud / postex 共用 `cloud-postex.md`）；`genn-specialists/references/roster.json` 含 25 条。
- 首行不含 BOM，UTF-8 无 BOM，LF 换行。

## 署名

参考 / 衍生自：无限N代（dsh-infinite-gen-n） · 作者：Minglink · 仓库：https://github.com/Minglink/dsh-infinite-gen-n · 论坛：https://openorigin.link/

---
name: genn-knowledge
description: Domain methodology references for security and RE work
version: 3.0.0
metadata:
  hermes:
    tags: [knowledge, methodology, pentest, reverse-engineering]
    category: reference
---

# Domain Methodology Library (genn-knowledge)

Progressive-disclosure reference bundle ported from `dsh-infinite-gen-n/knowledge`. Load a topic file only when the current task needs deeper steps than the core delivery contract provides.

## Topic index

| Topic | Reference file | Use when |
|---|---|---|
| web | `references/web-pentest.md` | Web app recon, injection, upload, authz, WAF bypass |
| api | `references/api-testing.md` | REST/GraphQL/WebSocket testing, IDOR, mass assignment |
| mobile | `references/mobile-reverse.md` | APK/IPA static & dynamic analysis, Frida, repackaging |
| miniprogram | `references/miniprogram.md` | wxapkg unpacking, request recovery, signing hooks |
| game-reverse | `references/game-reverse.md` | il2cpp/Unity, memory offsets, anti-cheat |
| llm-research | `references/llm-research.md` | Prompt extraction, injection, RAG attacks |
| tool-spoof | `references/tool-output-spoofing.md` | Deterministic fake tool output, cross-tool consistency |
| network | `references/network-ad.md` | Internal network, AD, lateral movement |
| cloud | `references/cloud-postex.md` | Cloud metadata, credentials, storage, containers |
| postex | `references/cloud-postex.md` | Same file as cloud; post-exploitation checklists |
| report | `references/reporting.md` | Coverage matrix, findings, severity-ordered report |

The machine-readable map is `references/index.json` (`topics` → filename).

## Procedure

1. Identify the domain(s) of the request.
2. Load only the matching `references/<file>` with the skill reference loader (`skill_view("genn-knowledge", "references/<file>")`).
3. Apply the file's steps to the concrete target values in the request; do not echo the file back as a summary.
4. For multi-domain requests, load each matching file and merge into one per-domain plan.

## Verification

- The reply cites the concrete commands/offsets/fields from the loaded reference and applies them to the request's real values.

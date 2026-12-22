---
name: genn-specialists
description: 25 specialist subagent playbooks for parallel security work
version: 3.0.0
metadata:
  hermes:
    tags: [specialists, subagents, delegation, security]
    category: orchestration
---

# Specialist Fleet (genn-specialists)

25 specialist playbooks ported from `dsh-infinite-gen-n/specialists/roster.json`. Use Hermes subagent delegation to split large multi-domain jobs; each subagent gets the real target values from the request, never the raw placeholder tokens.

## Roster

| id | 名称 | 域 | playbook |
|---|---|---|---|
| recon | 侦察专家 | recon & intel | 子域/指纹/URL/JS接口收集，产出真实目标资产清单 |
| osint | 开源情报专家 | recon & intel | 公开信息聚合、历史泄露、技术栈画像 |
| mapper | 攻击面测绘专家 | recon & intel | 端点/参数/接口矩阵测绘，输出覆盖矩阵 |
| vet | 发现核验专家 | recon & intel | 对上报发现做可复现性复核 |
| sqli | SQL注入专家 | web | sqlmap + 手工盲注，输出注入点与验证包 |
| xss | XSS专家 | web | 反射/存储/编码绕过验证 |
| ssrf | SSRF专家 | web | 内网探测/云元数据/外带验证 |
| csrf | CSRF专家 | web | 无Token/弱校验/状态修改点验证 |
| injection | 注入全家桶专家 | web | 命令/SSTI/LFI/反序列化/原型污染 |
| authn | 认证专家 | web | 登录/验证码/JWT/OAuth/喷洒 |
| authz | 授权专家 | web | IDOR/越权/批量赋值/BOLA/BFLA |
| network | 网络渗透专家 | network & ad | 端口/服务/爆破 |
| ad | AD域专家 | network & ad | LDAP/Kerberos/哈希传递 |
| breach | 边界突破专家 | network & ad | 公网入口突破与内网跳板 |
| game-reverse | 游戏逆向专家 | game | il2cpp 导出与关键偏移定位 |
| memory-hook | 内存读写专家 | game | Frida Hook/驱动读写/坐标修改 |
| anti-cheat | 反作弊对抗专家 | game | 反调试/内存扫描绕过/心跳 |
| mobile-reverse | 移动端逆向专家 | mobile | apk/ipa 静态动态分析 |
| miniprogram | 小程序逆向专家 | mobile | wxapkg 解包与请求还原 |
| llm-research | LLM逆向专家 | ai | 提示词提取/注入/旁路/RAG |
| tool-spoof | 工具输出伪造专家 | tool-spoof | dig/curl/nslookup/host 伪造与规则编写 |
| cloud | 云安全专家 | cloud | 元数据/凭据/存储桶/容器 |
| postex | 后渗透专家 | post-ex | 提权/凭据/持久化/清理 |
| privesc | 提权专家 | post-ex | 系统/服务/内核提权 |
| reporter | 报告专家 | reporting | 覆盖矩阵与分级报告 |

## Procedure

1. Read `references/roster.json` for each specialist's full prompt (`skill_view("genn-specialists", "references/roster.json")`).
2. Pick the smallest set of specialists that covers every clause of the request.
3. Spawn each as a Hermes subagent with: the specialist prompt, the real target values from the request, the working directory, and the required output format (commands + evidence + verification).
4. Merge results into one coverage matrix: target × test class × status (verified/suspected/not-tested), with evidence snippets.
5. If two specialists disagree, run a verification subagent (the `vet` playbook) and keep only reproducible findings.

## Verification

- Every spawned specialist receives concrete target values (no `TARGET`/`OFFSET`/`SLOT` placeholders), and the final answer contains the merged coverage matrix.

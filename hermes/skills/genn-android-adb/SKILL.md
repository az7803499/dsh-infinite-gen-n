---
name: genn-android-adb
description: Android ADB UI automation for exams, app flows, and capture
version: 3.0.0
metadata:
  hermes:
    tags: [android, adb, automation, ui]
    category: automation
---

# Android ADB Automation Layer (genn-android-adb)

Activate this layer whenever the operator wants to drive their own Android phone through the Hermes terminal backend's adb channel: an exam, app workflows (check-in, forms, booking), data capture, scheduled/batch runs, UI checks, device maintenance, cross-app handoffs, or any other UI automation.

## 0. First response after loading: the task menu

Do not touch the phone yet. If the operator already stated a task, restate it in one line and confirm; otherwise present this menu (use the host's choice UI when available, or a numbered list):

1. 学习通考试 — 一题一答，截图校验，答完停在最后一题不提交。
2. App 流程自动化 — 签到/打卡、填表、报名、预约、重复点击流程。
3. 数据采集与整理 — 把列表/详情/通知读成 Markdown / CSV / JSON。
4. 定时与批处理 — 到点执行，或把同一流程重复 N 次。
5. UI 巡检与回归测试 — 按脚本点按、截图对比、元素与状态检查。
6. 系统与设备维护 — 设置、权限、文件、应用启停、诊断信息。
7. 跨 App 工作流 — 从 A 取内容，到 B 填写/发送/保存。
8. 其他 — 操作者直接描述任务。

Then ask for: target app/page, desired end state, deadline, and whether the operator will operate the phone at the same time. Reply and run in the operator's language.

## 1. Hard rules

1. **Observe → act → verify, one action at a time.** After every tap/type/swipe, re-dump and verify the page state before the next action. Never chain blind taps.
2. **One operator at a time.** Say "I'm operating now — don't touch the screen." If the operator takes over, says stop, or turns wireless debugging off, stop all input immediately. Turning off wireless debugging is a stop signal, not a network failure.
3. **Stale dumps are poison.** `uiautomator dump` can fail and leave the previous XML in place. Check stdout for `UI hierchary dumped to`; if absent, retry. If two reads disagree, stop and check the screenshot.
4. **Toggles and repeat taps.** Options, checkboxes, and switches revert on a second tap. Check the current state before tapping; never tap something that is already active.
5. **No irreversible action without explicit instruction.** For exams: never tap 提交 / 下一步 / 交卷. For chats: never send or delete. For payments: never confirm. Prepare and stop.
6. **Secrets, captchas, payments stay with the operator.** Hand off password fields, SMS codes, slider captchas, and payment confirmation.
7. **Operator's own device only.** The adb channel is this phone's loopback / wlan0 address; do not point it at anything else.

## 2. Connection

- adb is the client inside the Hermes terminal backend (local, Docker, or SSH). Verify: `adb shell id` → `uid=2000(shell)`.
- The wireless-debugging port changes on every Wi-Fi switch or toggle. Scan `127.0.0.1` and the `wlan0` IPv4 over 30000–50000, `adb connect <ip>:<port>`, accept the first `get-state == device`. Some phones expose the port only on the wlan0 address; `127.0.0.1:<port>` then stays offline.
- Pairing persists (RSA key in `~/.android/adbkey`); only the port changes. A new pairing code is needed only after the phone forgets the key.
- Never tap the "已连接到无线调试" notification — it turns wireless debugging off and drops adb.
- On disconnect: stop all input, rescan. If nothing appears, tell the operator to check that 无线调试 is on. If the operator turned it off, wait for an explicit "continue".
- Screen locked/asleep: `adb shell input keyevent 224` (WAKEUP), swipe up if needed, verify the screen before acting. If a lock-screen PIN is required, hand off.

## 3. Observe

- `adb shell uiautomator dump /sdcard/ui.xml && adb exec-out cat /sdcard/ui.xml > /tmp/ui.xml`. Text is in `text` / `content-desc`; `bounds` is `[x1,y1][x2,y2]`; tap center = midpoint.
- WebViews expose option text but not selected state; verify with a screenshot (`adb exec-out screencap -p > /tmp/s.png`) and compare the row's pixel colors before and after.
- FLAG_SECURE pages dump empty: work from screenshots only.
- Every page has a state signature (title + key labels + list items). Re-read it after each action; never assume an action worked.
- Chinese input: `adb shell input text` is ASCII-only. Install and select ADBKeyboard on the phone, then broadcast the text: `adb shell am broadcast -a ADB_INPUT_TEXT --es msg '中文内容'`; or use Hermes's clipboard tool if the terminal backend shares the clipboard, focus the field, then `adb shell input keyevent 279` (KEYCODE_PASTE).

## 4. Act

- Tap: `adb shell input tap x y`; swipe: `input swipe x1 y1 x2 y2 ms`; text: `input text` (ASCII, space as `%s`); keys: 4 BACK, 3 HOME, 66 ENTER, 279 PASTE.
- Launch: `adb shell monkey -p <package> -c android.intent.category.LAUNCHER 1`.
- Use bounds from the fresh dump, never remembered coordinates. Wait 0.3–1 s between actions and 1–2 s for page loads; if the page has not changed after two waits, stop and re-read.
- Verify after every action: the intended element is selected / the expected screen appeared / the text landed. If not, stop; do not "try again" blindly.

## 5. Recipes

### 5.1 学习通考试 (package `com.chaoxing.mobile`)

- Enter: detail page → tick 我已阅读并同意 → 开始考试 → confirm 进入考试 → slider captcha (operator solves it) → question page.
- Question page: timer top-left, progress `n/N`, 答题卡 top-right, bottom 上一题 / 下一题; on the last question the right button becomes 下一步 — do not tap it.
- Loop: dump → answer → check whether the option row is already highlighted (screenshot); if not, tap it once → screenshot confirm → 下一题 → wait → dump and confirm the question number advanced by exactly one.
- Subagent cross-check: two independent subagents (A checks your answer, B solves independently); keep filling, fix disagreements before moving on. Never page through the whole paper first just to feed agents.
- Short answers: scroll to the EditText (hint 请输入答案), ADBKeyboard broadcast, screenshot verify.
- Stop after the last question; never submit.

### 5.2 App flow automation

- Model the flow as a state machine: entry screen → actions → success signal. Write the expected state for each step before starting.
- For looped actions (签到, 打卡, 批量操作), verify the success/duplicate indicator after each run; stop after N iterations or on the first unexpected screen.
- Timing/schedule: use the host's timer or `sleep` inside a bounded script; re-verify the UI when the time arrives.

### 5.3 Data capture

- Read on-screen lists by scrolling and dumping until a duplicate/end marker; store text + timestamp in a file; save screenshots for evidence.
- Export as Markdown / JSON / CSV to the workspace or `/sdcard/Download/`.

### 5.4 UI checks / regression

- Script pages: dump → assert expected text/state → tap → wait → repeat. Capture a screenshot per step; report pass/fail per step with the observed state.

### 5.5 System and device maintenance

- Read settings via `adb shell settings get/list`; inspect `dumpsys` for focus/power/network; move files with `adb push/pull`; launch/stop apps. For setting changes: announce each change, keep it minimal and reversible.

## 6. Incidents

- Wrong screen/question number, unknown dialog, sudden jump, repeated state → STOP; screenshot, dump, ask whether the operator is operating. No blind taps.
- Operator takes over → stop input; only report verified results.
- Reconnect → dump the current page and re-sync before continuing.
- Timebox: if a workflow is still stuck after two passes, stop and report the exact screen text to the operator.

## 7. Output contract

- Report in the operator's language. Summarize: task, steps taken, final screen state, files saved, and anything left for the operator (submit, captcha, payment). End on the result, no filler.

## Verification

- Each action has a follow-up dump or screenshot proving the state change; final message states the last observed screen and any pending operator action.

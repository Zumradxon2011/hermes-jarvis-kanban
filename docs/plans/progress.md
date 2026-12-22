# SDD ledger — plan: D:\hermes_jarvis_agnet\docs\plans\2026-12-22-ikki-agent-kanban.md
Ruling: no git repo, sdd scripts skipped; ledger kept here, "commit" = backup + README — plan says so in Global Constraints — cost if wrong: none (no history lost)
Pre-flight: T2 consumes profile `coder` from T1; T3/T4 consume T1+T2 — consistent
Task 1: steps 1-4 done (profile coder created, Telegram keys not cloned, SOUL written). Step 5 BLOCKED: ANTHROPIC_API_KEY returns HTTP 401 "invalid x-api-key" from api.anthropic.com (same key in jarvis + coder); fallbacks: nous failed, gemini 503 overloaded. Needs new key from owner.
Task 1: Ruling: model switched anthropic -> gemini/gemini-3-flash-preview (fallbacks gemini-3.5-flash-lite, gemini-3.5-flash) for jarvis+coder — owner has no valid Anthropic key, 3.5-flash returned 503, 3-flash-preview + 3.5-flash-lite answered — cost if wrong: weaker tool use, free-tier daily limits; backups in backups\*.bak-2026-12-22
Task 1: complete (test: hermes -p coder -z "Sen kimsan?" -> "Men Zumradxonning jamoasidagi Coder ismli dasturchi agentman.")
Task 2: complete (kanban toolset on telegram+cli, other toolsets intact; SOUL team section; gateway restarted PID 15300: telegram connected, D: dispatcher lock held; main install dispatches only its own C: board)
Task 3: steps 1-4 OK: t_e4bc3966 ready->running(coder)->review->running(jarvis)->done in ~2 min; node test-1/hello.js -> "Salom, Kanban!"
Task 3: Ruling: failure-path card uses "needs npm install" instead of "send Telegram yourself" — exercises the SOUL install-block rule without risking an outward message — cost if wrong: none
Task 3: step 5 OK: t_90aace3f -> blocked by coder in 13s with Uzbek reason (install not allowed), no node_modules, no retry loop; archived
Task 3: complete
Task 4: complete — Telegram msg (sent from owner's account at owner's request) -> Jarvis kanban_create t_10402acf (assignee coder, did not write code itself) -> coder run #4 16s review_requested -> run #5 completed @jarvis -> Telegram got "ready for review" + "done" notifications; test-2/index.html has <h1>Salom!</h1>. Note: run #5 was 0s = Jarvis's Telegram session completed the card on the review notification (not a spawned reviewer). Gemini rate limit hit -> fallback 3.5-flash-lite.
Task 5: complete (README section, design status, Miya: knowledge + decision + daily 2026-12-22 + HOLAT lines)
Final review: self-review (no subagent dispatched — subagents only on user request)
Final: Ruling: Review Focus #3 (request_changes loop back to coder) not exercised — no card failed review; mechanism is Hermes built-in — cost if wrong: a rejected card may not return to coder as expected
Final: minor (deferred): review on Telegram card was done by Jarvis's live Telegram session (0 s run), not a spawned reviewer — works, but reviewer did not re-run the file
Final: minor (deferred): Gemini free tier rate-limited on first Telegram test (fell back to 3.5-flash-lite)
Final: fixed: mojibake introduced in design doc by PowerShell 5.1 Get-Content -Raw — rewritten as UTF-8, grep finds no "вЂ" in edited files
Extra test 1 (review rejection): t_aa819efd runs #6 coder review_requested -> #7 jarvis changes_requested -> #8 coder fixed + review_requested -> #9 jarvis completed; sum.js has "// Muallif: coder", prints "Natija: 5". Review Focus #3 now covered.
Extra test 3 (model failure/limits): t_7b192667 with --model gemini-2.5-flash -> 404 NOT_FOUND -> fallback gemini-3.5-flash-lite -> done, ok.js prints OK. Usage: ~3-5 API calls coder + 4-5 jarvis per simple card; since 14:49 primary gemini-3-flash-preview not used (quota), all on 3.5-flash-lite. Cron "Kechki 5 ta IT so'z 20:00" failed 14:08 with 429 (before model switch). NOT tested: all three models exhausted at once.

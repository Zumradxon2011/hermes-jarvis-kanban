# Ikki agent (Jarvis + coder) Kanban orqali — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `jarvis` (orkestrator) Telegram'dan kelgan kod topshirig'ini kanban karta qilib `coder` ga beradi; `coder` bajaradi, review'ga topshiradi; Jarvis tekshirib `done` qiladi va Telegram'ga xabar keladi.

**Architecture:** Bitta HERMES_HOME (`D:\hermes_jarvis_agnet`), bitta `kanban.db`, bitta gateway (`-p jarvis`) ichidagi dispatcher. `coder` — gateway'siz profil, dispatcher uni har karta uchun alohida jarayon qilib ishga tushiradi.

**Tech Stack:** Hermes Agent CLI (`hermes.exe`), Kanban toolset, PowerShell, Telegram gateway.

**Spec:** `D:\hermes_jarvis_agnet\docs\2026-12-22-ikki-agent-kanban-design.md`

## Global Constraints
- Har buyruq oldidan: `$env:HERMES_HOME='D:\hermes_jarvis_agnet'`; `$h='C:\Users\LENOVO\AppData\Local\hermes\hermes-agent\venv\Scripts\hermes.exe'`.
- Hech narsa o'chirilmaydi; o'zgartiriladigan fayl oldin `backups\` ga `<nom>.bak-2026-12-22` bo'lib nusxalanadi.
- Kalit/token qiymatlari hech qayerga chiqarilmaydi (faqat nomi yoki xeshi).
- Faqat bitta Jarvis gateway; uni `Win32_Process.Create` bilan alohida oynada ishga tushirish (Claude Code fon jarayoni emas).
- Git repo emas: "commit" o'rniga backup + README yangilash.
- Ish papkasi: `dir:D:\hermes_jarvis_agnet\workspace\kanban-ishlar` (absolut yo'l).
- A2A bu rejada YO'Q.

## Review Focus
1. Jarvis kodni o'zi yozib qo'yadi (kanban chetlab o'tiladi) → kutilgan: Telegram topshirig'idan keyin `hermes kanban list` da yangi karta bor (Task 4 Step 2).
2. coder ishlay olmasa (xato, model yo'q) → karta `blocked` bo'ladi va Telegram'ga sabab keladi, cheksiz qayta urinmaydi (Task 3 Step 5: `--max-retries 2`).
3. Review rad etilsa (`kanban_request_changes`) → karta coder'ga qaytadi, yangi run ochiladi (Task 3 Step 4 da run tarixini tekshirish).
4. Ikkinchi dispatcher (asosiy o'rnatma junction orqali D: ni ko'radi) bir xil kartani da'vo qilishi → faqat Jarvis gateway dispatcher lock'ni ushlaydi (Task 2 Step 6).
5. Gateway o'chiq bo'lsa karta `ready` da qoladi, yo'qolmaydi; gateway yoqilgach ishlaydi (Task 3 Step 1 izohi).

---

### Task 1: `coder` profili

**Files:**
- Create: `profiles\coder\` (hermes yaratadi), `profiles\coder\SOUL.md` (ustidan yoziladi)

**Interfaces:**
- Produces: profil nomi `coder` (kanban `assignee` sifatida ishlatiladi).

- [ ] **Step 1: Profil yo'qligini tekshir** — `& $h profile list` → `coder` yo'q.
- [ ] **Step 2: Yarat** — `& $h profile create coder --clone-from jarvis --no-alias --description "Kanban worker: writes and runs code"`.
- [ ] **Step 3: Telegram kaliti klonlanmaganini tekshir** — `profiles\coder\.env` da `TELEGRAM_BOT_TOKEN=` qiymatli qator yo'q (faqat xesh/bor-yo'qligini chiqar). Bo'lsa — qatorni `#` bilan izohga o'tkaz.
- [ ] **Step 4: `profiles\coder\SOUL.md` ni yoz** — inglizcha; mazmuni: sen `coder`, Zumradxon'ning Jarvis jamoasidagi dasturchi; faqat kanban kartadagi vazifani bajarasan; `$HERMES_KANBAN_WORKSPACE` ichida vazifa uchun alohida papka ochasan; kodni yozasan va ishga tushirib tekshirasan; tugatgach `kanban_request_review(summary, reviewer="jarvis")`, tushunarsiz bo'lsa `kanban_block(reason)`; yangi karta yaratmaysan; fayl o'chirmaysan, o'rnatish (`npm install` va h.k.) kerak bo'lsa block qilib so'raysan; izoh va summary o'zbekcha (lotin), kod inglizcha.
- [ ] **Step 5: Tekshir** — `& $h -p coder -z "Sen kimsan? Bir jumlada."` → javobda "coder" va claude-sonnet-5-5 modelida (fallback emas) ishlagan.

### Task 2: Jarvis orkestrator + gateway qayta ishga tushirish

**Files:**
- Modify: `profiles\jarvis\SOUL.md` (oxiriga bo'lim qo'shiladi), `profiles\jarvis\config.yaml` (`tools enable` orqali)
- Backup: `backups\jarvis.SOUL.md.bak-2026-12-22`, `backups\jarvis.config.yaml.bak-2026-12-22`

**Interfaces:**
- Consumes: `coder` profili (Task 1).
- Produces: Telegram sessiyasida `kanban_create/list/show/comment` tool'lari.

- [ ] **Step 1: Backup** — ikkala faylni nusxala.
- [ ] **Step 2: Toolset** — `& $h -p jarvis tools enable kanban --platform telegram`; `& $h -p jarvis tools enable kanban` (cli). Kutilgan: `config.yaml` da `platform_toolsets.telegram` va `cli` ichida `kanban`.
- [ ] **Step 3: SOUL qo'shimchasi** — `## Team: coder` bo'limi: kod yozish/ishga tushirish topshirig'ini o'zing bajarma; `kanban_create(title, body, assignee="coder", workspace="dir:D:\\hermes_jarvis_agnet\\workspace\\kanban-ishlar")`; body'da aniq talab va "qanday tekshiriladi"; Zumradxon'ga karta id'sini ayt; reviewer bo'lib chaqirilganda fayllarni o'qib, ishga tushirib tekshir → `kanban_complete` yoki `kanban_request_changes(reason)`.
- [ ] **Step 4: Gateway'ni qayta ishga tushir** — hozirgi Jarvis gateway oynasini (PID `profiles\jarvis\gateway.pid` dagi) foydalanuvchi ruxsati bilan to'xtat (Ctrl+C yoki `& $h -p jarvis gateway stop`), keyin `start-gateway.ps1` ni `Win32_Process.Create` bilan qayta ishga tushir.
- [ ] **Step 5: Status** — `& $h -p jarvis gateway status` → `✓ Gateway is running`; `profiles\jarvis\logs\gateway.log` da `telegram connected` va `kanban dispatcher: embedded in gateway`.
- [ ] **Step 6: Yagona dispatcher** — logda `holding singleton dispatcher lock (D:\hermes_jarvis_agnet\kanban\.dispatcher.lock)`; asosiy o'rnatma gateway loglarida (`C:\Users\LENOVO\AppData\Local\hermes\logs\gateway.log`) `D:\hermes_jarvis_agnet\kanban` uchun dispatcher yozuvi yo'q. Bo'lsa — to'xta va foydalanuvchiga ayt (`kanban.dispatch_profiles` qarori).

### Task 3: CLI'dan test karta (to'liq aylana)

**Files:**
- Create: `workspace\kanban-ishlar\` (papka)

**Interfaces:**
- Consumes: `coder` (Task 1), gateway dispatcher (Task 2).

- [ ] **Step 1: Papka** — `New-Item -ItemType Directory -Force D:\hermes_jarvis_agnet\workspace\kanban-ishlar`. (Gateway o'chiq bo'lsa `kanban create` ogohlantiradi — karta `ready` da kutadi.)
- [ ] **Step 2: Karta** — `& $h kanban create "hello.js yoz" --assignee coder --workspace "dir:D:\hermes_jarvis_agnet\workspace\kanban-ishlar" --body "workspace ichida test-1/hello.js yarat: 'Salom, Kanban!' chiqarsin. node bilan ishga tushirib natijani summary'ga yoz." --max-retries 2 --json` → task id (`t_...`) saqla.
- [ ] **Step 3: Kuzat** — har ~60s `& $h kanban show <id>`: `ready → running (coder) → review → running (jarvis reviewer) → done`. 10 daqiqada `done` bo'lmasa — `show` chiqishi va `profiles\coder\logs\` ni o'qi, block sababini foydalanuvchiga ayt.
- [ ] **Step 4: Natija** — `node D:\hermes_jarvis_agnet\workspace\kanban-ishlar\test-1\hello.js` → `Salom, Kanban!`; `kanban show` da coder summary + jarvis review izohi bor; run tarixida request_changes bo'lgan bo'lsa coder'ga qaytgan run ko'rinadi.
- [ ] **Step 5: Xato yo'li** — ataylab bajarib bo'lmaydigan karta (`--assignee coder --body "internetsiz, faylsiz: Telegram'ga o'zing xabar yubor"` , `--max-retries 2`) → `blocked` bo'ladi va sabab yoziladi; cheksiz qayta ishga tushmaydi. So'ng `hermes kanban archive <id>` (o'chirish emas).

### Task 4: Telegram'dan haqiqiy oqim + dashboard

**Interfaces:**
- Consumes: hammasi.

- [ ] **Step 1: Foydalanuvchi** Telegram'da `/new`, keyin: "coder'ga ayt: test-2 papkada salom beradigan index.html sahifa yasasin".
- [ ] **Step 2: Tekshir** — `& $h kanban list` da `assignee=coder` yangi karta; Jarvis javobida karta id'si; Jarvis o'zi `index.html` yozmagan (karta run'i coder'niki).
- [ ] **Step 3: Natija** — karta `done`; Telegram'ga avtomatik bildirishnoma keldi; `workspace\kanban-ishlar\test-2\index.html` bor.
- [ ] **Step 4: Dashboard** — VS Code Simple Browser: `http://127.0.0.1:9120/kanban?profile=jarvis` (yoki sidebar → Kanban) da kartalar va ularning izohlari ko'rinadi; skrinshot ustoz uchun.

### Task 5: Hujjatlash

**Files:**
- Modify: `D:\hermes_jarvis_agnet\README.md` (yangi `## 2026-12-22: coder + Kanban` bo'limi)
- Create/Modify: Miya vault (`Miya/CLAUDE.md` qoidalariga ko'ra) loyiha notasi, `— HOLAT` havolasi, `01-daily/2026-12-22.md` qatori

- [ ] **Step 1: README** — profil, SOUL qoidalari, ish papkasi, test natijasi, ma'lum cheklovlar (xarajat ~2x, A2A 2-bosqich).
- [ ] **Step 2: Vault** — avval `Miya/CLAUDE.md` ni o'qi, keyin nota + daily qator.
- [ ] **Step 3: Design holatini** `Holat: amalga oshirildi` ga o'zgartir.

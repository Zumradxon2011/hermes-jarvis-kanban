# Hermes Jarvis + Coder — ikki agent Kanban orqali

Ustoz topshirig'i: ikkita agent bir-biriga Kanban orqali vazifa va ma'lumot uzatib ishlashi.
Qurilgan: [Hermes Agent](https://hermes-agent.nousresearch.com/docs/) ichida 2 ta profil.

| Agent | Roli |
|---|---|
| `jarvis` | Orkestrator va reviewer. Telegram bot `@zumrad_jarvis_bot` orqali topshiriq oladi, kod ishini kanban karta qilib `coder` ga beradi, natijani tekshiradi. |
| `coder` | Dasturchi. Faqat kanban kartadagi vazifani bajaradi: kod yozadi, ishga tushirib tekshiradi, review'ga topshiradi. Paket o'rnatmaydi, fayl o'chirmaydi. |

## Oqim

```
Telegram -> Jarvis: kanban_create(assignee="coder")
         -> dispatcher (Jarvis gateway ichida, 60 s) coder'ni ishga tushiradi
         -> coder: kod + ishga tushirish -> kanban_request_review(reviewer="jarvis")
         -> Jarvis: tekshiradi -> kanban_complete  yoki  kanban_request_changes (coder'ga qaytadi)
         -> Telegram'ga bildirishnoma
```

## Sinovlar (2026-12-22)

| Karta | Sinov | Natija |
|---|---|---|
| `t_e4bc3966` | CLI karta `hello.js` | done, `Salom, Kanban!` |
| `t_90aace3f` | `npm install` talab qilingan | coder `blocked` qildi (ruxsatsiz o'rnatmadi) |
| `t_10402acf` | Telegram'dan topshiriq | Jarvis karta ochdi, coder `index.html` yasadi, done |
| `t_aa819efd` | Review rad etish | changes_requested -> coder tuzatdi -> done |
| `t_7b192667` | Model 404 | fallback modelga o'tdi -> done |

Skrinshotlar: [`screenshots/`](screenshots/).

## Tuzilma

- `profiles/jarvis/SOUL.md`, `profiles/coder/SOUL.md` — agentlar shaxsiyati va qoidalari.
- `scripts/` — gateway va dashboard (port 9120) ishga tushirish skriptlari.
- `kanban-ishlar/` — coder kanban orqali yasagan fayllar.
- `docs/` — design, implementation plan va progress ledger.

## Sozlash (qisqa)

```powershell
$env:HERMES_HOME = 'D:\hermes_jarvis_agnet'
hermes profile create coder --clone-from jarvis --no-alias
hermes -p jarvis tools enable kanban --platform telegram
hermes kanban create "hello.js yoz" --assignee coder --workspace "dir:D:\...\kanban-ishlar" --body "..."
```

Model: `gemini / gemini-3-flash-preview` (fallback `gemini-3.5-flash-lite`, `gemini-3.5-flash`).
Kalitlar (`GEMINI_API_KEY`, `TELEGRAM_BOT_TOKEN`) faqat `.env` da turadi va bu repoga kirmaydi.

Keyingi bosqich: A2A (agentlar to'g'ridan-to'g'ri muloqoti).

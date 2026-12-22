# Ikki agent: Jarvis + coder (Kanban orqali) — design

Sana: 2026-12-22 · Holat: amalga oshirildi (2026-12-22); model Gemini — qarang docs\plans\progress.md

## Maqsad (nega)
Ustoz topshirig'i: ikkita agent Kanban orqali bir-biriga vazifa va ma'lumot uzatib ishlashi kerak.
Muvaffaqiyat = Telegram'dan bitta topshiriq berilganda, doskada karta Jarvis -> coder -> review -> done
yo'lini bosib o'tadi, kod `workspace/` da paydo bo'ladi va Telegram'ga natija keladi.

## Maqsadlar / maqsad emas
- Maqsad: 2 profil (`jarvis` orkestrator, `coder` bajaruvchi), bitta umumiy `kanban.db`, to'liq aylana.
- Maqsad emas (hozircha): A2A (2-bosqich), asosiy o'rnatmadagi profillar (ceo, cmo...), git/PR oqimi.
- Anti-maqsad: Jarvis kodni o'zi yozib qo'ysa (kanban chetlab o'tilsa) — texnik ishlasa ham topshiriq bajarilmagan bo'ladi.

## Cheklovlar
- Hammasi `D:\hermes_jarvis_agnet` (HERMES_HOME) ichida; doska `D:\hermes_jarvis_agnet\kanban.db`.
- Bitta gateway (`jarvis`), dispatcher shu gateway ichida ishlaydi (allaqachon yoqilgan).
- RAM kam: qo'shimcha gateway yo'q; coder faqat vazifa bo'lganda alohida jarayon bo'lib ishga tushadi.
- Ikkala agent bitta `ANTHROPIC_API_KEY` dan foydalanadi (xarajat ~2x).

## Yondashuvlar
- **A. Faqat Kanban — TANLANDI.** Dispatcher kartani ko'rib `coder` ni o'zi ishga tushiradi. Eng sodda, topshiriq talabiga to'g'ri.
- B. Kanban + A2A — coder uchun alohida gateway va port kerak; 2-bosqichga qoldirildi.
- C. `delegate_task` — kanbanni ishlatmaydi, rad etildi.

## Dizayn
1. **`coder` profili**: `hermes profile create coder --clone` (jarvis'dan: model, .env, skills). Telegram kalitlari
   coder `.env` dan olib tashlanadi (izohga o'tkaziladi) — bot faqat jarvis'da. Cron klonlanmaydi.
   Alohida `SOUL.md`: "Sen coder — faqat kanban'dan kelgan vazifani bajarasan, kod yozasan, ishga tushirib tekshirasan,
   natijani `kanban_request_review` bilan topshirasan; vazifa yaratmaysan."
2. **Jarvis orkestrator bo'ladi**: `hermes -p jarvis tools enable kanban --platform telegram` (va CLI uchun ham).
   Jarvis `SOUL.md` ga qo'shimcha: "Kod yozish topshirig'ini o'zing bajarma — `kanban_create(assignee=coder)` bilan
   coder'ga ber; review kelganda tekshir va natijani Zumradxon'ga ayt."
3. **Ish papkasi**: har karta `dir:D:\hermes_jarvis_agnet\workspace\kanban-ishlar` da ishlaydi (scratch emas —
   scratch vazifa tugagach o'chadi). Har vazifa o'z ichki papkasini ochadi.
4. **Oqim**: Telegram -> Jarvis `kanban_create` -> (60s ichida) dispatcher coder'ni ishga tushiradi ->
   coder kod yozadi + ishga tushiradi -> `kanban_request_review(reviewer=jarvis)` -> dispatcher jarvis
   reviewer jarayonini ishga tushiradi -> `kanban_complete` yoki `kanban_request_changes` (coder'ga qaytadi) ->
   Telegram chatga avtomatik bildirishnoma (kanban_create qilgan chat obuna bo'ladi).
5. **Tekshiruv**: avval CLI'dan bitta test karta (`hermes kanban create ... --assignee coder`), keyin Telegram'dan
   haqiqiy topshiriq; dashboard (9120) Kanban sahifasida karta harakatini ko'rish.

## Builder'ga qoldirilgan
- Aniq SOUL matnlari, test topshirig'ining o'zi (masalan, "hello.js yoz va ishga tushir").
- `kanban.dispatch_profiles` ni `[coder, jarvis]` bilan cheklash kerakmi — asosiy o'rnatma ham D: ni junction orqali
  ko'rgani uchun, buni rejada tekshirib hal qilish.

## Xavfsizlik
- Hech narsa o'chirilmaydi; o'zgartiriladigan har fayl oldin `backups/` ga nusxalanadi.
- Kalitlar faqat `.env` da; hujjat va logga yozilmaydi.


LUCKY SPIN — O'RNATISH YO'RIQNOMASI

MUHIM: Bu boshlang'ich demo. Ballar haqiqiy pul emas. Haqiqiy pul tikish yoki pul yechish funksiyasi yo'q.

1) ZIP faylni oching. Ichidagi fayllarni GitHub'dagi Lucky-Spin repozitoriyingizga yuklang (eski index.html o'rniga yangisini qo'ying).
2) Supabase > SQL Editor ga kiring va supabase/setup.sql ichidagi kodni to'liq Run qiling.
   Bu kod mavjud users/prizes/spins jadvallariga tegmaydi; ls_ prefiksli alohida jadvallar yaratadi.
3) Vercel > loyihangiz > Settings > Environment Variables:
   SUPABASE_URL = Supabase Project Settings > API > Project URL
   SUPABASE_SERVICE_ROLE_KEY = Supabase Project Settings > API Keys > service_role/secret key
   TELEGRAM_BOT_TOKEN = BotFather bergan bot token
   Qiymatlarni faqat Vercel'ga kiriting. Ularni hech kimga yubormang va GitHub'ga yozmang.
4) Vercel'da Redeploy qiling.
5) BotFather'dagi Mini App URL o'zgarmaydi. Telegram ichidan bot menyusidan ochib tekshiring.

ESLATMA:
- Mini App faqat Telegram ichidan ochilganda ishlaydi.
- Har Telegram foydalanuvchisiga UTC kuniga bir marta bepul aylantirish beriladi.
- Admin panel bu boshlang'ich paketga kiritilmagan.
- Real pul sovrinlari/payout qo'shishdan oldin O'zbekistondagi qonuniy talablarni tekshiring.
- Bot token va Supabase service role key maxfiy. Ularni chatga yubormang.

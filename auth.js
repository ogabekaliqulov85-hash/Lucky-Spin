const crypto = require("crypto");

function verifyTelegram(initData, botToken) {
  if (!initData || !botToken) throw new Error("Telegram ma'lumotlari topilmadi");
  const params = new URLSearchParams(initData);
  const hash = params.get("hash");
  if (!hash) throw new Error("Telegram imzosi yo'q");
  params.delete("hash");
  const dataCheck = [...params.entries()].sort(([a],[b]) => a.localeCompare(b))
    .map(([k,v]) => `${k}=${v}`).join("\n");
  const secret = crypto.createHmac("sha256", "WebAppData").update(botToken).digest();
  const expected = crypto.createHmac("sha256", secret).update(dataCheck).digest("hex");
  const a = Buffer.from(hash, "hex"), b = Buffer.from(expected, "hex");
  if (a.length !== b.length || !crypto.timingSafeEqual(a,b)) throw new Error("Telegram imzosi noto'g'ri");
  const authDate = Number(params.get("auth_date"));
  if (!authDate || Date.now()/1000 - authDate > 86400) throw new Error("Telegram sessiyasi eskirgan");
  const user = JSON.parse(params.get("user") || "{}");
  if (!user.id) throw new Error("Telegram foydalanuvchisi aniqlanmadi");
  return user;
}
function getUser(req) {
  return verifyTelegram(req.headers["x-telegram-init-data"], process.env.TELEGRAM_BOT_TOKEN);
}
module.exports = { getUser };

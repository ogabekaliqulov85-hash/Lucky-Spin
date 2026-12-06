const db = require("../lib/supabase");
const { getUser } = require("../lib/auth");
module.exports = async (req,res) => {
  if (req.method !== "POST") return res.status(405).json({error:"Faqat POST"});
  try {
    const user = getUser(req);
    const { data, error } = await db.rpc("ls_spin_once", { p_telegram_id:String(user.id), p_username:user.username||null });
    if (error) throw error;
    const result = Array.isArray(data) ? data[0] : data;
    return res.status(200).json(result);
  } catch(e) { return res.status(400).json({error:e.message || "Aylantirish amalga oshmadi"}); }
};

const db = require("../lib/supabase");
const { getUser } = require("../lib/auth");
module.exports = async (req,res) => {
  if (req.method !== "POST") return res.status(405).json({error:"Faqat POST"});
  try {
    const user = getUser(req);
    const { data, error } = await db.from("ls_users").select("balance").eq("telegram_id", String(user.id)).maybeSingle();
    if (error) throw error;
    if (!data) {
      const { error: insertError } = await db.from("ls_users").insert({telegram_id:String(user.id), username:user.username||null, balance:0});
      if (insertError && insertError.code !== "23505") throw insertError;
      return res.status(200).json({balance:0});
    }
    return res.status(200).json({balance:data.balance});
  } catch(e) { return res.status(401).json({error:e.message || "Xatolik"}); }
};

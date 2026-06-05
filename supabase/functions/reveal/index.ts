// reveal — given a token, returns exactly ONE giftee. Public (called by the app
// and by the static web reveal page). Marks the reveal as viewed on first open.
// There is no endpoint that returns more than one reveal.
//
// Deploy WITHOUT JWT verification so the web page / fresh installs can call it:
//   supabase functions deploy reveal --no-verify-jwt

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders, json } from "../_shared/cors.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  // Accept token via ?token= (GET) or JSON body (POST).
  let token: string | null = new URL(req.url).searchParams.get("token");
  if (!token && req.method === "POST") {
    try {
      token = (await req.json())?.token ?? null;
    } catch { /* ignore */ }
  }
  if (!token) return json({ error: "missing_token" }, 400);

  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const { data, error } = await admin
    .from("reveals")
    .select("recipient_name, giftee_name, giftee_wishlist, budget, currency, viewed_at")
    .eq("token", token)
    .maybeSingle();

  if (error) return json({ error: "lookup_failed" }, 500);
  if (!data) return json({ error: "not_found" }, 404);

  const firstView = data.viewed_at == null;
  if (firstView) {
    await admin.from("reveals").update({ viewed_at: new Date().toISOString() }).eq("token", token);
  }

  return json({
    recipientName: data.recipient_name,
    gifteeName: data.giftee_name,
    gifteeWishlist: data.giftee_wishlist ?? [],
    budget: data.budget,
    currency: data.currency,
    firstView,
  });
});

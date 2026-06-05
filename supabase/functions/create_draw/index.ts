// create_draw — computes the Secret Santa assignment server-side and stores one
// reveal row per participant. Returns ONLY the per-participant share links, never
// the giver→giftee mapping, so the organiser cannot learn who drew whom.
//
// Deploy: supabase functions deploy create_draw
// Required env (supabase secrets set ...):
//   REVEAL_BASE_URL          e.g. https://reveal.prezzy.app   (no trailing slash)
//   FREE_PARTICIPANT_CAP     optional, defaults to 8
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are injected automatically.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { runDraw, type ForbiddenPair } from "../_shared/draw.ts";
import { corsHeaders, json } from "../_shared/cors.ts";

interface WishItem {
  title: string;
  note?: string | null;
  url?: string | null;
}
interface Participant {
  name: string;
  wishlist?: WishItem[];
}
interface CreateDrawBody {
  organiserId: string;
  name: string;
  budget?: number | null;
  currency?: string;
  exchangeDate?: string | null; // ISO yyyy-mm-dd
  participants: Participant[];
  exclusions?: ForbiddenPair[];
  isPro?: boolean;
}

function newToken(): string {
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return [...bytes].map((b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  let body: CreateDrawBody;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }

  const participants = body.participants ?? [];
  const n = participants.length;
  const currency = body.currency ?? "AUD";
  const cap = Number(Deno.env.get("FREE_PARTICIPANT_CAP") ?? "8");

  // NOTE: `isPro` is currently asserted by the client. Harden before launch by
  // verifying the entitlement via the RevenueCat REST API using organiserId.
  if (!body.isPro && n > cap) {
    return json({ error: "cap_exceeded", cap }, 403);
  }

  const result = runDraw(n, body.exclusions ?? []);
  if (!result.ok) {
    return json({ error: "draw_infeasible", reason: result.reason, index: result.index }, 422);
  }

  const revealBase = (Deno.env.get("REVEAL_BASE_URL") ?? "").replace(/\/$/, "");
  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const { data: group, error: groupErr } = await admin
    .from("groups")
    .insert({
      organiser_id: body.organiserId,
      name: body.name,
      budget: body.budget ?? null,
      currency,
      exchange_date: body.exchangeDate ?? null,
    })
    .select("id")
    .single();

  if (groupErr || !group) return json({ error: "db_insert_failed", detail: groupErr?.message }, 500);

  const assignment = result.assignment!;
  const rows = participants.map((giver, i) => {
    const giftee = participants[assignment[i]];
    return {
      token: newToken(),
      group_id: group.id,
      recipient_name: giver.name,
      giftee_name: giftee.name,
      giftee_wishlist: giftee.wishlist ?? [],
      budget: body.budget ?? null,
      currency,
    };
  });

  const { error: revealErr } = await admin.from("reveals").insert(rows);
  if (revealErr) {
    await admin.from("groups").delete().eq("id", group.id); // best-effort cleanup
    return json({ error: "db_insert_failed", detail: revealErr.message }, 500);
  }

  // Return only recipient + link. The giftee is intentionally omitted.
  const links = rows.map((r) => ({
    recipientName: r.recipient_name,
    token: r.token,
    url: `${revealBase}/r/${r.token}`,
  }));

  return json({ groupId: group.id, links });
});

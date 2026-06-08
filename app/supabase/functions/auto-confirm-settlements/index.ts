import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// Called by Supabase cron every hour to auto-confirm settlements past their deadline
serve(async (_req) => {
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } }
  );

  const now = new Date().toISOString();

  const { data: due, error } = await supabase
    .from("settlements")
    .select("id, group_id, payer_id, payee_id, amount")
    .eq("status", "initiated")
    .lte("auto_confirm_at", now);

  if (error) {
    console.error("fetch failed:", error);
    return new Response(JSON.stringify({ error: error.message }), { status: 500 });
  }

  let confirmed = 0;
  for (const s of due ?? []) {
    const { error: updateError } = await supabase
      .from("settlements")
      .update({ status: "confirmed", confirmed_at: now })
      .eq("id", s.id);

    if (!updateError) {
      confirmed++;
      await supabase.from("activity_logs").insert({
        group_id: s.group_id,
        action: "settlement_confirmed",
        entity_id: s.id,
        entity_type: "settlement",
        metadata: { auto_confirmed: true, amount: s.amount },
      });
    }
  }

  return new Response(JSON.stringify({ confirmed }), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
});

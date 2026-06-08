import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Headers": "authorization, content-type",
      },
    });
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader) return new Response(JSON.stringify({ error: "missing_auth" }), { status: 401 });

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } }
  );

  const userClient = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: authHeader } }, auth: { persistSession: false } }
  );

  const { data: { user }, error: authError } = await userClient.auth.getUser();
  if (authError || !user) return new Response(JSON.stringify({ error: "unauthorized" }), { status: 401 });

  const { settlement_id, action } = await req.json();
  if (!settlement_id || !["confirm", "dispute"].includes(action)) {
    return new Response(JSON.stringify({ error: "invalid_params" }), { status: 400 });
  }

  // Fetch settlement — only payee can confirm/dispute
  const { data: settlement } = await supabase
    .from("settlements")
    .select("*")
    .eq("id", settlement_id)
    .single();

  if (!settlement) return new Response(JSON.stringify({ error: "not_found" }), { status: 404 });
  if (settlement.payee_id !== user.id) {
    return new Response(JSON.stringify({ error: "forbidden" }), { status: 403 });
  }
  if (settlement.status !== "initiated") {
    return new Response(JSON.stringify({ error: "already_resolved" }), { status: 409 });
  }

  const newStatus = action === "confirm" ? "confirmed" : "disputed";

  const { error: updateError } = await supabase
    .from("settlements")
    .update({ status: newStatus, confirmed_at: action === "confirm" ? new Date().toISOString() : null })
    .eq("id", settlement_id);

  if (updateError) {
    return new Response(JSON.stringify({ error: "update_failed" }), { status: 500 });
  }

  // Log activity
  await supabase.from("activity_logs").insert({
    group_id: settlement.group_id,
    actor_id: user.id,
    action: `settlement_${newStatus}`,
    entity_id: settlement_id,
    entity_type: "settlement",
    metadata: { amount: settlement.amount },
  });

  // Notify payer
  const { data: payerTokens } = await supabase
    .from("push_tokens")
    .select("token")
    .eq("user_id", settlement.payer_id);

  if (payerTokens?.length) {
    const { data: payeeData } = await supabase
      .from("users")
      .select("display_name")
      .eq("id", user.id)
      .single();

    const amountRupees = (settlement.amount / 100).toFixed(0);
    await supabase.functions.invoke("send-push-notification", {
      body: {
        tokens: payerTokens.map((t: any) => t.token),
        title: action === "confirm" ? "Payment Confirmed" : "Payment Disputed",
        body: action === "confirm"
          ? `${payeeData?.display_name ?? "Payee"} confirmed your ₹${amountRupees} payment`
          : `${payeeData?.display_name ?? "Payee"} disputed your ₹${amountRupees} payment`,
        data: { type: `settlement_${newStatus}`, settlement_id },
      },
    });
  }

  return new Response(JSON.stringify({ status: newStatus }), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
});

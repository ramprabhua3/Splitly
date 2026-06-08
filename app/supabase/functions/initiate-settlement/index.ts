import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

interface InitiateBody {
  group_id: string;
  payee_id: string;
  amount: number; // paise
  method: "upi" | "cash" | "bank_transfer" | "other";
}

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

  const body: InitiateBody = await req.json();
  const { group_id, payee_id, amount, method } = body;

  if (!group_id || !payee_id || !amount) {
    return new Response(JSON.stringify({ error: "missing_fields" }), { status: 400 });
  }

  // Get payee VPA for UPI deep link
  const { data: payeeData } = await supabase
    .from("users")
    .select("display_name, user_upi_vpas(vpa)")
    .eq("id", payee_id)
    .single();

  const defaultVpa = (payeeData?.user_upi_vpas as any[])?.[0]?.vpa;
  const payeeName = payeeData?.display_name ?? "Payee";
  const amountRupees = (amount / 100).toFixed(2);

  // Auto-confirm after 48 hours if payer doesn't confirm
  const autoConfirmAt = new Date(Date.now() + 48 * 60 * 60 * 1000).toISOString();

  const { data: settlement, error: settlementError } = await supabase
    .from("settlements")
    .insert({
      group_id,
      payer_id: user.id,
      payee_id,
      amount,
      method,
      status: "initiated",
      auto_confirm_at: autoConfirmAt,
    })
    .select("id")
    .single();

  if (settlementError || !settlement) {
    return new Response(JSON.stringify({ error: "insert_failed", detail: settlementError?.message }), { status: 500 });
  }

  const settlementId: string = settlement.id;

  // Build UPI deep link (Splitly never processes the payment)
  let upiDeepLink: string | null = null;
  if (method === "upi" && defaultVpa) {
    const ref = `Splitly-${settlementId.substring(0, 8)}`;
    upiDeepLink = `upi://pay?pa=${encodeURIComponent(defaultVpa)}&pn=${encodeURIComponent(payeeName)}&am=${amountRupees}&cu=INR&tn=${encodeURIComponent(ref)}`;
  }

  // Log activity
  await supabase.from("activity_logs").insert({
    group_id,
    actor_id: user.id,
    action: "settlement_initiated",
    entity_id: settlementId,
    entity_type: "settlement",
    metadata: { amount, method },
  });

  // Notify payee
  const { data: payeeTokens } = await supabase
    .from("push_tokens")
    .select("token")
    .eq("user_id", payee_id);

  if (payeeTokens?.length) {
    const { data: payerData } = await supabase
      .from("users")
      .select("display_name")
      .eq("id", user.id)
      .single();

    await supabase.functions.invoke("send-push-notification", {
      body: {
        tokens: payeeTokens.map((t: any) => t.token),
        title: "Payment Incoming",
        body: `${payerData?.display_name ?? "Someone"} is settling ₹${amountRupees}`,
        data: { type: "settlement_initiated", settlement_id: settlementId },
      },
    });
  }

  return new Response(
    JSON.stringify({
      settlement_id: settlementId,
      upi_deep_link: upiDeepLink,
      payee_vpa: defaultVpa ?? null,
      auto_confirm_at: autoConfirmAt,
    }),
    { status: 201, headers: { "Content-Type": "application/json" } }
  );
});

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// Scheduled cron — send reminders for outstanding balances > ₹100 (10000 paise)
serve(async (_req) => {
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } }
  );

  const THRESHOLD_PAISE = 10000;

  // Find unsettled splits older than 3 days
  const cutoff = new Date(Date.now() - 3 * 24 * 60 * 60 * 1000).toISOString();

  const { data: splits } = await supabase
    .from("expense_splits")
    .select(`
      user_id,
      amount,
      expense:expenses!inner(group_id, paid_by_id, title, expense_date)
    `)
    .eq("is_settled", false)
    .lte("expenses.expense_date", cutoff.split("T")[0])
    .gte("amount", THRESHOLD_PAISE);

  let sent = 0;
  const seenUsers = new Set<string>();

  for (const split of splits ?? []) {
    if (seenUsers.has(split.user_id)) continue;
    seenUsers.add(split.user_id);

    const { data: tokens } = await supabase
      .from("push_tokens")
      .select("token")
      .eq("user_id", split.user_id);

    if (!tokens?.length) continue;

    const expense = split.expense as any;
    const amountRupees = Math.round(split.amount / 100);

    await supabase.functions.invoke("send-push-notification", {
      body: {
        tokens: tokens.map((t: any) => t.token),
        title: "Outstanding Balance Reminder",
        body: `You owe ₹${amountRupees} from "${expense.title}". Tap to settle now.`,
        data: {
          type: "payment_reminder",
          group_id: expense.group_id,
        },
      },
    });
    sent++;
  }

  return new Response(JSON.stringify({ reminders_sent: sent }), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
});

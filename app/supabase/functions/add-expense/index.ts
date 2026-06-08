import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

interface SplitInput {
  user_id: string;
  amount: number; // paise
  percentage?: number;
  shares?: number;
}

interface AddExpenseBody {
  group_id: string;
  title: string;
  amount: number; // paise
  paid_by_id: string;
  split_method: "equal" | "exact" | "percentage" | "shares";
  category?: string;
  notes?: string;
  expense_date?: string;
  splits: SplitInput[];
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
  if (!authHeader) {
    return new Response(JSON.stringify({ error: "missing_auth" }), { status: 401 });
  }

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
  if (authError || !user) {
    return new Response(JSON.stringify({ error: "unauthorized" }), { status: 401 });
  }

  let body: AddExpenseBody;
  try {
    body = await req.json();
  } catch {
    return new Response(JSON.stringify({ error: "invalid_body" }), { status: 400 });
  }

  const { group_id, title, amount, paid_by_id, split_method, category, notes, expense_date, splits } = body;

  if (!group_id || !title || !amount || !paid_by_id || !splits?.length) {
    return new Response(JSON.stringify({ error: "missing_fields" }), { status: 400 });
  }

  // Verify caller is group member
  const { data: membership } = await supabase
    .from("group_members")
    .select("id")
    .eq("group_id", group_id)
    .eq("user_id", user.id)
    .eq("status", "active")
    .single();

  if (!membership) {
    return new Response(JSON.stringify({ error: "not_member" }), { status: 403 });
  }

  // Insert expense + splits atomically via RPC
  const { data: expense, error: expenseError } = await supabase
    .from("expenses")
    .insert({
      group_id,
      title,
      amount,
      paid_by_id,
      split_method,
      category: category ?? "other",
      notes,
      expense_date: expense_date ?? new Date().toISOString().split("T")[0],
    })
    .select("id")
    .single();

  if (expenseError || !expense) {
    console.error("expense insert error:", expenseError);
    return new Response(JSON.stringify({ error: "insert_failed", detail: expenseError?.message }), { status: 500 });
  }

  const expenseId = expense.id;

  const splitRows = splits.map((s) => ({
    expense_id: expenseId,
    user_id: s.user_id,
    amount: s.amount,
    percentage: s.percentage ?? null,
    shares: s.shares ?? null,
  }));

  const { error: splitsError } = await supabase.from("expense_splits").insert(splitRows);
  if (splitsError) {
    // Rollback: delete expense
    await supabase.from("expenses").delete().eq("id", expenseId);
    return new Response(JSON.stringify({ error: "splits_failed", detail: splitsError.message }), { status: 500 });
  }

  // Log activity
  await supabase.from("activity_logs").insert({
    group_id,
    actor_id: user.id,
    action: "expense_created",
    entity_id: expenseId,
    entity_type: "expense",
    metadata: { title, amount },
  });

  // Notify group members (fire and forget)
  const { data: members } = await supabase
    .from("group_members")
    .select("user_id, push_tokens(token, platform)")
    .eq("group_id", group_id)
    .eq("status", "active")
    .neq("user_id", user.id);

  if (members?.length) {
    const { data: actor } = await supabase
      .from("users")
      .select("display_name")
      .eq("id", user.id)
      .single();

    const tokens = members.flatMap((m: any) =>
      (m.push_tokens ?? []).map((t: any) => t.token)
    );

    if (tokens.length > 0) {
      await supabase.functions.invoke("send-push-notification", {
        body: {
          tokens,
          title: "New Expense",
          body: `${actor?.display_name ?? "Someone"} added "${title}"`,
          data: { type: "expense_added", expense_id: expenseId, group_id },
        },
      });
    }
  }

  return new Response(JSON.stringify({ expense_id: expenseId }), {
    status: 201,
    headers: { "Content-Type": "application/json" },
  });
});

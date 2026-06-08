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

  // Fetch all expenses where user is involved (paid or owes)
  const { data: splits } = await supabase
    .from("expense_splits")
    .select(`
      amount,
      is_settled,
      expense:expenses!inner(
        title,
        amount,
        category,
        expense_date,
        notes,
        paid_by:users!paid_by_id(display_name),
        group:groups!group_id(name)
      )
    `)
    .eq("user_id", user.id)
    .order("expenses.expense_date", { ascending: false });

  const header = "Date,Group,Title,Category,Total Amount (₹),Your Share (₹),Paid By,Status,Notes\n";
  const rows = (splits ?? []).map((s: any) => {
    const e = s.expense;
    return [
      e.expense_date,
      `"${e.group.name}"`,
      `"${e.title}"`,
      e.category,
      (e.amount / 100).toFixed(2),
      (s.amount / 100).toFixed(2),
      `"${e.paid_by.display_name}"`,
      s.is_settled ? "Settled" : "Pending",
      `"${e.notes ?? ""}"`,
    ].join(",");
  });

  const csv = header + rows.join("\n");

  return new Response(csv, {
    status: 200,
    headers: {
      "Content-Type": "text/csv",
      "Content-Disposition": `attachment; filename="splitly-export-${new Date().toISOString().split("T")[0]}.csv"`,
    },
  });
});

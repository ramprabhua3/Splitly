# Supabase Schema — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Supabase Features Used:** Auth, Database (PostgreSQL 15), Storage, Edge Functions, Realtime, Row-Level Security  

---

## 1. Authentication

### Provider Configuration

```
Auth Provider: Phone (OTP via SMS)
SMS Provider: Twilio (primary) / MSG91 (fallback)
OTP expiry: 300 seconds
OTP max attempts: 3
JWT expiry: 3600 seconds (access token)
Refresh token rotation: enabled (7 days)
```

### Auth → Public Schema Sync

After OTP verification, Supabase creates a record in `auth.users`. A database trigger creates the corresponding record in `public.users`:

```sql
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  INSERT INTO public.users (id, phone, display_name)
  VALUES (
    NEW.id,
    NEW.phone,
    COALESCE(NEW.raw_user_meta_data->>'display_name', 'New User')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
```

---

## 2. Row-Level Security Policies

RLS is **enabled on all tables**. Users can only access data they are authorised to see.

### Helper Functions

```sql
-- Returns the auth.uid() as a convenience
CREATE OR REPLACE FUNCTION auth_uid()
RETURNS UUID LANGUAGE SQL STABLE AS $$
  SELECT auth.uid()
$$;

-- Returns true if calling user is an active member of a group
CREATE OR REPLACE FUNCTION is_group_member(p_group_id UUID)
RETURNS BOOLEAN LANGUAGE SQL STABLE AS $$
  SELECT EXISTS (
    SELECT 1 FROM group_members
    WHERE group_id = p_group_id
      AND user_id = auth.uid()
      AND status = 'active'
  )
$$;

-- Returns true if calling user is an admin of a group
CREATE OR REPLACE FUNCTION is_group_admin(p_group_id UUID)
RETURNS BOOLEAN LANGUAGE SQL STABLE AS $$
  SELECT EXISTS (
    SELECT 1 FROM group_members
    WHERE group_id = p_group_id
      AND user_id = auth.uid()
      AND role = 'admin'
      AND status = 'active'
  )
$$;
```

---

### `users` Table RLS

```sql
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Users can read any non-deleted user (needed for name display in groups)
CREATE POLICY "users_read_public"
  ON users FOR SELECT
  USING (deleted_at IS NULL);

-- Users can only update their own profile
CREATE POLICY "users_update_own"
  ON users FOR UPDATE
  USING (id = auth_uid());
```

---

### `user_upi_vpas` Table RLS

```sql
ALTER TABLE user_upi_vpas ENABLE ROW LEVEL SECURITY;

-- Anyone can read VPAs (needed to construct settlement deep-links)
CREATE POLICY "vpas_read_any"
  ON user_upi_vpas FOR SELECT
  USING (deleted_at IS NULL);

-- Only owner manages their VPAs
CREATE POLICY "vpas_write_own"
  ON user_upi_vpas FOR ALL
  USING (user_id = auth_uid());
```

---

### `groups` Table RLS

```sql
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;

-- Member can read groups they belong to
CREATE POLICY "groups_read_member"
  ON groups FOR SELECT
  USING (is_group_member(id) AND deleted_at IS NULL);

-- Any authenticated user can create a group
CREATE POLICY "groups_insert_auth"
  ON groups FOR INSERT
  WITH CHECK (created_by = auth_uid());

-- Only admin can update group settings
CREATE POLICY "groups_update_admin"
  ON groups FOR UPDATE
  USING (is_group_admin(id));
```

---

### `group_members` Table RLS

```sql
ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;

-- Members can read membership list of their groups
CREATE POLICY "members_read_group"
  ON group_members FOR SELECT
  USING (is_group_member(group_id));

-- Admin can insert new members
CREATE POLICY "members_insert_admin"
  ON group_members FOR INSERT
  WITH CHECK (is_group_admin(group_id));

-- Member can update own status (leave); admin can update any
CREATE POLICY "members_update"
  ON group_members FOR UPDATE
  USING (user_id = auth_uid() OR is_group_admin(group_id));
```

---

### `expenses` Table RLS

```sql
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;

-- Member can read group expenses
CREATE POLICY "expenses_read_member"
  ON expenses FOR SELECT
  USING (is_group_member(group_id) AND deleted_at IS NULL);

-- Member can create expenses in their group
CREATE POLICY "expenses_insert_member"
  ON expenses FOR INSERT
  WITH CHECK (is_group_member(group_id) AND created_by = auth_uid());

-- Member can soft-delete or edit expenses they created; admin can edit any
CREATE POLICY "expenses_update"
  ON expenses FOR UPDATE
  USING (
    (created_by = auth_uid() OR is_group_admin(group_id))
    AND is_group_member(group_id)
  );
```

---

### `expense_splits` Table RLS

```sql
ALTER TABLE expense_splits ENABLE ROW LEVEL SECURITY;

-- Member can read splits for expenses in their groups
CREATE POLICY "splits_read_member"
  ON expense_splits FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM expenses e
      WHERE e.id = expense_id
        AND is_group_member(e.group_id)
    )
  );

-- Splits managed via server-side function (SECURITY DEFINER)
-- No direct insert/update policy for clients
```

---

### `settlements` Table RLS

```sql
ALTER TABLE settlements ENABLE ROW LEVEL SECURITY;

-- Member can read settlements in their group
CREATE POLICY "settlements_read_member"
  ON settlements FOR SELECT
  USING (is_group_member(group_id));

-- Payer can initiate settlement
CREATE POLICY "settlements_insert_payer"
  ON settlements FOR INSERT
  WITH CHECK (payer_id = auth_uid() AND is_group_member(group_id));

-- Payer or payee can update (confirm/dispute)
CREATE POLICY "settlements_update_parties"
  ON settlements FOR UPDATE
  USING (payer_id = auth_uid() OR payee_id = auth_uid());
```

---

### `notifications` Table RLS

```sql
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Users can only read their own notifications
CREATE POLICY "notifications_read_own"
  ON notifications FOR SELECT
  USING (user_id = auth_uid());

-- Users can mark own notifications as read
CREATE POLICY "notifications_update_own"
  ON notifications FOR UPDATE
  USING (user_id = auth_uid());

-- Notifications inserted by Edge Functions (SECURITY DEFINER)
```

---

## 3. Supabase Storage

### Buckets

| Bucket | Public | Allowed Types | Max Size |
|---|---|---|---|
| `avatars` | Yes | image/jpeg, image/png, image/webp | 2 MB |
| `receipts` | No (signed URLs) | image/jpeg, image/png | 10 MB |
| `settlement-proofs` | No (signed URLs) | image/jpeg, image/png | 10 MB |

### Storage Policies

```sql
-- avatars: anyone can read; owner can write
CREATE POLICY "avatars_public_read"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'avatars');

CREATE POLICY "avatars_owner_write"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'avatars'
    AND auth.uid()::TEXT = (storage.foldername(name))[1]
  );

-- receipts: group members can read; uploader can write
CREATE POLICY "receipts_member_read"
  ON storage.objects FOR SELECT
  USING (
    bucket_id = 'receipts'
    AND EXISTS (
      SELECT 1 FROM expense_attachments ea
      JOIN expenses e ON e.id = ea.expense_id
      WHERE ea.storage_path = name
        AND is_group_member(e.group_id)
    )
  );
```

---

## 4. Realtime Subscriptions

Enable Realtime on tables needed for live updates:

```sql
-- Enable realtime
ALTER PUBLICATION supabase_realtime ADD TABLE group_members;
ALTER PUBLICATION supabase_realtime ADD TABLE expenses;
ALTER PUBLICATION supabase_realtime ADD TABLE expense_splits;
ALTER PUBLICATION supabase_realtime ADD TABLE settlements;
ALTER PUBLICATION supabase_realtime ADD TABLE activity_logs;
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
```

### Flutter Client Subscription Pattern

```
groups/{group_id}/expenses    → update expense list + balances
groups/{group_id}/settlements → update settlement status
notifications                 → update notification bell badge
```

---

## 5. Edge Functions

All Edge Functions are deployed to Supabase Edge Runtime (Deno).

### `add-expense`

Atomic expense creation with split calculation.

**Trigger:** POST `/functions/v1/add-expense`  
**Auth:** Required (JWT)  
**Logic:**
1. Validate request body.
2. Insert `expenses` row.
3. Calculate splits based on `split_method`.
4. Insert `expense_splits` rows.
5. Insert `activity_logs` row.
6. Dispatch push notifications to affected members.
7. Return expense with splits.

---

### `initiate-settlement`

Creates settlement and constructs UPI deep-link.

**Trigger:** POST `/functions/v1/initiate-settlement`  
**Auth:** Required (JWT)  
**Logic:**
1. Validate payer balance > 0 in group.
2. Look up payee's default VPA.
3. Insert `settlements` row (status: initiated).
4. Set `auto_confirm_at = now() + interval '48 hours'`.
5. Insert `activity_logs` row.
6. Send push notification to payee.
7. Return `{ settlement_id, upi_deep_link }`.

**UPI Deep-Link format:**
```
upi://pay?pa={payee_vpa}&pn={payee_name}&am={amount_inr}&cu=INR&tn=Splitly-{settlement_id_short}
```

---

### `confirm-settlement`

Payee confirms receipt of payment.

**Trigger:** POST `/functions/v1/confirm-settlement`  
**Auth:** Required (JWT; must be payee)  
**Logic:**
1. Update `settlements` row: `status = 'confirmed'`, `confirmed_at = now()`.
2. Update `expense_splits.settled_at` for relevant splits.
3. Log activity.
4. Notify payer.

---

### `auto-confirm-settlements`

Scheduled function (runs every hour via pg_cron or Supabase cron).

**Logic:**
```sql
UPDATE settlements
SET status = 'confirmed', confirmed_at = now()
WHERE status = 'initiated'
  AND auto_confirm_at < now();
```

---

### `send-payment-reminders`

Scheduled function (runs daily at 10:00 IST).

**Logic:**
1. Find `expense_splits` where `settled_at IS NULL` and `owed_amount > 10000` (> ₹100) and expense is older than 3 days.
2. Exclude users who snoozed the reminder.
3. Send push notification.

---

### `ocr-process-receipt`

Cloud OCR fallback (when on-device ML Kit confidence < 70%).

**Trigger:** POST `/functions/v1/ocr-process-receipt`  
**Auth:** Required (JWT)  
**Logic:**
1. Receive base64-encoded image.
2. Call Google Vision API (`TEXT_DETECTION`).
3. Parse response: extract total, merchant, date, line items.
4. Return structured JSON.

---

## 6. Database Functions (PostgreSQL)

### `calculate_group_balances(p_group_id UUID)`

Returns simplified debt graph for a group.

```sql
CREATE OR REPLACE FUNCTION calculate_group_balances(p_group_id UUID)
RETURNS TABLE(debtor UUID, creditor UUID, amount_paise BIGINT)
LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  -- Uses greedy minimum cash flow algorithm
BEGIN
  -- Implementation: aggregate net positions, then simplify
  RETURN QUERY
  WITH net AS (
    SELECT
      gm.user_id,
      COALESCE(SUM(
        CASE
          WHEN e.paid_by = gm.user_id THEN e.amount - es.owed_amount
          ELSE -es.owed_amount
        END
      ), 0) AS net_paise
    FROM group_members gm
    LEFT JOIN expenses e ON e.group_id = p_group_id AND e.deleted_at IS NULL
    LEFT JOIN expense_splits es ON es.expense_id = e.id AND es.user_id = gm.user_id
    WHERE gm.group_id = p_group_id AND gm.status = 'active'
    GROUP BY gm.user_id
  )
  -- Simplified debt pairs computed in application layer
  SELECT user_id, user_id, net_paise FROM net WHERE net_paise <> 0;
END;
$$;
```

---

## 7. Indexes Summary

```sql
-- Performance indexes (in addition to those in schema doc)
CREATE INDEX idx_expense_splits_unsettled
  ON expense_splits(user_id, expense_id)
  WHERE settled_at IS NULL;

CREATE INDEX idx_settlements_pending_auto
  ON settlements(auto_confirm_at)
  WHERE status = 'initiated';

CREATE INDEX idx_activity_logs_group_recent
  ON activity_logs(group_id, created_at DESC);

CREATE INDEX idx_notifications_unread
  ON notifications(user_id, created_at DESC)
  WHERE NOT is_read;
```

---

## 8. Environment Variables (Supabase)

```
SUPABASE_URL=https://<project>.supabase.co
SUPABASE_ANON_KEY=<anon-key>
SUPABASE_SERVICE_ROLE_KEY=<service-role-key>   # Edge Functions only
GOOGLE_VISION_API_KEY=<key>                    # OCR fallback
TWILIO_ACCOUNT_SID=<sid>
TWILIO_AUTH_TOKEN=<token>
FCM_SERVER_KEY=<key>
```

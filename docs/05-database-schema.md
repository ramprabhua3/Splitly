# Database Schema — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Engine:** PostgreSQL 15 (via Supabase)  
**Conventions:**  
- All primary keys: `UUID` (gen_random_uuid())  
- All timestamps: `TIMESTAMPTZ` stored in UTC  
- Soft-deletes: `deleted_at TIMESTAMPTZ NULL` (NULL = active)  
- Money stored as `BIGINT` (paise, i.e., ₹1 = 100 paise)  

---

## Entity Relationship Overview

```
users
  ├── user_upi_vpas
  └── group_members ──→ groups
                           ├── expenses
                           │     ├── expense_splits
                           │     ├── expense_items (OCR)
                           │     └── expense_attachments
                           ├── settlements
                           └── activity_logs

notifications
push_tokens
```

---

## Table Definitions

### `users`

Stores authenticated user profiles.

```sql
CREATE TABLE users (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone             TEXT NOT NULL UNIQUE,           -- E.164 (+919876543210)
    display_name      TEXT NOT NULL,
    avatar_url        TEXT,
    default_vpa_id    UUID,                           -- FK → user_upi_vpas.id (deferred)
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at        TIMESTAMPTZ
);

CREATE INDEX idx_users_phone ON users(phone) WHERE deleted_at IS NULL;
```

---

### `user_upi_vpas`

One user may register multiple UPI Virtual Payment Addresses.

```sql
CREATE TABLE user_upi_vpas (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    vpa         TEXT NOT NULL,                        -- arjun@ybl
    label       TEXT,                                 -- "PhonePe", "GPay"
    is_default  BOOLEAN NOT NULL DEFAULT FALSE,
    verified    BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at  TIMESTAMPTZ,

    CONSTRAINT uq_user_vpa UNIQUE (user_id, vpa)
);

CREATE INDEX idx_vpas_user ON user_upi_vpas(user_id) WHERE deleted_at IS NULL;
```

---

### `groups`

Expense-sharing groups (flats, trips, households).

```sql
CREATE TYPE group_type AS ENUM ('flat', 'trip', 'household', 'custom');
CREATE TYPE group_status AS ENUM ('active', 'archived');

CREATE TABLE groups (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            TEXT NOT NULL,
    description     TEXT,
    type            group_type NOT NULL DEFAULT 'custom',
    status          group_status NOT NULL DEFAULT 'active',
    cover_color     TEXT NOT NULL DEFAULT '#6C63FF',  -- hex
    avatar_url      TEXT,
    invite_token    TEXT UNIQUE,                       -- shareable join link token
    invite_expires  TIMESTAMPTZ,
    created_by      UUID NOT NULL REFERENCES users(id),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ
);

CREATE INDEX idx_groups_status ON groups(status) WHERE deleted_at IS NULL;
```

---

### `group_members`

Many-to-many: users ↔ groups, with roles.

```sql
CREATE TYPE member_role AS ENUM ('admin', 'member');
CREATE TYPE member_status AS ENUM ('invited', 'active', 'left', 'removed');

CREATE TABLE group_members (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id    UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role        member_role NOT NULL DEFAULT 'member',
    status      member_status NOT NULL DEFAULT 'active',
    joined_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    left_at     TIMESTAMPTZ,
    invited_by  UUID REFERENCES users(id),

    CONSTRAINT uq_group_member UNIQUE (group_id, user_id)
);

CREATE INDEX idx_members_group ON group_members(group_id) WHERE status = 'active';
CREATE INDEX idx_members_user  ON group_members(user_id)  WHERE status = 'active';
```

---

### `expenses`

Individual expense records within a group.

```sql
CREATE TYPE expense_category AS ENUM (
    'food', 'travel', 'rent', 'utilities',
    'entertainment', 'groceries', 'healthcare',
    'shopping', 'subscriptions', 'other'
);

CREATE TABLE expenses (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id        UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    paid_by         UUID NOT NULL REFERENCES users(id),
    title           TEXT NOT NULL,
    amount          BIGINT NOT NULL CHECK (amount > 0),   -- paise
    category        expense_category NOT NULL DEFAULT 'other',
    notes           TEXT,
    expense_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    split_method    TEXT NOT NULL DEFAULT 'equal',        -- equal|exact|percentage|shares
    is_ocr_scanned  BOOLEAN NOT NULL DEFAULT FALSE,
    created_by      UUID NOT NULL REFERENCES users(id),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ
);

CREATE INDEX idx_expenses_group    ON expenses(group_id, expense_date DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_expenses_paid_by  ON expenses(paid_by) WHERE deleted_at IS NULL;
```

---

### `expense_splits`

How an expense is divided among members.

```sql
CREATE TABLE expense_splits (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    expense_id      UUID NOT NULL REFERENCES expenses(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES users(id),
    owed_amount     BIGINT NOT NULL,                      -- paise; what this user owes
    paid_amount     BIGINT NOT NULL DEFAULT 0,            -- paise; what this user paid
    shares          NUMERIC(10,4),                        -- for 'shares' split method
    percentage      NUMERIC(5,2),                         -- for 'percentage' split method
    settled_at      TIMESTAMPTZ,

    CONSTRAINT uq_expense_user UNIQUE (expense_id, user_id)
);

CREATE INDEX idx_splits_expense ON expense_splits(expense_id);
CREATE INDEX idx_splits_user    ON expense_splits(user_id) WHERE settled_at IS NULL;
```

---

### `expense_items`

OCR-extracted line items for item-level splitting.

```sql
CREATE TABLE expense_items (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    expense_id  UUID NOT NULL REFERENCES expenses(id) ON DELETE CASCADE,
    name        TEXT NOT NULL,
    amount      BIGINT NOT NULL,                          -- paise
    quantity    NUMERIC(8,2) NOT NULL DEFAULT 1,
    sort_order  INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE expense_item_splits (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_id     UUID NOT NULL REFERENCES expense_items(id) ON DELETE CASCADE,
    user_id     UUID NOT NULL REFERENCES users(id),
    share       NUMERIC(5,2) NOT NULL DEFAULT 1.0,        -- fraction of item

    CONSTRAINT uq_item_user UNIQUE (item_id, user_id)
);
```

---

### `expense_attachments`

Receipt images and proof photos.

```sql
CREATE TYPE attachment_type AS ENUM ('receipt', 'settlement_proof');

CREATE TABLE expense_attachments (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    expense_id      UUID REFERENCES expenses(id) ON DELETE CASCADE,
    settlement_id   UUID,                                  -- FK → settlements (nullable)
    type            attachment_type NOT NULL DEFAULT 'receipt',
    storage_path    TEXT NOT NULL,                         -- Supabase Storage path
    ocr_raw_text    TEXT,                                  -- raw OCR output
    ocr_confidence  NUMERIC(4,2),                          -- 0.00–1.00
    uploaded_by     UUID NOT NULL REFERENCES users(id),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

---

### `settlements`

Records of debt settlements between two users in a group.

```sql
CREATE TYPE settlement_method AS ENUM ('upi', 'cash', 'bank_transfer', 'other');
CREATE TYPE settlement_status AS ENUM ('initiated', 'confirmed', 'disputed', 'cancelled');

CREATE TABLE settlements (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id        UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    payer_id        UUID NOT NULL REFERENCES users(id),
    payee_id        UUID NOT NULL REFERENCES users(id),
    amount          BIGINT NOT NULL CHECK (amount > 0),   -- paise
    method          settlement_method NOT NULL DEFAULT 'upi',
    status          settlement_status NOT NULL DEFAULT 'initiated',
    upi_ref         TEXT,                                  -- UPI transaction reference (if available)
    notes           TEXT,
    initiated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    confirmed_at    TIMESTAMPTZ,
    auto_confirm_at TIMESTAMPTZ,                           -- initiated_at + 48h
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT chk_different_users CHECK (payer_id <> payee_id)
);

CREATE INDEX idx_settlements_group  ON settlements(group_id, initiated_at DESC);
CREATE INDEX idx_settlements_payer  ON settlements(payer_id);
CREATE INDEX idx_settlements_payee  ON settlements(payee_id);
CREATE INDEX idx_settlements_auto   ON settlements(auto_confirm_at) WHERE status = 'initiated';
```

---

### `activity_logs`

Immutable audit trail of all group actions.

```sql
CREATE TYPE activity_action AS ENUM (
    'expense_created', 'expense_updated', 'expense_deleted',
    'settlement_initiated', 'settlement_confirmed', 'settlement_disputed',
    'member_joined', 'member_left', 'group_created', 'group_archived'
);

CREATE TABLE activity_logs (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id    UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    actor_id    UUID REFERENCES users(id),
    action      activity_action NOT NULL,
    entity_id   UUID,                                      -- expense_id or settlement_id
    entity_type TEXT,                                      -- 'expense' | 'settlement'
    metadata    JSONB,                                     -- diff or extra context
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_activity_group ON activity_logs(group_id, created_at DESC);
CREATE INDEX idx_activity_actor ON activity_logs(actor_id);
```

---

### `reactions`

Emoji reactions on expenses and activity items.

```sql
CREATE TABLE reactions (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_id   UUID NOT NULL,
    entity_type TEXT NOT NULL,                             -- 'expense' | 'activity'
    user_id     UUID NOT NULL REFERENCES users(id),
    emoji       TEXT NOT NULL,                             -- '👍' | '👀' | '🙏'
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_reaction UNIQUE (entity_id, entity_type, user_id, emoji)
);
```

---

### `notifications`

In-app notification store.

```sql
CREATE TYPE notification_type AS ENUM (
    'expense_added', 'expense_updated',
    'settlement_initiated', 'settlement_confirmed', 'settlement_disputed',
    'payment_reminder', 'group_invite', 'general'
);

CREATE TABLE notifications (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type            notification_type NOT NULL,
    title           TEXT NOT NULL,
    body            TEXT NOT NULL,
    deep_link       TEXT,                                  -- app route
    entity_id       UUID,
    entity_type     TEXT,
    is_read         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_notifications_user ON notifications(user_id, created_at DESC) WHERE NOT is_read;
```

---

### `push_tokens`

FCM device tokens per user.

```sql
CREATE TABLE push_tokens (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token       TEXT NOT NULL,
    platform    TEXT NOT NULL DEFAULT 'android',          -- android | ios | web
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_used   TIMESTAMPTZ,

    CONSTRAINT uq_push_token UNIQUE (token)
);
```

---

## Computed / Derived Views

### `v_group_balances`

Pre-computed net balance per user per group (materialised periodically or via triggers).

```sql
CREATE OR REPLACE VIEW v_group_balances AS
SELECT
    gm.group_id,
    gm.user_id,
    COALESCE(SUM(
        CASE WHEN es.user_id = gm.user_id
             THEN -es.owed_amount + es.paid_amount
             ELSE 0
        END
    ), 0) AS net_balance_paise
FROM group_members gm
LEFT JOIN expenses e ON e.group_id = gm.group_id AND e.deleted_at IS NULL
LEFT JOIN expense_splits es ON es.expense_id = e.id AND es.user_id = gm.user_id
WHERE gm.status = 'active'
GROUP BY gm.group_id, gm.user_id;
```

---

## Key Constraints & Business Rules

1. **Money in paise:** All `amount` and `owed_amount` columns store integer paise. The application layer converts to/from ₹.
2. **Soft deletes:** `deleted_at IS NULL` on expenses; all queries must filter this.
3. **Split integrity:** Sum of `expense_splits.owed_amount` for an expense MUST equal `expenses.amount`. Enforced at application layer + DB trigger.
4. **Settlement auto-confirm:** A cron job (Supabase Edge Function) runs every hour; sets `status = 'confirmed'` where `auto_confirm_at < now()`.
5. **Single admin:** A group must always have at least one admin. Prevent last admin from leaving.

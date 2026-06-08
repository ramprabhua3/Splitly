# API Contracts — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Base URL:** `https://<project>.supabase.co`  
**Auth:** All endpoints require `Authorization: Bearer <access_token>` (Supabase JWT) unless marked `[Public]`.  
**Content-Type:** `application/json`  
**Money:** All amounts are in **paise** (integer). ₹1 = 100.  
**Errors:** Standard error envelope:  

```json
{
  "error": {
    "code": "EXPENSE_NOT_FOUND",
    "message": "Expense not found or you are not a member of the group.",
    "status": 404
  }
}
```

---

## 1. Authentication

### `POST /auth/v1/otp` — Request OTP
**[Supabase Built-in]**

```json
// Request
{
  "phone": "+919876543210",
  "channel": "sms"
}

// Response 200
{ "message_id": "SM..." }
```

---

### `POST /auth/v1/verify` — Verify OTP
**[Supabase Built-in]**

```json
// Request
{
  "phone": "+919876543210",
  "token": "123456",
  "type": "sms"
}

// Response 200
{
  "access_token": "eyJ...",
  "refresh_token": "...",
  "expires_in": 3600,
  "user": {
    "id": "uuid",
    "phone": "+919876543210",
    "created_at": "2026-06-08T00:00:00Z"
  }
}
```

---

## 2. User Profile

### `GET /rest/v1/users?id=eq.{user_id}` — Get Profile

```json
// Response 200
{
  "id": "uuid",
  "phone": "+919876543210",
  "display_name": "Arjun Sharma",
  "avatar_url": "https://storage.supabase.co/avatars/uuid.jpg",
  "default_vpa_id": "uuid",
  "created_at": "2026-06-08T00:00:00Z"
}
```

---

### `PATCH /rest/v1/users?id=eq.{user_id}` — Update Profile

```json
// Request
{
  "display_name": "Arjun S.",
  "avatar_url": "https://..."
}

// Response 200 — Updated user object
```

---

### `GET /rest/v1/user_upi_vpas?user_id=eq.{user_id}` — List VPAs

```json
// Response 200
[
  {
    "id": "uuid",
    "vpa": "arjun@ybl",
    "label": "PhonePe",
    "is_default": true,
    "verified": false
  }
]
```

---

### `POST /rest/v1/user_upi_vpas` — Add VPA

```json
// Request
{
  "vpa": "arjun@oksbi",
  "label": "SBI UPI",
  "is_default": false
}

// Response 201
{ "id": "uuid", "vpa": "arjun@oksbi", ... }
```

---

### `DELETE /rest/v1/user_upi_vpas?id=eq.{vpa_id}` — Delete VPA
Response 204

---

## 3. Groups

### `POST /rest/v1/groups` — Create Group

```json
// Request
{
  "name": "Goa Trip 2026",
  "type": "trip",
  "description": "Monsoon Goa with the squad",
  "cover_color": "#FF6B6B"
}

// Response 201
{
  "id": "uuid",
  "name": "Goa Trip 2026",
  "type": "trip",
  "status": "active",
  "cover_color": "#FF6B6B",
  "invite_token": "abc123",
  "invite_expires": "2026-06-15T00:00:00Z",
  "created_by": "uuid",
  "created_at": "2026-06-08T00:00:00Z"
}
```

---

### `GET /rest/v1/groups?select=*,group_members!inner(user_id)&group_members.user_id=eq.{me}` — List My Groups

```json
// Response 200
[
  {
    "id": "uuid",
    "name": "Flat 204",
    "type": "flat",
    "status": "active",
    "cover_color": "#6C63FF",
    "member_count": 3,
    "total_spend_paise": 125000,
    "my_balance_paise": -4200
  }
]
```

---

### `GET /rest/v1/groups?id=eq.{group_id}&select=*` — Get Group Detail

```json
// Response 200
{
  "id": "uuid",
  "name": "Flat 204",
  "type": "flat",
  "members": [
    {
      "user_id": "uuid",
      "display_name": "Arjun Sharma",
      "avatar_url": "...",
      "role": "admin",
      "net_balance_paise": 4200
    }
  ],
  "simplified_debts": [
    {
      "debtor_id": "uuid",
      "creditor_id": "uuid",
      "amount_paise": 4200
    }
  ]
}
```

---

### `PATCH /rest/v1/groups?id=eq.{group_id}` — Update Group (Admin only)

```json
// Request
{
  "name": "Flat 204 — 2026",
  "cover_color": "#43A047"
}
// Response 200 — Updated group object
```

---

### `POST /functions/v1/invite-member` — Invite Member

```json
// Request
{
  "group_id": "uuid",
  "phone": "+919876540001"
}

// Response 200
{
  "invite_id": "uuid",
  "status": "invited",
  "join_link": "https://splitly.app/join/abc123"
}
```

---

### `POST /functions/v1/join-group` — Join via Link [Public for link; Auth required]

```json
// Request
{
  "invite_token": "abc123"
}

// Response 200
{
  "group_id": "uuid",
  "group_name": "Goa Trip 2026"
}

// Error 410 — Link expired
// Error 409 — Already a member
```

---

## 4. Expenses

### `POST /functions/v1/add-expense` — Add Expense

```json
// Request
{
  "group_id": "uuid",
  "title": "Dinner at Thalassa",
  "amount_paise": 340000,
  "paid_by": "uuid",
  "category": "food",
  "expense_date": "2026-06-08",
  "split_method": "equal",
  "notes": "Saturday night dinner",
  "splits": [
    { "user_id": "uuid-arjun", "owed_amount_paise": 85000 },
    { "user_id": "uuid-rohan", "owed_amount_paise": 85000 },
    { "user_id": "uuid-meera", "owed_amount_paise": 85000 },
    { "user_id": "uuid-priya", "owed_amount_paise": 85000 }
  ]
}

// Response 201
{
  "id": "uuid",
  "title": "Dinner at Thalassa",
  "amount_paise": 340000,
  "paid_by": { "id": "uuid", "display_name": "Arjun Sharma" },
  "splits": [...],
  "created_at": "2026-06-08T20:00:00Z"
}

// Error 400 — splits sum != amount
// Error 403 — not a group member
```

---

### `GET /rest/v1/expenses?group_id=eq.{id}&order=expense_date.desc&limit=20` — List Expenses

```json
// Response 200
[
  {
    "id": "uuid",
    "title": "Groceries",
    "amount_paise": 85000,
    "paid_by": "uuid",
    "category": "groceries",
    "expense_date": "2026-06-07",
    "split_method": "equal",
    "my_share_paise": 21250,
    "has_attachment": true
  }
]
```

**Pagination:** `&offset=20` for next page.  
**Filters:** `&category=eq.food`, `&expense_date=gte.2026-06-01`

---

### `GET /rest/v1/expenses?id=eq.{expense_id}&select=*,expense_splits(*),expense_attachments(*)` — Get Expense Detail

```json
// Response 200
{
  "id": "uuid",
  "title": "Thalassa Dinner",
  "amount_paise": 340000,
  "paid_by": { "id": "uuid", "display_name": "Arjun" },
  "category": "food",
  "expense_date": "2026-06-08",
  "splits": [
    { "user_id": "uuid", "display_name": "Rohan", "owed_amount_paise": 85000, "settled_at": null }
  ],
  "attachments": [
    { "id": "uuid", "type": "receipt", "signed_url": "https://..." }
  ],
  "created_at": "2026-06-08T20:00:00Z"
}
```

---

### `PATCH /functions/v1/update-expense` — Update Expense

```json
// Request
{
  "expense_id": "uuid",
  "title": "Thalassa — corrected",
  "amount_paise": 350000,
  "splits": [...]
}

// Response 200 — Updated expense object
// Error 403 — not creator or admin
```

---

### `DELETE /rest/v1/expenses?id=eq.{expense_id}` — Soft Delete Expense

```json
// PATCH (soft delete)
{ "deleted_at": "2026-06-08T21:00:00Z" }

// Response 200
```

---

## 5. Settlements

### `POST /functions/v1/initiate-settlement` — Initiate Settlement

```json
// Request
{
  "group_id": "uuid",
  "payee_id": "uuid",
  "amount_paise": 85000,
  "method": "upi",
  "notes": "Paying for Goa groceries"
}

// Response 201
{
  "settlement_id": "uuid",
  "upi_deep_link": "upi://pay?pa=meera@ybl&pn=Meera+Iyer&am=850.00&cu=INR&tn=Splitly-abc12",
  "payee": { "id": "uuid", "display_name": "Meera Iyer", "default_vpa": "meera@ybl" },
  "amount_paise": 85000,
  "auto_confirm_at": "2026-06-10T20:00:00Z"
}

// Error 400 — payee has no VPA registered (for UPI method)
// Error 400 — amount > outstanding balance
```

---

### `POST /functions/v1/confirm-settlement` — Confirm Settlement

```json
// Request
{
  "settlement_id": "uuid",
  "action": "confirm"   // or "dispute"
}

// Response 200
{
  "settlement_id": "uuid",
  "status": "confirmed",
  "confirmed_at": "2026-06-08T20:10:00Z"
}
```

---

### `GET /rest/v1/settlements?group_id=eq.{id}&order=initiated_at.desc` — List Settlements

```json
// Response 200
[
  {
    "id": "uuid",
    "payer": { "id": "uuid", "display_name": "Rohan" },
    "payee": { "id": "uuid", "display_name": "Meera" },
    "amount_paise": 85000,
    "method": "upi",
    "status": "confirmed",
    "initiated_at": "2026-06-08T20:00:00Z",
    "confirmed_at": "2026-06-08T20:10:00Z"
  }
]
```

---

## 6. OCR

### `POST /functions/v1/ocr-process-receipt` — Cloud OCR

```json
// Request
{
  "image_base64": "...",
  "mime_type": "image/jpeg"
}

// Response 200
{
  "merchant": "Thalassa Cafe",
  "date": "2026-06-08",
  "total_amount_paise": 340000,
  "confidence": 0.92,
  "items": [
    { "name": "Veg Platter", "amount_paise": 49900, "quantity": 2 },
    { "name": "Fresh Lime Soda", "amount_paise": 9900, "quantity": 4 }
  ],
  "raw_text": "THALASSA CAFE\n..."
}

// Response 422 — confidence < 0.40 (unusable)
{
  "error": { "code": "OCR_LOW_CONFIDENCE", "confidence": 0.32 }
}
```

---

## 7. Activity Feed

### `GET /rest/v1/activity_logs?group_id=eq.{id}&order=created_at.desc&limit=20` — Group Activity

```json
// Response 200
[
  {
    "id": "uuid",
    "action": "expense_created",
    "actor": { "id": "uuid", "display_name": "Arjun", "avatar_url": "..." },
    "entity_id": "uuid",
    "entity_type": "expense",
    "metadata": { "title": "Dinner", "amount_paise": 340000 },
    "created_at": "2026-06-08T20:00:00Z",
    "reactions": [
      { "emoji": "👍", "count": 2, "reacted_by_me": false }
    ]
  }
]
```

---

### `POST /rest/v1/reactions` — Add Reaction

```json
// Request
{
  "entity_id": "uuid",
  "entity_type": "activity",
  "emoji": "🙏"
}
// Response 201
```

---

## 8. Notifications

### `GET /rest/v1/notifications?user_id=eq.{me}&order=created_at.desc&limit=30` — List Notifications

```json
// Response 200
[
  {
    "id": "uuid",
    "type": "expense_added",
    "title": "Arjun added an expense",
    "body": "Groceries ₹850 — your share ₹212.50",
    "deep_link": "/groups/uuid/expenses/uuid",
    "is_read": false,
    "created_at": "2026-06-08T20:00:00Z"
  }
]
```

---

### `PATCH /rest/v1/notifications?id=eq.{id}` — Mark Read

```json
// Request
{ "is_read": true }
// Response 200
```

### `POST /functions/v1/register-push-token` — Register FCM Token

```json
// Request
{
  "token": "fcm-token-string",
  "platform": "android"
}
// Response 201
```

---

## 9. Search

### `POST /functions/v1/search` — Full-Text Search

```json
// Request
{
  "query": "groceries",
  "group_id": "uuid",            // optional filter
  "filters": {
    "category": "food",          // optional
    "date_from": "2026-01-01",   // optional
    "date_to": "2026-06-08",     // optional
    "amount_min_paise": 10000,   // optional
    "amount_max_paise": 500000   // optional
  },
  "limit": 20,
  "offset": 0
}

// Response 200
{
  "results": [
    {
      "type": "expense",
      "id": "uuid",
      "title": "Big Basket Groceries",
      "amount_paise": 234500,
      "group_name": "Flat 204",
      "expense_date": "2026-06-05"
    }
  ],
  "total": 5
}
```

---

## 10. Exports

### `POST /functions/v1/export-csv` — Export Expenses

```json
// Request
{
  "group_id": "uuid",           // null = all groups
  "date_from": "2026-01-01",
  "date_to": "2026-06-08"
}

// Response 200
Content-Type: text/csv
Content-Disposition: attachment; filename="splitly-export-2026-06-08.csv"

Date,Group,Title,Category,Total (₹),My Share (₹),Paid By,Settlement Status
2026-06-08,Flat 204,Groceries,Food,850.00,212.50,Arjun Sharma,Settled
```

---

## 11. Error Codes Reference

| Code | HTTP | Description |
|---|---|---|
| `UNAUTHENTICATED` | 401 | No or invalid JWT |
| `FORBIDDEN` | 403 | Not a member / not admin |
| `NOT_FOUND` | 404 | Resource does not exist or access denied |
| `VALIDATION_ERROR` | 400 | Request body invalid |
| `SPLIT_SUM_MISMATCH` | 400 | splits total ≠ expense amount |
| `NO_VPA_REGISTERED` | 400 | Payee has no UPI VPA |
| `OCR_LOW_CONFIDENCE` | 422 | OCR result below usable threshold |
| `INVITE_EXPIRED` | 410 | Join link has expired |
| `ALREADY_MEMBER` | 409 | User is already in group |
| `LAST_ADMIN` | 409 | Cannot leave/delete; transfer admin first |
| `RATE_LIMITED` | 429 | Too many requests |
| `INTERNAL_ERROR` | 500 | Unexpected server error |

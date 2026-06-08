# Navigation Flow — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Router:** GoRouter (Flutter)  
**Shell:** Bottom navigation bar (persistent across main screens)  

---

## 1. Route Map

```
/ (root)
├── /splash                    ← Logo + auth check
│
├── /onboarding
│   ├── /onboarding/phone      ← Phone number input
│   ├── /onboarding/otp        ← OTP verification
│   ├── /onboarding/profile    ← Name + avatar
│   └── /onboarding/vpa        ← UPI VPA setup (skippable)
│
└── /app (ShellRoute — Bottom Nav)
    ├── /home                  ← Dashboard (tab 0)
    │   └── /home/group/:id    ← Group detail (push)
    │       ├── /home/group/:id/expense/:eid     ← Expense detail
    │       ├── /home/group/:id/settlements      ← Settlement history
    │       ├── /home/group/:id/members          ← Member list
    │       └── /home/group/:id/settings         ← Group settings
    │
    ├── /activity              ← Activity feed (tab 1)
    │   └── /activity/group/:id                  ← Filtered activity
    │
    ├── /add                   ← Add expense FAB (modal, tab 2)
    │   ├── /add/manual        ← Manual entry form
    │   └── /add/scan          ← OCR camera flow
    │       └── /add/scan/review  ← Confirm OCR data
    │
    ├── /settle                ← Settlements overview (tab 3)
    │   └── /settle/:id        ← Settlement detail / confirm
    │
    └── /profile               ← Profile & settings (tab 4)
        ├── /profile/edit       ← Edit name / avatar
        ├── /profile/vpa        ← Manage UPI VPAs
        ├── /profile/notifications  ← Notification prefs
        ├── /profile/export     ← CSV export
        └── /profile/danger     ← Delete account

── /join/:token               ← Shareable join link (deep-link)
── /expense/:id               ← Direct expense deep-link (notification)
── /settlement/:id            ← Direct settlement deep-link (notification)
```

---

## 2. Screen-by-Screen Flow

### Splash → Auth Decision

```
┌─────────────┐
│   /splash   │
│   (1.5s)    │
└──────┬──────┘
       │
  Supabase session?
       │
  YES ─┼─ /home
       │
  NO ──┼─ /onboarding/phone
```

---

### Onboarding Flow

```
┌──────────────────┐
│ /onboarding/phone│
│ Enter +91 number │
│ [Send OTP]       │
└────────┬─────────┘
         │ OTP sent
         ▼
┌──────────────────┐
│ /onboarding/otp  │
│ Enter 6-digit    │
│ OTP              │
│ [Verify]         │
│ [Resend (30s)]   │
└────────┬─────────┘
         │ Verified
         │
  New user?
         │
    YES ─┼─────────────────────────────┐
         │                             ▼
    NO ──┼─ /home          ┌──────────────────────┐
                           │ /onboarding/profile  │
                           │ Display name + avatar │
                           │ [Continue]           │
                           └────────┬─────────────┘
                                    │
                                    ▼
                           ┌──────────────────────┐
                           │ /onboarding/vpa      │
                           │ UPI VPA entry        │
                           │ [Save] [Skip →]      │
                           └────────┬─────────────┘
                                    │
                                    ▼
                                 /home
```

---

### Home (Dashboard) → Group Detail

```
┌──────────────────────────────────┐
│ /home                            │
│                                  │
│  [You owe ₹1,200]                │
│  [Owed to you ₹3,400]           │
│                                  │
│  Group Cards:                    │
│  ┌──────────┐  ┌──────────┐     │
│  │ Flat 204 │  │ Goa Trip │ ... │
│  │ -₹420    │  │ +₹1,200  │     │
│  └────┬─────┘  └──────────┘     │
│       │                          │
│  [+ New Group]   [🔔] [👤]      │
└───────┼──────────────────────────┘
        │ tap group card
        ▼
┌──────────────────────────────────┐
│ /home/group/:id                  │
│                                  │
│  [← Back]  Flat 204   [⚙️]       │
│                                  │
│  Tabs: [Expenses] [Balances]     │
│        [Activity] [Settlements]  │
│                                  │
│  Expenses tab:                   │
│  ┌────────────────────────────┐  │
│  │ Groceries    ₹850  Jun 7  │  │
│  │ Paid by Arjun             │  │
│  │ Your share: ₹212          │  │
│  └───────────┬────────────────┘  │
│              │ tap
│              ▼                   │
│  /home/group/:id/expense/:eid    │
│                                  │
│  Balances tab:                   │
│  Arjun → you  ₹420   [Settle ▶] │
│  You → Meera  ₹280   [Settle ▶] │
└──────────────────────────────────┘
```

---

### Add Expense Flow

```
FAB [+] tapped (any screen)
        │
        ▼
┌──────────────────────────────────┐
│ Bottom Sheet: Add Expense        │
│                                  │
│  [📝 Manual Entry]               │
│  [📷 Scan Receipt]               │
│  [Cancel]                        │
└──────────────────────────────────┘
        │                    │
  Manual ─────────────────┐  Scan
        │                 │    │
        ▼                 │    ▼
┌────────────────┐        │  ┌────────────────────────┐
│ /add/manual    │        │  │ /add/scan              │
│                │        │  │                        │
│ Title:  [___] │        │  │  Camera viewfinder     │
│ Amount: [___] │        │  │  [Capture] / [Gallery] │
│ Paid by: [me▼]│        │  └──────────┬─────────────┘
│ Group:  [▼]   │        │             │ image captured
│ Split:  [▼]   │        │             ▼
│ Date:   [📅]  │        │  ┌─────────────────────────┐
│ Cat:    [🍔▼] │        │  │ /add/scan/review        │
│ Notes:  [___] │        │  │                         │
│ Receipt:[📷]  │        │  │ Merchant: [Thalassa]    │
│               │        │  │ Amount:  [₹3,400]       │
│ [Save]        │        │  │ Date:    [Jun 8]        │
└───────┬────────┘        │  │ Items:  [...list...]   │
        │                 │  │                         │
        └─────────────────┘  │ [Confirm & Split]      │
                             └──────────┬──────────────┘
                                        │ confirm
                                        ▼
                                  /add/manual (pre-filled)
```

---

### Settlement Flow

```
From Balances tab: [Settle ▶]
        │
        ▼
┌──────────────────────────────────┐
│ Settlement Sheet                 │
│                                  │
│  Pay Meera                       │
│  ₹280.00                        │
│                                  │
│  Method:                         │
│  ◉ UPI (meera@ybl)               │
│  ○ Cash / Bank                   │
│                                  │
│  [Pay with UPI ▶]               │
└──────────┬───────────────────────┘
           │
           ▼
    Android UPI Intent
    (Opens PhonePe / GPay)
           │
           │ User completes payment
           │ Returns to Splitly
           ▼
┌──────────────────────────────────┐
│ Confirmation Dialog              │
│                                  │
│  "Did you complete the payment?" │
│                                  │
│  [Yes, I paid]  [No, cancel]     │
└──────────┬───────────────────────┘
           │ Yes
           ▼
    Balance updated
    Notification sent to Meera
    → Success screen / back to group
```

---

### Notification Deep-Links

| Notification Type | Tapped → Navigate To |
|---|---|
| expense_added | `/home/group/:gid/expense/:eid` |
| settlement_initiated | `/settle/:sid` |
| settlement_confirmed | `/settle/:sid` |
| payment_reminder | `/settle` (overview) |
| group_invite | `/join/:token` |

---

### Join via Link Flow

```
User taps: https://splitly.app/join/abc123
           (or QR code scan)
        │
        ▼
App installed?
        │
   YES ─┼─ /join/abc123 (deep-link intent)
        │
   NO ──┼─ PWA browser: web.splitly.app/join/abc123
        │
        ▼
┌──────────────────────────────────┐
│ /join/:token                     │
│                                  │
│  "Meera invited you to           │
│   Goa Trip 2026"                │
│                                  │
│  Members: 6  Created: Jun 2026   │
│                                  │
│  Logged in?                      │
│  YES → [Join Group]             │
│  NO  → [Sign in to join]        │
└──────────────────────────────────┘
        │
        ▼
   Joined → /home/group/:id
```

---

## 3. Bottom Navigation Bar

```
┌──────────────────────────────────────────────┐
│  [🏠 Home] [📋 Activity] [+] [💸 Settle] [👤]│
│     0           1        2       3         4  │
└──────────────────────────────────────────────┘
```

| Tab | Icon | Label | Route |
|---|---|---|---|
| 0 | 🏠 | Home | `/home` |
| 1 | 📋 | Activity | `/activity` |
| 2 | ➕ | Add | Modal (no route) |
| 3 | 💸 | Settle | `/settle` |
| 4 | 👤 | Profile | `/profile` |

Tab 2 (Add) is a FAB-style centre button that opens a bottom sheet — it has no persistent route.

---

## 4. GoRouter Configuration Sketch

```dart
final router = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final isAuth = ref.read(authProvider).isAuthenticated;
    final isOnboarded = ref.read(authProvider).isOnboarded;
    if (!isAuth && !state.uri.path.startsWith('/onboarding'))
      return '/onboarding/phone';
    if (isAuth && !isOnboarded && !state.uri.path.startsWith('/onboarding'))
      return '/onboarding/profile';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: ...),
    GoRoute(path: '/onboarding/phone', builder: ...),
    GoRoute(path: '/onboarding/otp', builder: ...),
    GoRoute(path: '/onboarding/profile', builder: ...),
    GoRoute(path: '/onboarding/vpa', builder: ...),
    GoRoute(path: '/join/:token', builder: ...),
    ShellRoute(
      builder: (ctx, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: ...,
          routes: [
            GoRoute(path: 'group/:id', builder: ..., routes: [
              GoRoute(path: 'expense/:eid', builder: ...),
              GoRoute(path: 'settlements', builder: ...),
              GoRoute(path: 'members', builder: ...),
              GoRoute(path: 'settings', builder: ...),
            ]),
          ],
        ),
        GoRoute(path: '/activity', builder: ...),
        GoRoute(path: '/settle', builder: ..., routes: [
          GoRoute(path: ':sid', builder: ...),
        ]),
        GoRoute(path: '/profile', builder: ..., routes: [
          GoRoute(path: 'edit', builder: ...),
          GoRoute(path: 'vpa', builder: ...),
          GoRoute(path: 'notifications', builder: ...),
          GoRoute(path: 'export', builder: ...),
          GoRoute(path: 'danger', builder: ...),
        ]),
      ],
    ),
  ],
);
```

---

## 5. Transition Styles

| Transition Type | Used For |
|---|---|
| Fade | Splash → Onboarding / Home |
| Slide right | Pushing to sub-screens (group detail, expense detail) |
| Slide up | Bottom sheets (Add expense, Settlement) |
| Fade scale | Modal dialogs (confirmation dialogs) |
| None | Tab switches (instant) |

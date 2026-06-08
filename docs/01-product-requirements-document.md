# Product Requirements Document — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Status:** Draft  

---

## 1. Executive Summary

Splitly is an India-first mobile-and-web expense-sharing application that solves the friction of splitting bills among flatmates, roommates, travel groups, and shared households. Its primary differentiator is **one-tap UPI settlement** — users settle debts without leaving the app. Its secondary differentiator is **smart expense detection via OCR receipt scanning**, which eliminates manual data entry.

---

## 2. Problem Statement

### 2.1 Core Pain Points

| Pain Point | Current Workaround | Why It Fails |
|---|---|---|
| Tracking shared expenses is manual | WhatsApp message threads | No accountability, entries get lost |
| Settling dues requires switching apps | Open UPI app, enter VPA, enter amount | Context-switch friction; errors in amounts |
| Splitting restaurant bills is tedious | Manual calculator | Slow, error-prone, socially awkward |
| No record of who paid what | Spreadsheets | Unsyncronised, no real-time updates |
| Foreign friends can't use global apps | Splitwise | INR-first, UPI-native workflow missing |

### 2.2 Market Gap

Splitwise and similar global apps lack native UPI support. Google Pay / PhonePe lack group expense tracking. No single app combines both with an OCR-first entry flow optimised for Indian receipts (GST, service charge, round-off).

---

## 3. Goals and Non-Goals

### 3.1 Goals (v1.0)

- Allow users to create groups and add expenses in under 30 seconds.
- Enable one-tap UPI settlement using the user's registered VPA.
- Provide OCR scanning of Indian receipts (restaurant/grocery/utility bills).
- Maintain real-time balance summaries per group and across all groups.
- Send push and in-app notifications for new expenses, settlements, and reminders.
- Support offline-first data entry with background sync.

### 3.2 Non-Goals (v1.0)

- Multi-currency support (INR only at launch).
- Bank-level payment processing (Splitly initiates UPI deep-links; it does not hold money).
- Loan / credit features.
- Business / corporate expense management.
- iOS version (Android + Web PWA first).

---

## 4. Target Platforms

| Platform | Priority | Notes |
|---|---|---|
| Android (Flutter) | P0 | Minimum SDK 21 (Android 5.0+), target SDK 34 |
| Web (Flutter Web) | P1 | PWA, desktop-responsive |
| iOS (Flutter) | P2 | Post-v1.0 |

---

## 5. Core Features

### 5.1 Authentication & Onboarding (P0)

- Phone-number OTP login (Supabase Auth + SMS provider).
- UPI VPA registration and verification during onboarding.
- Display name + avatar setup.
- Tutorial overlay on first launch.

### 5.2 Groups (P0)

- Create / edit / archive groups.
- Invite members by phone number or shareable link.
- Group types: Flat, Trip, Household, Custom.
- Per-group currency lock (INR).
- Group avatar and cover colour.

### 5.3 Expense Management (P0)

- Add expense: title, amount, payer, split method, date, category, notes, receipt photo.
- Split methods: Equal, Exact, Percentage, Shares, Adjust (round-off aware).
- Edit / delete expense (soft-delete with audit log).
- Expense categories with icons (Food, Travel, Rent, Utilities, Entertainment, Other).
- Attach receipt image (OCR auto-fill flow).

### 5.4 OCR Receipt Scanning (P1)

- Camera capture or gallery upload.
- On-device ML Kit text recognition (primary) + cloud fallback (Google Vision API).
- Parse: total amount, items list, date, merchant name, GST, service charge.
- User confirms / edits parsed data before saving.
- Smart item-level splitting (assign items to individuals).

### 5.5 Balances & Settlements (P0)

- Real-time balance per member per group.
- Simplified debt graph (minimise transactions).
- One-tap UPI deep-link settlement (initiates payment in user's UPI app).
- Manual mark-as-settled (with optional note and proof photo).
- Settlement history with status (pending / completed / disputed).

### 5.6 Activity Feed (P0)

- Chronological feed per group and global (all groups).
- Actions: expense added, expense edited, settlement initiated, settlement confirmed.
- Reactions (👍 / 👀 / 🙏) on activity items.

### 5.7 Notifications (P0)

- Push notifications (FCM): new expense, settlement request, reminder.
- In-app notification bell with unread badge.
- Configurable quiet hours.
- Smart reminders: nudge 3 days after an outstanding balance > ₹100.

### 5.8 Dashboard / Home (P0)

- Total amount you owe (aggregate).
- Total amount owed to you (aggregate).
- Quick-add FAB.
- Recent activity preview.
- Group cards with member avatars and net balance.

### 5.9 Profile & Settings (P0)

- Edit display name, avatar, phone.
- Manage linked UPI VPAs (add / remove / set default).
- Notification preferences.
- Data export (CSV).
- Delete account (GDPR-aligned).

### 5.10 Search (P1)

- Full-text search across expenses and groups.
- Filter by date range, category, amount range, group.

---

## 6. UPI Settlement Flow (Detailed)

```
User taps "Settle ₹X with Priya"
  → App constructs UPI deep-link:
    upi://pay?pa=priya@upi&pn=Priya&am=X&cu=INR&tn=Splitly+Settlement
  → Android Intent opens user's default UPI app
  → User completes payment in UPI app
  → Returns to Splitly
  → App prompts: "Did you complete the payment?"
  → On confirm → balance updated → notification sent to Priya
  → Priya confirms receipt (optional) or auto-confirms after 48h
```

**No money transits through Splitly servers.**

---

## 7. Non-Functional Requirements

| Requirement | Target |
|---|---|
| App cold start time | < 3 seconds on mid-range Android (2 GB RAM) |
| Expense add end-to-end | < 30 seconds (manual), < 60 seconds (OCR) |
| API response time (p95) | < 500 ms |
| Offline capability | Full read + write; sync on reconnect |
| Data encryption | TLS 1.3 in transit; AES-256 at rest (Supabase RLS) |
| Crash-free sessions | > 99.5% |
| Availability (backend) | 99.9% uptime (Supabase managed) |

---

## 8. Constraints

- UPI payments are governed by NPCI guidelines; Splitly acts as a deep-link initiator only.
- Phone numbers used as primary identifiers (Indian +91 format at launch).
- SMS OTP costs must be budgeted (target < ₹0.10/OTP).
- App size < 30 MB download (use deferred assets).

---

## 9. Success Metrics

| Metric | 3-Month Target | 12-Month Target |
|---|---|---|
| MAU | 1,000 | 25,000 |
| Groups created | 2,000 | 60,000 |
| Expenses logged / month | 10,000 | 300,000 |
| UPI settlements initiated / month | 3,000 | 100,000 |
| D7 Retention | 40% | 55% |
| OCR usage rate (of expenses with receipts) | 60% | 75% |
| App Store rating | ≥ 4.3 | ≥ 4.5 |

---

## 10. Assumptions & Risks

| Assumption / Risk | Mitigation |
|---|---|
| Users have UPI apps installed | Fallback: manual mark-as-settled with bank transfer proof |
| OCR accuracy on printed receipts > 80% | Human review / confirmation step always shown |
| Supabase free tier sufficient for MVP | Monitor usage; upgrade to Pro at 500 MAU |
| SMS OTP deliverability in India | Use multiple SMS providers (Twilio + MSG91 fallback) |
| Play Store policy on financial apps | Ensure no payment processing in-app; UPI deep-link only |

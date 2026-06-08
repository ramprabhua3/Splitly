# User Stories — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Format:** `As a [persona], I want to [action] so that [benefit].`  
**Acceptance Criteria** listed per story.  

---

## Epic 1: Authentication & Onboarding

### US-101 — Phone OTP Login
**As a** new user,  
**I want to** sign up using my mobile number and OTP,  
**so that** I don't need to create or remember a password.

**Acceptance Criteria:**
- [ ] User enters Indian phone number (+91 format).
- [ ] OTP received via SMS within 30 seconds.
- [ ] OTP expires after 5 minutes and 3 attempts.
- [ ] On success, user session persists across app restarts.
- [ ] On failure (wrong OTP), clear error shown; resend available after 30s.

---

### US-102 — Profile Setup
**As a** new user,  
**I want to** set my display name and avatar during onboarding,  
**so that** my friends can identify me in groups.

**Acceptance Criteria:**
- [ ] Name field: 2–40 chars, no special chars.
- [ ] Avatar: camera capture or gallery pick, cropped to circle.
- [ ] Default avatar generated from initials if skipped.
- [ ] Skippable; can be completed later from Settings.

---

### US-103 — UPI VPA Registration
**As a** new user,  
**I want to** register my UPI VPA (e.g., arjun@ybl) during onboarding,  
**so that** others can send me money via one tap.

**Acceptance Criteria:**
- [ ] UPI VPA field validates format: `handle@provider`.
- [ ] Known providers auto-suggested (ybl, okaxis, oksbi, okhdfcbank, paytm, upi, apl).
- [ ] VPA stored; used in settlement deep-links.
- [ ] User can add / change VPA in Settings at any time.
- [ ] Skippable; app warns they cannot receive one-tap payments without it.

---

### US-104 — Returning User Login
**As a** returning user,  
**I want to** remain logged in between sessions,  
**so that** I don't have to re-authenticate every time I open the app.

**Acceptance Criteria:**
- [ ] Session persists via Supabase refresh token.
- [ ] Biometric unlock (fingerprint) offered as optional second factor.
- [ ] Session invalidated after 30 days of inactivity; re-login required.

---

## Epic 2: Group Management

### US-201 — Create a Group
**As** Meera (trip organiser),  
**I want to** create a trip group before leaving,  
**so that** everyone can start logging expenses from day one.

**Acceptance Criteria:**
- [ ] Group name: 2–50 chars.
- [ ] Group type selector: Flat / Trip / Household / Custom.
- [ ] Cover colour picker (12 preset colours).
- [ ] Optional group description.
- [ ] Creator is automatically a member.

---

### US-202 — Invite Members
**As** Meera,  
**I want to** invite friends by phone number or a shareable link,  
**so that** friends without the app can also join.

**Acceptance Criteria:**
- [ ] Search contacts by name or phone number.
- [ ] Generate a unique join link (valid 7 days).
- [ ] Join link opens app (or web PWA if not installed).
- [ ] Invited members see a pending badge until they join.
- [ ] Admin can revoke or regenerate the link.

---

### US-203 — View Group Dashboard
**As** Arjun,  
**I want to** see the overall balance for my flat group at a glance,  
**so that** I know exactly who owes what without scrolling through history.

**Acceptance Criteria:**
- [ ] Net balance per member shown as +/- amount.
- [ ] "You owe" vs "owed to you" clearly differentiated (colour + sign).
- [ ] Total group spend visible.
- [ ] Simplified debt graph shown (minimised transactions).

---

### US-204 — Archive / Leave Group
**As** a group member,  
**I want to** leave a group or archive it after all balances are settled,  
**so that** my home screen stays clean.

**Acceptance Criteria:**
- [ ] Member can leave if their net balance is ₹0.
- [ ] Warn if leaving with outstanding balance; offer to settle first.
- [ ] Admin can archive; archived groups are hidden from home but accessible via filter.
- [ ] Archived groups are read-only.

---

## Epic 3: Expense Management

### US-301 — Add a Manual Expense
**As** Arjun,  
**I want to** log an expense in under 30 seconds,  
**so that** the record is captured before I forget.

**Acceptance Criteria:**
- [ ] Required fields: title, amount (INR), payer, group.
- [ ] Optional: date (default today), category, notes, receipt photo.
- [ ] Default split: equal among all members.
- [ ] Expense saved and reflected in balances immediately.
- [ ] Success toast shown with undo option (5 seconds).

---

### US-302 — Choose Split Method
**As** Meera,  
**I want to** choose how an expense is split (equal, exact, percentage, shares),  
**so that** complex splits (e.g., Rohan ate less) are reflected accurately.

**Acceptance Criteria:**
- [ ] Split methods available: Equal, Exact Amounts, Percentage, Shares.
- [ ] Real-time validation: split totals must equal expense amount.
- [ ] Round-off difference (≤ ₹1) auto-assigned to payer or first member.
- [ ] Split preview shown before saving.

---

### US-303 — Edit / Delete an Expense
**As** a group member,  
**I want to** edit or delete an expense I added,  
**so that** mistakes can be corrected.

**Acceptance Criteria:**
- [ ] Any group member can edit expenses in their group.
- [ ] Edit history logged (who changed what, when).
- [ ] Delete is soft: expense marked deleted, not purged (recoverable by admin within 30 days).
- [ ] Notification sent to affected members on edit/delete.

---

### US-304 — View Expense Detail
**As** Rohan,  
**I want to** tap on an expense to see exactly what I owe and why,  
**so that** I understand the calculation.

**Acceptance Criteria:**
- [ ] Shows: payer, total amount, split breakdown per person, date, category, notes.
- [ ] Receipt image viewable full-screen.
- [ ] Reactions available on expense detail.
- [ ] Edit and delete actions accessible (with permission check).

---

## Epic 4: OCR Receipt Scanning

### US-401 — Scan a Receipt
**As** Meera,  
**I want to** photograph a restaurant bill,  
**so that** the amount and merchant name are auto-filled without typing.

**Acceptance Criteria:**
- [ ] Camera opens with receipt-optimised framing guide.
- [ ] ML Kit extracts: total amount, merchant name, date, line items (best-effort).
- [ ] Extracted data shown in editable form; user must confirm.
- [ ] If OCR confidence < 70%, flag for manual review (fields highlighted).
- [ ] Processing completes in < 3 seconds on device.

---

### US-402 — Item-Level Splitting
**As** Meera,  
**I want to** assign specific bill items to specific people,  
**so that** I don't have to pay for Rohan's beer.

**Acceptance Criteria:**
- [ ] OCR-extracted item list shown with amount per item.
- [ ] Each item assignable to one or more members.
- [ ] Items split equally among assigned members.
- [ ] Unassigned items auto-split equally among all.
- [ ] Final per-person amounts calculated and shown before saving.

---

## Epic 5: Settlements

### US-501 — Initiate One-Tap UPI Settlement
**As** Rohan,  
**I want to** pay what I owe with one tap,  
**so that** I don't have to open PhonePe, find Arjun's UPI ID, and type the amount.

**Acceptance Criteria:**
- [ ] "Settle" button shows amount and payee name.
- [ ] Tapping opens UPI deep-link in user's default UPI app.
- [ ] Amount and VPA pre-filled; user only approves.
- [ ] On return to Splitly: prompt "Did you complete the payment?"
- [ ] On "Yes": balance updated, notification sent to payee.
- [ ] Deep-link uses format: `upi://pay?pa=VPA&pn=NAME&am=AMOUNT&cu=INR&tn=SPLITLY_REF`.

---

### US-502 — Confirm Receipt of Payment
**As** Arjun,  
**I want to** confirm when I've received a settlement payment,  
**so that** the balance is marked as cleared on both sides.

**Acceptance Criteria:**
- [ ] Push notification on settlement initiation: "Rohan says he paid you ₹850".
- [ ] Confirm / Dispute options available.
- [ ] Auto-confirm after 48 hours of no response.
- [ ] On dispute: balance reverted; dispute flag shown; both parties notified.

---

### US-503 — Manual Settlement (Non-UPI)
**As** Priya,  
**I want to** mark a debt as settled even if payment was done via cash or bank transfer,  
**so that** the record is accurate regardless of payment method.

**Acceptance Criteria:**
- [ ] "Settle manually" option with note field and optional proof photo.
- [ ] Settlement recorded with method = "Manual".
- [ ] Same confirmation flow as UPI settlement.

---

### US-504 — View Settlement History
**As** Arjun,  
**I want to** see a history of all settlements in a group,  
**so that** I can verify who paid what and when.

**Acceptance Criteria:**
- [ ] Settlement history tab in group view.
- [ ] Each entry: date, payer, payee, amount, method, status.
- [ ] Filterable by status (pending / confirmed / disputed).
- [ ] Export settlements as CSV.

---

## Epic 6: Activity Feed & Notifications

### US-601 — Global Activity Feed
**As** Arjun,  
**I want to** see a feed of all recent activity across my groups,  
**so that** I don't miss any expenses added by my flatmates.

**Acceptance Criteria:**
- [ ] Chronological feed (newest first).
- [ ] Each item shows: action type, actor, group, amount (if applicable), time.
- [ ] Filterable by group.
- [ ] Infinite scroll / pagination (page size 20).

---

### US-602 — Push Notification for New Expense
**As** Rohan,  
**I want to** get a push notification when someone adds an expense I'm part of,  
**so that** I know without opening the app.

**Acceptance Criteria:**
- [ ] FCM notification delivered within 1 minute of expense creation.
- [ ] Notification body: "[Name] added [Title] ₹[Amount] — your share ₹[Share]".
- [ ] Tapping notification deep-links to the expense detail.
- [ ] Notification preference can be muted per group.

---

### US-603 — Smart Payment Reminder
**As** Meera,  
**I want** Splitly to remind group members about outstanding balances,  
**so that** I don't have to chase them manually.

**Acceptance Criteria:**
- [ ] Automated reminder if balance > ₹100 for > 3 days.
- [ ] Notification: "You owe Meera ₹1,200 — settle now".
- [ ] User can snooze reminder for 3 days.
- [ ] Admin can manually trigger a reminder blast.
- [ ] Reminder respects quiet hours (22:00–08:00 IST).

---

## Epic 7: Profile & Settings

### US-701 — Manage UPI VPAs
**As** Arjun,  
**I want to** add multiple UPI VPAs and set a default,  
**so that** friends can pay me on whichever handle I prefer.

**Acceptance Criteria:**
- [ ] Add up to 5 VPAs.
- [ ] Set / change default VPA.
- [ ] Delete a VPA (warns if active settlements reference it).

---

### US-702 — Export Data
**As** Priya,  
**I want to** export my expense history as CSV,  
**so that** I can use it for tax records or share with family.

**Acceptance Criteria:**
- [ ] Export scope: all groups / single group.
- [ ] Date range picker.
- [ ] Exported fields: date, group, title, category, total, my share, payer, settlement status.
- [ ] File delivered via share sheet or saved to Downloads.

---

### US-703 — Delete Account
**As** a user,  
**I want to** permanently delete my account and data,  
**so that** my personal information is removed.

**Acceptance Criteria:**
- [ ] Accessible from Settings → Danger Zone.
- [ ] Warning: if you are the only admin of a group, you must transfer ownership first.
- [ ] 30-day soft-delete grace period (reactivatable via login).
- [ ] After 30 days: personal data purged; expense records anonymised.

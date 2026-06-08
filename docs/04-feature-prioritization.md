# Feature Prioritization — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Framework:** MoSCoW + RICE scoring  

---

## 1. MoSCoW Classification

### Must Have (v1.0 — MVP)

| ID | Feature | Justification |
|---|---|---|
| F-01 | Phone OTP authentication | Identity without passwords; India standard |
| F-02 | UPI VPA registration | Enables core settlement USP |
| F-03 | Create / join group | Core product loop |
| F-04 | Add expense (manual, equal split) | Minimum viable expense tracking |
| F-05 | Multiple split methods | Without this, most real-world use cases fail |
| F-06 | Real-time balance calculation | Primary value display |
| F-07 | One-tap UPI deep-link settlement | Primary USP — without this, we are Splitwise clone |
| F-08 | Manual settlement (cash/bank) | Fallback for users without UPI |
| F-09 | Push notifications (expense added, settlement) | Engagement and trust loop |
| F-10 | Activity feed per group | Transparency; reduces disputes |
| F-11 | Home dashboard (owe / owed) | First thing users check |
| F-12 | Invite by phone + shareable link | Adoption without both parties having app |
| F-13 | Offline-first data entry with sync | Reliability on Indian networks |

---

### Should Have (v1.1)

| ID | Feature | Justification |
|---|---|---|
| F-14 | OCR receipt scanning (basic) | Secondary USP; reduces friction significantly |
| F-15 | Settlement confirmation / dispute flow | Prevents balance disagreements |
| F-16 | Expense categories with icons | Sorting, analytics, user delight |
| F-17 | Smart payment reminders | Reduces chasing; drives settlement rate |
| F-18 | Receipt image attachment (non-OCR) | Evidence for expense disputes |
| F-19 | Edit / delete expense | Basic data correctness |
| F-20 | Group archive | Cleanliness for frequent trip users |
| F-21 | Reactions on activity items | Social engagement; low dev cost |

---

### Could Have (v1.2+)

| ID | Feature | Justification |
|---|---|---|
| F-22 | Item-level OCR splitting | Power users; high delight but complex |
| F-23 | Full-text search across expenses | Useful but not critical for MVP |
| F-24 | CSV export | Compliance / power users (Priya persona) |
| F-25 | Dark mode | Developer expectation; moderate effort |
| F-26 | Multiple UPI VPA management | Edge case; most users have one |
| F-27 | Recurring expense templates | Flatmate use case (monthly rent) |
| F-28 | Simplified debt optimisation toggle | Nice-to-have display optimisation |
| F-29 | Group-level quiet hours | Fine-grained notification control |

---

### Won't Have (v1.x)

| ID | Feature | Reason |
|---|---|---|
| F-30 | In-app payment processing | NPCI / RBI licensing required |
| F-31 | Multi-currency support | Complexity; INR-only at launch |
| F-32 | iOS app | Android-first; post MVP |
| F-33 | Business / team expense management | Different product persona |
| F-34 | AI expense categorisation | Post MVP; needs data corpus |
| F-35 | Lending / credit scoring | Regulatory complexity |

---

## 2. RICE Scoring

**RICE = (Reach × Impact × Confidence) / Effort**  
- Reach: estimated users/month affected (out of 1,000 MAU target)  
- Impact: 0.25 / 0.5 / 1 / 2 / 3  
- Confidence: 50% / 80% / 100%  
- Effort: person-weeks  

| Feature | Reach | Impact | Confidence | Effort | RICE Score | Priority |
|---|---|---|---|---|---|---|
| F-07 One-tap UPI settlement | 800 | 3 | 100% | 2 | 1,200 | 1 |
| F-04 Add expense (manual) | 1,000 | 2 | 100% | 1 | 2,000 | 2 |
| F-03 Create / join group | 1,000 | 2 | 100% | 1 | 2,000 | 2 |
| F-01 Phone OTP auth | 1,000 | 3 | 100% | 1.5 | 2,000 | 2 |
| F-06 Real-time balances | 1,000 | 2 | 100% | 1 | 2,000 | 2 |
| F-09 Push notifications | 900 | 2 | 80% | 1 | 1,440 | 3 |
| F-05 Multiple split methods | 700 | 2 | 100% | 2 | 700 | 4 |
| F-14 OCR receipt scanning | 500 | 3 | 80% | 4 | 300 | 5 |
| F-17 Smart reminders | 600 | 2 | 80% | 1.5 | 640 | 5 |
| F-19 Edit / delete expense | 800 | 1 | 100% | 0.5 | 1,600 | 3 |
| F-22 Item-level OCR split | 300 | 3 | 60% | 5 | 108 | 8 |
| F-24 CSV export | 200 | 1 | 100% | 1 | 200 | 7 |

---

## 3. Phased Delivery Plan

### Phase 1 — Foundation (Weeks 1–6)

**Theme:** Core loop works end-to-end.

- Auth (OTP login, profile, VPA setup)
- Group CRUD
- Expense add (equal split)
- Balance calculation
- One-tap UPI settlement
- Basic push notifications
- Home dashboard

**Exit criteria:** Internal team can create a group, add 5 expenses, and settle balances using UPI.

---

### Phase 2 — Polish & Should-Haves (Weeks 7–10)

**Theme:** Real-world usability.

- Multiple split methods (exact, percentage, shares)
- Expense edit / delete with audit
- Activity feed (per group + global)
- Settlement confirmation / dispute flow
- Receipt image attachment
- Smart payment reminders
- Expense categories

**Exit criteria:** Beta testers (50 users) use it for 2 weeks without filing critical bugs.

---

### Phase 3 — Differentiation (Weeks 11–14)

**Theme:** Ship the OCR USP.

- OCR receipt scanning (on-device ML Kit)
- Item-level splitting (OCR-derived)
- Full-text expense search
- Group archive / leave
- Dark mode
- CSV export

**Exit criteria:** OCR used in >30% of expenses with receipt photos by beta cohort.

---

### Phase 4 — Scale & Retention (Weeks 15–18)

**Theme:** Engagement and virality.

- Recurring expense templates
- Multi-VPA management
- Simplified debt optimisation display
- Referral / invite incentives
- Analytics dashboard (admin)
- Web PWA release

**Exit criteria:** D7 retention ≥ 40%; Play Store rating ≥ 4.0.

---

## 4. Dependency Map

```
Auth (F-01, F-02)
    └── Groups (F-03, F-12)
            └── Expenses (F-04, F-05, F-19)
                    └── Balances (F-06)
                            └── UPI Settlement (F-07, F-08, F-15)
                                    └── Notifications (F-09, F-17)
                                            └── Activity Feed (F-10)

OCR (F-14) ──→ Item Split (F-22)
Expenses ──→ Search (F-23)
Expenses ──→ Export (F-24)
```

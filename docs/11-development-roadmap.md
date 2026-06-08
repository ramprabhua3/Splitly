# Development Roadmap — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Team Assumption:** 2 Flutter developers, 1 backend/Supabase engineer, 1 designer (part-time)  
**Sprint Cadence:** 1 week sprints  

---

## 1. Tech Stack

| Layer | Technology | Rationale |
|---|---|---|
| Mobile | Flutter 3.x (Dart) | Cross-platform; single codebase for Android + Web |
| State Management | Riverpod 2.x | Compile-safe, testable, async-first |
| Routing | GoRouter | Deep-link support, nested navigation |
| Local Storage | Hive 2.x | Lightweight, offline-first, Dart-native |
| Backend | Supabase | Auth + DB + Storage + Realtime + Edge Functions in one |
| Database | PostgreSQL 15 (Supabase) | ACID, RLS, full-text search |
| Edge Functions | Deno (Supabase) | Co-located with DB; serverless |
| Push Notifications | Firebase Cloud Messaging (FCM) | Android standard |
| OCR (on-device) | google_mlkit_text_recognition | Free, fast, offline |
| OCR (cloud fallback) | Google Cloud Vision API | Higher accuracy for complex receipts |
| HTTP Client | Supabase Flutter SDK + Dio | SDK for Supabase; Dio for custom calls |
| Analytics | PostHog (self-hosted) | Privacy-first; India data residency |
| Crash Reporting | Firebase Crashlytics | Industry standard; free tier |
| CI/CD | GitHub Actions + Fastlane | Automated builds and Play Store deploys |

---

## 2. Development Phases

### Phase 1 — Foundation (Weeks 1–6)

**Goal:** Core loop works end-to-end on Android.

---

#### Week 1 — Project Setup & Auth

| Task | Owner | Effort |
|---|---|---|
| Initialize Flutter project (clean arch folder structure) | Dev 1 | 0.5d |
| Configure Supabase project (Auth, DB, Storage) | Backend | 1d |
| Apply PostgreSQL schema (users, groups, expenses, settlements) | Backend | 1d |
| Implement RLS policies for all tables | Backend | 1d |
| Phone OTP auth flow (screens + Supabase integration) | Dev 1 | 2d |
| Riverpod auth provider + session persistence | Dev 1 | 1d |
| GoRouter setup with auth guard | Dev 2 | 1d |
| Design tokens + ThemeData (Nunito, colors, components) | Designer | 2d |

**Deliverable:** App opens → OTP login → lands on empty home screen.

---

#### Week 2 — Profile & Group Creation

| Task | Owner | Effort |
|---|---|---|
| Onboarding screens (profile + VPA) | Dev 1 | 2d |
| User profile CRUD (Supabase REST) | Dev 1 | 1d |
| Avatar upload to Supabase Storage | Dev 1 | 1d |
| Group creation screen + API | Dev 2 | 2d |
| Group list on home screen | Dev 2 | 1d |
| Invite by phone + shareable link generation | Backend | 2d |
| Join via link flow (deep-link intent) | Dev 2 | 1d |

**Deliverable:** Can create a group and invite members via link.

---

#### Week 3 — Expense Entry (Equal Split)

| Task | Owner | Effort |
|---|---|---|
| Add expense screen (manual, equal split only) | Dev 1 | 3d |
| `add-expense` Edge Function (atomic insert + split calc) | Backend | 2d |
| Expense list in group (PostgREST query) | Dev 2 | 2d |
| Expense detail screen | Dev 2 | 1d |
| Real-time balance calculation (view + trigger) | Backend | 1d |
| Balance display in group detail | Dev 1 | 1d |

**Deliverable:** Can add an expense split equally and see balances update.

---

#### Week 4 — UPI Settlement

| Task | Owner | Effort |
|---|---|---|
| `initiate-settlement` Edge Function | Backend | 2d |
| Settlement bottom sheet UI (UPI + manual) | Dev 1 | 2d |
| Android UPI Intent launcher | Dev 2 | 1d |
| Post-payment confirmation dialog | Dev 1 | 1d |
| `confirm-settlement` Edge Function | Backend | 1d |
| Settlement list in group | Dev 2 | 1d |
| `auto-confirm-settlements` cron Edge Function | Backend | 1d |

**Deliverable:** Full UPI settlement flow works on real Android device.

---

#### Week 5 — Push Notifications

| Task | Owner | Effort |
|---|---|---|
| Firebase project setup + FCM integration | Dev 2 | 1d |
| `push_tokens` table + registration Edge Function | Backend | 1d |
| FCM send logic in Edge Functions (add-expense, settlement) | Backend | 2d |
| `flutter_local_notifications` integration | Dev 2 | 1d |
| Notification deep-link routing (GoRouter) | Dev 2 | 1d |
| In-app notification bell + list screen | Dev 1 | 2d |

**Deliverable:** Push notifications received for expenses and settlements.

---

#### Week 6 — Home Dashboard + Offline Support

| Task | Owner | Effort |
|---|---|---|
| Home dashboard (owe / owed summary, group cards) | Dev 1 | 2d |
| Activity feed (per group) | Dev 2 | 2d |
| Hive local cache setup (offline read) | Dev 1 | 1d |
| Offline write queue (expenses) | Dev 1 | 2d |
| Sync queue on network restore | Dev 1 | 1d |
| Phase 1 QA pass + bug fixes | All | 2d |

**Deliverable:** Phase 1 complete. Internal team can use app for 1 week.

---

### Phase 2 — Polish & Should-Haves (Weeks 7–10)

**Goal:** Real-world usability. Beta release.

---

#### Week 7 — Multiple Split Methods

| Task | Owner | Effort |
|---|---|---|
| Split method selector component | Designer + Dev 1 | 1d |
| Exact amount split UI + validation | Dev 1 | 2d |
| Percentage split UI + validation | Dev 1 | 1d |
| Shares split UI + validation | Dev 1 | 1d |
| Round-off handling (assign to payer) | Dev 1 | 0.5d |
| Update `add-expense` Edge Function for all methods | Backend | 1d |
| Split preview screen | Dev 2 | 1d |

---

#### Week 8 — Expense Edit, Delete & Categories

| Task | Owner | Effort |
|---|---|---|
| Edit expense screen (pre-filled form) | Dev 1 | 2d |
| `update-expense` Edge Function + audit log | Backend | 2d |
| Soft delete expense | Dev 2 | 1d |
| Expense categories UI (icon grid picker) | Dev 2 | 1d |
| Category filter in expense list | Dev 2 | 1d |
| Receipt image attachment (camera + gallery) | Dev 1 | 2d |

---

#### Week 9 — Settlement Enhancements & Reminders

| Task | Owner | Effort |
|---|---|---|
| Settlement dispute flow (UI + Edge Function) | Dev 1 | 2d |
| Settlement confirmation notification to payer | Backend | 1d |
| Smart payment reminders cron Edge Function | Backend | 2d |
| Reminder snooze preference (3 days) | Dev 2 | 1d |
| Simplified debt graph calculation + display | Dev 2 | 2d |
| Admin: manual reminder blast | Dev 1 | 1d |

---

#### Week 10 — Group Management + Beta Prep

| Task | Owner | Effort |
|---|---|---|
| Group settings screen (rename, colour, archive) | Dev 1 | 2d |
| Member management (role change, remove) | Dev 2 | 2d |
| Reactions on activity items | Dev 2 | 1d |
| Notification preferences screen | Dev 1 | 1d |
| TestFlight-equivalent: Play Store internal track | Dev 2 | 1d |
| Phase 2 QA + 50-user beta recruitment | All | 2d |

**Deliverable:** Beta release to 50 users. Monitor for 2 weeks.

---

### Phase 3 — Differentiation (Weeks 11–14)

**Goal:** Ship OCR USP. Stabilise based on beta feedback.

---

#### Week 11 — OCR Integration

| Task | Owner | Effort |
|---|---|---|
| `google_mlkit_text_recognition` integration | Dev 1 | 2d |
| Camera capture screen (receipt framing guide) | Dev 2 | 1d |
| OCR parser (amount, merchant, date extraction) | Dev 1 | 2d |
| OCR review / confirmation screen | Dev 1 | 2d |
| Cloud fallback Edge Function (Google Vision API) | Backend | 2d |
| Confidence threshold handling + error states | Dev 1 | 1d |

---

#### Week 12 — Item-Level Splitting

| Task | Owner | Effort |
|---|---|---|
| OCR line item parser | Dev 1 | 2d |
| Item-level split assignment UI | Dev 2 | 3d |
| `expense_items` + `expense_item_splits` DB tables | Backend | 1d |
| Save item splits to DB | Backend | 1d |
| Item split view in expense detail | Dev 2 | 1d |

---

#### Week 13 — Search, Archive & Dark Mode

| Task | Owner | Effort |
|---|---|---|
| Full-text search Edge Function (PostgreSQL ts_vector) | Backend | 2d |
| Search screen UI (filters + results) | Dev 1 | 2d |
| Group archive / restore | Dev 2 | 1d |
| Dark mode (ThemeData.dark + all overrides) | Dev 2 | 2d |
| CSV export Edge Function | Backend | 1d |
| Export screen UI + share sheet | Dev 1 | 1d |

---

#### Week 14 — Stabilisation & Play Store Release

| Task | Owner | Effort |
|---|---|---|
| Performance profiling (DevTools) | Dev 1 | 1d |
| App size optimisation (deferred components) | Dev 2 | 1d |
| Crashlytics + analytics integration | Dev 2 | 1d |
| Privacy policy + ToS pages | All | 1d |
| Play Store listing (screenshots, description) | Designer | 2d |
| Phase 3 QA + store submission | All | 2d |

**Deliverable:** Production release on Google Play Store.

---

### Phase 4 — Scale & Retention (Weeks 15–18)

**Goal:** Drive engagement, web release, retention features.

---

#### Week 15 — Recurring Expenses

| Task | Owner | Effort |
|---|---|---|
| Recurring expense template data model | Backend | 1d |
| Recurrence rule UI (daily/weekly/monthly) | Dev 1 | 2d |
| Cron Edge Function to instantiate recurring expenses | Backend | 2d |
| Manage / pause / delete templates screen | Dev 1 | 2d |

---

#### Week 16 — Web PWA

| Task | Owner | Effort |
|---|---|---|
| Flutter Web build configuration | Dev 2 | 1d |
| Responsive layout adjustments (tablet/desktop) | Dev 2 | 3d |
| PWA manifest + service worker | Dev 2 | 1d |
| Web UPI flow (show QR / copy link fallback) | Dev 1 | 2d |
| Deploy to Vercel / Netlify | Backend | 1d |

---

#### Week 17 — Referral & Virality

| Task | Owner | Effort |
|---|---|---|
| Referral link generation | Backend | 1d |
| "Invite friends" screen + share sheet | Dev 1 | 1d |
| Referral tracking (who invited whom) | Backend | 1d |
| Analytics dashboard for admin | Dev 2 | 2d |
| PostHog event tracking across all key flows | Dev 2 | 2d |

---

#### Week 18 — Retention & Roadmap Review

| Task | Owner | Effort |
|---|---|---|
| Multi-VPA management screen | Dev 1 | 1d |
| In-app feedback / rating prompt | Dev 2 | 1d |
| User interviews (10 users) | PM | — |
| Phase 4 QA + hotfix release | All | 2d |
| Roadmap review for v2.0 | All | 1d |

---

## 3. Key Milestones

| Milestone | Target Date | Success Criteria |
|---|---|---|
| M1: Internal Alpha | Week 6 | Core team uses app for real expenses |
| M2: Closed Beta (50 users) | Week 10 | 50 users active for 2 weeks |
| M3: Play Store Release | Week 14 | Live on Play Store, rating ≥ 4.0 |
| M4: 1,000 MAU | Week 20 | Organic growth via sharing |
| M5: Web PWA Launch | Week 16 | PWA live; 10% of users use web |
| M6: 25,000 MAU | Month 12 | Retention + virality loops working |

---

## 4. Dependency & Risk Tracker

| Risk | Probability | Impact | Mitigation |
|---|---|---|---|
| OCR accuracy < 80% on Indian receipts | Medium | High | Ship with manual fallback always visible; tune parser iteratively |
| UPI deep-link rejected by Play Store policy | Low | Critical | Research NPCI guidelines early (Week 1); prepare policy response |
| Supabase free tier limits hit | Medium | Medium | Monitor usage weekly; upgrade at 500 MAU |
| FCM delivery issues in India | Low | Medium | Retry logic in Edge Functions; fallback SMS notification |
| Beta users don't adopt OCR | Medium | Medium | UX simplification; in-app tutorial |
| Android Intent fragmentation (UPI apps) | Medium | High | Test on top 10 UPI apps; graceful fallback message |

---

## 5. Definition of Done

A feature is "done" when:

- [ ] Code reviewed by at least 1 other developer
- [ ] Unit tests written for domain / use case logic
- [ ] Widget tests written for critical UI components
- [ ] Integration test for the happy path
- [ ] RLS policies verified (attempt access as non-member → 403)
- [ ] Tested on low-end device (2 GB RAM, Android 10)
- [ ] Dark mode verified
- [ ] Offline behaviour verified (airplane mode test)
- [ ] Accessibility: screen reader test on key screens
- [ ] No open P0 or P1 bugs

---

## 6. Flutter Package Manifest

```yaml
# pubspec.yaml — planned dependencies

dependencies:
  flutter:
    sdk: flutter
  
  # Supabase
  supabase_flutter: ^2.x
  
  # State management
  flutter_riverpod: ^2.x
  riverpod_annotation: ^2.x
  
  # Navigation
  go_router: ^13.x
  
  # Local storage
  hive_flutter: ^1.x
  
  # HTTP
  dio: ^5.x
  
  # Push notifications
  firebase_core: ^3.x
  firebase_messaging: ^15.x
  flutter_local_notifications: ^17.x
  
  # OCR
  google_mlkit_text_recognition: ^0.13.x
  
  # Image
  image_picker: ^1.x
  cached_network_image: ^3.x
  
  # UPI
  url_launcher: ^6.x         # UPI deep-link intent
  
  # Biometric
  local_auth: ^2.x
  
  # UI
  google_fonts: ^6.x
  flutter_animate: ^4.x
  lottie: ^3.x               # Empty state animations
  shimmer: ^3.x
  
  # Utils
  intl: ^0.19.x              # Currency + date formatting
  connectivity_plus: ^6.x
  path_provider: ^2.x
  share_plus: ^9.x
  
  # Analytics & monitoring
  posthog_flutter: ^4.x
  firebase_crashlytics: ^4.x

dev_dependencies:
  flutter_test:
    sdk: flutter
  riverpod_generator: ^2.x
  build_runner: ^2.x
  mocktail: ^1.x
  integration_test:
    sdk: flutter
```

---

## 7. CI/CD Pipeline

```yaml
# .github/workflows/ci.yml (outline)

on: [push, pull_request]

jobs:
  test:
    - flutter analyze
    - flutter test --coverage
    - Upload coverage to Codecov

  build-android:
    - flutter build apk --release
    - Sign with keystore
    
  deploy-play-store:
    on: push to main
    - flutter build appbundle --release
    - fastlane supply (internal track)
    - Promote to production after manual approval

  supabase-migrations:
    - supabase db diff → apply migration
    - Run RLS policy tests (pg_tap)
```

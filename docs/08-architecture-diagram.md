# Architecture Diagram — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  

---

## 1. High-Level System Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         CLIENT LAYER                                │
│                                                                     │
│  ┌─────────────────────┐        ┌─────────────────────────────┐    │
│  │  Flutter Android App │        │   Flutter Web App (PWA)     │    │
│  │                     │        │                             │    │
│  │  ┌───────────────┐  │        │  ┌───────────────────────┐  │    │
│  │  │  Presentation │  │        │  │   Presentation Layer  │  │    │
│  │  │  (Riverpod)   │  │        │  │   (Riverpod)          │  │    │
│  │  └───────┬───────┘  │        │  └──────────┬────────────┘  │    │
│  │          │          │        │             │               │    │
│  │  ┌───────▼───────┐  │        │  ┌──────────▼────────────┐  │    │
│  │  │  Domain Layer │  │        │  │    Domain Layer        │  │    │
│  │  │  (Use Cases)  │  │        │  │    (Use Cases)         │  │    │
│  │  └───────┬───────┘  │        │  └──────────┬────────────┘  │    │
│  │          │          │        │             │               │    │
│  │  ┌───────▼───────┐  │        │  ┌──────────▼────────────┐  │    │
│  │  │  Data Layer   │  │        │  │    Data Layer          │  │    │
│  │  │ (Repositories)│  │        │  │  (Repositories)        │  │    │
│  │  └───────┬───────┘  │        │  └──────────┬────────────┘  │    │
│  │          │          │        │             │               │    │
│  │  ┌───────▼───────┐  │        │  ┌──────────▼────────────┐  │    │
│  │  │  Local Store  │  │        │  │  Local Store (Hive)   │  │    │
│  │  │ (Hive / Drift)│  │        │  └───────────────────────┘  │    │
│  │  └───────────────┘  │        └─────────────────────────────┘    │
│  │                     │                                           │
│  │  ┌───────────────┐  │                                           │
│  │  │  ML Kit OCR   │  │        (On-device, no network needed)     │
│  │  └───────────────┘  │                                           │
│  └─────────────────────┘                                           │
└───────────────────────────────┬─────────────────────────────────────┘
                                │ HTTPS / WebSocket (TLS 1.3)
                                │
┌───────────────────────────────▼─────────────────────────────────────┐
│                        SUPABASE PLATFORM                            │
│                                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────────┐  │
│  │  Auth        │  │  PostgREST   │  │   Realtime (WebSocket)   │  │
│  │  (Phone OTP) │  │  (REST API)  │  │   - expenses             │  │
│  │              │  │              │  │   - settlements          │  │
│  └──────┬───────┘  └──────┬───────┘  │   - notifications        │  │
│         │                 │          └──────────────────────────┘  │
│         └────────┬────────┘                                        │
│                  │                                                  │
│         ┌────────▼────────┐         ┌────────────────────────────┐ │
│         │  PostgreSQL 15  │         │   Edge Functions (Deno)    │ │
│         │  (with RLS)     │◄────────│   - add-expense            │ │
│         │                 │         │   - initiate-settlement    │ │
│         │  Tables:        │         │   - confirm-settlement     │ │
│         │  users          │         │   - ocr-process-receipt    │ │
│         │  groups         │         │   - send-reminders         │ │
│         │  expenses       │         │   - auto-confirm           │ │
│         │  settlements    │         │   - register-push-token    │ │
│         │  activity_logs  │         │   - export-csv             │ │
│         │  notifications  │         └────────────┬───────────────┘ │
│         └─────────────────┘                      │                 │
│                                                  │                 │
│         ┌─────────────────┐         ┌────────────▼───────────────┐ │
│         │  Storage        │         │   External Services        │ │
│         │  - avatars      │         │   - Twilio (SMS OTP)       │ │
│         │  - receipts     │         │   - MSG91 (SMS fallback)   │ │
│         │  - proofs       │         │   - FCM (Push notifs)      │ │
│         └─────────────────┘         │   - Google Vision API (OCR)│ │
│                                     └────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                │ UPI Deep-Link (OS Intent)
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                 USER'S UPI APP (PhonePe / GPay / Paytm / etc.)     │
│                 Splitly never touches payment data                  │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 2. Flutter App Architecture (Clean Architecture)

```
lib/
├── core/
│   ├── constants/
│   ├── errors/               ← Failure types
│   ├── network/              ← Supabase client, interceptors
│   ├── utils/                ← Currency formatter, UPI builder
│   └── theme/
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/  ← SupabaseAuthDataSource
│   │   │   └── repositories/ ← AuthRepositoryImpl
│   │   ├── domain/
│   │   │   ├── entities/     ← User
│   │   │   ├── repositories/ ← AuthRepository (abstract)
│   │   │   └── usecases/     ← RequestOtp, VerifyOtp, Logout
│   │   └── presentation/
│   │       ├── providers/    ← Riverpod providers
│   │       ├── pages/        ← PhoneInputPage, OtpPage
│   │       └── widgets/
│   │
│   ├── groups/               ← Same structure
│   ├── expenses/             ← Same structure
│   ├── settlements/          ← Same structure
│   ├── ocr/                  ← Same structure
│   ├── activity/             ← Same structure
│   └── notifications/        ← Same structure
│
└── app/
    ├── router/               ← GoRouter configuration
    ├── providers/            ← Global providers (Supabase, theme)
    └── main.dart
```

---

## 3. State Management Architecture (Riverpod)

```
                    ┌─────────────────────┐
                    │   UI Widget Tree    │
                    └──────────┬──────────┘
                               │ ref.watch / ref.read
                    ┌──────────▼──────────┐
                    │  Riverpod Providers  │
                    │                     │
     ┌──────────────┴──────────────┐      │
     │  AsyncNotifierProvider       │      │
     │  (groups, expenses, etc.)   │      │
     └──────────────┬──────────────┘      │
                    │                     │
     ┌──────────────▼──────────────┐      │
     │  Use Case (Domain)          │      │
     └──────────────┬──────────────┘      │
                    │                     │
     ┌──────────────▼──────────────┐      │
     │  Repository (Data)          │      │
     │  ┌────────────┐ ┌─────────┐│      │
     │  │ Remote DS  │ │Local DS ││      │
     │  │(Supabase)  │ │(Hive)   ││      │
     │  └────────────┘ └─────────┘│      │
     └─────────────────────────────┘      │
                                          │
                    ┌─────────────────────▼┐
                    │  Realtime Stream     │
                    │  (Supabase WS)       │
                    │  → invalidates       │
                    │    providers         │
                    └──────────────────────┘
```

---

## 4. Offline-First Data Flow

```
User adds expense
       │
       ▼
┌──────────────────┐
│ Write to Hive    │  ← Immediate local write (optimistic)
│ (local queue)    │
└──────┬───────────┘
       │
       ▼
Is network available?
       │
      YES ──────────────────────────────────────────►  POST /add-expense
       │                                                      │
      NO                                                      │ 200 OK
       │                                                      │
       ▼                                                      ▼
Queue persisted               Remove from local queue
in Hive                       Update with server-assigned ID
       │
       ▼
Network restored
(connectivity stream)
       │
       ▼
Process queue in order
POST each pending expense
       │
       ▼
Merge server response → local cache
```

---

## 5. UPI Settlement Flow

```
User: tap "Settle ₹850 with Meera"
             │
             ▼
   ┌─────────────────────┐
   │ POST /initiate-     │
   │ settlement          │
   │ { group, payee,     │
   │   amount, method }  │
   └────────┬────────────┘
            │ 201
            │ { upi_deep_link, settlement_id }
            ▼
   ┌─────────────────────┐
   │ Launch Android      │
   │ Intent with UPI URL │
   │ upi://pay?pa=...    │
   └────────┬────────────┘
            │ User completes payment in PhonePe/GPay
            │ Returns to Splitly
            ▼
   ┌─────────────────────┐
   │ Show confirmation   │
   │ dialog:             │
   │ "Did you complete   │
   │  the payment?"      │
   └────────┬────────────┘
            │ Yes
            ▼
   ┌─────────────────────┐
   │ POST /confirm-      │
   │ settlement          │
   │ { settlement_id,    │
   │   action: confirm } │
   └────────┬────────────┘
            │ 200
            ▼
   Balances updated
   Push notification → Meera
   "Rohan says he paid you ₹850"
            │
            ▼
   Meera: confirm / dispute (48h auto-confirm)
```

---

## 6. OCR Pipeline

```
User taps "Scan Receipt"
             │
             ▼
   ┌─────────────────────┐
   │ Camera / Gallery    │
   │ (image_picker)      │
   └────────┬────────────┘
            │ image bytes
            ▼
   ┌─────────────────────┐
   │ On-device           │
   │ ML Kit OCR          │
   │ (google_mlkit_text_ │
   │  recognition)       │
   └────────┬────────────┘
            │
   confidence ≥ 70%?
      │            │
     YES           NO
      │            │
      │            ▼
      │   ┌────────────────────┐
      │   │ POST /ocr-process- │
      │   │ receipt (cloud)    │
      │   │ Google Vision API  │
      │   └────────┬───────────┘
      │            │
      └────────────┘
            │ Parsed receipt data
            ▼
   ┌─────────────────────┐
   │ Show confirmation   │
   │ form (pre-filled)   │
   │ User edits + saves  │
   └─────────────────────┘
```

---

## 7. Push Notification Architecture

```
Supabase Edge Function
  (add-expense / initiate-settlement)
             │
             ▼
   ┌─────────────────────┐
   │ Query push_tokens   │
   │ for affected users  │
   └────────┬────────────┘
            │ FCM tokens
            ▼
   ┌─────────────────────┐
   │ Firebase Cloud      │
   │ Messaging (FCM)     │
   │ HTTP v1 API         │
   └────────┬────────────┘
            │
            ▼
   Android Device
   ┌─────────────────────┐
   │ FCM SDK receives    │
   │ notification        │
   │ (flutter_local_     │
   │  notifications)     │
   └────────┬────────────┘
            │ User taps
            ▼
   Deep-link navigation
   (GoRouter)
```

---

## 8. Security Architecture

```
┌──────────────────────────────────────────────────────────┐
│  TRANSPORT SECURITY                                      │
│  • TLS 1.3 for all API calls                            │
│  • Certificate pinning on Android (production build)    │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│  AUTHENTICATION                                          │
│  • Supabase JWT (HS256, 1h expiry, refresh rotation)    │
│  • Biometric unlock (android_auth) for session resume   │
│  • OTP via SMS (5min expiry, 3 attempts)                │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│  AUTHORISATION (DATABASE)                                │
│  • PostgreSQL Row-Level Security on all tables          │
│  • Service-role key only in Edge Functions (server)     │
│  • Anon key scoped to RLS-protected operations          │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│  DATA AT REST                                            │
│  • Supabase managed AES-256 encryption                  │
│  • Local Hive boxes encrypted with AES key              │
│    stored in Android Keystore                           │
└──────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────┐
│  PAYMENT SECURITY                                        │
│  • No card / bank data stored by Splitly               │
│  • UPI deep-link only; NPCI-compliant                   │
│  • Settlement amounts validated server-side             │
└──────────────────────────────────────────────────────────┘
```

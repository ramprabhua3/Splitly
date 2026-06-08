# Splitly — Documentation Index

**India-first expense sharing with one-tap UPI settlement.**

---

## Documents

| # | Document | Description |
|---|---|---|
| 01 | [Product Requirements Document](01-product-requirements-document.md) | Goals, features, NFRs, success metrics |
| 02 | [User Personas](02-user-personas.md) | 5 personas incl. anti-persona |
| 03 | [User Stories](03-user-stories.md) | 25+ stories across 7 epics with acceptance criteria |
| 04 | [Feature Prioritization](04-feature-prioritization.md) | MoSCoW + RICE scoring; 4-phase plan |
| 05 | [Database Schema](05-database-schema.md) | Full PostgreSQL schema with indexes and constraints |
| 06 | [Supabase Schema](06-supabase-schema.md) | RLS, Storage, Realtime, Edge Functions config |
| 07 | [API Contracts](07-api-contracts.md) | REST + Edge Function contracts with request/response shapes |
| 08 | [Architecture Diagram](08-architecture-diagram.md) | System, app, state, offline, UPI, OCR, notification architectures |
| 09 | [Navigation Flow](09-navigation-flow.md) | Route map, screen flows, GoRouter config |
| 10 | [Design System](10-design-system.md) | Colors, typography, components, spacing, motion |
| 11 | [Development Roadmap](11-development-roadmap.md) | 18-week sprint plan, milestones, tech stack, packages |

---

## Quick Reference

- **Primary USP:** One-tap UPI settlement (deep-link, no payment processing in-app)
- **Secondary USP:** OCR receipt scanning with item-level splitting
- **Backend:** Supabase (Auth + PostgreSQL + Storage + Realtime + Edge Functions)
- **Target:** Android first, Web PWA second, iOS post-v1.0
- **Money unit:** All DB values stored in **paise** (₹1 = 100)
- **Auth:** Phone OTP (Supabase + Twilio/MSG91)
- **State:** Riverpod 2.x with Clean Architecture
- **Router:** GoRouter with deep-link support

---

## Phase Summary

| Phase | Weeks | Theme | Exit Criteria |
|---|---|---|---|
| 1 | 1–6 | Foundation | Core loop: auth → group → expense → UPI settle |
| 2 | 7–10 | Polish | Beta: 50 users, 2 weeks |
| 3 | 11–14 | OCR USP | Play Store release |
| 4 | 15–18 | Scale | 1,000 MAU; Web PWA live |

# User Personas — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  

---

## Persona 1 — Arjun, The Urban Flatmate

| Attribute | Detail |
|---|---|
| **Name** | Arjun Sharma |
| **Age** | 24 |
| **Occupation** | Junior Software Engineer, Bengaluru |
| **Income** | ₹6–8 LPA |
| **Living Situation** | Shares a 2BHK with 2 other engineers |
| **Devices** | OnePlus Nord (Android), laptop |
| **UPI Apps** | PhonePe (primary), Google Pay |
| **Tech Savviness** | High |

### Goals
- Track who paid rent, electricity, groceries, and weekend outings without WhatsApp arguments.
- Settle once a month, not after every transaction.
- See at a glance how much he owes vs. is owed.

### Frustrations
- Flatmates forget to log expenses.
- Spreadsheet is always outdated.
- Having to remind people to pay feels awkward.

### Behaviour Patterns
- Logs expenses immediately after paying.
- Prefers dark mode.
- Uses voice/keyboard shortcuts.
- Checks app 2–3× per week.

### Quote
> "I just want to know the final number at the end of the month and tap to pay. No calculations, no drama."

---

## Persona 2 — Meera, The Trip Organiser

| Attribute | Detail |
|---|---|
| **Name** | Meera Iyer |
| **Age** | 27 |
| **Occupation** | Product Manager, Mumbai |
| **Income** | ₹14 LPA |
| **Living Situation** | Lives alone; organises group trips 4–5× per year |
| **Devices** | Samsung Galaxy S23, iPad |
| **UPI Apps** | Google Pay, Paytm |
| **Tech Savviness** | Medium-High |

### Goals
- Collect money from 8–12 friends seamlessly after a Goa or Ladakh trip.
- Not chase people individually for hotel splits.
- Keep a clean record of who paid the Airbnb vs. the cab vs. the restaurant.

### Frustrations
- Splitwise is complex; friends don't install it.
- People forget what was split how.
- Post-trip settlement takes weeks.

### Behaviour Patterns
- Creates the group before the trip starts.
- Adds expenses in batches at end of day.
- Scans restaurant bills with her phone camera.
- Sends payment reminders via WhatsApp.

### Quote
> "I end up being the banker for every trip. I just need everyone to pay me back without me having to nag them one by one."

---

## Persona 3 — Rohan, The Casual Participant

| Attribute | Detail |
|---|---|
| **Name** | Rohan Verma |
| **Age** | 22 |
| **Occupation** | College Student, Delhi |
| **Income** | ₹0 (pocket money ₹8K/month) |
| **Living Situation** | Hostel; hangs out in a friend group of 6 |
| **Devices** | Redmi Note 12 (4 GB RAM) |
| **UPI Apps** | PhonePe |
| **Tech Savviness** | Medium |

### Goals
- Know quickly how much he owes without doing math.
- Pay in one tap without opening another app and typing amounts.

### Frustrations
- Doesn't like complex apps — skips sign-up if too many steps.
- Forgets to check balances until someone reminds him.
- Hates apps with too many notifications.

### Behaviour Patterns
- Opens the app only when reminded.
- Prefers simple, visually clear UI.
- Relies on push notifications to know when to act.
- Doesn't add expenses — only views and pays.

### Quote
> "Just tell me what I owe and let me pay it. I'll do it right now if it's easy enough."

---

## Persona 4 — Priya, The Homemaker Manager

| Attribute | Detail |
|---|---|
| **Name** | Priya Nair |
| **Age** | 34 |
| **Occupation** | Freelance Designer, Kochi |
| **Income** | ₹10–12 LPA |
| **Living Situation** | Nuclear family + manages expenses for parents' household |
| **Devices** | iPhone 13 (secondary; web browser) → migrating to Android |
| **UPI Apps** | Google Pay |
| **Tech Savviness** | Medium |

### Goals
- Track shared household expenses across two homes.
- Ensure contributors (spouse, siblings) know their share automatically.
- Export data for tax purposes.

### Frustrations
- No app handles ongoing recurring splits (rent, internet, maid salary).
- Can't easily prove to family members what was spent.

### Behaviour Patterns
- Uses web interface on laptop as primary.
- Photographs every grocery receipt.
- Exports monthly summaries to share in family WhatsApp.

### Quote
> "Managing two households is a second job. I need something that just tracks it all and tells each person what to pay."

---

## Persona 5 — Karan, The Non-Adopter (Anti-Persona)

| Attribute | Detail |
|---|---|
| **Name** | Karan Gupta |
| **Age** | 28 |
| **Occupation** | Sales Executive |
| **Device** | Budget Android (2 GB RAM, Android 8) |

### Why He Won't Use Splitly (Design Constraints)
- Doesn't install new apps for a one-time trip.
- Privacy concern: doesn't want to share phone contacts with unknown apps.
- Low storage — avoids apps > 50 MB.

### Design Response
- Shareable invite link (no app install required to view what you owe).
- Web app (PWA) as zero-install alternative.
- Contacts never uploaded without explicit permission.
- App download size kept < 30 MB.

---

## Persona Matrix

| Persona | Primary Device | UPI Comfort | Primary Use | Session Frequency |
|---|---|---|---|---|
| Arjun (Flatmate) | Android | High | Add expenses + settle | 3×/week |
| Meera (Organiser) | Android + Web | High | Create groups, scan receipts | Daily during trips |
| Rohan (Participant) | Android | Medium | View balance + pay | 1×/week |
| Priya (Homemaker) | Web primary | Medium | Ongoing tracking + export | Daily |
| Karan (Anti-persona) | Low-end Android | Low | Web link view only | Rare |

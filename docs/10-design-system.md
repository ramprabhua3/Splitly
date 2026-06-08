# Design System — Splitly

**Version:** 1.0  
**Date:** 2026-06-08  
**Framework:** Flutter + Material 3  
**Design Philosophy:** Clarity first. Money is serious — the UI must convey trust and precision while remaining warm enough for social use among friends.  

---

## 1. Brand Identity

| Property | Value |
|---|---|
| **App Name** | Splitly |
| **Tagline** | Split bills. Tap to pay. |
| **Brand Personality** | Trustworthy, Clean, Friendly, India-native |
| **Visual Style** | Soft card-based UI, generous whitespace, accent-driven |

---

## 2. Color Palette

### Primary Colors

| Token | Hex | Usage |
|---|---|---|
| `primary` | `#6C63FF` | Primary actions, active states, brand accent |
| `primaryContainer` | `#EDE9FF` | Primary button backgrounds, chips |
| `onPrimary` | `#FFFFFF` | Text/icons on primary |
| `onPrimaryContainer` | `#3D35B8` | Text on primaryContainer |

### Secondary Colors

| Token | Hex | Usage |
|---|---|---|
| `secondary` | `#00BCD4` | Secondary actions, highlights |
| `secondaryContainer` | `#B2EBF2` | Secondary chip backgrounds |
| `onSecondary` | `#FFFFFF` | Text on secondary |

### Semantic Colors (Finance)

| Token | Hex | Semantic |
|---|---|---|
| `positive` | `#2E7D32` | Money owed to you (green) |
| `positiveContainer` | `#E8F5E9` | Background for positive amounts |
| `negative` | `#C62828` | Money you owe (red) |
| `negativeContainer` | `#FFEBEE` | Background for negative amounts |
| `settled` | `#757575` | Settled amounts (neutral grey) |
| `pending` | `#F57F17` | Pending settlements (amber) |

### Neutral Colors

| Token | Hex | Usage |
|---|---|---|
| `surface` | `#FFFFFF` | Card backgrounds |
| `surfaceVariant` | `#F5F5F5` | Input field backgrounds, chips |
| `outline` | `#E0E0E0` | Dividers, borders |
| `onSurface` | `#212121` | Primary text |
| `onSurfaceVariant` | `#757575` | Secondary text, placeholders |
| `background` | `#F8F8FC` | Screen background (light lavender tint) |

### Dark Mode Counterparts

| Light Token | Dark Equivalent |
|---|---|
| `background` | `#121212` |
| `surface` | `#1E1E1E` |
| `surfaceVariant` | `#2C2C2C` |
| `onSurface` | `#E0E0E0` |
| `primary` | `#9D97FF` |
| `positive` | `#66BB6A` |
| `negative` | `#EF9A9A` |

---

## 3. Typography

**Font Family:** `Nunito` (Google Fonts) — rounded, friendly, excellent Hindi numeral rendering.  
**Fallback:** `Roboto`

### Type Scale (Material 3)

| Style | Weight | Size | Line Height | Usage |
|---|---|---|---|---|
| `displayLarge` | 700 | 57sp | 64sp | — (unused) |
| `displayMedium` | 700 | 45sp | 52sp | Balance total on dashboard |
| `headlineLarge` | 700 | 32sp | 40sp | Screen headings |
| `headlineMedium` | 700 | 28sp | 36sp | Group name, section headers |
| `headlineSmall` | 600 | 24sp | 32sp | Card headings |
| `titleLarge` | 600 | 22sp | 28sp | App bar title |
| `titleMedium` | 600 | 16sp | 24sp | List item title, tab labels |
| `titleSmall` | 600 | 14sp | 20sp | Chip labels |
| `bodyLarge` | 400 | 16sp | 24sp | Primary body text |
| `bodyMedium` | 400 | 14sp | 20sp | Secondary body text |
| `bodySmall` | 400 | 12sp | 16sp | Captions, timestamps |
| `labelLarge` | 600 | 14sp | 20sp | Button text |
| `labelMedium` | 500 | 12sp | 16sp | Input labels |
| `labelSmall` | 500 | 11sp | 16sp | Badge text |

### Amount Display Convention

Large amounts (on dashboard):
- ₹ symbol: `bodyLarge` weight 600
- Integer part: `displayMedium` weight 700
- Decimal part: `headlineSmall` weight 600

Small inline amounts (expense list):
- Full amount: `titleMedium` weight 600

---

## 4. Spacing System

Base unit: **4dp**

| Token | Value | Usage |
|---|---|---|
| `space2` | 2dp | Micro gap (badge to text) |
| `space4` | 4dp | Tight gap (icon to label) |
| `space8` | 8dp | Standard small gap |
| `space12` | 12dp | Medium gap |
| `space16` | 16dp | Standard padding (horizontal screen margin) |
| `space20` | 20dp | Card internal padding |
| `space24` | 24dp | Section gap |
| `space32` | 32dp | Large section gap |
| `space48` | 48dp | Hero section padding |

**Screen horizontal margin:** 16dp  
**Card corner radius:** 16dp  
**Chip corner radius:** 8dp  
**Button corner radius:** 12dp  

---

## 5. Elevation & Shadow

| Level | Elevation | Use |
|---|---|---|
| 0 | 0dp | Background, lists (no shadow) |
| 1 | 1dp | Input fields (resting state) |
| 2 | 3dp | Cards, sheets |
| 3 | 6dp | Dialogs, FAB |
| 4 | 8dp | Bottom sheet drag handle |
| 5 | 12dp | Modals (full-screen dialogs) |

Shadow color: `rgba(108, 99, 255, 0.12)` (branded purple shadow, not generic grey)

---

## 6. Core Components

### 6.1 Balance Chip

Displays a user's net balance with colour coding.

```
Positive (owed to you):  ┌──────────────┐
                         │ +₹1,200.50   │  ← green bg, green text
                         └──────────────┘

Negative (you owe):      ┌──────────────┐
                         │ -₹420.00     │  ← red bg, red text
                         └──────────────┘

Settled:                 ┌──────────────┐
                         │ ₹0.00        │  ← grey bg, grey text
                         └──────────────┘
```

Specs:
- Height: 28dp
- Horizontal padding: 10dp
- Corner radius: 14dp (pill shape)
- Font: `labelLarge`

---

### 6.2 Expense Card

```
┌─────────────────────────────────────────┐
│  🍔  Dinner at Thalassa        Jun 8   │
│      Paid by Arjun                      │
│                              ₹3,400.00  │
│      Your share:              ₹850.00  │
└─────────────────────────────────────────┘
```

Specs:
- Corner radius: 16dp
- Padding: 16dp
- Elevation: 2
- Category icon: 24×24dp, surfaceVariant background, 8dp radius
- Amount aligned right, `titleMedium` weight 700
- Share amount: `bodySmall`, onSurfaceVariant

---

### 6.3 Group Card (Home)

```
┌─────────────────────────────────────────┐
│  ████  Flat 204              3 members  │
│  ████  Bengaluru flat                   │
│                                         │
│  Total: ₹12,500         You owe: ₹420  │
│         [Settle now →]                  │
└─────────────────────────────────────────┘
```

- Left accent: 4dp wide strip in `cover_color`
- "Settle now" only shown when balance ≠ 0
- Compact variant for home list; expanded for group detail header

---

### 6.4 Primary Button

```
┌─────────────────────────────────┐
│        Pay with UPI ▶           │
└─────────────────────────────────┘
```

Specs:
- Height: 52dp
- Full-width by default
- Background: `primary`
- Text: `onPrimary`, `labelLarge`
- Corner radius: 12dp
- Loading state: circular progress indicator (white, 20dp)
- Disabled state: `primary.withOpacity(0.4)`

---

### 6.5 Settlement Action Button (UPI)

Special variant — larger, with UPI branding.

```
┌─────────────────────────────────────────┐
│  [UPI logo]   Pay ₹850 via UPI    ▶    │
└─────────────────────────────────────────┘
```

- Height: 56dp
- Background: gradient `#6C63FF → #9C27B0`
- UPI logo: 24×24dp white SVG
- Amount prominently displayed

---

### 6.6 Avatar Group

Stacked avatar display for group member previews.

```
[👤][👤][👤] +3
```

- Avatar size: 32dp (home cards), 40dp (group detail)
- Overlap: -8dp
- Max visible: 4 (then "+N" chip)
- Border: 2dp white

---

### 6.7 Category Icon

```
┌──────┐
│  🍔  │   Food
└──────┘
```

Categories and icons:

| Category | Icon | Color |
|---|---|---|
| food | 🍔 | `#FF7043` |
| travel | ✈️ | `#1976D2` |
| rent | 🏠 | `#7B1FA2` |
| utilities | ⚡ | `#F57C00` |
| entertainment | 🎬 | `#E91E63` |
| groceries | 🛒 | `#388E3C` |
| healthcare | 💊 | `#D32F2F` |
| shopping | 🛍️ | `#F06292` |
| subscriptions | 📱 | `#00897B` |
| other | 💰 | `#757575` |

---

### 6.8 Split Method Selector

```
┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐
│  Equal   │ │  Exact   │ │   %      │ │  Shares  │
│  ✓ sel   │ │          │ │          │ │          │
└──────────┘ └──────────┘ └──────────┘ └──────────┘
```

- Horizontal scroll row
- Selected: `primaryContainer` bg, `primary` border 2dp
- Unselected: `surfaceVariant` bg

---

### 6.9 OCR Confidence Banner

```
┌─────────────────────────────────────────┐
│  ⚠️  Some fields may be incorrect.     │
│      Please verify before saving.      │
└─────────────────────────────────────────┘
```

- Background: `#FFF8E1` (amber 50)
- Icon: ⚠️ amber
- Shown when OCR confidence 50–69%
- Hidden when confidence ≥ 70%
- Error variant (red) when confidence < 50%

---

## 7. Icons

**Icon Library:** Material Symbols (Rounded variant)  
**Fallback:** Material Icons  

| Usage | Icon |
|---|---|
| Home | `home_rounded` |
| Activity | `receipt_long_rounded` |
| Add | `add_circle_rounded` |
| Settle | `payments_rounded` |
| Profile | `account_circle_rounded` |
| Notification | `notifications_rounded` |
| Group | `group_rounded` |
| Edit | `edit_rounded` |
| Delete | `delete_rounded` |
| Camera | `camera_alt_rounded` |
| UPI | custom SVG |
| Settled | `check_circle_rounded` (green) |
| Pending | `schedule_rounded` (amber) |
| Disputed | `error_rounded` (red) |

---

## 8. Motion & Animation

| Interaction | Animation | Duration | Easing |
|---|---|---|---|
| Screen push | Slide right (Hero) | 300ms | `easeInOutCubic` |
| Bottom sheet open | Slide up | 250ms | `easeOut` |
| Card tap | Ripple | 200ms | Material ripple |
| Balance update | Number counter | 600ms | `easeOut` |
| Success (add expense) | Checkmark pulse + confetti | 800ms | Spring |
| Notification badge | Scale bounce | 300ms | Spring |
| Loading shimmer | Shimmer sweep | 1200ms | Linear (loop) |
| FAB expand | Scale + rotate 45° | 200ms | `easeInOut` |

---

## 9. Empty States

Each empty state has: illustration (Lottie or SVG), headline, body text, and a CTA button.

| Screen | Illustration | Headline | CTA |
|---|---|---|---|
| Home (no groups) | Friends waving | "No groups yet" | Create a Group |
| Group (no expenses) | Empty receipt | "Nothing to split yet" | Add First Expense |
| Activity (empty) | Calm waves | "All quiet here" | — |
| Settle (no balance) | Checkmark | "You're all settled!" | — |
| Search (no results) | Magnifying glass | "No results found" | — |

---

## 10. Loading States

| State | Component |
|---|---|
| List loading | Shimmer skeleton cards (match final card shape) |
| Button loading | Inline `CircularProgressIndicator` (white, 20dp, strokeWidth 2) |
| Full screen initial load | Centered `CircularProgressIndicator` + branded colour |
| OCR processing | Full overlay with animated scan line |
| Balance calculation | Number shimmer on balance widget |

---

## 11. Error States

| Error Type | Display |
|---|---|
| Network offline | Persistent top banner: "No internet — changes saved locally" |
| API error (retry-able) | Snackbar with [Retry] action |
| Auth session expired | Full-screen dialog; re-authenticate |
| VPA not found (settlement) | Inline warning in settlement sheet |
| Split mismatch | Inline error on split form; highlight offending row |

---

## 12. Accessibility

| Requirement | Implementation |
|---|---|
| Min touch target | 48×48dp (all tappable elements) |
| Contrast ratio | ≥ 4.5:1 for body text; ≥ 3:1 for large text |
| Screen reader | All images have `semanticLabel`; amounts read as "eight hundred fifty rupees" |
| Text scaling | UI tested at 1.3× font scale; no overflow |
| Colour alone | Never use colour as sole indicator; always pair with icon or label |
| Focus order | Logical tab order in all forms |

---

## 13. Group Cover Colors

12 preset colours for group cards:

```
#6C63FF  #E53935  #43A047  #1E88E5
#FB8C00  #8E24AA  #00ACC1  #F4511E
#FFB300  #6D4C41  #546E7A  #EC407A
```

---

## 14. Flutter Theme Configuration Summary

```dart
ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Color(0xFF6C63FF),
    brightness: Brightness.light,
  ),
  fontFamily: 'Nunito',
  cardTheme: CardTheme(
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: Size(double.infinity, 52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Color(0xFFF5F5F5),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  ),
  useMaterial3: true,
);
```

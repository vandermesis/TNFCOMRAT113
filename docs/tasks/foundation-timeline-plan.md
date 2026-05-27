# Implementation Plan: Foundation + Timeline View (F1)

**Plan scope**: PRD Phase 1 — Core scaffold, SwiftData schema, Timeline View (F1)
**PRD reference**: F1 (Timeline View); Technical Constraints; Non-Functional Requirements
**Status**: Draft (planning only — no code written)
**Last updated**: 2026-05-27
**Target effort**: ~11–14 working days (≈ 2.5–3 weeks), aligns with PRD Phase 1 estimate

> This document is a plan, not an implementation. It defines the work, the order, the
> success checks, and the decisions to confirm before coding starts.

---

## 1. Scope

### In scope
- Replace the default Xcode SwiftData template (`Item`, `ContentView` `NavigationSplitView`) with the project's real foundation.
- Project configuration: Swift 6 mode + strict concurrency, folder/MVVM restructure.
- Core SwiftData schema needed to *render* a day: `ScheduledEvent`, `ProtectedBlock` (+ supporting enums), designed CloudKit-ready.
- Design-system primitives that F1 renders and later features reuse: `TintToken`, layout metrics, `AppError`, type-safe `Route`.
- **F1 Timeline View**: scrollable full-day grid, live "Now" indicator, protected-block zones, event blocks (icon + title + tint + duration), scroll-to-now on launch, Reduce Motion handling, accessibility pass.
- Unit tests for the pure logic (projection + layout math).

### Explicitly deferred (not this plan)
- F2 Quick Add / Smart Placement (writes, slot-finding) — F1 is **read-only display**.
- F3 Save for Later, F4 Overrun, F5 protected-block *settings/onboarding UI*, F6 Gentle Guide, F7 Daily Budget.
- CloudKit sync activation (Phase 5) — schema is made compatible now, entitlement stays off.
- Event tap → detail/edit screen (F1 provides the tap target + route stub only).
- macOS target setup (see Open Question Q5).

---

## 2. Current-state analysis

| Area | Finding | Implication |
|------|---------|-------------|
| Source | Default template only: `Item.swift`, `ContentView.swift` (`NavigationSplitView` list), `TNFCOMRAT113App.swift` | Nothing reusable; replace wholesale |
| Project format | `objectVersion = 77`, 5× `PBXFileSystemSynchronizedRootGroup` | Synchronized groups → moving files on disk auto-syncs; **no manual pbxproj editing** |
| Swift version | `SWIFT_VERSION = 5.0` | Must flip to 6.0 + strict concurrency to honor PRD/CLAUDE.md |
| Deployment | `IPHONEOS_DEPLOYMENT_TARGET = 26.5`; no macOS target | iOS-only today; macOS is a separate decision |
| Entitlements | Uncommitted diff **removes** CloudKit + iCloud containers + `aps-environment` | Sync is off; design schema CloudKit-ready but don't enable |
| Info.plist | Uncommitted diff removes `remote-notification` background mode | Consistent with "push out of scope" |
| Specs | No F1 spec exists; only `docs/specs/template.md` | Work from PRD F1 section; optionally author the spec as Step 0 byproduct |

---

## 3. Key architectural decisions (with rationale + tradeoffs)

These are the load-bearing choices. Confirm the ones flagged in §9 before coding.

### D1 — F1 is read-only ⇒ ViewModel is a *pure transformer*, `@Query` stays in the view
F1 only displays a day; it performs no writes. The thin `TimelineScreen` view holds the
SwiftData `@Query` (auto-updating, main-actor safe). `TimelineViewModel` (`@Observable`,
`@MainActor`) is a **pure function** of `(events, protectedBlocks, date, now, settings)` →
`(layout slots, now-offset, scroll-anchor)`.
- **Why**: satisfies the MVVM mandate, keeps SwiftData's reactivity, and—critically—makes
  the scheduling/layout logic trivially unit-testable (supports the 80%-coverage rule).
- **Tradeoff**: VM doesn't own a `ModelContext` (slightly unconventional MVVM). Writes,
  context ownership, and a background `ModelActor` arrive with F2 — deliberately deferred.

### D2 — Protected blocks are recurring *time-of-day templates*, materialized per displayed day
Store a template: `type`, `startTimeOfDay`, `duration`, `weekdayMask`. Project onto the
displayed date at render time rather than persisting concrete instances forever.
- **Why**: sleep/meals recur daily; concrete instances are unbounded and wasteful.
- **Tradeoff**: midnight-spanning blocks (sleep 23:00→07:00) need split logic (see C1);
  per-day exceptions ("skip lunch today") are unsupported — deferred.

### D3 — Layout = `ScrollView` + `ZStack` with proportional offsets (not `Canvas`)
A points-per-minute metric maps each slot to a y-offset + height; events are positioned views.
- **Why**: events must be **tappable** and **VoiceOver-accessible**; `Canvas` is neither.
  A day has <~30 slots, so positioned views are cheap (120fps ProMotion easily met).
- **Tradeoff**: none meaningful at this scale.

### D4 — Live "Now" via an isolated `TimelineView(.periodic(…60s))`
Only the now-indicator subview re-renders each minute; the grid does not.
- **Why**: per-minute updates without re-laying-out the whole day.
- Reduce Motion: position updates without animation; launch scroll-to-now is an instant jump.

### D5 — `TintToken` design-system enum backed by asset-catalog colors with High-Contrast variants
Each token resolves to a named color set carrying an Increased-Contrast appearance, and is
**always rendered with an SF Symbol + text label**.
- **Why**: satisfies "tint renders correctly in high contrast" and "tint never the only
  differentiator." Foundational: F2 assigns tints, F1 renders them.

### D6 — SwiftData models are CloudKit-ready *now*, sync enabled in Phase 5
CloudKit (NSPersistentCloudKitContainer-backed) requires: every attribute optional or
defaulted; **no** `@Attribute(.unique)`; relationships optional with inverses; no `.deny`
delete rules.
- **Why**: PRD says build cross-cutting concerns in from the start, don't retrofit. Designing
  the schema shape now avoids a painful Phase-5 migration.
- **Tradeoff**: can't lean on unique constraints / non-optional required columns; enforce those
  as app-level invariants instead (and in tests).

### D7 — Swift 6 mode + strict concurrency, enabled early
Flip `SWIFT_VERSION` to 6.0 in Step 0 so concurrency issues surface immediately, not at F2.

### D8 — Folder restructure via synchronized groups
Because the project uses synchronized root groups, restructuring is a filesystem move; keep
Assets/Info.plist/entitlements references intact and rename the app entry file safely.

---

## 4. Dependencies & integration points

- **`ModelContainer`** (`TNFCOMRAT113App`): register `ScheduledEvent` + `ProtectedBlock`,
  remove `Item`. Keep `isStoredInMemoryOnly: false`; CloudKit config left off.
- **App scene**: replace `ContentView` with `NavigationStack(path:)` driven by a `Route` enum
  (per CLAUDE.md navigation pattern). F1 hosts `TimelineScreen`; detail routes are stubs.
- **Assets catalog**: add tint color sets with High-Contrast appearance variants.
- **Entitlements / Info.plist**: leave CloudKit/push off (matches current uncommitted state);
  revisit in Phase 5.
- **Calendar/timezone**: all day-boundary and offset math goes through `Calendar.current`
  (DST-safe) — never raw `86400`.
- **Tests target** (`TNFCOMRAT113Tests`): Swift Testing (`@Test`/`#expect`) for pure logic.

---

## 5. Target folder structure (post-restructure)

```
TNFCOMRAT113/
├── App/
│   ├── TNFCOMRAT113App.swift        # scene + ModelContainer
│   └── Navigation/Route.swift       # type-safe Route enum
├── Core/
│   ├── Models/                      # SwiftData @Model + enums
│   │   ├── ScheduledEvent.swift
│   │   ├── ProtectedBlock.swift
│   │   └── (EventKind, ProtectedBlockType, TintToken)
│   ├── DesignSystem/                # TintToken→Color, LayoutMetrics, spacing
│   ├── Scheduling/                  # ProtectedBlockProjector (pure)
│   ├── Support/                     # AppError, Calendar/Date helpers
│   └── Extensions/
├── Features/
│   └── Timeline/
│       ├── Views/                   # TimelineScreen, grid, EventBlockView,
│       │                            #   ProtectedBlockView, NowIndicatorView, HourGutter
│       ├── ViewModels/              # TimelineViewModel (pure transformer)
│       └── Models/                  # TimelineSlot, TimelineLayout (view models)
└── Resources/                       # Assets (tint color sets), Localizable
```

---

## 6. Data model design (field-level, CloudKit-ready per D6)

### `ScheduledEvent` (`@Model`)
| Field | Type | Notes |
|-------|------|-------|
| `id` | `UUID` | defaulted; not `.unique` (CloudKit) |
| `title` | `String` | defaulted `""` |
| `startTime` | `Date` | absolute |
| `durationMinutes` | `Int` | store duration, derive `endTime` |
| `iconName` | `String?` | SF Symbol; nil → default per kind |
| `tintTokenRaw` | `String?` | maps to `TintToken` |
| `kindRaw` | `String` | `EventKind` (focus / passive) — drives Daily Budget later |
| `isComplete` | `Bool` | defaulted `false` |
| `notes` | `String?` | |
| `createdAt` | `Date` | defaulted `.now` |

### `ProtectedBlock` (`@Model`) — recurring template (D2)
| Field | Type | Notes |
|-------|------|-------|
| `id` | `UUID` | defaulted |
| `typeRaw` | `String` | `ProtectedBlockType`: sleep / breakfast / lunch / dinner / recovery / custom |
| `title` | `String` | display + VoiceOver ("Protected: …") |
| `startMinuteOfDay` | `Int` | 0–1439 |
| `durationMinutes` | `Int` | may exceed end-of-day (sleep) |
| `weekdayMask` | `Int` | bitmask; default = all days |
| `isEnabled` | `Bool` | defaulted `true` |

### Supporting enums (string-raw, for CloudKit + stability)
- `EventKind`: `.focus`, `.passive`
- `ProtectedBlockType`: `.sleep`, `.breakfast`, `.lunch`, `.dinner`, `.recovery`, `.custom`
- `TintToken`: small calm/desaturated palette; resolves to HC-aware `Color` + default SF Symbol.

### View-layer (not persisted)
- `TimelineSlot`: normalized render unit (`kind: event|protected`, `yOffset`, `height`,
  `title`, `icon`, `tint`, `isTappable`, `accessibilityLabel`).
- `TimelineLayout`: `[TimelineSlot]` + `nowOffset` + `scrollAnchorOffset` + `pointsPerMinute`.

---

## 7. Step-by-step implementation plan

Each step lists **goal → work → verify** (success criterion) and an effort estimate.

### Step 0 — Project config & pre-flight  · ~0.5 day
- **Work**: Set `SWIFT_VERSION = 6.0` + strict concurrency; confirm synchronized-group behavior; (optional) author `docs/specs/timeline.md` from the PRD F1 section.
- **Verify**: project builds clean in Swift 6 mode on the iOS 26 simulator before any feature code.

### Step 1 — Folder scaffold + remove template  · ~0.5 day
- **Work**: create `App/Core/Features/Resources` tree; delete `Item.swift`; remove `Item` from the schema; replace `ContentView` body with a placeholder `TimelineScreen`.
- **Verify**: app launches to an empty placeholder; no references to `Item` remain; build green.

### Step 2 — Design-system + navigation primitives  · ~1 day
- **Work**: `TintToken` (→ HC-aware Color + default symbol), `LayoutMetrics` (points-per-minute, hour height, gutter width), `AppError: LocalizedError`, `Route` enum, `NavigationStack(path:)` host.
- **Verify**: a SwiftUI preview renders each tint token swatch in Light/Dark/Increased-Contrast.

### Step 3 — SwiftData models + container  · ~1–1.5 days
- **Work**: define `ScheduledEvent`, `ProtectedBlock`, enums (per §6, CloudKit-ready); register both in `ModelContainer`.
- **Verify**: container builds; an in-memory preview inserts and fetches one of each without error.

### Step 4 — Protected-block projection (pure)  · ~1 day
- **Work**: `ProtectedBlockProjector` — given templates + a date → concrete intervals for that day, **splitting midnight-spanning blocks** (C1), respecting `weekdayMask`, DST-safe via `Calendar`.
- **Verify**: unit tests pass for: normal block, sleep crossing midnight, weekday-excluded block, DST transition day.

### Step 5 — `TimelineViewModel` transformer (pure)  · ~1.5–2 days
- **Work**: transform `(events, projectedBlocks, date, now, settings)` → `TimelineLayout`: y-offsets/heights from points-per-minute, `nowOffset`, `scrollAnchorOffset` (= now − 1h), per-slot accessibility labels and tappability.
- **Verify**: unit tests for time→offset mapping, now-offset, scroll-anchor (now − 1h), and the "protected blocks are non-tappable" flag.

### Step 6 — Timeline views  · ~2–3 days
- **Work**: `TimelineScreen` (holds `@Query`, owns VM), hour grid + `HourGutter`, `EventBlockView` (icon+title+tint+duration), `ProtectedBlockView` (softer/lower-contrast, non-tappable), assembled in `ScrollView`+`ZStack` (D3).
- **Verify**: with seed data, a full day renders; events tappable, protected zones not; no event visually overlaps a protected zone.

### Step 7 — Live Now indicator + scroll-to-now  · ~1 day
- **Work**: `NowIndicatorView` in an isolated `TimelineView(.periodic …60s)` (D4); `ScrollViewReader` jumps to the now-anchor on appear with ~1h context above; Reduce Motion → no animation.
- **Verify**: indicator advances each minute; launch lands on "now"; with Reduce Motion on there is no auto-scroll/slide animation.

### Step 8 — Accessibility pass  · ~1–1.5 days
- **Work**: VoiceOver labels (events: title/duration/start; protected: "Protected: [type]"; now indicator); Dynamic Type behavior in proportional blocks (C3); High-Contrast tint verification; RTL via leading/trailing; 44×44pt tap targets.
- **Verify**: VoiceOver reads each slot meaningfully; largest Dynamic Type doesn't clip the gutter; RTL pseudolanguage mirrors correctly.

### Step 9 — Seed data + previews + run  · ~0.5–1 day
- **Work**: DEBUG seeding (a realistic day: meals, sleep, a few focus/passive events); SwiftUI previews (in-memory); run on simulator.
- **Verify**: app launches to a populated, scrolled-to-now timeline on the iOS 26 simulator.

### Step 10 — Unit tests (Swift Testing)  · ~1–1.5 days
- **Work**: cover projector (Step 4) + VM layout math (Step 5) + invariants (no overlap into protected zones; non-tappable protected); DST/midnight edge cases.
- **Verify**: suite green; business-logic coverage ≥ 80% (CLAUDE.md). No UITests (scaffolding phase).

---

## 8. Potential challenges & solutions

| # | Challenge | Solution |
|---|-----------|----------|
| C1 | **Midnight-spanning protected blocks** (sleep 23:00→07:00) on a single-day timeline | Projector splits the template into the visible portion(s) for the displayed day; render clipped at day bounds. Unit-tested in Step 4. |
| C2 | SwiftData + `@Observable` + MVVM reactivity tension | D1: `@Query` in the thin view, VM is a pure transformer. No context in the VM for F1. |
| C3 | Dynamic Type vs **time-proportional** block height (short events overflow with huge text) | Min legible content + graceful truncation; full text on tap (detail deferred). Accept that a 15-min block can't show everything at XXL; flag for design. |
| C4 | CloudKit constraints baked in early limit modeling convenience | D6: optionals/defaults, no `.unique`; enforce invariants in app + tests, document them. |
| C5 | Swift 6 strict concurrency with non-`Sendable` `@Model` crossing actors | F1 keeps all SwiftData access on `@MainActor` (read-only display); never pass models across actors. Background `ModelActor` revisited in F2. |
| C6 | "No event overlaps a protected block" is an F2 *placement* invariant, but F1 must render gracefully if data violates it | F1 layers protected zones correctly and (DEBUG) asserts; real enforcement lands with Smart Placement (F2). |
| C7 | Time zone / **DST** day-length (23/25h) breaks naive offset math | All math via `Calendar.current` date components; explicit DST-day unit test. |
| C8 | Per-minute re-render cost | D4: isolate the now indicator in its own `TimelineView`; grid is static. |
| C9 | macOS target absent despite PRD macOS 26+ goal | **Resolved**: iOS-only for foundation. macOS target added in a later phase. |

---

## 9. Open questions — RESOLVED 2026-05-27

- **Q1 — Hour height**: **60pt/hour** (30-min block = 30pt). No user zoom in v1.
- **Q2 — Weekday mask**: **Ship `weekdayMask: Int` now** (default `0b1111111` = all days). Weekday picker UI deferred to F5.
- **Q3 — Event tap in F1**: **Route stub only.** `Route.eventDetail(ScheduledEvent)` declared; destination is a placeholder. Full detail/edit wired in F2.
- **Q4 — Seed data**: **DEBUG-only.** Sample day (sleep, meals, focus events) in `#if DEBUG` only. Release starts empty; default protected blocks seeded during F5 onboarding.
- **Q5 — macOS target**: **iOS-only for now.** macOS 26+ target added in a later phase when the design stabilizes.

---

## 10. Effort summary

| Step | Description | Estimate |
|------|-------------|----------|
| 0 | Project config & pre-flight | 0.5 d |
| 1 | Folder scaffold + remove template | 0.5 d |
| 2 | Design-system + navigation primitives | 1 d |
| 3 | SwiftData models + container | 1–1.5 d |
| 4 | Protected-block projection (pure) | 1 d |
| 5 | TimelineViewModel transformer (pure) | 1.5–2 d |
| 6 | Timeline views | 2–3 d |
| 7 | Live Now indicator + scroll-to-now | 1 d |
| 8 | Accessibility pass | 1–1.5 d |
| 9 | Seed data + previews + run | 0.5–1 d |
| 10 | Unit tests | 1–1.5 d |
| | **Total** | **~11–14 days (≈ 2.5–3 weeks)** |

Consistent with the PRD's Phase 1 estimate (2–3 weeks).

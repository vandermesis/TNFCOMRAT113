# Implementation Plan: Quick Add + Smart Placement (F2)

**Plan scope**: PRD Phase 2 (first half) — F2 Quick Add toolbar + Smart Placement engine
**PRD reference**: F2 (Quick Add + Smart Placement); touches F3 (Save for Later fallback), F5 (protected-block avoidance), F7 (Daily Budget cap)
**Status**: Decisions resolved — ready to implement
**Last updated**: 2026-05-27
**Target effort**: ~7–10 working days (F2 portion of the 3–4 week Phase 2 estimate)

> This is a plan, not an implementation. It defines the work, the order, success checks,
> and the decisions to confirm before coding starts. Code snippets here are design
> artifacts (signatures / pseudocode), not files to copy.

---

## 1. Scope

### In scope
- **Quick Add entry point**: make the capture bar's plus/hint area open a focused capture input.
- **Capture input UI**: text field + live placement preview (suggested icon, tint, time, duration) + duration override + confirm.
- **Smart Placement engine** (`Core/Scheduling/`): a pure, `Sendable`, unit-tested component that takes a day snapshot and a placement request and returns a proposed slot or a non-punitive fallback.
- **Local NLP** (pattern-matching only, no LLM): duration parsing + keyword→icon/tint/kind classification.
- **Write path**: introduce `ModelContext` writes (the first writes in the app) — create a `ScheduledEvent` on confirm.
- **Fallback flows**: budget-cap redirect → Save for Later (create a `JarItem`); no-fit-today → gentle banner with two actions.
- **Unit tests** for the engine, parser, and classifier (the bulk of the 80% business-logic coverage target).

### Explicitly deferred (not this plan)
- **F3 Save for Later full UI** — add/edit/delete/cloud interactions, and the "Convert to event" *UI*. F2 only ships the engine those will reuse, plus the minimal "write a JarItem" fallback.
- **F7 Daily Budget UI** — the soft progress indicator, settings configurability, Simplified Mode. F2 ships only a minimal cap constant + the redirect behavior.
- **F5 protected-block settings/onboarding UI** — F2 consumes existing `ProtectedBlock` templates (seeded in DEBUG) but builds no configuration UI.
- **F4 Overrun**, **F6 Gentle Guide**.
- **Event detail / edit screen** — `Route.eventDetail` stays a stub; tap-to-edit is its own task.
- **CloudKit sync activation** — schema stays compatible; entitlement stays off.

---

## 2. Current-state analysis

| Area | Finding | Implication |
|------|---------|-------------|
| `Core/Scheduling/` | Exists, empty | Reserved by the F1 plan — engine lands here |
| `AppError` | Already defines `.schedulingConflict`, `.noFitToday(neededHours:largestGapHours:)`, `.pastSlotRefusal` | Fallback errors pre-built; engine maps to these |
| `Route` | `.eventDetail(UUID)` stub, comment says "wired up fully in F2" | Decide: wire now or keep deferred (see Q7 — recommend defer) |
| `CaptureBarView` | Amber plus + "Add to timeline…" hint are decorative; only `onJarTap` is live | Quick Add entry point; add an `onCaptureTap` callback |
| `ScheduledEvent` | `title, startTime, durationMinutes, iconName, tintTokenRaw, kindRaw, isComplete, notes`; `EventKind.focus` comment: "counts toward Daily Budget cap" | Write target; budget counts `.focus` only |
| `ProtectedBlock` | Recurring template: `startMinuteOfDay`, `durationMinutes`, `weekdayMask`, `applies(onWeekday:)`, `endHour` may exceed 24 | Engine must *project* onto the target date + clamp midnight-spanning blocks |
| `TimelineViewModel` | `@Observable @MainActor`, pure transformer, **no `ModelContext`** (D1) | F2 introduces the write path — either VM gains a context or a dedicated `QuickAddViewModel` does |
| `DebugSeedData` | Seeds `ScheduledEvent`s + `JarItem`s, **no `ProtectedBlock`s** | Add protected-block seeds so avoidance is testable in previews |
| Test targets | `TNFCOMRAT113Tests`, `TNFCOMRAT113UITests` exist | Unit tests go in `TNFCOMRAT113Tests` (Swift Testing per CLAUDE.md) |
| `DayMetrics` | Day window 06:00–23:00; `fractionalHour(hour:minute:)` | Engine shares the same fractional-hour convention |

---

## 3. Key architectural decisions (with rationale + tradeoffs)

### D1 — The engine is a pure `Sendable` function over value-type snapshots
The placement algorithm takes arrays of plain value types (not `@Model` objects) and returns
a value-type outcome. The ViewModel converts `[ScheduledEvent]` + `[ProtectedBlock]` →
`[BusyInterval]`, calls the engine, then performs the write.
- **Why**: mirrors the F1 pattern (`TimelineEvent` as a `Sendable` projection); makes the
  algorithm trivially unit-testable with no `ModelContext` or main-actor hop; keeps the
  hard logic out of the view layer.
- **Tradeoff**: one mapping step from models → snapshots per placement. Negligible (a day
  holds a handful of intervals).

### D2 — Writes stay on the `@MainActor` `ModelContext`; no `ModelActor` yet
A day's event set is tiny and placement is pure CPU work that finishes in microseconds, so
the <1s budget is met without backgrounding. Confirm-and-write happens on the main context.
- **Why**: avoids premature concurrency machinery; SwiftData's main context is simplest and
  safe. The F1 plan flagged a possible `ModelActor` "with F2" — this plan argues it is not
  yet warranted (revisit when bulk writes / sync arrive in Phase 5).
- **Tradeoff**: if a future feature does heavy batch writes, a `ModelActor` refactor is
  needed then. Acceptable — see Q2.

### D3 — Budget cap and Save-for-Later fallback are minimal, engine-level hooks
The engine accepts `focusCount` + `focusCap` and can return `.budgetExceeded`; the redirect
simply writes a `JarItem`. No budget UI, no jar UI — just the behavior the PRD's algorithm
step 6 requires.
- **Why**: F2's algorithm is *defined* to include the cap check; stubbing it cleanly now
  avoids a later retrofit, while keeping F7/F3 UI out of scope.
- **Tradeoff**: the cap is a constant (default 4) until F7 makes it configurable. See Q1.

### D4 — Quick Add is its own feature module with a dedicated `QuickAddViewModel`
New `Features/QuickAdd/` with `Views/` + `ViewModels/` + `Models/`, presented as a sheet over
the timeline.
- **Why**: capture has its own state (draft text, live preview, override), its own write
  responsibility, and will be reused by F3's "Convert to event". Keeping it separate from
  `TimelineViewModel` preserves that VM as a pure read transformer.
- **Tradeoff**: a second VM coordinating with the timeline's `@Query`. Clean: the timeline
  `@Query` auto-refreshes after the write, so no manual cross-VM signaling.

### D5 — Engine is reusable by both Quick Add (F2) and Convert-to-event (F3)
The public API takes a generic `PlacementRequest` (duration, kind, "place from" hour). Quick
Add passes `from: now`; F3's Convert will pass the same shape later.
- **Why**: avoids two divergent placement code paths.
- **Tradeoff**: none meaningful — designing the signature for reuse costs nothing now.

---

## 4. Component design

### 4.1 `Core/Scheduling/` (pure, Sendable, tested)

**`SchedulingConstants.swift`**
```
enum Scheduling {
    static let defaultDurationMin = 30
    static let transitionBufferMin = 10   // applied on both sides of each busy interval
    static let defaultFocusCap = 4
    static let dayStart = 6.0
    static let dayEnd   = 23.0
}
```

**`BusyInterval.swift`** — value type the engine reasons over
```
struct BusyInterval: Sendable, Equatable {
    let start: Double      // fractional hour
    let end: Double
    let isProtected: Bool
    let title: String
}
```

**`PlacementRequest.swift` / `PlacementOutcome.swift`**
```
struct PlacementRequest: Sendable {
    let durationMin: Int
    let kind: EventKind
    let fromHour: Double          // "try to place at" — Quick Add passes now
}

enum PlacementOutcome: Sendable, Equatable {
    case placed(startHour: Double, durationMin: Int)
    case budgetExceeded(focusCap: Int)
    case noFitToday(largestGapHours: Double)
}
```

**`PlacementEngine.swift`** — the algorithm (PRD §F2 Smart Placement)
```
func place(
    _ request: PlacementRequest,
    busy: [BusyInterval],
    focusCount: Int,
    focusCap: Int,
    dayStart: Double, dayEnd: Double,
    bufferMin: Int
) -> PlacementOutcome
```
Algorithm:
1. `dur = durationMin/60`. Earliest start = `max(request.fromHour, dayStart)`.
2. Pad each busy interval by `buffer` on both sides; clamp to `[dayStart, dayEnd]`; merge overlaps → `blocked`.
3. Free gaps = complement of `blocked` within `[earliest, dayEnd]`.
4. Place at `request.fromHour` if it sits in a free gap with `fromHour + dur ≤ gapEnd`; else take the first free gap with width ≥ `dur` and place at its start.
5. If `kind == .focus && focusCount ≥ focusCap` → `.budgetExceeded(focusCap)` (cap gates focus work regardless of slot).
6. Else if a slot was found → `.placed(...)`.
7. Else → `.noFitToday(largestGapHours:)` (largest free gap, for the message).

Edge cases to cover in tests: `fromHour` inside an event; inside a protected block; before `dayStart`; at/after `dayEnd`; zero free gaps; exact-fit gap; buffer pushing past `dayEnd`; midnight-spanning protected block clamped.

**`DurationParser.swift`** — pure, `Sendable`
- Recognizes `30m`, `30min`, `1h`, `1.5h`, `1h30`, `2h30m`, word forms ("half an hour", "quick"→15, "a bit"→15).
- Returns `(minutes: Int, matchedRange: Range?)` so the title can strip the duration token.
- No match → `nil` → caller uses `defaultDurationMin`.

**`TaskClassifier.swift`** — pure, `Sendable`
- Keyword table → `(symbol: String, hue: EventHueName, kind: EventKind)`, first-match priority.
  - call/meeting/sync → `video.fill` / `lilac` / `.focus`
  - email/write/draft/proposal/doc → `pencil` / `sky` / `.focus`
  - lunch/eat/dinner/breakfast/coffee → `fork.knife`/`cup.and.saucer.fill` / `amber` / `.passive`
  - walk/run/gym/move → `figure.walk` / `sage` / `.recovery`
  - read/learn/study → `book.fill` / `plum` / `.focus`
  - breathe/rest/break → `leaf.fill` / `mint` / `.recovery`
- Fallback: `calendar` / `sky` / `.focus`.
- Reuses `AppGlyph` symbol names from `EventHue.swift`.

### 4.2 `Features/QuickAdd/`

**`Models/QuickAddDraft.swift`** — `Sendable` value type: raw text, resolved title (token stripped), durationMin (parsed or overridden), suggested symbol/hue/kind.

**`ViewModels/QuickAddViewModel.swift`** — `@Observable @MainActor`
- State: `rawText`, `draft`, `overrideDurationMin?`, `previewOutcome: PlacementOutcome?`, `presentedError: AppError?`.
- Holds the `ModelContext` (injected via `@Environment(\.modelContext)` from the view, or passed in).
- `func recompute(events:protectedBlocks:date:now:)` → builds `[BusyInterval]`, runs parser/classifier/engine, sets `previewOutcome`. Called on text change and duration-override change (live preview).
- `func confirm()` → on `.placed`, insert `ScheduledEvent`; on `.budgetExceeded`, insert `JarItem` + set gentle message; on `.noFitToday`, surface `AppError.noFitToday` with two actions.
- `func saveForLater()` / `func scheduleTomorrow()` → fallback actions.

**`Views/QuickAddSheet.swift`** — presented from the capture bar
- Text field (autofocus), live preview row (icon chip + tint + "Today HH:MM · Nm"), duration stepper/segmented override, primary "Add" button.
- Budget-exceeded and no-fit states render inline as calm banners with the two alternatives (never modal alerts) — copy sourced from `AppError`.
- VoiceOver: announces the proposed placement ("Draft proposal, 14:00, 30 minutes").

### 4.3 Integration points
- **`CaptureBarView`**: add `var onCaptureTap: (() -> Void)? = nil`; make the plus + hint a button that calls it. (Mic stays out of scope.)
- **`TimelineScreen` / `TimelineContent`**: add `@State private var showQuickAdd`; present `QuickAddSheet`; pass the day's `events` + a `@Query` of `ProtectedBlock` + `selectedDate` + `now` into the sheet's recompute.
- **`DebugSeedData`**: add 2–3 `ProtectedBlock` seeds (e.g., sleep 23:00→07:00, recovery block) so placement avoidance is visible/testable in previews.

---

## 5. Step-by-step plan

> Order is dependency-driven: pure logic first (testable in isolation), then the write path,
> then UI, then wiring. Each step states its verify check.

### Step 1 — Scheduling primitives + constants
- Add `SchedulingConstants`, `BusyInterval`, `PlacementRequest`, `PlacementOutcome`.
- **Verify**: builds; types are `Sendable`; no SwiftData import in `Core/Scheduling`.

### Step 2 — `PlacementEngine` (no UI, no models)
- Implement the gap-finding algorithm against `[BusyInterval]`.
- **Verify**: unit tests pass for all §4.1 edge cases (place-at-now, blocked→next, buffer respected, protected avoidance, no-fit→largest gap, budget-exceeded, midnight clamp).

### Step 3 — `DurationParser`
- Implement token recognition + title-strip range.
- **Verify**: table-driven unit tests (`"call mom 30min"` → 30 + stripped title; `"1h30 deep work"` → 90; `"quick email"` → 15; `"lunch"` → nil→default).

### Step 4 — `TaskClassifier`
- Implement keyword→(symbol, hue, kind) with fallback.
- **Verify**: unit tests for each category + fallback; symbols resolve via `AppGlyph`.

### Step 5 — Snapshot mapping helpers
- `ScheduledEvent` → `BusyInterval`; `ProtectedBlock` → projected `BusyInterval` for a given date (apply `applies(onWeekday:)`, clamp `endHour` to day window).
- **Verify**: unit test — a sleep block 23:00→07:00 projects to a single clamped interval at the day edges; a block whose `weekdayMask` excludes the target day projects to nothing.

### Step 6 — `QuickAddViewModel` (write path)
- Wire parser + classifier + engine; implement `recompute`, `confirm`, `saveForLater`, `scheduleTomorrow`. First app writes (`insert` `ScheduledEvent` / `JarItem`).
- **Verify**: VM unit test with an in-memory `ModelContainer` (reuse `DebugSeedData` pattern): confirm a placed event inserts one `ScheduledEvent` at the expected time; budget-exceeded inserts a `JarItem` and inserts no event.

### Step 7 — `QuickAddSheet` UI
- Build the input + live preview + duration override + calm fallback banners.
- **Verify**: SwiftUI preview renders placed / budget-exceeded / no-fit states; duration override re-runs preview; build clean (SwiftLint + `build_sim`).

### Step 8 — Capture bar + timeline wiring
- Add `onCaptureTap` to `CaptureBarView`; present the sheet from `TimelineContent`; add `@Query` for `ProtectedBlock`; seed protected blocks in `DebugSeedData`.
- **Verify**: in the simulator, tapping the capture bar opens Quick Add; typing "call Sam 30m" previews a slot avoiding seeded events/protected blocks; Add inserts the event and the timeline updates live.

### Step 9 — Accessibility + Reduce Motion + RTL pass
- VoiceOver labels for the preview and fallback actions; `.leading/.trailing` only; no slide-in under Reduce Motion.
- **Verify**: VoiceOver reads the proposed placement; Reduce Motion suppresses sheet motion per NFRs.

### Step 10 — Test/coverage sweep + plan close-out
- Fill coverage gaps; confirm engine/parser/classifier ≥ 80%.
- **Verify**: `swift_package_test` (or `test_sim`) green; update this plan's status to Complete.

---

## 6. Challenges & solutions

| Challenge | Risk | Solution |
|-----------|------|----------|
| Buffer + protected + day-window interaction in slot-finding | High (core correctness) | Pad-then-merge model: expand each busy interval by buffer, clamp, merge, take complement. New event needs only `dur` in a gap → buffers are automatic. |
| Protected blocks are recurring templates spanning midnight | Med | Project per-date via `applies(onWeekday:)`; clamp `endHour > dayEnd` and `startHour < dayStart` to the window; a block fully outside the window projects to nothing. |
| "Place at now" when now is inside a busy interval / past dayEnd | Med | `earliest = max(now, dayStart)`; if now is blocked, fall through to "first gap ≥ dur after now"; if `now ≥ dayEnd`, return `.noFitToday`. |
| Budget cap counting | Low | Count only `EventKind.focus` for the target day (per model comment); pass as `focusCount`. |
| <1s placement NFR | Low | Pure CPU over a handful of intervals — trivially met; no backgrounding (D2). |
| First writes introduce concurrency surface | Med | Engine stays pure/Sendable; writes on `@MainActor` context (D2); no shared mutable state. |
| NLP false matches (icon/tint/duration) | Low | Deterministic first-match keyword table + sensible fallback; override available for duration; classification is a *suggestion*, not a gate. |
| Cross-VM coordination after write | Low | Timeline `@Query` auto-refreshes post-insert; no manual signaling needed. |

---

## 7. Effort estimate

| Step | Estimate |
|------|----------|
| 1 Primitives | 0.5 d |
| 2 Engine + tests | 1.5–2 d |
| 3 Duration parser + tests | 1 d |
| 4 Classifier + tests | 0.5–1 d |
| 5 Snapshot mapping + tests | 0.5 d |
| 6 QuickAddViewModel + write tests | 1 d |
| 7 QuickAddSheet UI | 1–1.5 d |
| 8 Capture bar + timeline wiring | 1 d |
| 9 Accessibility / Reduce Motion / RTL | 0.5 d |
| 10 Coverage sweep + close-out | 0.5 d |
| **Total** | **~8–9.5 working days** |

Aligns with F2's share of the PRD Phase 2 (3–4 weeks for F2 + F3).

---

## 8. Open questions — resolved 2026-05-27

| # | Question | Decision |
|---|----------|----------|
| Q1 | Budget cap in F2? | **Minimal cap + redirect now.** `Scheduling.defaultFocusCap = 4` + engine redirect to Save for Later. No progress indicator or settings until F7. |
| Q2 | `ModelActor` for writes? | **`@MainActor` context** (D2). Revisit with bulk writes / sync in Phase 5. |
| Q3 | Quick Add presentation? | **Focused sheet** with live preview, duration override, and calm fallback banners. |
| Q4 | Feature module location? | **`Features/QuickAdd/`** (D4) — separate from Timeline. |
| Q5 | Seed `ProtectedBlock`s in DEBUG? | **Yes** — sleep + one recovery block. |
| Q6 | F3 "Convert to event" UI now? | **Engine API only** (D5). No Convert UI until F3 is planned. |
| Q7 | Wire `Route.eventDetail` / tap-to-edit? | **Deferred.** Stub stays. |
| Q8 | Transition buffer length? | **10 min both sides.** `Scheduling.transitionBufferMin = 10`. |

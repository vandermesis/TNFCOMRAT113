# Product Requirements Document: Cognitive Prosthetic Daily Planner

## Executive Summary

A daily planner designed from the ground up as a **cognitive prosthetic** for neurodivergent users — specifically those with ADHD and Autism. Unlike conventional calendars that present a blank schedule and demand executive function, this app proactively manages time estimation failures, task-switching costs, and cognitive overload through automation and gentle support systems.

The app has two primary screens: a **Timeline View** (full-day scroll with a live "Now" indicator) and a **Save for Later** action sheet (a brain dump cloud for unscheduled captures). Its engine automates scheduling decisions, adjusts to real life when plans drift, and communicates exclusively through calm, supportive language.

---

## Problem Statement

People with ADHD and Autism face specific, predictable failures with conventional calendars:

| Struggle | Root Cause | How Apps Fail Today |
|----------|-----------|---------------------|
| Decision paralysis | Executive dysfunction | Blank schedule requires explicit planning decisions |
| Time blindness | Poor time estimation | No accommodation when tasks run long |
| Shame spiral | Rigid schedule breaks emotionally | Hard failure when plan is missed, no recovery path |
| Over-scheduling | Optimism bias / hyper-focus | No cap on how much can be scheduled |
| Forgetting self-care | Interoception deficits | Meals, sleep, recovery never protected |
| Cognitive overload | Sensory processing differences | Dense information layouts, harsh alarms |
| Lost ideas | Working memory limitations | Capture requires scheduling decisions upfront |

Existing apps assume executive function the user may not have. This app assumes the user **doesn't have it**, and fills in the gap.

---

## Target Users

**Primary — Adults with ADHD**

- Experience time blindness and task initiation difficulty
- Lose track of "Now" during the day
- Over-schedule and then crash when plans break
- Need momentum-preserving tools when reality diverges from the plan

**Secondary — Autistic Adults**

- Need predictable structure and protected downtime to prevent burnout
- May struggle with interoception (forgetting to eat, sleep, or recover)
- Benefit from reduced information density and sensory calm
- Require non-punitive, predictable communication

**Tertiary — Self-identifying neurodivergent individuals** who recognize these patterns without a formal diagnosis.

---

## Success Metrics

| Metric | Target | Measurement |
|--------|--------|-------------|
| DAU / MAU ratio | ≥ 40% | Anonymous analytics |
| Events added via Quick Add | ≥ 60% of all events | Feature tracking |
| Save for Later → Scheduled conversion | ≥ 30% within 7 days | Feature tracking |
| Overrun events auto-resolved | ≥ 80% without manual edit | Feature tracking |
| Daily Budget not exceeded | ≥ 70% of active days | Feature tracking |
| App Store rating | ≥ 4.5 stars | App Store Connect |
| Crash-free rate | ≥ 99.5% | Crash reporting |

---

## Core Features

---

### F1: Timeline View (P0)

**Description**: The primary screen. A scrollable full-day view with a live "Now" indicator line. Makes "where am I in my day" instantly visible without cognitive effort.

**User Stories**:

- As a user with ADHD, I want to see exactly where I am in my day at a glance, so I don't lose track of time.
- As a user, I want to see what's coming next without having to scroll or think.
- As an autistic user, I want protected blocks (sleep, meals) to be clearly visible so I know they're safe.

**Acceptance Criteria**:

- [ ] Current time indicator line updates every minute
- [ ] App opens with the timeline scrolled to show current time with ~1 hour of past context above
- [ ] "Now" block (current or next event) is visually distinct from future events
- [ ] Protected blocks render as non-tappable zones with a distinct visual treatment
- [ ] Each event shows: SF Symbol icon, title, tint color, and duration
- [ ] Tint token system renders correctly in high contrast mode
- [ ] No scheduled event can visually overlap a protected block
- [ ] Reduce Motion is respected — no auto-scrolling animations when enabled

**Technical Requirements**:

- SwiftData fetch of daily events, sorted by start time
- Live clock via `TimelineView` or `Timer`
- Scroll position management via `ScrollViewReader`
- Custom `Canvas` or `ZStack` layout for the time grid and event blocks

---

### F2: Quick Add + Smart Placement (P0)

**Description**: A persistent toolbar input for rapid event capture. The user types raw text; the app places the event automatically. Eliminates the "paralysis of choice" when facing a blank schedule.

**User Stories**:

- As a user with ADHD, I want to capture a task instantly without deciding when it happens, so the thought isn't lost.
- As a user, I want the app to find the right time slot so I don't have to think about it.
- As a user, I want the app to suggest an icon and color so I don't have to choose.

**Smart Placement Algorithm**:

1. Parse raw input for duration hints (e.g., "30min", "1h", "quick")
2. Default duration if none found: 30 minutes
3. Try to place at current time
4. If blocked by existing event or protected block → find next open slot after current time
5. Apply transition buffer before and after the new event
6. Check Daily Budget cap — if Focus cap reached, redirect to Save for Later with explanation
7. If no slot available today → offer "Schedule for tomorrow" or "Save for Later"

**Acceptance Criteria**:

- [ ] Quick Add toolbar is always accessible from Timeline view (one tap)
- [ ] Placement completes within 1 second of user confirmation
- [ ] SF Symbol auto-suggested from task text (keyword matching)
- [ ] Tint token auto-assigned based on inferred task type
- [ ] Placement never violates a protected block
- [ ] If no slot available, clear non-punitive message with two alternatives
- [ ] Duration can be overridden before confirming placement

---

### F3: Save for Later (P0)

**Description**: A brain dump capture zone. Ideas, tasks, and thoughts that don't need immediate scheduling are stored here as a visual "cloud." No time pressure, no decisions required.

**User Stories**:

- As a user with ADHD, I want to dump a thought instantly so my brain can let go of it.
- As a user, I want a "parking lot" for tasks that I'll schedule when I'm ready.
- As a user, I want to convert a Save for Later item to a real event without re-typing it.

**Acceptance Criteria**:

- [ ] Save for Later opens as an action sheet over the Timeline view
- [ ] Adding an item requires ≤ 3 taps from anywhere in the app
- [ ] Items displayed as a visual cloud layout (not a rigid list)
- [ ] Each item: title, optional icon, created date
- [ ] Actions per item: Convert to event (triggers Smart Placement), Edit, Delete
- [ ] Items persist indefinitely with CloudKit sync
- [ ] No empty state shame — a welcoming message when cloud is empty

---

### F4: Overrun Handling / Dynamic Adjustment (P0)

**Description**: When the current task runs past its scheduled end time, the app gently detects this and offers to shift subsequent events forward. Prevents the "shame spiral" when a rigid plan breaks.

**User Stories**:

- As a user with ADHD, I want the app to adjust my schedule when I run over, so I don't feel like I've failed and abandon the rest of the day.
- As a user, I want a flexible schedule that flows around real life rather than breaking.

**Detection Logic**:

- Monitor: current time vs. scheduled end time of active (current) event
- Threshold: 5 minutes past end time without the event being marked complete
- Prompt appears as a non-blocking gentle banner

**Cascade Shift Rules**:

- Shift all subsequent events forward by the overrun delta
- Skip over protected blocks (events shift past them, not into them)
- If shifting would compress an event below its minimum duration: alert user for manual resolution
- Never delete or lose an event — preserve all data

**Acceptance Criteria**:

- [ ] Overrun detected within 5 minutes of scheduled end time
- [ ] Prompt language is non-punitive (no "late", "behind", "failed")
- [ ] One-tap cascade shift available in the prompt
- [ ] Shift skips protected blocks correctly
- [ ] User can dismiss without taking any action — no forced interaction
- [ ] Dismissed prompt does not re-appear for the same overrun
- [ ] Undo available for 30 seconds after cascade shift

---

### F5: Protected Time Blocks (P0)

**Description**: System-defined anchors for essential self-care that the scheduling engine never violates. Protects sleep, meals, and recovery from being eroded by task scheduling.

**Built-in Protected Block Types**:

- Sleep
- Breakfast / Lunch / Dinner
- Recovery / Downtime
- (User can define custom protected blocks)

**User Stories**:

- As an autistic user, I want sleep and meals to be non-negotiable anchors that no task can overwrite.
- As a user who forgets to eat, I want the app to guarantee meal times are always visible and protected.

**Acceptance Criteria**:

- [ ] Protected blocks visible on Timeline as distinct, non-editable zones
- [ ] Smart Placement never places events inside a protected block
- [ ] Cascade shift never pushes tasks into protected blocks
- [ ] Protected blocks configurable in settings: type, start time, duration
- [ ] Default protected blocks pre-configured during onboarding
- [ ] Visual treatment: softer, lower contrast than regular events — present but not dominant
- [ ] VoiceOver announces protected blocks as "Protected: [type]"

---

### F6: Gentle Guide System (P0)

**Description**: Contextual, non-blocking nudges that surface at the right moment with supportive language. Never punitive, never nagging, never modal.

**Guide Categories**:

| Category | Tone | Example |
|----------|------|---------|
| `.calm` | Neutral, informational | "You've got 2 hours of open time this afternoon." |
| `.attention` | Gentle heads-up | "This day is carrying a lot. Protecting recovery may make tomorrow feel easier." |
| `.encouragement` | Warm, positive | "Nice work getting that on the calendar." |
| `.overload` | Caring warning | "You've hit your focus limit. New tasks are going to Save for Later." |

**User Stories**:

- As a user with ADHD, I want gentle, supportive feedback that doesn't trigger shame when I'm struggling.
- As an autistic user, I want predictable, calm communication — no surprises, no urgency.

**Acceptance Criteria**:

- [ ] Guide tips appear as non-blocking banners (never modal alerts)
- [ ] Maximum 2 guide tips surfaced per active session
- [ ] Tips can be dismissed with one tap
- [ ] All guide tips can be disabled in settings
- [ ] No guide tip uses words: "late," "behind," "failed," "missed," "overdue"
- [ ] Tips are contextual (triggered by real app state, not random)
- [ ] Reduce Motion: banner appears without slide animation if enabled

---

### F7: Daily Budget Snapshot (P0)

**Description**: A lightweight daily cognitive load indicator with a configurable cap on Focus items. Prevents over-scheduling by gently redirecting excess items to Save for Later.

**Key Concepts**:

- **Focus Item**: Any event that requires active cognitive effort (excludes protected blocks and passive events)
- **Daily Cap**: User-defined maximum Focus items per day (default: 4)
- **Simplified Mode**: Reduces visual density to essentials when user feels overwhelmed

**User Stories**:

- As a user with ADHD, I want the app to stop me from over-scheduling, since I always think I can do more than I can.
- As a user feeling overwhelmed, I want to switch to a simpler view that shows less.

**Acceptance Criteria**:

- [ ] Focus item cap configurable in settings (range: 1–8, default: 4)
- [ ] Budget indicator visible on Timeline (soft progress indicator, not a harsh counter)
- [ ] When cap reached: Quick Add redirects to Save for Later with non-punitive explanation
- [ ] Simplified Mode toggle accessible from Timeline
- [ ] Simplified Mode hides: event descriptions, buffer indicators, secondary metadata
- [ ] Simplified Mode persists until manually toggled off (or new day)
- [ ] Budget indicator accessible via VoiceOver: "3 of 4 focus items scheduled"

---

## Non-Functional Requirements

### Performance

- Cold launch: < 2 seconds
- Warm launch: < 0.5 seconds
- Timeline scroll: 60fps (120fps on ProMotion displays)
- Quick Add placement: < 1 second end-to-end
- Overrun detection latency: < 5 minutes

### Accessibility

- Full VoiceOver support with meaningful accessibility labels
- Dynamic Type: all text scales, no clipping or truncation
- High Contrast Mode: all tint tokens remain distinguishable
- Reduce Motion: all animations suppressed or replaced with crossfades
- Minimum touch target: 44×44pt for all interactive elements
- Color blindness: tint tokens never used as the **only** differentiator — always paired with icon or label
- No flashing animations or high-intensity motion under any setting

### Sensory Design

- No sounds by default
- No badge notifications (use in-app Gentle Guide instead)
- Color palette: calming, desaturated defaults; avoid harsh reds except for genuine errors
- Animation duration: < 300ms, ease-in-out curves

### Data & Privacy

- All scheduling data local + CloudKit — no external servers
- No third-party analytics SDKs
- No data sold or shared
- CloudKit private database only (never public)

### Localization

- English for v1
- RTL layout support built in from the start (do not retrofit later)

---

## Technical Constraints

- Swift 6.0 with strict concurrency (`Sendable`, `actor` isolation)
- SwiftUI only — no UIKit unless a capability is genuinely unavailable in SwiftUI
- SwiftData for local persistence, CloudKit for sync
- iOS 26.0 minimum deployment target
- macOS 26.0 (Mac Catalyst or native, TBD)
- MVVM architecture with `@Observable` ViewModels
- `NavigationStack` with type-safe `Route` enum
- Typed `AppError` conforming to `LocalizedError`
- No force unwrapping without documented justification

---

## Out of Scope (v1.0)

- Apple Calendar / EventKit bi-directional sync
- Push notifications (Guide tips are in-app banners only)
- watchOS companion app
- Home Screen or Lock Screen widgets
- Shared / collaborative calendars
- Time tracking or detailed personal analytics
- AI/LLM integration (NLP is local pattern-matching only)
- Social features of any kind
- Recurring event templates (v2 candidate)

---

## Timeline

No fixed ship date — quality and neurodivergent-appropriate design take precedence over speed.

| Phase | Deliverable | Estimated Duration |
|-------|-------------|-------------------|
| 1 | Core scaffold, SwiftData schema, Timeline View | 2–3 weeks |
| 2 | Quick Add + Smart Placement + Save for Later | 3–4 weeks |
| 3 | Protected Blocks + Overrun Handling | 2–3 weeks |
| 4 | Gentle Guide System + Daily Budget Snapshot | 2–3 weeks |
| 5 | CloudKit sync, accessibility pass, polish | 3–4 weeks |
| 6 | Beta testing with neurodivergent users | 4–6 weeks |
| 7 | App Store submission | 1 week |

**Estimated total**: 4–6 months

Beta testing (Phase 6) is treated as a feature, not a checkbox. Feedback from neurodivergent beta users may revise any acceptance criteria above.

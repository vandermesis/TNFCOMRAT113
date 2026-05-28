# Feature Specification: Timeline View + Gravity Cloud (F1 + F3)

**Status**: In Progress
**Priority**: P0
**PRD Reference**: F1 (Timeline View), F3 (Save for Later)
**Author**: Marek Skrzelowski
**Last Updated**: 2026-05-27
**Design Handoff**: `TNFCOMRAT13-handoff.zip` → `Time Navigator.html`

---

## Design direction (locked)

From handoff post-it: *"Direction locked. Timeline = Day Stack with every-hour rail and ghost
suggestions in the free time. Jar = Gravity Cloud as a bottom-sheet over the timeline, with
three heights driving the interaction."*

---

## 1. Day Stack — home screen

### Layout

Fixed full-day view. 00:00–23:59 = 24 hours, **no scrolling**. The entire day fits on one screen
so the user always has temporal context without gesture overhead.

| Constant | Value | Notes |
|----------|-------|-------|
| Day start | 00:00 | h = 0 |
| Day end | 23:59 | h = 24 exclusive |
| Total hours | 24 | |
| Points per hour | `availableHeight / 24` | ~27.4pt on a 874pt device |
| HOUR_X (label left) | 14pt | |
| RAIL_X (spine x) | 62pt | |
| TILE_LEFT | 88pt | event tiles start here |
| TILE_RIGHT | `screenWidth – 28pt` | 374pt on 402pt screen |
| Header height | ~138pt (incl. status bar) | computed from safe-area |
| Capture bar height | ~74pt | 10 + 54 + 10 |

> **Q1 revision**: Original plan said 60pt/hour (scrollable). The design uses ~27.4pt/hour with
> a fixed whole-day view. The fixed view is a deliberate ADHD/autism UX choice — "see your
> entire day without scrolling."

### Hour rail

- Vertical spine: 2px, `T.hairline`, at `x = RAIL_X`
- Hour dots: 8×8pt circles at each hour tick
  - Even hours: `T.ink3` border, 2px
  - Odd hours: `T.hairline` border, 2px
- Hour labels: right-aligned text, 12pt, weight 700
  - Even hours: `T.ink2`
  - Odd hours: `T.ink3`
- Reduce Motion: no change (purely positional)

### Event tiles

Each event tile:
- `left = TILE_LEFT`, `top = y(for: event.startHour)`
- `width = TILE_RIGHT – TILE_LEFT`
- `height = max(36, duration_hours × pxPerHour – 4)`
- Radius: 14pt
- **Left color rail**: 5pt wide, full height, `hue.mid` color
  - Top-left radius 13, bottom-left radius 13
- **Time label**: 56pt wide center-aligned, 12pt bold, `hue.ink`
  - Past events: strikethrough
- **Big icon**: centered in remaining horizontal space; SF Symbol sized by height
  - height ≥ 70: iconSize 38pt; ≥ 50: 32pt; else 28pt
- **Background**: NOW = `#ffffff`; else `hue.soft`
- **Border**: NOW = `2px solid T.ink`; else `1px solid hue.mid`
- **Shadow**: NOW = amber glow `rgba(196,147,79,0.22)` 24pt; else hairline `1pt`
- **Opacity**: past = 0.6; present/future = 1.0
- **NOW callout** (current tile only): `NowDot` + "NOW" label in amber, top-right corner
- **Duration pill** (if height ≥ 48): bottom-right, white background, 11pt bold, `hue.ink`

### Ghost suggestions

Rendered **behind** event tiles (lower z-order) in future free-time gaps:
- Only shown for future gaps (not past)
- Min gap height: 22pt (otherwise skip)
- Background: `repeating-linear-gradient(135deg, transparent 0 6px, hue.soft×0.6 6px 7px)`
- Border: `1.5px dashed hue.mid`
- Duration label: "Nm FREE", 11pt, bold, `hue.ink`
- Suggestion label (if gap ≥ 40pt height): "try · {label}", 11pt, `T.ink2` — class `.tnf-secondary` (hidden in Simplified mode)
- Candidate selection: ≥60m → walk/sage; ≥40m → read/plum; ≥25m → breathing/mint; ≥15m → coffee/coral

### NOW line

Three treatments available (`nowLine` prop): **dashed** (default locked), glow, chip.

**Dashed (default)**:
- Dashed amber line from `RAIL_X – 16` to right edge, at `y(for: nowHour)`
- `NowDot` centered on the spine at the same y

**NowDot** (reused across all screens):
- Inner circle: 14pt, `T.now` (`#2a261f`), halo: `T.paper` 4pt ring + `T.nowRing` 1pt ring
- Outer ring: 26pt, `T.nowRing` at 35% opacity, slow pulse (`scale: 1.35, opacity: 0`) every 2.4s ease-in-out
- Reduce Motion: no pulse animation (ring is static)
- Implemented as `TimelineView(.periodic(every: 60))` wrapper so only the indicator
  re-renders each minute; the rest of the timeline is static

### App header

- Height: cleared dynamically via SwiftUI safe area (`ignoresSafeArea: .top` on parent)
- Leading: compass icon in 44×44 card (radius 14, shadow1)
- Title: "Today", 22pt, weight 800, `T.ink`
- Subtitle (`.tnf-secondary`): "Tue 23 May · whole day", 14pt, weight 500, `T.ink2`
- Trailing: `DayPickerPill` (↑ TUE 23 ↓)

### Capture bar

- `[amber circle + plus] [hint text] [mic icon] [divider] [jar icon]`
- Bar: `T.card` background, radius 999, `T.shadow2`
- Tapping the jar icon opens the Gravity Cloud sheet
- Hint text: "Add to timeline…", 16pt, `T.ink2`

---

## 2. Gravity Cloud — bottom sheet

One `Sheet` component in three heights, rendered as an overlay over the Day Stack.

### Sheet heights

| State | Height | Description |
|-------|--------|-------------|
| Peek | 460pt | Half-height glance at the cloud |
| Lifted | 740pt | Full field, axis labels prominent |
| Drag | 196pt | Sheet collapses; bubble floats on timeline |

### Sheet container

- Top radius: 28pt both corners
- Shadow: `0 –10px 40px rgba(42,38,31,0.18)`
- Scrim: `rgba(42,38,31, dim)` + `backdropFilter: blur(2px)` over timeline
  - Peek: dim = 0.16; Lifted: dim = 0.10; Drag: dim = 0.03
- Grabber: pill (44×5pt, `T.ink3` at 50% opacity), centered, 8pt from top
- Background: `T.paper`

### Gravity field

An **effort × energy** 2D field. X-axis = effort (left = easy, right = hard). Y-axis = energy
(top = high energy, bottom = low energy). Axis labels:

| Corner | Big | Small |
|--------|-----|-------|
| Top-left | Restful | ↑ light |
| Top-right | Joy | quick · light |
| Bottom-left | Quick | under 15m |
| Bottom-right | Heavy | deep work |

- Field: `radial-gradient(circle at 50% 50%, T.cardSoft, T.paper)`, radius 22, hairline border
- Dashed cross-axes: 1.5px `T.hairline` at 50% horizontal and vertical
- Bubble layout: force-directed relaxation (60 iterations of O(n²) separation pushes)

### Bubble (JarBubble)

- Size: `max(36, min(62, 36 + effort × 38))` pt diameter
- Shape: circle, `hue.soft` background, `1.5px hue.mid` border
- Shadow: `0 4px 12px rgba(42,38,31,0.08), inset 0 1px 0 rgba(255,255,255,0.7)`
- Icon: centered SF Symbol at `max(20, size × 0.42)`
- Label: 10pt bold `hue.ink`, shown only if `size > 50pt` (clipped/ellipsis)
- Dragging state: scale 1.08, ring border `3px hue.ink`, larger shadow

### Sheet header

- 38×38 icon: amber `tray.fill` in `T.amberSoft` card (radius 12)
- Title: "Jar", 20pt bold `T.ink`
- Count: "{n} ideas waiting · sort by feel", 12pt `T.ink2`
- Trailing: varies by state

### Drag state (state C)

When dragging:
1. Sheet collapses to 196pt (compact icon strip of remaining items)
2. The lifted bubble floats above the timeline at the candidate slot's midpoint
3. A dashed slot highlight appears on the timeline (style matches ghost suggestions but with solid dashed border of the bubble's hue)
4. A dashed SVG connector line runs from the bubble to the slot
5. A suggestion banner near the header: "Best slot for {item}: {time} · drag to override"

---

## 3. Design tokens

All token values from `tnf-system.jsx` / `T{}` object:

### Surfaces
| Token | Hex | Use |
|-------|-----|-----|
| `T.paper` | `#f3eee4` | Page/screen background |
| `T.paper2` | `#ebe5d8` | Receding zones |
| `T.card` | `#fbf8f1` | Raised surface / card |
| `T.cardSoft` | `#f7f3ea` | Soft card variant |

### Ink
| Token | Hex | Use |
|-------|-----|-----|
| `T.ink` | `#2a261f` | Primary text (warm dark) |
| `T.ink2` | `#6b6357` | Secondary text |
| `T.ink3` | `#a8a094` | Tertiary / disabled |
| `T.hairline` | `rgba(42,38,31,0.10)` | Dividers, borders |

### Semantic palette
| Token | Hex | Soft | Use |
|-------|-----|------|-----|
| `T.sage` | `#6e8d6f` | `#d9e3d4` | Protected / recovery / calm |
| `T.sky` | `#4d7da9` | `#d7e4ef` | Focus / work |
| `T.amber` | `#c4934f` | `#f0e0c3` | NOW / attention / warning |
| `T.plum` | `#8e6a8a` | `#e6dce5` | Creative / joy |

### Event hues (per-event color triples: ink / soft / mid)
| Name | ink | soft | mid |
|------|-----|------|-----|
| amber | `#a26d2c` | `#f4d9a3` | `#e8b56e` |
| sage | `#3f5b40` | `#cfe1cc` | `#9fc09c` |
| sky | `#2c4f74` | `#cbdcec` | `#9cbed8` |
| plum | `#5d4259` | `#e4d2e3` | `#c79cc6` |
| mint | `#326253` | `#cee8da` | `#9fceb9` |
| ochre | `#7c6924` | `#efe2a3` | `#dbc56e` |
| coral | `#9c4e35` | `#f4cebf` | `#e09a82` |
| lilac | `#4a4374` | `#dad4ec` | `#b3a8d8` |

### Typography
- Primary font: **Atkinson Hyperlegible** (bundle required; fallback: system-ui)
- Dyslexia mode: **OpenDyslexic** (bundle required; toggled via accessibility setting)
- Weights: 500 (medium), 700 (bold), 800 (extrabold) — no italics

### Geometry
| Token | Value |
|-------|-------|
| r1 | 12pt |
| r2 | 18pt |
| r3 | 24pt |
| r4 | 32pt |
| shadow1 | `0 1px 0 rgba(42,38,31,0.04), 0 2px 6px rgba(42,38,31,0.04)` |
| shadow2 | `0 1px 0 rgba(42,38,31,0.05), 0 6px 16px rgba(42,38,31,0.07)` |

---

## 4. Icon-to-SF Symbol mapping

| Design glyph | SF Symbol |
|-------------|-----------|
| shield | `shield` |
| target | `target` |
| fork | `fork.knife` |
| wave | `waveform` |
| moon | `moon.fill` |
| video | `video.fill` |
| book | `book.fill` |
| walk | `figure.walk` |
| spark | `sparkles` |
| pen | `pencil` |
| note | `note.text` |
| mug | `cup.and.saucer.fill` |
| phone | `phone.fill` |
| mountain | `mountain.2.fill` |
| leaf | `leaf.fill` |
| guitar | `music.note` |
| plus | `plus` |
| mic | `mic.fill` |
| search | `magnifyingglass` |
| check | `checkmark` |
| compass | `location.north.fill` |
| sliders | `slider.horizontal.3` |
| jar | `tray` |
| x | `xmark` |
| undo | `arrow.uturn.backward` |
| arrow-up | `chevron.up` |
| arrow-down | `chevron.down` |

---

## 5. Accessibility requirements

- Font: Atkinson Hyperlegible (dyslexia-tested); Dynamic Type via `.font(.custom(..., relativeTo:))`
- Touch targets: minimum 44×44pt for all interactive elements
- VoiceOver: events announce as "{title}, {startTime}–{endTime}, {duration}"
- VoiceOver: protected blocks announce as "Protected: {type}"
- VoiceOver: NOW indicator announces as "Current time: {time}"
- Reduce Motion: `NowDot` pulse suppressed; no auto-scroll animations
- High Contrast: all hue triples remain distinguishable; never color as sole differentiator
- Color blindness: each event hue paired with a distinct SF Symbol shape
- Simplified Mode: `.tnf-secondary` elements hidden (ghost suggestion labels, header subtitle)
- RTL: use `.leading`/`.trailing` throughout — no hardcoded `.left`/`.right`

---

## 6. Seed data (DEBUG only)

```
Morning routine  | 07:30–08:15 | sage  | shield  | protected
Draft proposal   | 09:00–10:30 | sky   | target  | focus
Client call      | 10:45–11:30 | lilac | video   | focus
Lunch            | 12:00–13:00 | amber | fork    | protected
Reset break      | 13:15–13:45 | mint  | wave    | protected
Deep work        | 14:00–15:30 | ochre | target  | focus
Coffee w/ Sam    | 16:00–16:45 | coral | mug     | social
Walk             | 18:30–19:30 | sage  | walk    | recovery
Wind down        | 22:00–23:00 | plum  | moon    | protected
```

Jar items seed: Plan trip (sky/mountain), Pricing page (sky/pen), Learn guitar (plum/music.note),
Call dentist (amber/phone), Email Jay (amber/note.text), Order coffee (coral/mug), Breathing 5m
(mint/leaf), No screens (mint/moon), Long walk (sage/walk), Sketch (lilac/sparkles), Read 20m
(plum/book), Coffee w/ Sam (coral/mug).

---

## 7. Error states (from tnf-details.jsx)

Three scheduling error states defined in the design (implement with F2/F4):
- **Conflict on drop**: coral warning border on conflicting tile; "Overlaps {event}" banner; Push / Cancel actions
- **No fit today**: friendly explainer with item's size vs. biggest open window; Look tomorrow / Block / Keep in jar actions
- **Past slot refusal**: "That's already past. Drop later in the day, or log it as done."; gentle `undo` icon on bubble

---

## 8. Open questions

- [ ] **Simplified mode toggle**: where does the user turn it on? (Design shows it as a dev knob; needs a real UI entry point, possibly in the capture bar or from a header menu)
- [ ] **Dyslexia mode**: same — needs user-facing toggle. Consider Settings screen (F5).
- [ ] **NowLine variant**: dashed is locked default; glow / chip are explorations. Keep as a hidden developer option for now.
- [ ] **DayPickerPill interaction**: does tapping it open a date-picker? Deferred to F2.

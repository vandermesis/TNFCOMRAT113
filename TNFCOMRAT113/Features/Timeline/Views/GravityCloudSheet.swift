import SwiftUI

enum JarState: Equatable {
    case hidden
    case peek    // 460pt — half-height glance
    case lifted  // 740pt — full field
    case drag    // 196pt — compact strip while dragging a bubble
}

// Gravity Cloud bottom sheet. Overlays the Day Stack at three heights.
struct GravityCloudSheet: View {
    @Binding var state: JarState
    let items: [JarItem]

    private var sheetHeight: CGFloat {
        switch state {
        case .hidden: return 0
        case .peek:   return 460
        case .lifted: return 740
        case .drag:   return 196
        }
    }

    private var scrimOpacity: Double {
        switch state {
        case .hidden: return 0
        case .peek:   return 0.16
        case .lifted: return 0.10
        case .drag:   return 0.03
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if state != .hidden {
                // Scrim
                T.ink
                    .opacity(scrimOpacity)
                    .blur(radius: 2)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                            state = .hidden
                        }
                    }
                    .transition(.opacity)
                    .allowsHitTesting(state != .drag)

                // Sheet panel
                sheetPanel
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: state)
    }

    private var sheetPanel: some View {
        VStack(spacing: 0) {
            grabber.padding(.top, 8)

            SheetHeader(itemCount: items.count)
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 12)

            Divider()
                .background(T.hairline)
                .padding(.horizontal, 0)

            switch state {
            case .peek, .lifted:
                GravityField(items: items, showAxisLabels: state == .lifted)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 16)
            case .drag:
                compactStrip
            case .hidden:
                EmptyView()
            }

            Spacer(minLength: 0)
        }
        .frame(height: sheetHeight)
        .background(
            T.paper
                .clipShape(.rect(
                    topLeadingRadius:    28,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius:   28
                ))
                .shadow(color: T.ink.opacity(0.18), radius: 40, y: -10)
        )
        .gesture(sheetDragGesture)
    }

    private var grabber: some View {
        Capsule()
            .fill(T.ink3.opacity(0.5))
            .frame(width: 44, height: 5)
    }

    // Compact horizontal strip of bubble icons shown during drag state
    private var compactStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items) { item in
                    let hue = item.hueName.colors
                    ZStack {
                        Circle()
                            .fill(hue.soft)
                            .overlay(Circle().stroke(hue.mid, lineWidth: 1))
                        Image(systemName: item.iconName ?? "sparkles")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(hue.ink)
                    }
                    .frame(width: 44, height: 44)
                    .accessibilityLabel(item.title)
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.top, 12)
    }

    private var sheetDragGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                let dy = value.translation.height
                withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                    if dy < -80 {
                        state = state == .peek ? .lifted : state
                    } else if dy > 80 {
                        switch state {
                        case .lifted: state = .peek
                        case .peek:   state = .hidden
                        default: break
                        }
                    }
                }
            }
    }
}

// MARK: - Sheet Header

private struct SheetHeader: View {
    let itemCount: Int

    var body: some View {
        HStack(spacing: 12) {
            // Amber jar icon card
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(T.amberSoft)
                Image(systemName: "tray.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(T.amber)
            }
            .frame(width: 38, height: 38)

            // Title + count
            VStack(alignment: .leading, spacing: 2) {
                Text("Jar")
                    .font(T.font(size: 20, weight: .bold))
                    .foregroundStyle(T.ink)

                Text("\(itemCount) ideas waiting · sort by feel")
                    .font(T.font(.body, size: 12, weight: .medium))
                    .foregroundStyle(T.ink2)
            }

            Spacer()
        }
    }
}

// MARK: - Gravity Field

struct GravityField: View {
    let items: [JarItem]
    var showAxisLabels: Bool = true

    @State private var positions: [UUID: CGPoint] = [:]

    var body: some View {
        GeometryReader { geo in
            let fieldSize = geo.size

            ZStack {
                // Background — radial gradient
                RadialGradient(
                    colors: [Color(hex: "#f7f3ea"), T.paper],
                    center: .center,
                    startRadius: 0,
                    endRadius: max(fieldSize.width, fieldSize.height) / 2
                )

                // Dashed cross-axes
                Canvas { ctx, size in
                    var h = Path()
                    h.move(to: CGPoint(x: 0, y: size.height / 2))
                    h.addLine(to: CGPoint(x: size.width, y: size.height / 2))
                    ctx.stroke(h, with: .color(T.hairline),
                               style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))

                    var v = Path()
                    v.move(to: CGPoint(x: size.width / 2, y: 0))
                    v.addLine(to: CGPoint(x: size.width / 2, y: size.height))
                    ctx.stroke(v, with: .color(T.hairline),
                               style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                }

                // Axis corner labels
                if showAxisLabels {
                    axisLabels
                }

                // Bubbles at force-relaxed positions
                ForEach(items) { item in
                    if let pos = positions[item.id] {
                        JarBubble(item: item).position(pos)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(T.hairline, lineWidth: 1))
            .frame(width: fieldSize.width, height: fieldSize.height)
            .onAppear {
                positions = relaxedPositions(for: items, in: fieldSize)
            }
            .onChange(of: items.count) {
                positions = relaxedPositions(for: items, in: fieldSize)
            }
        }
    }

    // Effort × energy axis corner labels
    private var axisLabels: some View {
        ZStack {
            // Top-left: Restful
            cornerLabel(big: "Restful", small: "↑ light", alignment: .topLeading)
            // Top-right: Joy
            cornerLabel(big: "Joy", small: "quick · light", alignment: .topTrailing)
            // Bottom-left: Quick
            cornerLabel(big: "Quick", small: "under 15m", alignment: .bottomLeading)
            // Bottom-right: Heavy
            cornerLabel(big: "Heavy", small: "deep work", alignment: .bottomTrailing)
        }
    }

    @ViewBuilder
    private func cornerLabel(big: String, small: String,
                              alignment: Alignment) -> some View {
        let isLeading = alignment == .topLeading || alignment == .bottomLeading
        VStack(alignment: isLeading ? .leading : .trailing, spacing: 2) {
            Text(big)
                .font(T.font(size: 11, weight: .bold))
                .foregroundStyle(T.ink3)
            Text(small)
                .font(T.font(size: 9, weight: .medium))
                .foregroundStyle(T.ink3)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
    }

    // Force-directed relaxation: 60 iterations of pairwise separation
    private func relaxedPositions(for items: [JarItem], in size: CGSize) -> [UUID: CGPoint] {
        let pad: CGFloat = 8
        var pts: [(UUID, CGPoint, CGFloat)] = items.map { item in
            let x = CGFloat(item.effortScore) * (size.width  - pad * 2) + pad
            let y = (1.0 - CGFloat(item.energyScore)) * (size.height - pad * 2) + pad
            return (item.id, CGPoint(x: x, y: y), item.bubbleDiameter)
        }

        for _ in 0..<60 {
            for i in 0..<pts.count {
                for j in (i + 1)..<pts.count {
                    let (_, pa0, da) = pts[i]
                    let (_, pb0, db) = pts[j]
                    var pa = pa0; var pb = pb0
                    let minDist = (da + db) / 2 + 4
                    let dx = pb.x - pa.x; let dy = pb.y - pa.y
                    let dist = max(0.001, (dx * dx + dy * dy).squareRoot())
                    guard dist < minDist else { continue }
                    let push = (minDist - dist) / 2
                    let nx = dx / dist * push; let ny = dy / dist * push
                    pa.x -= nx; pa.y -= ny; pb.x += nx; pb.y += ny
                    let ra = da / 2; let rb = db / 2
                    pa.x = min(max(pa.x, ra), size.width  - ra)
                    pa.y = min(max(pa.y, ra), size.height - ra)
                    pb.x = min(max(pb.x, rb), size.width  - rb)
                    pb.y = min(max(pb.y, rb), size.height - rb)
                    pts[i].1 = pa; pts[j].1 = pb
                }
            }
        }

        return Dictionary(uniqueKeysWithValues: pts.map { ($0.0, $0.1) })
    }
}

// MARK: - Jar Bubble

struct JarBubble: View {
    let item: JarItem

    private var hue:      EventHue { item.hueName.colors }
    private var diameter: CGFloat  { item.bubbleDiameter }
    private var iconSize: CGFloat  { max(20, diameter * 0.42) }

    var body: some View {
        ZStack {
            Circle()
                .fill(hue.soft)
                .overlay(Circle().stroke(hue.mid, lineWidth: 1.5))
                .shadow(color: T.ink.opacity(0.08), radius: 12, y: 4)

            VStack(spacing: 2) {
                Image(systemName: item.iconName ?? "sparkles")
                    .font(.system(size: iconSize - 2, weight: .semibold))
                    .foregroundStyle(hue.ink)

                if diameter > 50 {
                    Text(item.title)
                        .font(T.font(size: 10, weight: .bold))
                        .foregroundStyle(hue.ink)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: diameter - 14)
                }
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(.isButton)
    }
}

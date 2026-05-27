import SwiftUI
import SwiftData

// Focused capture sheet: text input → live placement preview → confirm.
// Presented over the timeline when the user taps the amber plus button.
struct QuickAddSheet: View {
    let events: [ScheduledEvent]
    let protectedBlocks: [ProtectedBlock]
    let date: Date
    let nowHour: Double

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = QuickAddViewModel()
    @FocusState private var textFocused: Bool

    // Duration presets shown as chips
    private let durationPresets = [15, 30, 45, 60, 90, 120]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    inputField
                    durationChips
                    previewArea
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(T.paper.ignoresSafeArea())
            .navigationTitle("Quick Add")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
        .onAppear {
            textFocused = true
            recompute()
        }
        .onChange(of: viewModel.rawText) { recompute() }
        .onChange(of: viewModel.overrideDurationMin) { recompute() }
        .onChange(of: viewModel.shouldDismiss) {
            if viewModel.shouldDismiss { dismiss() }
        }
    }

    // MARK: - Input

    private var inputField: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("What's on your mind?", text: $viewModel.rawText, axis: .vertical)
                .font(T.font(size: 18, weight: .medium))
                .foregroundStyle(T.ink)
                .focused($textFocused)
                .submitLabel(.done)
                .padding(14)
                .background(T.card)
                .clipShape(RoundedRectangle(cornerRadius: T.r1))
                .overlay(RoundedRectangle(cornerRadius: T.r1).stroke(T.hairline, lineWidth: 1))
                .accessibilityLabel("Task description")

            if !viewModel.rawText.isEmpty {
                Text(viewModel.draft.title)
                    .font(T.font(size: 13, weight: .medium))
                    .foregroundStyle(T.ink3)
                    .padding(.horizontal, 4)
                    .accessibilityLabel("Resolved title: \(viewModel.draft.title)")
            }
        }
    }

    // MARK: - Duration chips

    private var durationChips: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Duration")
                .font(T.font(size: 12, weight: .bold))
                .foregroundStyle(T.ink3)
                .kerning(0.5)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // "Auto" chip — clears override
                    chipView(label: "auto",
                             isSelected: viewModel.overrideDurationMin == nil,
                             action: { viewModel.overrideDurationMin = nil })

                    ForEach(durationPresets, id: \.self) { preset in
                        chipView(label: durationLabel(preset),
                                 isSelected: viewModel.overrideDurationMin == preset,
                                 action: { viewModel.overrideDurationMin = preset })
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }

    private func chipView(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(T.font(size: 13, weight: isSelected ? .bold : .medium))
                .foregroundStyle(isSelected ? T.card : T.ink2)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? T.amber : T.card)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? T.amber : T.hairline, lineWidth: 1))
        }
        .accessibilityLabel("\(label), \(isSelected ? "selected" : "unselected")")
    }

    // MARK: - Live preview area

    @ViewBuilder
    private var previewArea: some View {
        switch viewModel.previewOutcome {
        case .placed(let startHour, let durationMin):
            placedPreview(startHour: startHour, durationMin: durationMin)

        case .budgetExceeded(let cap):
            calendarBanner(
                icon: "tray.fill",
                iconColor: T.amber,
                bgColor: T.amberSoft,
                text: "You've reached your \(cap)-item focus limit today. This will go to your Jar instead."
            )

        case .noFitToday(let largestGap):
            noFitBanner(largestGap: largestGap)

        case nil:
            EmptyView()
        }
    }

    private func placedPreview(startHour: Double, durationMin: Int) -> some View {
        let hue = viewModel.draft.hueName.colors
        let timeStr = formattedHour(startHour)
        let durStr = durationLabel(durationMin)

        return HStack(spacing: 12) {
            // Icon chip
            ZStack {
                Circle().fill(hue.soft)
                    .frame(width: 40, height: 40)
                Image(systemName: viewModel.draft.symbolName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(hue.ink)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Today \(timeStr) · \(durStr)")
                    .font(T.font(size: 15, weight: .bold))
                    .foregroundStyle(T.ink)
                Text(viewModel.draft.title.isEmpty ? viewModel.rawText : viewModel.draft.title)
                    .font(T.font(size: 13, weight: .medium))
                    .foregroundStyle(T.ink2)
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(14)
        .background(T.card)
        .clipShape(RoundedRectangle(cornerRadius: T.r1))
        .overlay(RoundedRectangle(cornerRadius: T.r1).stroke(hue.mid, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(viewModel.draft.title), today \(timeStr), \(durStr)")
    }

    private func calendarBanner(icon: String, iconColor: Color, bgColor: Color, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 24)
            Text(text)
                .font(T.font(size: 14, weight: .medium))
                .foregroundStyle(T.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(14)
        .background(bgColor)
        .clipShape(RoundedRectangle(cornerRadius: T.r1))
    }

    @ViewBuilder
    private func noFitBanner(largestGap: Double) -> some View {
        let gapStr = durationLabel(Int(largestGap * 60))
        VStack(alignment: .leading, spacing: 12) {
            calendarBanner(
                icon: "calendar.badge.exclamationmark",
                iconColor: T.ink2,
                bgColor: T.card,
                text: "No room today. Biggest open window is \(gapStr)."
            )

            HStack(spacing: 12) {
                Button("Look tomorrow") {
                    viewModel.saveForLater(modelContext: modelContext)
                }
                .buttonStyle(SecondaryButtonStyle())

                Button("Keep in Jar") {
                    viewModel.saveForLater(modelContext: modelContext)
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
                .foregroundStyle(T.ink2)
        }

        ToolbarItem(placement: .confirmationAction) {
            addButton
        }
    }

    @ViewBuilder
    private var addButton: some View {
        switch viewModel.previewOutcome {
        case .placed:
            Button("Add") {
                viewModel.confirm(modelContext: modelContext,
                                  events: events, blocks: protectedBlocks,
                                  date: date, nowHour: nowHour)
            }
            .font(T.font(size: 15, weight: .bold))
            .foregroundStyle(T.amber)
            .accessibilityLabel("Add to timeline")

        case .budgetExceeded:
            Button("Add to Jar") {
                viewModel.confirm(modelContext: modelContext,
                                  events: events, blocks: protectedBlocks,
                                  date: date, nowHour: nowHour)
            }
            .font(T.font(size: 15, weight: .bold))
            .foregroundStyle(T.ink2)
            .accessibilityLabel("Add to Jar")

        default:
            Button("Add") {}
                .font(T.font(size: 15, weight: .bold))
                .foregroundStyle(T.ink3)
                .disabled(true)
        }
    }

    // MARK: - Helpers

    private func recompute() {
        viewModel.recompute(events: events, blocks: protectedBlocks, date: date, nowHour: nowHour)
    }

    private func formattedHour(_ hour: Double) -> String {
        let hrs = Int(hour)
        let min = Int((hour - Double(hrs)) * 60)
        return String(format: "%02d:%02d", hrs, min)
    }

    private func durationLabel(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let hrs = minutes / 60
        let min = minutes % 60
        return min == 0 ? "\(hrs)h" : "\(hrs)h \(min)m"
    }
}

// MARK: - Button styles

private struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(T.font(size: 14, weight: .medium))
            .foregroundStyle(T.ink2)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(T.card)
            .clipShape(RoundedRectangle(cornerRadius: T.r1))
            .overlay(RoundedRectangle(cornerRadius: T.r1).stroke(T.hairline, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

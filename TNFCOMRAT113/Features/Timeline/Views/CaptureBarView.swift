import SwiftUI

// Bottom quick-capture bar. Always accessible from the timeline.
// Tapping the jar icon (trailing) opens the Gravity Cloud sheet.
struct CaptureBarView: View {
    var onCaptureTap: (() -> Void)? = nil
    var onJarTap: (() -> Void)? = nil
    var hint = "Add to timeline…"

    var body: some View {
        HStack(spacing: 10) {
            // Amber plus button + hint text — tapping either opens Quick Add
            Button {
                onCaptureTap?()
            } label: {
                HStack(spacing: 10) {
                    Circle()
                        .fill(T.amber.gradient)
                        .frame(width: 32, height: 32)
                        .overlay {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.white)
                        }

                    Text(hint)
                        .font(T.font(.body, size: 16, weight: .medium))
                        .foregroundStyle(T.ink2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .accessibilityLabel("Add to timeline")

            // Mic icon
            Image(systemName: "mic.fill")
                .font(.system(size: 20))
                .foregroundStyle(T.ink2)
                .frame(width: 44, height: 44)

            // Divider
            Rectangle()
                .fill(T.hairline)
                .frame(width: 1, height: 22)

            // Jar icon — opens Gravity Cloud
            Button {
                onJarTap?()
            } label: {
                Image(systemName: "tray")
                    .font(.system(size: 22))
                    .foregroundStyle(T.ink)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Open Jar")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(T.card.opacity(0.54))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.72), lineWidth: 1))
        .glassEffect(.regular.tint(T.amber.opacity(0.10)).interactive(), in: .capsule)
        .shadow(color: T.ink.opacity(0.12), radius: 18, y: 10)
    }
}

import SwiftUI

// Pulsing NOW marker — used on the NOW line and on the current event tile.
// Animation: 2.4s ease-in-out breath cycle on the amber ring. Suppressed
// when Reduce Motion is on (ring is shown statically at reduced opacity).
struct NowDotView: View {
    var dotDiameter:  CGFloat = 14
    var ringDiameter: CGFloat = 26

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    var body: some View {
        ZStack {
            // Pulsing outer ring
            Circle()
                .fill(T.amber)
                .frame(width: ringDiameter, height: ringDiameter)
                .scaleEffect(pulsing && !reduceMotion ? 1.35 : 1.0)
                .opacity(pulsing && !reduceMotion ? 0 : 0.35)

            // Inner dot with halo rings
            Circle()
                .fill(T.ink)
                .frame(width: dotDiameter, height: dotDiameter)
                .overlay {
                    Circle()
                        .stroke(T.paper, lineWidth: 4)
                        .frame(width: dotDiameter + 4, height: dotDiameter + 4)
                }
                .overlay {
                    Circle()
                        .stroke(T.amber, lineWidth: 1)
                        .frame(width: dotDiameter + 10, height: dotDiameter + 10)
                }
        }
        .frame(width: ringDiameter, height: ringDiameter)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                pulsing = true
            }
        }
        .accessibilityHidden(true) // announced by the parent NowLineView
    }
}

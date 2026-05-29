import SwiftUI

// Day Stack header: large event title + optional subtitle + liquid-glass date pill
struct AppHeaderView: View {
    let date: Date
    var title: String = "Today"
    var subtitle: String?

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(T.font(size: 34, weight: .bold))
                    .foregroundStyle(T.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                if let subtitle {
                    Text(subtitle)
                        .font(T.font(.body, size: 13, weight: .medium))
                        .foregroundStyle(T.ink2)
                        .lineLimit(1)
                        .accessibilityIdentifier("tnf-secondary")
                }
            }

            Spacer()

            Text(dateLabel)
                .font(T.font(size: 13, weight: .bold))
                .foregroundStyle(T.ink2)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .glassEffect(.regular, in: .capsule)
                .accessibilityLabel("Date: \(dateLabel)")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            LinearGradient(
                colors: [T.paper.opacity(0.96), T.paper.opacity(0.72), T.paper.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
        }
    }
}

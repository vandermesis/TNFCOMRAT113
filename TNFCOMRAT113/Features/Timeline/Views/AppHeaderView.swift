import SwiftUI

// Day Stack header: compass card | "Today" + date subtitle | DayPickerPill
struct AppHeaderView: View {
    let date: Date

    private var dateSubtitle: String {
        let f = DateFormatter()
        f.dateFormat = "EEE d MMM"
        return "\(f.string(from: date)) · whole day"
    }

    var body: some View {
        HStack(spacing: 12) {
            // Compass icon card
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(T.card)
                    .shadow(color: T.ink.opacity(0.04), radius: 6, y: 2)
                Image(systemName: "location.north.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(T.amber)
            }
            .frame(width: 44, height: 44)

            // Title + subtitle
            VStack(alignment: .leading, spacing: 2) {
                Text("Today")
                    .font(T.font(size: 22, weight: .heavy))
                    .foregroundStyle(T.ink)

                Text(dateSubtitle)
                    .font(T.font(.body, size: 14, weight: .medium))
                    .foregroundStyle(T.ink2)
                    .accessibilityIdentifier("tnf-secondary")
            }

            Spacer()

            // DayPickerPill — tapping deferred to F2
            DayPickerPill(date: date)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// ↑ TUE 23 ↓ pill — interaction deferred to F2
private struct DayPickerPill: View {
    let date: Date

    private var label: String {
        let f = DateFormatter()
        f.dateFormat = "EEE d"
        return f.string(from: date).uppercased()
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "chevron.up")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(T.ink3)
            Text(label)
                .font(T.font(size: 12, weight: .bold))
                .foregroundStyle(T.ink2)
            Image(systemName: "chevron.down")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(T.ink3)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(T.card)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(T.hairline, lineWidth: 1))
        .shadow(color: T.ink.opacity(0.05), radius: 4, y: 2)
        .accessibilityLabel("Day picker: \(label)")
    }
}

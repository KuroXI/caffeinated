import Foundation

struct DurationOption: Identifiable, Hashable {
    let id: Int
    let label: String
    let seconds: TimeInterval?

    static let presets: [DurationOption] = [
        .init(id: 0, label: "∞",   seconds: nil),
        .init(id: 1, label: "15m", seconds: 15 * 60),
        .init(id: 2, label: "30m", seconds: 30 * 60),
        .init(id: 3, label: "1h",  seconds: 60 * 60),
        .init(id: 4, label: "2h",  seconds: 2 * 60 * 60),
        .init(id: 5, label: "4h",  seconds: 4 * 60 * 60),
    ]
}

func formatRemaining(_ seconds: TimeInterval) -> String {
    let total = Int(seconds.rounded(.up))
    let h = total / 3600
    let m = (total % 3600) / 60
    let s = total % 60
    return h > 0
        ? String(format: "%d:%02d:%02d", h, m, s)
        : String(format: "%d:%02d", m, s)
}

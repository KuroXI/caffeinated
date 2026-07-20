import SwiftUI

/// Checks GitHub Releases once at launch. Sets `latestVersion` only when the
/// newest published release is newer than the running build.
@MainActor
final class UpdateChecker: ObservableObject {
    @Published private(set) var latestVersion: String?

    private let repo = "KuroXI/caffeinated"
    let releasesPage = URL(string: "https://github.com/KuroXI/caffeinated/releases/latest")!

    func check() async {
        guard let url = URL(string: "https://api.github.com/repos/\(repo)/releases/latest") else { return }
        var req = URLRequest(url: url)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        guard
            let (data, _) = try? await URLSession.shared.data(for: req),
            let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let tag = obj["tag_name"] as? String
        else { return }  // offline / rate-limited: silently skip

        let current = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
        if isNewer(strip(tag), than: current) {
            latestVersion = tag
        }
    }

    private func strip(_ v: String) -> String { v.hasPrefix("v") ? String(v.dropFirst()) : v }

    private func isNewer(_ a: String, than b: String) -> Bool {
        let x = a.split(separator: ".").map { Int($0) ?? 0 }
        let y = b.split(separator: ".").map { Int($0) ?? 0 }
        for i in 0..<max(x.count, y.count) {
            let xi = i < x.count ? x[i] : 0
            let yi = i < y.count ? y[i] : 0
            if xi != yi { return xi > yi }
        }
        return false
    }
}

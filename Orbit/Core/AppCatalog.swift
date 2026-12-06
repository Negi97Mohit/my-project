import UIKit

struct CatalogApp: Identifiable, Hashable {
    let id: String
    let name: String
    let scheme: String
    let symbol: String

    var launchURL: URL { URL(string: "\(scheme)://")! }
}

/// iOS gives apps no list of installed apps. The only public technique is
/// asking `canOpenURL` about URL schemes that were declared in Info.plist under
/// `LSApplicationQueriesSchemes` (capped at 50). So Orbit can only recognise
/// the apps listed here, and an app that is installed but does not respond to
/// its scheme will show as "not detected".
/// Keep this list in sync with project.yml (scripts/check_schemes.py enforces it).
enum AppCatalog {
    static let all: [CatalogApp] = [
        CatalogApp(id: "whatsapp", name: "WhatsApp", scheme: "whatsapp", symbol: "bubble.left.and.bubble.right.fill"),
        CatalogApp(id: "instagram", name: "Instagram", scheme: "instagram", symbol: "camera.fill"),
        CatalogApp(id: "x", name: "X", scheme: "twitter", symbol: "text.bubble.fill"),
        CatalogApp(id: "facebook", name: "Facebook", scheme: "fb", symbol: "person.2.fill"),
        CatalogApp(id: "youtube", name: "YouTube", scheme: "youtube", symbol: "play.rectangle.fill"),
        CatalogApp(id: "spotify", name: "Spotify", scheme: "spotify", symbol: "music.note"),
        CatalogApp(id: "gmail", name: "Gmail", scheme: "googlegmail", symbol: "envelope.fill"),
        CatalogApp(id: "outlook", name: "Outlook", scheme: "ms-outlook", symbol: "envelope.badge.fill"),
        CatalogApp(id: "gmaps", name: "Google Maps", scheme: "comgooglemaps", symbol: "map.fill"),
        CatalogApp(id: "chrome", name: "Chrome", scheme: "googlechrome", symbol: "globe"),
        CatalogApp(id: "telegram", name: "Telegram", scheme: "tg", symbol: "paperplane.fill"),
        CatalogApp(id: "signal", name: "Signal", scheme: "sgnl", symbol: "lock.shield.fill"),
        CatalogApp(id: "slack", name: "Slack", scheme: "slack", symbol: "number"),
        CatalogApp(id: "discord", name: "Discord", scheme: "discord", symbol: "headphones"),
        CatalogApp(id: "teams", name: "Teams", scheme: "msteams", symbol: "person.3.fill"),
        CatalogApp(id: "zoom", name: "Zoom", scheme: "zoomus", symbol: "video.fill"),
        CatalogApp(id: "linkedin", name: "LinkedIn", scheme: "linkedin", symbol: "briefcase.fill"),
        CatalogApp(id: "netflix", name: "Netflix", scheme: "nflx", symbol: "tv.fill"),
        CatalogApp(id: "uber", name: "Uber", scheme: "uber", symbol: "car.fill"),
        CatalogApp(id: "snapchat", name: "Snapchat", scheme: "snapchat", symbol: "camera.viewfinder"),
        CatalogApp(id: "tiktok", name: "TikTok", scheme: "tiktok", symbol: "video.badge.waveform.fill"),
        CatalogApp(id: "reddit", name: "Reddit", scheme: "reddit", symbol: "text.bubble"),
        CatalogApp(id: "notion", name: "Notion", scheme: "notion", symbol: "doc.text.fill"),
        CatalogApp(id: "todoist", name: "Todoist", scheme: "todoist", symbol: "checkmark.circle.fill"),
    ]

    @MainActor
    static func installedIDs() -> Set<String> {
        Set(all.filter { UIApplication.shared.canOpenURL($0.launchURL) }.map(\.id))
    }
}

import Foundation

struct AppInfo: Identifiable, Codable, Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: AppInfo, rhs: AppInfo) -> Bool {
        lhs.id == rhs.id
    }

    let id = UUID()
    let name: String
    let bundleIdentifier: String?
    let path: String
    let size: Int64
    let version: String?
    let icon: Data?
    
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
    
    var displayName: String {
        name.isEmpty ? (path as NSString).lastPathComponent : name
    }
}

enum AppSortOption: String, CaseIterable, Identifiable {
    case sizeDescending = "大小 (降序)"
    case sizeAscending = "大小 (升序)"
    case name = "名称"
    
    var id: String { self.rawValue }
}

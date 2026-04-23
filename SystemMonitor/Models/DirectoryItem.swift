import Foundation

struct DirectoryItem: Identifiable, Codable, Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: DirectoryItem, rhs: DirectoryItem) -> Bool {
        lhs.id == rhs.id
    }

    let id = UUID()
    let name: String
    let path: String
    let isDirectory: Bool
    let size: Int64
    let modificationDate: Date?
    let itemCount: Int?
    
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
    
    var formattedModificationDate: String {
        guard let date = modificationDate else { return "未知" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

enum DirectorySortOption: String, CaseIterable, Identifiable {
    case sizeDescending = "大小 (降序)"
    case sizeAscending = "大小 (升序)"
    case name = "名称"
    case date = "修改日期"
    
    var id: String { self.rawValue }
}

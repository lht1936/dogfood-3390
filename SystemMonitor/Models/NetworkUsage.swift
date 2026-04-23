import Foundation

struct NetworkUsage: Identifiable, Codable, Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: NetworkUsage, rhs: NetworkUsage) -> Bool {
        lhs.id == rhs.id
    }

    let id = UUID()
    let processName: String
    let processId: Int32
    let bytesSent: Int64
    let bytesReceived: Int64
    let bytesSentPerSecond: Int64
    let bytesReceivedPerSecond: Int64
    let timestamp: Date
    
    var totalBytes: Int64 {
        bytesSent + bytesReceived
    }
    
    var totalBytesPerSecond: Int64 {
        bytesSentPerSecond + bytesReceivedPerSecond
    }
    
    var formattedBytesSent: String {
        ByteCountFormatter.string(fromByteCount: bytesSent, countStyle: .binary)
    }
    
    var formattedBytesReceived: String {
        ByteCountFormatter.string(fromByteCount: bytesReceived, countStyle: .binary)
    }
    
    var formattedBytesSentPerSecond: String {
        ByteCountFormatter.string(fromByteCount: bytesSentPerSecond, countStyle: .binary) + "/s"
    }
    
    var formattedBytesReceivedPerSecond: String {
        ByteCountFormatter.string(fromByteCount: bytesReceivedPerSecond, countStyle: .binary) + "/s"
    }
    
    var formattedTotal: String {
        ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .binary)
    }
    
    var formattedTotalPerSecond: String {
        ByteCountFormatter.string(fromByteCount: totalBytesPerSecond, countStyle: .binary) + "/s"
    }
}

enum NetworkSortOption: String, CaseIterable, Identifiable {
    case totalBytesDescending = "总流量 (降序)"
    case totalBytesAscending = "总流量 (升序)"
    case realtimeDescending = "实时流量 (降序)"
    case realtimeAscending = "实时流量 (升序)"
    case sentDescending = "上传流量 (降序)"
    case receivedDescending = "下载流量 (降序)"
    case processName = "进程名称"
    
    var id: String { self.rawValue }
}

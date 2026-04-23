import Foundation
import Combine

@MainActor
class NetworkMonitorViewModel: ObservableObject {
    @Published var networkUsages: [NetworkUsage] = []
    @Published var filteredUsages: [NetworkUsage] = []
    @Published var isLoading = false
    @Published var sortOption: NetworkSortOption = .realtimeDescending {
        didSet {
            sortUsages()
        }
    }
    @Published var searchText = "" {
        didSet {
            filterUsages()
        }
    }
    @Published var isMonitoring = false
    @Published var totalBytesSent: Int64 = 0
    @Published var totalBytesReceived: Int64 = 0
    @Published var totalBytesSentPerSecond: Int64 = 0
    @Published var totalBytesReceivedPerSecond: Int64 = 0
    
    private let networkService = NetworkMonitorService.shared
    private var cancellables = Set<AnyCancellable>()
    private var monitorTask: Task<Void, Never>?
    
    init() {
        setupObservers()
    }
    
    private func setupObservers() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.filterUsages()
            }
            .store(in: &cancellables)
    }
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        networkService.resetStats()
        
        monitorTask = Task {
            while !Task.isCancelled {
                await refreshNetworkData()
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }
    
    func stopMonitoring() {
        isMonitoring = false
        monitorTask?.cancel()
        monitorTask = nil
    }
    
    func refreshNetworkData() async {
        isLoading = true
        defer { isLoading = false }
        
        let usages = await networkService.getNetworkUsage()
        networkUsages = usages
        
        totalBytesSent = usages.reduce(0) { $0 + $1.bytesSent }
        totalBytesReceived = usages.reduce(0) { $0 + $1.bytesReceived }
        totalBytesSentPerSecond = usages.reduce(0) { $0 + $1.bytesSentPerSecond }
        totalBytesReceivedPerSecond = usages.reduce(0) { $0 + $1.bytesReceivedPerSecond }
        
        sortUsages()
    }
    
    private func sortUsages() {
        networkUsages = networkUsages.sorted(by: sortOption)
        filterUsages()
    }
    
    private func filterUsages() {
        if searchText.isEmpty {
            filteredUsages = networkUsages
        } else {
            filteredUsages = networkUsages.filter { usage in
                usage.processName.localizedCaseInsensitiveContains(searchText) ||
                String(usage.processId).localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var formattedTotalBytesSent: String {
        ByteCountFormatter.string(fromByteCount: totalBytesSent, countStyle: .binary)
    }
    
    var formattedTotalBytesReceived: String {
        ByteCountFormatter.string(fromByteCount: totalBytesReceived, countStyle: .binary)
    }
    
    var formattedTotalBytesSentPerSecond: String {
        ByteCountFormatter.string(fromByteCount: totalBytesSentPerSecond, countStyle: .binary) + "/s"
    }
    
    var formattedTotalBytesReceivedPerSecond: String {
        ByteCountFormatter.string(fromByteCount: totalBytesReceivedPerSecond, countStyle: .binary) + "/s"
    }
}

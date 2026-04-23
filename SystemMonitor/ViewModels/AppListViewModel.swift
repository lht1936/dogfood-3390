import Foundation
import Combine
import AppKit

@MainActor
class AppListViewModel: ObservableObject {
    @Published var apps: [AppInfo] = []
    @Published var filteredApps: [AppInfo] = []
    @Published var isLoading = false
    @Published var sortOption: AppSortOption = .sizeDescending {
        didSet {
            sortApps()
        }
    }
    @Published var searchText = "" {
        didSet {
            filterApps()
        }
    }
    
    private let appScanner = AppScannerService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupObservers()
    }
    
    private func setupObservers() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.filterApps()
            }
            .store(in: &cancellables)
    }
    
    func scanApps() async {
        isLoading = true
        defer { isLoading = false }
        
        apps = await appScanner.scanInstalledApps()
        sortApps()
    }
    
    private func sortApps() {
        apps = apps.sorted(by: sortOption)
        filterApps()
    }
    
    private func filterApps() {
        if searchText.isEmpty {
            filteredApps = apps
        } else {
            filteredApps = apps.filter { app in
                app.displayName.localizedCaseInsensitiveContains(searchText) ||
                (app.bundleIdentifier?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    func openApp(_ app: AppInfo) {
        let url = URL(fileURLWithPath: app.path)
        NSWorkspace.shared.open(url.deletingLastPathComponent())
    }
}

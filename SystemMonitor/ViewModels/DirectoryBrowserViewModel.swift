import Foundation
import Combine
import AppKit

@MainActor
class DirectoryBrowserViewModel: ObservableObject {
    @Published var currentPath: URL
    @Published var directoryItems: [DirectoryItem] = []
    @Published var filteredItems: [DirectoryItem] = []
    @Published var isLoading = false
    @Published var sortOption: DirectorySortOption = .sizeDescending {
        didSet {
            sortItems()
        }
    }
    @Published var searchText = "" {
        didSet {
            filterItems()
        }
    }
    @Published var navigationHistory: [URL] = []
    
    private let directoryService = DirectorySizeService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        self.currentPath = DirectorySizeService.shared.getHomeDirectory()
        setupObservers()
    }
    
    private func setupObservers() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.filterItems()
            }
            .store(in: &cancellables)
    }
    
    func navigate(to directory: URL) async {
        navigationHistory.append(currentPath)
        currentPath = directory
        await loadContents()
    }
    
    func goBack() async {
        guard let previousPath = navigationHistory.popLast() else { return }
        currentPath = previousPath
        await loadContents()
    }
    
    func goUp() async {
        let parentPath = currentPath.deletingLastPathComponent()
        if parentPath != currentPath {
            navigationHistory.append(currentPath)
            currentPath = parentPath
            await loadContents()
        }
    }
    
    func loadContents() async {
        isLoading = true
        defer { isLoading = false }
        
        directoryItems = await directoryService.listContents(of: currentPath)
        sortItems()
    }
    
    private func sortItems() {
        directoryItems = directoryItems.sorted(by: sortOption)
        filterItems()
    }
    
    private func filterItems() {
        if searchText.isEmpty {
            filteredItems = directoryItems
        } else {
            filteredItems = directoryItems.filter { item in
                item.name.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    func navigateToHome() async {
        navigationHistory.removeAll()
        currentPath = directoryService.getHomeDirectory()
        await loadContents()
    }
    
    func openInFinder(_ item: DirectoryItem) {
        let url = URL(fileURLWithPath: item.path)
        NSWorkspace.shared.selectFile(item.path, inFileViewerRootedAtPath: url.deletingLastPathComponent().path)
    }
}

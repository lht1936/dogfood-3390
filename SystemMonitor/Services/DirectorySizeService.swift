import Foundation

class DirectorySizeService {
    static let shared = DirectorySizeService()
    
    private init() {}
    
    func getHomeDirectory() -> URL {
        FileManager.default.homeDirectoryForCurrentUser
    }
    
    func listContents(of directory: URL) async -> [DirectoryItem] {
        var items: [DirectoryItem] = []
        let fileManager = FileManager.default
        
        do {
            let contents = try fileManager.contentsOfDirectory(
                at: directory,
                includingPropertiesForKeys: [
                    .isDirectoryKey,
                    .fileSizeKey,
                    .contentModificationDateKey
                ],
                options: [.skipsHiddenFiles]
            )
            
            for fileURL in contents {
                do {
                    let resources = try fileURL.resourceValues(forKeys: [
                        .isDirectoryKey,
                        .fileSizeKey,
                        .contentModificationDateKey
                    ])
                    
                    let isDirectory = resources.isDirectory ?? false
                    let name = fileURL.lastPathComponent
                    let path = fileURL.path
                    let modificationDate = resources.contentModificationDate
                    
                    if isDirectory {
                        let size = await calculateDirectorySize(at: fileURL)
                        let itemCount = try? fileManager.contentsOfDirectory(
                            at: fileURL,
                            includingPropertiesForKeys: nil,
                            options: [.skipsHiddenFiles]
                        ).count
                        
                        items.append(DirectoryItem(
                            name: name,
                            path: path,
                            isDirectory: true,
                            size: size,
                            modificationDate: modificationDate,
                            itemCount: itemCount
                        ))
                    } else {
                        let size = Int64(resources.fileSize ?? 0)
                        items.append(DirectoryItem(
                            name: name,
                            path: path,
                            isDirectory: false,
                            size: size,
                            modificationDate: modificationDate,
                            itemCount: nil
                        ))
                    }
                } catch {
                    continue
                }
            }
        } catch {
            print("Error listing directory \(directory.path): \(error)")
        }
        
        return items
    }
    
    private func calculateDirectorySize(at url: URL) async -> Int64 {
        var totalSize: Int64 = 0
        let fileManager = FileManager.default
        
        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }
        
        for case let fileURL as URL in enumerator {
            do {
                let resources = try fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey])
                if !(resources.isDirectory ?? false) {
                    totalSize += Int64(resources.fileSize ?? 0)
                }
            } catch {
                continue
            }
        }
        
        return totalSize
    }
    
    func calculateSize(for item: DirectoryItem) async -> Int64 {
        if item.isDirectory {
            return await calculateDirectorySize(at: URL(fileURLWithPath: item.path, isDirectory: true))
        } else {
            return item.size
        }
    }
}

extension Array where Element == DirectoryItem {
    func sorted(by option: DirectorySortOption) -> [DirectoryItem] {
        switch option {
        case .sizeDescending:
            return self.sorted { $0.size > $1.size }
        case .sizeAscending:
            return self.sorted { $0.size < $1.size }
        case .name:
            return self.sorted {
                if $0.isDirectory != $1.isDirectory {
                    return $0.isDirectory
                }
                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
        case .date:
            return self.sorted {
                guard let date1 = $0.modificationDate, let date2 = $1.modificationDate else {
                    return $0.modificationDate != nil
                }
                return date1 > date2
            }
        }
    }
}

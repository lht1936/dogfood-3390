import Foundation

class AppScannerService {
    static let shared = AppScannerService()
    
    private init() {}
    
    func scanInstalledApps() async -> [AppInfo] {
        var apps: [AppInfo] = []
        
        let applicationsPaths = [
            "/Applications",
            "/System/Applications",
            "/System/Applications/Utilities"
        ]
        
        for applicationsPath in applicationsPaths {
            let directoryURL = URL(fileURLWithPath: applicationsPath, isDirectory: true)
            
            do {
                let contents = try FileManager.default.contentsOfDirectory(
                    at: directoryURL,
                    includingPropertiesForKeys: [.isDirectoryKey, .creationDateKey],
                    options: [.skipsHiddenFiles, .skipsPackageDescendants]
                )
                
                for fileURL in contents {
                    if fileURL.pathExtension == "app" {
                        if let appInfo = await parseAppBundle(at: fileURL) {
                            apps.append(appInfo)
                        }
                    }
                }
            } catch {
                print("Error scanning \(applicationsPath): \(error)")
            }
        }
        
        return apps.removingDuplicates()
    }
    
    private func parseAppBundle(at url: URL) async -> AppInfo? {
        let bundlePath = url.path
        
        guard let bundle = Bundle(url: url) else {
            return AppInfo(
                name: url.deletingPathExtension().lastPathComponent,
                bundleIdentifier: nil,
                path: bundlePath,
                size: await calculateDirectorySize(at: url),
                version: nil,
                icon: nil
            )
        }
        
        let name = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String 
            ?? bundle.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? url.deletingPathExtension().lastPathComponent
        
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
            ?? bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        
        let bundleIdentifier = bundle.bundleIdentifier
        
        let size = await calculateDirectorySize(at: url)
        
        let icon = await getAppIcon(from: bundle)
        
        return AppInfo(
            name: name,
            bundleIdentifier: bundleIdentifier,
            path: bundlePath,
            size: size,
            version: version,
            icon: icon
        )
    }
    
    private func calculateDirectorySize(at url: URL) async -> Int64 {
        var totalSize: Int64 = 0
        let fileManager = FileManager.default
        
        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }
        
        for case let fileURL as URL in enumerator {
            do {
                let resources = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                totalSize += Int64(resources.fileSize ?? 0)
            } catch {
                continue
            }
        }
        
        return totalSize
    }
    
    private func getAppIcon(from bundle: Bundle) async -> Data? {
        guard let iconFile = bundle.object(forInfoDictionaryKey: "CFBundleIconFile") as? String,
              let iconURL = bundle.url(forResource: iconFile, withExtension: "icns") ??
                          bundle.url(forResource: iconFile, withExtension: nil) else {
            return nil
        }
        
        do {
            return try Data(contentsOf: iconURL)
        } catch {
            return nil
        }
    }
}

extension Array where Element == AppInfo {
    func removingDuplicates() -> [AppInfo] {
        var seen = Set<String>()
        return filter { app in
            let identifier = app.bundleIdentifier ?? app.path
            if seen.contains(identifier) {
                return false
            }
            seen.insert(identifier)
            return true
        }
    }
    
    func sorted(by option: AppSortOption) -> [AppInfo] {
        switch option {
        case .sizeDescending:
            return self.sorted { $0.size > $1.size }
        case .sizeAscending:
            return self.sorted { $0.size < $1.size }
        case .name:
            return self.sorted { $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending }
        }
    }
}

import SwiftUI
import AppKit

struct AppListView: View {
    @StateObject private var viewModel = AppListViewModel()
    @State private var selectedApp: AppInfo?
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("搜索应用...", text: $viewModel.searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 250)
                
                Spacer()
                
                Picker("排序方式", selection: $viewModel.sortOption) {
                    ForEach(AppSortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .frame(width: 180)
                
                Button(action: {
                    Task {
                        await viewModel.scanApps()
                    }
                }) {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            if viewModel.isLoading && viewModel.apps.isEmpty {
                ProgressView("正在扫描应用...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(selection: $selectedApp) {
                    ForEach(viewModel.filteredApps) { app in
                        AppListItemView(app: app)
                            .tag(app)
                            .contextMenu {
                                Button("在 Finder 中显示") {
                                    viewModel.openApp(app)
                                }
                                Divider()
                                Button("复制路径") {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(app.path, forType: .string)
                                }
                            }
                    }
                }
                .listStyle(PlainListStyle())
            }
            
            HStack {
                Text("共 \(viewModel.filteredApps.count) 个应用")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let selected = selectedApp {
                    Text("选中: \(selected.displayName)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .task {
            await viewModel.scanApps()
        }
    }
}

struct AppListItemView: View {
    let app: AppInfo
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "app.fill")
                .font(.system(size: 32))
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(app.displayName)
                    .font(.headline)
                    .lineLimit(1)
                
                if let version = app.version {
                    Text("版本: \(version)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let bundleId = app.bundleIdentifier {
                    Text(bundleId)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(app.formattedSize)
                    .font(.system(.body, design: .monospaced))
                    .fontWeight(.medium)
                
                Text(app.path)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.head)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
    }
}

struct AppListView_Previews: PreviewProvider {
    static var previews: some View {
        AppListView()
            .frame(width: 800, height: 600)
    }
}

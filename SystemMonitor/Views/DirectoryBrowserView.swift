import SwiftUI
import AppKit

struct DirectoryBrowserView: View {
    @StateObject private var viewModel = DirectoryBrowserViewModel()
    @State private var selectedItem: DirectoryItem?
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: {
                    Task {
                        await viewModel.goBack()
                    }
                }) {
                    Image(systemName: "chevron.left")
                }
                .disabled(viewModel.navigationHistory.isEmpty)
                .help("返回")
                
                Button(action: {
                    Task {
                        await viewModel.goUp()
                    }
                }) {
                    Image(systemName: "chevron.up")
                }
                .help("上级目录")
                
                Button(action: {
                    Task {
                        await viewModel.navigateToHome()
                    }
                }) {
                    Image(systemName: "house.fill")
                }
                .help("主目录")
                
                Text(viewModel.currentPath.path)
                    .font(.body)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .textSelection(.enabled)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.loadContents()
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
                .help("刷新")
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            HStack {
                TextField("搜索...", text: $viewModel.searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 250)
                
                Spacer()
                
                Picker("排序方式", selection: $viewModel.sortOption) {
                    ForEach(DirectorySortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .frame(width: 160)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            
            if viewModel.isLoading && viewModel.directoryItems.isEmpty {
                ProgressView("正在计算目录大小...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(selection: $selectedItem) {
                    ForEach(viewModel.filteredItems) { item in
                        DirectoryListItemView(item: item)
                            .tag(item)
                            .onTapGesture(count: 2) {
                                if item.isDirectory {
                                    Task {
                                        await viewModel.navigate(to: URL(fileURLWithPath: item.path, isDirectory: true))
                                    }
                                }
                            }
                            .contextMenu {
                                if item.isDirectory {
                                    Button("进入目录") {
                                        Task {
                                            await viewModel.navigate(to: URL(fileURLWithPath: item.path, isDirectory: true))
                                        }
                                    }
                                }
                                Button("在 Finder 中显示") {
                                    viewModel.openInFinder(item)
                                }
                                Divider()
                                Button("复制路径") {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(item.path, forType: .string)
                                }
                            }
                    }
                }
                .listStyle(PlainListStyle())
            }
            
            HStack {
                Text("当前目录: \(viewModel.currentPath.lastPathComponent)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("|")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("共 \(viewModel.filteredItems.count) 项")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let selected = selectedItem {
                    Text("选中: \(selected.name)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .task {
            await viewModel.loadContents()
        }
    }
}

struct DirectoryListItemView: View {
    let item: DirectoryItem
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.isDirectory ? "folder.fill" : "doc.fill")
                .font(.system(size: 24))
                .foregroundColor(item.isDirectory ? .blue : .gray)
                .frame(width: 30, height: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                    .lineLimit(1)
                
                if item.isDirectory, let count = item.itemCount {
                    Text("\(count) 项")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Text("修改于: \(item.formattedModificationDate)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(item.formattedSize)
                    .font(.system(.body, design: .monospaced))
                    .fontWeight(.medium)
                
                if item.isDirectory {
                    Text("文件夹")
                        .font(.caption2)
                        .foregroundColor(.blue)
                } else {
                    Text(URL(fileURLWithPath: item.path).pathExtension.uppercased())
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
    }
}

struct DirectoryBrowserView_Previews: PreviewProvider {
    static var previews: some View {
        DirectoryBrowserView()
            .frame(width: 800, height: 600)
    }
}

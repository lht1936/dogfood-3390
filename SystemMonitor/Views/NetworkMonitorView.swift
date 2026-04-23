import SwiftUI
import AppKit

struct NetworkMonitorView: View {
    @StateObject private var viewModel = NetworkMonitorViewModel()
    @State private var selectedUsage: NetworkUsage?
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("总上传流量")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(viewModel.formattedTotalBytesSent)
                            .font(.system(.title, design: .monospaced))
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .center, spacing: 4) {
                        Text("实时上传速率")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(viewModel.formattedTotalBytesSentPerSecond)
                            .font(.system(.title2, design: .monospaced))
                            .fontWeight(.medium)
                            .foregroundColor(.green)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("实时下载速率")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(viewModel.formattedTotalBytesReceivedPerSecond)
                            .font(.system(.title2, design: .monospaced))
                            .fontWeight(.medium)
                            .foregroundColor(.purple)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("总下载流量")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(viewModel.formattedTotalBytesReceived)
                            .font(.system(.title, design: .monospaced))
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            HStack {
                TextField("搜索进程...", text: $viewModel.searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 250)
                
                Spacer()
                
                Button(action: {
                    if viewModel.isMonitoring {
                        viewModel.stopMonitoring()
                    } else {
                        viewModel.startMonitoring()
                    }
                }) {
                    Label(viewModel.isMonitoring ? "停止监控" : "开始监控", 
                          systemImage: viewModel.isMonitoring ? "pause.fill" : "play.fill")
                }
                
                Picker("排序方式", selection: $viewModel.sortOption) {
                    ForEach(NetworkSortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .frame(width: 180)
                
                Button(action: {
                    Task {
                        await viewModel.refreshNetworkData()
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
                .help("手动刷新")
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            
            if viewModel.isLoading && viewModel.networkUsages.isEmpty {
                ProgressView("正在获取网络数据...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.networkUsages.isEmpty && !viewModel.isMonitoring {
                VStack(spacing: 16) {
                    Image(systemName: "network")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    Text("点击\"开始监控\"以查看网络使用情况")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(selection: $selectedUsage) {
                    ForEach(viewModel.filteredUsages) { usage in
                        NetworkUsageItemView(usage: usage)
                            .tag(usage)
                            .contextMenu {
                                Button("复制进程名称") {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(usage.processName, forType: .string)
                                }
                                Button("复制PID") {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(String(usage.processId), forType: .string)
                                }
                            }
                    }
                }
                .listStyle(PlainListStyle())
            }
            
            HStack {
                Text("共 \(viewModel.filteredUsages.count) 个进程")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if viewModel.isMonitoring {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(.green)
                            .frame(width: 8, height: 8)
                        Text("正在监控 (每秒刷新)")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                } else {
                    Text("监控已暂停")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .task {
            await viewModel.refreshNetworkData()
        }
        .onDisappear {
            viewModel.stopMonitoring()
        }
    }
}

struct NetworkUsageItemView: View {
    let usage: NetworkUsage
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "terminal.fill")
                .font(.system(size: 24))
                .foregroundColor(.orange)
                .frame(width: 30, height: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(usage.processName)
                    .font(.headline)
                    .lineLimit(1)
                
                Text("PID: \(usage.processId)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                    Text(usage.formattedBytesSentPerSecond)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.green)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "arrow.down.circle.fill")
                        .foregroundColor(.purple)
                        .font(.caption)
                    Text(usage.formattedBytesReceivedPerSecond)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.purple)
                }
            }
            .frame(width: 140)
            
            Divider()
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up")
                        .foregroundColor(.blue)
                        .font(.caption)
                    Text(usage.formattedBytesSent)
                        .font(.system(.caption, design: .monospaced))
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "arrow.down")
                        .foregroundColor(.red)
                        .font(.caption)
                    Text(usage.formattedBytesReceived)
                        .font(.system(.caption, design: .monospaced))
                }
            }
            .frame(width: 120)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
    }
}

struct NetworkMonitorView_Previews: PreviewProvider {
    static var previews: some View {
        NetworkMonitorView()
            .frame(width: 900, height: 600)
    }
}

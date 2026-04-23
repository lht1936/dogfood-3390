import SwiftUI
import AppKit

enum TabSelection: String, CaseIterable, Identifiable {
    case apps = "应用列表"
    case directory = "目录浏览"
    case network = "网络监控"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .apps: return "app.fill"
        case .directory: return "folder.fill"
        case .network: return "network"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: TabSelection = .apps
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selectedTab) {
                Section("功能模块") {
                    ForEach(TabSelection.allCases) { tab in
                        Label(tab.rawValue, systemImage: tab.icon)
                            .tag(tab)
                    }
                }
            }
            .listStyle(SidebarListStyle())
            .frame(minWidth: 180)
            .navigationTitle("系统监控")
        } detail: {
            switch selectedTab {
            case .apps:
                AppListView()
            case .directory:
                DirectoryBrowserView()
            case .network:
                NetworkMonitorView()
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button(action: {
                    NSApp.keyWindow?.firstResponder?.tryToPerform(#selector(NSSplitViewController.toggleSidebar(_:)), with: nil)
                }) {
                    Image(systemName: "sidebar.leading")
                }
                .help("切换侧边栏")
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .frame(width: 1000, height: 700)
    }
}

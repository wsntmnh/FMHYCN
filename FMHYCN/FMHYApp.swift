import SwiftUI

@main
struct FMHYApp: App {
    @StateObject private var library = Library.shared
    @StateObject private var favorites = FavoritesStore.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(library)
                .environmentObject(favorites)
                .tint(Theme.accent)
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("分类", systemImage: "square.grid.2x2.fill") }
            SearchView()
                .tabItem { Label("搜索", systemImage: "magnifyingglass") }
            FavoritesView()
                .tabItem { Label("收藏", systemImage: "star.fill") }
            AboutView()
                .tabItem { Label("关于", systemImage: "info.circle.fill") }
        }
    }
}

import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var favorites: FavoritesStore
    @State private var selected: FlatItem?

    private var items: [FlatItem] {
        favorites.ids.compactMap { library.item(id: $0) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                                Button {
                                    selected = item
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.entry.n)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundStyle(Theme.ink)
                                            .lineLimit(1)
                                        Text("\(item.pageIcon) \(item.pageTitle) · \(item.section)")
                                            .font(.system(size: 11))
                                            .foregroundStyle(Theme.ink3)
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 11)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if idx < items.count - 1 {
                                    Divider().overlay(Theme.hair).padding(.leading, 12)
                                }
                            }
                        }
                        .cardBG(radius: 14)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 28)
                    }
                }
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("收藏")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selected) { item in
                EntryDetail(item: item)
                    .environmentObject(favorites)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "star")
                .font(.system(size: 30))
                .foregroundStyle(Theme.ink3)
            Text("还没有收藏")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.ink2)
            Text("在条目详情页点右上角星标，就会出现在这里")
                .font(.system(size: 12))
                .foregroundStyle(Theme.ink3)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }
}

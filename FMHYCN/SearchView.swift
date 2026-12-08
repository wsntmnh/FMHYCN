import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var favorites: FavoritesStore

    @State private var query = ""
    @State private var selected: FlatItem?
    @FocusState private var focused: Bool

    private var results: [FlatItem] {
        library.search(query, limit: 400)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                if query.trimmingCharacters(in: .whitespaces).isEmpty {
                    hints
                } else if results.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            HStack {
                                Text("找到 \(results.count) 条\(results.count >= 400 ? "（仅显示前 400 条）" : "")")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.ink3)
                                Spacer()
                            }
                            .padding(.horizontal, 4)
                            .padding(.vertical, 8)

                            VStack(spacing: 0) {
                                ForEach(Array(results.enumerated()), id: \.element.id) { idx, item in
                                    Button {
                                        selected = item
                                    } label: {
                                        resultRow(item)
                                    }
                                    .buttonStyle(.plain)
                                    if idx < results.count - 1 {
                                        Divider().overlay(Theme.hair).padding(.leading, 12)
                                    }
                                }
                            }
                            .cardBG(radius: 14)
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 28)
                    }
                }
                Spacer(minLength: 0)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("搜索")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selected) { item in
                EntryDetail(item: item)
                    .environmentObject(favorites)
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.ink3)
            TextField("站点名、关键词，如 4K / 漫画 / 下载器", text: $query)
                .font(.system(size: 14))
                .focused($focused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.ink3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
            .strokeBorder(Theme.hair, lineWidth: 1))
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func resultRow(_ item: FlatItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                if item.entry.star || item.entry.ver {
                    Image(systemName: "star.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(Color(hex: 0xF5A623))
                }
                Text(item.entry.n)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            HStack(spacing: 4) {
                Text(item.pageIcon).font(.system(size: 10))
                Text("\(item.pageTitle) · \(item.section)")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.ink3)
                    .lineLimit(1)
                if !item.entry.s.isEmpty {
                    Text("· " + item.entry.s.prefix(2).joined(separator: " / "))
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.accent.opacity(0.8))
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private static let hintsWords = ["4K", "漫画", "种子", "下载器", "字幕", "AI", "模拟器", "网盘", "教程", "去广告"]

    private var hints: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("试试这些")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.ink3)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)],
                      alignment: .leading, spacing: 8) {
                ForEach(Self.hintsWords, id: \.self) { w in
                    Button {
                        query = w
                        focused = false
                    } label: {
                        Text(w)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.accent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(Theme.accent.opacity(0.09)))
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("搜索覆盖站点名、原文说明、中文分区与分类，结果按原文顺序返回。")
                .font(.system(size: 11))
                .foregroundStyle(Theme.ink3)
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 26))
                .foregroundStyle(Theme.ink3)
            Text("没有匹配的条目")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.ink2)
            Text("换个更短的关键词再试")
                .font(.system(size: 12))
                .foregroundStyle(Theme.ink3)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
}

import SwiftUI

struct PageView: View {
    let page: FPage
    @EnvironmentObject private var favorites: FavoritesStore
    @State private var selected: FlatItem?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                header
                ForEach(page.groups, id: \.self) { group in
                    groupBlock(group)
                }
                Text("共 \(page.count) 条 · 数据来自 FMHY 官方 wiki")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.ink3)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 28)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(page.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selected) { item in
            EntryDetail(item: item)
                .environmentObject(favorites)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(page.icon).font(.system(size: 26))
                Text(page.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.ink)
            }
            Text(page.intro)
                .font(.system(size: 13))
                .foregroundStyle(Theme.ink2)
        }
        .padding(.bottom, 2)
    }

    @ViewBuilder
    private func groupBlock(_ group: FGroup) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(group.t)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.ink)
                .padding(.top, 6)

            ForEach(group.secs, id: \.self) { section in
                VStack(alignment: .leading, spacing: 8) {
                    if section.t != group.t {
                        HStack(spacing: 6) {
                            Text(section.t)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Theme.accent)
                            Text("\(section.items.count)")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.ink3)
                                .monospacedDigit()
                        }
                    }
                    if !section.note.isEmpty {
                        Text(section.note)
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.ink3)
                            .lineLimit(4)
                    }
                    VStack(spacing: 0) {
                        ForEach(Array(section.items.enumerated()), id: \.offset) { idx, entry in
                            Button {
                                selected = FlatItem(pageId: page.id, pageTitle: page.title,
                                                    pageIcon: page.icon, group: group.t,
                                                    section: section.t, entry: entry)
                            } label: {
                                EntryRow(entry: entry, isFavorite: favorites.contains(entry.id))
                            }
                            .buttonStyle(.plain)
                            if idx < section.items.count - 1 {
                                Divider().overlay(Theme.hair).padding(.leading, 12)
                            }
                        }
                    }
                    .cardBG(radius: 14)
                }
            }
        }
    }
}

struct EntryRow: View {
    let entry: FEntry
    var isFavorite: Bool = false

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 5) {
                    if entry.star || entry.ver {
                        Image(systemName: "star.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Color(hex: 0xF5A623))
                    }
                    Text(entry.n)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    if isFavorite {
                        Image(systemName: "bookmark.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.accent)
                    }
                }
                if !entry.s.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(entry.s.prefix(4), id: \.self) { tag in
                            TagChip(text: tag)
                        }
                    }
                } else if !entry.d.isEmpty {
                    Text(entry.d)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.ink3)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 6)
            if !entry.a.isEmpty {
                Text("+\(entry.a.count)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.ink3)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Theme.chipBg))
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.ink3.opacity(0.7))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var library: Library
    @EnvironmentObject private var favorites: FavoritesStore

    @State private var randomItem: FlatItem?
    @State private var favItem: FlatItem?

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    quickActions
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(library.doc.pages) { page in
                            NavigationLink {
                                PageView(page: page)
                            } label: {
                                pageCard(page)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    footer
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $randomItem) { item in
                EntryDetail(item: item)
                    .environmentObject(favorites)
            }
            .sheet(item: $favItem) { item in
                EntryDetail(item: item)
                    .environmentObject(favorites)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("FMHY 中文版")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("v1.0")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.ink3)
            }
            Text("FreeMediaHeckYeah 中文离线版 · 免费影视、图书、软件、AI 工具的中文索引")
                .font(.system(size: 13))
                .foregroundStyle(Theme.ink2)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                stat("\(library.doc.pages.count)", "个分类")
                stat("\(library.total)", "条资源")
                stat(library.updated, "更新")
            }
            .padding(.top, 2)
        }
        .padding(.top, 8)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Theme.ink3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .cardBG(radius: 14)
    }

    private var quickActions: some View {
        HStack(spacing: 10) {
            Button {
                randomItem = library.flat.randomElement()
            } label: {
                Label("随便看看", systemImage: "shuffle")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(colors: [Theme.accent, Theme.accent2],
                                       startPoint: .leading, endPoint: .trailing),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                    )
            }
            .buttonStyle(.plain)

            if let first = favorites.ids.first, library.item(id: first) != nil {
                Button {
                    favItem = library.item(id: first)
                } label: {
                    Label("最近收藏", systemImage: "star.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Theme.accent.opacity(0.10))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func pageCard(_ page: FPage) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(page.icon)
                    .font(.system(size: 22))
                Spacer()
                Text("\(page.count)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.ink3)
                    .monospacedDigit()
            }
            Text(page.title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(page.intro)
                .font(.system(size: 11))
                .foregroundStyle(Theme.ink3)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
        .padding(13)
        .cardBG()
    }

    private var footer: some View {
        Text("内容来自 FMHY 官方 wiki，按原文结构整理并做中文分类；条目说明保留英文原文，便于对照官网。链接均以浏览器打开。")
            .font(.system(size: 11))
            .foregroundStyle(Theme.ink3)
            .padding(.top, 6)
    }
}

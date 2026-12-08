import SwiftUI

struct EntryDetail: View {
    let item: FlatItem
    @EnvironmentObject private var favorites: FavoritesStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    private var entry: FEntry { item.entry }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    titleBlock
                    if !entry.s.isEmpty { specBlock }
                    if !entry.d.isEmpty { descBlock }
                    primaryButton
                    if !entry.a.isEmpty { altBlock }
                    if !entry.x.isEmpty { extraBlock }
                    pathBlock
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
                .padding(.bottom, 30)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                        .font(.system(size: 15, weight: .medium))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        favorites.toggle(entry.id)
                    } label: {
                        Image(systemName: favorites.contains(entry.id) ? "star.fill" : "star")
                            .foregroundStyle(favorites.contains(entry.id) ? Color(hex: 0xF5A623) : Theme.ink3)
                    }
                }
            }
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                if entry.star || entry.ver {
                    Image(systemName: "star.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Color(hex: 0xF5A623))
                }
                Text(entry.n)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if entry.b {
                    TagChip(text: "备用站", color: Color(hex: 0x9B8CFF))
                }
            }
            Text(entry.u)
                .font(.system(size: 11))
                .foregroundStyle(Theme.ink3)
                .lineLimit(2)
        }
    }

    private var specBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("规格")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.ink3)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 78), spacing: 8)],
                      alignment: .leading, spacing: 8) {
                ForEach(entry.s, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(Theme.accent.opacity(0.09)))
                }
            }
        }
    }

    private var descBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("原文说明")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.ink3)
            Text(entry.d)
                .font(.system(size: 13))
                .foregroundStyle(Theme.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .cardBG(radius: 14)
    }

    private var primaryButton: some View {
        Button {
            if let url = entry.link { openURL(url) }
        } label: {
            HStack {
                Image(systemName: "safari.fill")
                Text("在浏览器打开")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                LinearGradient(colors: [Theme.accent, Theme.accent2],
                               startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }

    private var altBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("备用地址（主站打不开时依次尝试）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.ink3)
            ForEach(Array(entry.a.enumerated()), id: \.offset) { idx, raw in
                Button {
                    if let url = URL(string: raw) { openURL(url) }
                } label: {
                    HStack(spacing: 10) {
                        Text("备用 \(idx + 1)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 52, alignment: .leading)
                        Text(raw)
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.ink2)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.ink3)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(Theme.chipBg))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var extraBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("相关链接")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.ink3)
            HStack(spacing: 8) {
                ForEach(entry.x, id: \.self) { extra in
                    Button {
                        if let url = URL(string: extra.url) { openURL(url) }
                    } label: {
                        Text(extra.label)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Theme.accent.opacity(0.09)))
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
        }
    }

    private var pathBlock: some View {
        HStack(spacing: 4) {
            Text(item.pageIcon).font(.system(size: 12))
            Text("\(item.pageTitle) · \(item.group) · \(item.section)")
                .font(.system(size: 11))
                .foregroundStyle(Theme.ink3)
                .lineLimit(2)
        }
        .padding(.top, 4)
    }
}

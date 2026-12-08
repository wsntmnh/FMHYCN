import SwiftUI

struct AboutView: View {
    @EnvironmentObject private var library: Library
    @Environment(\.openURL) private var openURL

    private let siteURL = URL(string: "https://fmhy.net")!

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Text("📚").font(.system(size: 30))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("FMHY 中文版")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(Theme.ink)
                                Text("离线收录 \(library.total) 条 · 更新 \(library.updated)")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.ink3)
                            }
                        }
                        Text("FMHY（FreeMediaHeckYeah）是一个由社区维护的免费资源索引，覆盖影视、音乐、图书、软件、AI 工具、安卓与越狱、隐私安全等方向。本 App 把官方 wiki 全量离线内置，并把分类与分区翻译成中文，方便在手机上翻查。")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .cardBG()

                    section("关于汉化", [
                        "分类、分区、规格词条已中文化；条目名称保留原名，站点说明保留英文原文，方便对照官网和搜索。",
                        "所有链接都原样来自 FMHY 官方 wiki，App 只做整理与展示，不代理任何内容。"
                    ])

                    section("使用建议", [
                        "一些站点需要梯子或广告拦截器才能正常打开，被墙属正常现象。",
                        "主站打不开时，详情页里的「备用地址」通常还能用。",
                        "官方标星的站点经过社区实测，优先尝试。"
                    ])

                    section("数据来源与声明", [
                        "内容来自 github.com/fmhy/FMHY（wiki），整理日期 \(library.updated)。",
                        "资源均为第三方站点，与本 App 无关；请自行判断当地法律法规与风险。",
                        "本 App 为个人学习用的非官方客户端。"
                    ])

                    Button {
                        openURL(siteURL)
                    } label: {
                        HStack {
                            Image(systemName: "globe")
                            Text("打开官网 fmhy.net")
                                .font(.system(size: 15, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(colors: [Theme.accent, Theme.accent2],
                                           startPoint: .leading, endPoint: .trailing),
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)

                    Text("版本 1.0.0")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.ink3)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func section(_ title: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.ink3)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .top, spacing: 6) {
                    Text("·").foregroundStyle(Theme.ink3)
                    Text(line)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .cardBG(radius: 14)
    }
}

import Foundation

// MARK: - 数据结构（与 tools/build_data.py 输出的 JSON 对应）

struct FExtra: Codable, Hashable {
    let label: String
    let url: String
}

struct FEntry: Codable, Hashable, Identifiable {
    let n: String          // 名称
    let u: String          // 主链接
    let d: String          // 原文说明
    let s: [String]        // 中文化后的规格词条
    let a: [String]        // 备用链接
    let x: [FExtra]        // 附加链接（Discord / 状态页等）
    let star: Bool         // 官方星标（社区精选）
    let ver: Bool          // 认证星标
    let b: Bool            // 备用站点标记

    var id: String { n + "|" + u }
    var link: URL? { URL(string: u) }
}

struct FSection: Codable, Hashable {
    let t: String
    let raw: String
    let note: String
    let items: [FEntry]
}

struct FGroup: Codable, Hashable {
    let t: String
    let raw: String
    let secs: [FSection]
}

struct FPage: Codable, Hashable, Identifiable {
    let id: String
    let icon: String
    let title: String
    let intro: String
    let count: Int
    let groups: [FGroup]
}

struct FDoc: Codable {
    let updated: String
    let pages: [FPage]
}

// MARK: - 带上下文的条目

struct FlatItem: Identifiable, Hashable {
    let pageId: String
    let pageTitle: String
    let pageIcon: String
    let group: String
    let section: String
    let entry: FEntry

    var id: String { entry.id }
}

// MARK: - 数据仓库

final class Library: ObservableObject {
    static let shared = Library()

    let doc: FDoc
    let flat: [FlatItem]
    private let searchBlob: [String: String]

    var updated: String { doc.updated }
    var total: Int { doc.pages.reduce(0) { $0 + $1.count } }

    init() {
        var loaded: FDoc? = nil
        if let url = Bundle.main.url(forResource: "fmhy", withExtension: "json"),
           let data = try? Data(contentsOf: url) {
            loaded = try? JSONDecoder().decode(FDoc.self, from: data)
        }
        let doc = loaded ?? FDoc(updated: "—", pages: [])

        var items: [FlatItem] = []
        var blob: [String: String] = [:]
        items.reserveCapacity(12000)
        for page in doc.pages {
            for group in page.groups {
                for section in group.secs {
                    for entry in section.items {
                        let item = FlatItem(pageId: page.id, pageTitle: page.title,
                                            pageIcon: page.icon, group: group.t,
                                            section: section.t, entry: entry)
                        items.append(item)
                        blob[item.id] = [entry.n, entry.d, entry.s.joined(separator: " "),
                                         section.t, group.t, page.title]
                            .joined(separator: " ").lowercased()
                    }
                }
            }
        }
        self.doc = doc
        self.flat = items
        self.searchBlob = blob
    }

    func items(in page: FPage) -> [FlatItem] {
        flat.filter { $0.pageId == page.id }
    }

    func search(_ text: String, limit: Int = 300) -> [FlatItem] {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard q.count >= 1 else { return [] }
        var result: [FlatItem] = []
        for item in flat {
            guard let blob = searchBlob[item.id] else { continue }
            if blob.contains(q) {
                result.append(item)
                if result.count >= limit { break }
            }
        }
        return result
    }

    func page(_ id: String) -> FPage? { doc.pages.first { $0.id == id } }

    func item(id: String) -> FlatItem? { flat.first { $0.id == id } }
}

// MARK: - 收藏

final class FavoritesStore: ObservableObject {
    static let shared = FavoritesStore()

    @Published private(set) var ids: [String] = []
    private var set: Set<String> = []
    private let key = "fmhy.favorites.v1"

    init() {
        if let raw = UserDefaults.standard.array(forKey: key) as? [String] {
            ids = raw
            set = Set(raw)
        }
    }

    func contains(_ id: String) -> Bool { set.contains(id) }

    func toggle(_ id: String) {
        if set.contains(id) {
            set.remove(id)
            if let i = ids.firstIndex(of: id) { ids.remove(at: i) }
        } else {
            set.insert(id)
            ids.insert(id, at: 0)
        }
        UserDefaults.standard.set(ids, forKey: key)
    }
}

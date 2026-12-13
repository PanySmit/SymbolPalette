import Foundation

final class SymbolStore {

    private(set) var all: [Symbol]
    private var usage: [String: Int]

    private static let usageKey = "symbolUsage"

    init() {
        self.all = SymbolSeed.build()
        self.usage = UserDefaults.standard.dictionary(forKey: Self.usageKey) as? [String: Int] ?? [:]
    }

    // MARK: - Search

    func search(_ query: String, category: SymbolCategory?) -> [Symbol] {
        let pool = category.map { cat in all.filter { $0.category == cat } } ?? all
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !q.isEmpty else {
            return pool.enumerated().sorted { lhs, rhs in
                let l = usage[lhs.element.id] ?? 0
                let r = usage[rhs.element.id] ?? 0
                if l != r { return l > r }
                // Stable tiebreaker: keep the category's original order.
                return lhs.offset < rhs.offset
            }.map(\.element)
        }

        var scored: [(symbol: Symbol, score: Int)] = []
        scored.reserveCapacity(pool.count)

        for symbol in pool {
            var score = 0
            if symbol.char == q {
                score = 1000
            } else if symbol.en.lowercased().hasPrefix(q) {
                score = 800
            } else if symbol.zh.contains(q) {
                score = 650
            } else if symbol.aliases.contains(where: { $0.lowercased().hasPrefix(q) }) {
                score = 550
            } else if symbol.searchHaystack.contains(q) {
                score = 300
            }
            guard score > 0 else { continue }
            score += min(usage[symbol.id] ?? 0, 50)
            scored.append((symbol, score))
        }

        return scored.sorted { $0.score > $1.score }.map(\.symbol)
    }

    // MARK: - Usage

    func recordUse(_ symbol: Symbol) {
        usage[symbol.id, default: 0] += 1
        UserDefaults.standard.set(usage, forKey: Self.usageKey)
    }
}

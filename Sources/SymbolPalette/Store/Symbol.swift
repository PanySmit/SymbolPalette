import Foundation

enum SymbolCategory: String, CaseIterable, Codable, Identifiable {
    case math, arrow, greek, punct, currency, unit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .math: return "数学"
        case .arrow: return "箭头"
        case .greek: return "希腊"
        case .punct: return "标点"
        case .currency: return "货币"
        case .unit: return "单位"
        }
    }

    var systemImage: String {
        switch self {
        case .math: return "function"
        case .arrow: return "arrow.right"
        case .greek: return "textformat.abc"
        case .punct: return "quote.opening"
        case .currency: return "yensign"
        case .unit: return "ruler"
        }
    }
}

struct Symbol: Identifiable, Hashable {
    let id: String
    let char: String
    let zh: String
    let en: String
    let aliases: [String]
    let category: SymbolCategory

    var searchHaystack: String {
        ([char, zh, en] + aliases).joined(separator: " ").lowercased()
    }
}

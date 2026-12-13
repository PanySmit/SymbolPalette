import Combine
import Foundation

final class PaletteModel: ObservableObject {

    @Published var query: String = ""
    @Published var category: SymbolCategory?
    @Published var results: [Symbol] = []
    @Published var selectedIndex: Int = 0

    let columnCount = 8

    private var store: SymbolStore?

    func attach(_ store: SymbolStore) {
        self.store = store
        refresh()
    }

    func reset() {
        query = ""
        category = nil
        selectedIndex = 0
        refresh()
    }

    func refresh() {
        results = store?.search(query, category: category) ?? []
        if selectedIndex >= results.count {
            selectedIndex = max(0, results.count - 1)
        }
    }

    func appendCharacter(_ text: String) {
        query += text
        selectedIndex = 0
        refresh()
    }

    func deleteBackward() {
        guard !query.isEmpty else { return }
        query.removeLast()
        selectedIndex = 0
        refresh()
    }

    func moveSelection(dx: Int = 0, dy: Int = 0) {
        guard !results.isEmpty else { return }
        let candidate = selectedIndex + dx + dy * columnCount
        selectedIndex = min(max(candidate, 0), results.count - 1)
    }

    func cycleCategory(forward: Bool) {
        var options: [SymbolCategory?] = [nil]
        options.append(contentsOf: SymbolCategory.allCases.map { $0 })

        let current = options.firstIndex { $0 == category } ?? 0
        let next = forward
            ? (current + 1) % options.count
            : (current - 1 + options.count) % options.count

        category = options[next]
        selectedIndex = 0
        refresh()
    }

    func select(category newValue: SymbolCategory?) {
        category = newValue
        selectedIndex = 0
        refresh()
    }

    var selectedSymbol: Symbol? {
        guard results.indices.contains(selectedIndex) else { return nil }
        return results[selectedIndex]
    }
}

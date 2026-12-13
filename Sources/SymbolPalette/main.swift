import AppKit

if CommandLine.arguments.contains("--dump-symbols") {
    let all = SymbolSeed.build()
    print("total: \(all.count)")
    for category in SymbolCategory.allCases {
        let items = all.filter { $0.category == category }
        let sample = items.prefix(10).map(\.char).joined(separator: " ")
        print("  \(category.rawValue): \(items.count)  [\(sample)]")
    }
    let store = SymbolStore()
    print("--- search(\"\", category:) ---")
    for category in SymbolCategory.allCases {
        let results = store.search("", category: category)
        let sample = results.prefix(8).map(\.char).joined(separator: " ")
        print("  \(category.rawValue): \(results.count)  [\(sample)]")
    }
    let everything = store.search("", category: nil)
    print("  all: \(everything.count)  [\(everything.prefix(8).map(\.char).joined(separator: " "))]")
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

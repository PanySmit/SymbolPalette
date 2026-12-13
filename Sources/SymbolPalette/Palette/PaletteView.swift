import SwiftUI

struct PaletteView: View {

    @ObservedObject var model: PaletteModel
    var onPick: (Symbol) -> Void
    var onDismiss: () -> Void

    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 6), count: model.columnCount)
    }

    var body: some View {
        VStack(spacing: 0) {
            searchBar
            categoryBar
            Divider().opacity(0.35)
            resultsGrid
            footer
        }
        .frame(width: 560, height: 200)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onChange(of: model.query) { _, _ in
            model.selectedIndex = 0
            model.refresh()
        }
        .contextMenu {
            Button("退出 SymbolPalette") { NSApp.terminate(nil) }
        }
    }

    // MARK: - Search

    private var searchBar: some View {
        HStack(spacing: 8) {
            // Drag affordance: the panel has no title bar, this whole row is a
            // window-background drag handle.
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.quaternary)

            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)

            SearchField(
                text: $model.query,
                onCommit: {
                    if let symbol = model.selectedSymbol {
                        onPick(symbol)
                    } else {
                        onDismiss()
                    }
                },
                onCancel: onDismiss,
                onMoveVertical: { model.moveSelection(dy: $0) },
                onMoveHorizontal: { model.moveSelection(dx: $0) },
                onCycleCategory: { model.cycleCategory(forward: $0) }
            )
            .frame(height: 22)

            Spacer(minLength: 8)

            Text("\(model.results.count)")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .frame(height: 40)
    }

    // MARK: - Categories

    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                chip(title: "全部", selected: model.category == nil) {
                    model.select(category: nil)
                }
                ForEach(SymbolCategory.allCases) { category in
                    chip(title: category.title, selected: model.category == category) {
                        model.select(category: category)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 8)
        }
    }

    private func chip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: selected ? .semibold : .regular))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(selected ? Color.accentColor.opacity(0.18)
                                            : Color.primary.opacity(0.04))
                )
                .foregroundStyle(selected ? Color.accentColor : Color.secondary)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Grid

    private var resultsGrid: some View {
        ScrollViewReader { proxy in
            ScrollView {
                if model.results.isEmpty {
                    Text("没有匹配的符号")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 70)
                } else {
                    LazyVGrid(columns: gridColumns, spacing: 6) {
                        ForEach(model.results) { symbol in
                            cell(symbol, selected: symbol.id == model.selectedSymbol?.id)
                                .id(symbol.id)
                                .onTapGesture { onPick(symbol) }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
            }
            .onChange(of: model.selectedIndex) { _, newValue in
                guard model.results.indices.contains(newValue) else { return }
                withAnimation(.easeOut(duration: 0.1)) {
                    proxy.scrollTo(model.results[newValue].id, anchor: .center)
                }
            }
        }
    }

    private func cell(_ symbol: Symbol, selected: Bool) -> some View {
        VStack(spacing: 1) {
            Text(symbol.char)
                .font(.system(size: 18))
                .frame(height: 22)
            Text(symbol.zh)
                .font(.system(size: 8))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(selected ? Color.accentColor : Color.clear)
        )
        .foregroundStyle(selected ? Color.white : Color.primary)
        .contentShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
    }

    // MARK: - Footer

    private var footer: some View {
        HStack(spacing: 12) {
            hint("↑↓←→", "选择")
            hint("⏎", "插入")
            hint("⇥", "分类")
            hint("esc", "关闭")
            Spacer()
            Text("双击右侧 ⌥")
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .frame(height: 28)
        .background(Color.primary.opacity(0.03))
    }

    private func hint(_ key: String, _ label: String) -> some View {
        HStack(spacing: 4) {
            Text(key)
                .font(.system(size: 9, design: .monospaced))
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .background(
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(Color.primary.opacity(0.07))
                )
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }
}

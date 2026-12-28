import Foundation
import TCFundamentals
import Web

final class ServiceOrderSubcategoryPicker: Div {
    nonisolated override class var name: String { "div" }

    private let subcategories: [any SystemSubcategory]
    @State private var focusedIndex: Int? = nil
    private let onSelect: (String) -> Void

    init(subcategories: [any SystemSubcategory], onSelect: @escaping (String) -> Void) {
        let spanish = Locale(identifier: "es_MX")
        self.subcategories = subcategories.sorted { left, right in
            if left.rawValue == "other" { return false }
            if right.rawValue == "other" { return true }
            return left.description.compare(
                right.description, options: .caseInsensitive, locale: spanish
            ) == .orderedAscending
        }
        self.onSelect = onSelect
        super.init()
    }

    required init() { fatalError("Use init(subcategories:onSelect:)") }

    private var pickerLayout: (size: VPopUpSize, columns: Int) {
        switch subcategories.count {
        case ...12: return (.fitContent(w: 900), 4)
        case 13...20: return (.semiFull, 4)
        default: return (.full, 5)
        }
    }

    private lazy var buttons: [Button] = subcategories.indices.map { self.tile(at: $0) }

    private lazy var itemGrid = ForEach(Array(self.subcategories.indices)) { index in
            self.buttons[index]
        }
        .display(.grid)
        .custom("grid-template-columns", "repeat(\(self.pickerLayout.columns), minmax(0, 1fr))")
        .custom("grid-auto-rows", "max-content")
        .custom("gap", "clamp(4px, 1vw, 12px)")

    @DOM override var body: DOM.Content {
        VPopUp(self.pickerLayout.size) {
            VHeader("Selecciona una subcategoría") {
                Span("Usa las flechas ⬆️ ⬇️ o la 𝓲nicial para navegar y ENTER para seleccionar.")
                    .color(.white)
                    .fontSize(14.px)
                    .custom("white-space", "normal")
            } onClose: {
                self.remove()
            }
            VBodyGrid {
                self.itemGrid
            }
            .custom("max-height", "calc(100dvh - 78px)")
            .custom("overscroll-behavior-y", "contain")
            .custom("overflow-y", "auto")
            .custom("min-height", "0")
            .display(.block)
        }
    }

    private var lastInitial: String?

    private func navigate(_ key: String) {
        guard !buttons.isEmpty else { return }
        let columns = pickerLayout.columns
        let target: Int
        switch key {
        case "ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown":
            lastInitial = nil
            guard let current = focusedIndex else {
                buttons[0].focus()
                return
            }
            switch key {
            case "ArrowLeft": target = current % columns == 0 ? current : current - 1
            case "ArrowRight": target = current % columns == columns - 1 ? current : current + 1
            case "ArrowUp": target = current - columns
            default: target = current + columns
            }
        default:
            let initial = key.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es_MX"))
            let matches = subcategories.indices.filter { index in
                subcategories[index].description.range(of: key, options: [.anchored, .caseInsensitive, .diacriticInsensitive]) != nil
            }
            let previous = lastInitial
            lastInitial = initial
            guard let first = matches.first else { return }
            if previous == initial, let current = focusedIndex, matches.contains(current) {
                target = matches.first(where: { $0 > current }) ?? first
            } else {
                target = first
            }
        }
        guard buttons.indices.contains(target) else { return }
        buttons[target].focus()
    }

    private func choose(_ index: Int) {
        let key = subcategories[index].rawValue
        remove()
        onSelect(key)
    }

    private func tile(at index: Int) -> Button {
        let item = subcategories[index]
        return Button {
            Img()
                .src("/skyline/SystemSubcategoryIcons/\(item.icon)")
                .attribute("alt", "")
                .width(33.percent)
                .custom("aspect-ratio", "1")
                .custom("object-fit", "contain")
                .custom("filter", "brightness(0) invert(1)")
            Span(item.description)
                .custom("font-size", "clamp(12px, 2.4vw, 21px)")
                .custom("font-weight", "500")
                .custom("line-height", "1.15")
                .custom("white-space", "normal")
                .custom("overflow-wrap", "anywhere")
        }
        .custom("box-sizing", "border-box")
        .attribute("type", "button")
        .width(100.percent)
        .custom("min-width", "0")
        .display(.flex)
        .flexDirection(.column)
        .alignItems(.center)
        .justifyContent(.center)
        .custom("gap", "clamp(4px, 1vw, 12px)")
        .custom("padding", "4%")
        .custom("border", "2px solid transparent")
        .borderColor(self.$focusedIndex.map { $0 == index ? .goldenRod : .init(r: 102, g: 112, b: 133) })
        .backgroundColor(self.$focusedIndex.map { $0 == index ? .init(r: 33, g: 70, b: 92) : .init(r: 37, g: 44, b: 59) })
        .color(.white)
        .custom("border-radius", "6px")
        .cursor(.pointer)
        .onFocus { [weak self] in self?.focusedIndex = index }
        .onBlur { [weak self] in self?.focusedIndex = nil }
        .onClick { [weak self] in self?.choose(index) }
    }

    override func buildUI() {
        super.buildUI()
        TCCrystalSurfaceTheme.apply(to: self, variant: .startServiceOrder)
        position(.absolute)
        width(100.percent)
        height(100.percent)
        left(0.px)
        top(0.px)
        attribute("tabindex", "-1")
        onKeyDown { [weak self] _, event in
            guard let self, !event.isComposing, !event.ctrlKey, !event.metaKey, !event.altKey else { return }
            if event.key == "Enter" {
                guard let index = self.focusedIndex else { return }
                event.preventDefault()
                event.stopPropagation()
                if !event.repeat { self.choose(index) }
                return
            }
            let key = event.key
            guard ["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown"].contains(key)
                    || (key.count == 1 && key.first?.isLetter == true) else { return }
            event.preventDefault()
            event.stopPropagation()
            self.navigate(key)
        }
    }

    override func didAddToDOM() {
        super.didAddToDOM()
        itemGrid.appendChild(Div().height(70.px))
        focus(preventScroll: true)

    }
}

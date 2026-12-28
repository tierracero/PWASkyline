import Foundation
import TCFundamentals
import TCFireSignal
import Web

final class AddChargeSelectView: Div {
    nonisolated override class var name: String { "div" }

    private let form: AddChargeFormView
    private let menu = Div()
    private let cards = Div()
    private let rows = Div()
    private let heading = Div()
    private let summary = Div()
    private var department: UUID?
    private var request = UUID()
    private var loading = false
    private var finished = false
    @State private var term = ""
    private lazy var search = InputText(self.$term)
        .placeholder("Buscar servicio, producto, SKU o modelo")
        .custom("box-sizing", "border-box").custom("width", "100%")
        .custom("color-scheme", "dark").custom("color", "var(--tc-crystal-ink)")
        .custom("border", "1px solid #245a7c").custom("border-radius", "10px")
        .custom("padding", "14px").fontSize(16.px)
        .onKeyUp { [weak self] _ in self?.browse() }

    private struct Line {
        let item: SearchChargeResponse
        let details: CustComponents.LoadServiceSaleActionItemsResponse
        let configured: ChargeObject?
        var count = 1
        var units: Int64 { configured?.units ?? Int64(count) * 100 }
        var price: Int64 { configured?.price ?? item.p }
        var adjustable: Bool { configured == nil && details.codeType != .adjustment }
        var total: Int64 {
            let signed = details.codeType == .adjustment ? -abs(price) : price
            return signed * units / 100
        }

        func charge() -> ChargeObject {
            if let configured { return configured }
            return .init(
                refid: UUID(), id: item.i, fiscCode: details.fiscCode, fiscUnit: details.fiscUnit,
                code: "", units: units, price: price, description: item.n, type: .service,
                billingType: details.codeType == .adjustment ? .adjustment : .charge,
                cost: details.cost, productionTime: details.productionTime, ids: [],
                saleAction: [], serviceAction: details.serviceAction, isWarenty: false,
                internalWarenty: nil, generateRepositionOrder: nil
            )
        }
    }
    private var lines: [Line] = []

    struct ProductLine {
        let name: String
        let quantity: Int
        let price: Int64
        let inventoryIDs: [UUID]
        let apply: () -> Void
        var total: Int64 { price * Int64(quantity) }
    }

    final class ProductCart {
        let enabled = configStoreProcessing.orderPricePickerMode == .selector
        private(set) var products: [ProductLine] = []
        var inventoryIDs: [UUID] { products.flatMap { $0.inventoryIDs } }
        var onChange: (() -> Void)?

        func confirm(name: String, quantity: Int, price: Int64, ids: [UUID], apply: @escaping () -> Void) {
            guard enabled else { apply(); return }
            guard quantity > 0, Set(inventoryIDs).isDisjoint(with: ids) else {
                showError(.generalError, "Verifica la cantidad y los artículos ya seleccionados.")
                return
            }
            products.append(ProductLine(name: name, quantity: quantity, price: price, inventoryIDs: ids, apply: apply))
            onChange?()
        }

        func remove(at index: Int) {
            products.remove(at: index)
            onChange?()
        }
    }

    private let cart: ProductCart

    init(form: AddChargeFormView, cart: ProductCart) {
        self.form = form
        self.cart = cart
        super.init()
        cart.onChange = { [weak self] in self?.renderCart() }
    }
    required init() { fatalError("Use init(form:cart:)") }

    @DOM override var body: DOM.Content {
        Div {
            Div {
                Div("Agregar cargos").fontSize(22.px).custom("font-weight", "700")
                Div().custom("flex", "1")
                self.secondaryButton("×").attribute("aria-label", "Cerrar").fontSize(26.px)
                    .onClick { [weak self] in self?.close() }
            }.custom("display", "flex").custom("gap", "18px").custom("align-items", "center")
                .custom("padding", "14px 22px").custom("background", "#252c3b")
                .custom("border-bottom", "1px solid var(--tc-crystal-border)")
            Div {
                self.menu.custom("background", "var(--tc-crystal-raised)").custom("overflow", "auto").custom("padding", "14px 10px")
                Div {
                    self.search
                    self.heading.custom("padding", "16px 0").custom("font-weight", "700")
                    self.cards.custom("display", "grid").custom("gap", "14px")
                        .custom("grid-template-columns", "repeat(auto-fill,minmax(164px,1fr))")
                }.custom("background", "rgba(3, 15, 27, 0.66)").custom("overflow", "auto").custom("padding", "18px")
                Div {
                    Div("Selección").fontSize(19.px).custom("font-weight", "700")
                    self.rows.custom("flex", "1").custom("overflow", "auto")
                    self.summary
                }.custom("display", "flex").custom("flex-direction", "column")
                    .custom("background", "var(--tc-crystal-raised)")
                    .custom("padding", "18px").custom("gap", "16px").custom("min-height", "0")
            }.custom("display", "grid").custom("flex", "1").custom("min-height", "0")
                .custom("border-radius", "12px").custom("column-gap", "1px")
                .custom("grid-template-rows", "minmax(0,1fr)")
                .custom("grid-template-columns", "minmax(135px,16%) minmax(215px,1fr) minmax(255px,25%)")
                .custom("overflow", "auto")
        }.custom("display", "flex").custom("flex-direction", "column")
            .custom("width", "min(96vw,1440px)").custom("height", "92vh")
            .custom("color", "var(--tc-crystal-ink)").custom("background", "var(--tc-crystal-surface)")
            .custom("border", "1px solid var(--tc-crystal-border)").custom("gap", "12px")
            .custom("border-radius", "18px").custom("overflow", "hidden")
            .custom("box-shadow", "0 20px 80px rgba(0, 0, 0, 0.45), inset 0 1px 0 rgba(255, 255, 255, 0.07)")
    }

    override func buildUI() {
        super.buildUI()
        TCCrystalSurfaceTheme.apply(to: self, variant: .addCharge)
        position(.fixed).top(0.px).left(0.px).width(100.percent).height(100.percent)
            .custom("display", "grid").custom("place-items", "center")
    }

    override func didAddToDOM() {
        super.didAddToDOM()
        browse()
        renderCart()
        search.select()
    }

    private func category(_ label: String, _ id: UUID?) {
        menu.appendChild(Button(label)
            .custom("background", department == id ? "#ffbf16" : "transparent")
            .custom("color", department == id ? "#172033" : "var(--tc-crystal-ink)").custom("width", "100%").custom("border", "0")
            .custom("padding", "14px 10px").custom("text-align", "left")
            .custom("border-radius", "9px").custom("cursor", "pointer")
            .onClick { [weak self] in
                self?.department = id
                self?.term = ""
                self?.browse()
            })
    }

    private func browse() {
        let token = UUID()
        request = token
        menu.innerHTML = ""
        category("★  Principal", nil)
        for dep in socDeps { category(dep.name, dep.id) }
        cards.innerHTML = ""
        let query = term.purgeSpaces
        if !query.isEmpty {
            guard query.count >= 3 else {
                heading.innerText("Escribe al menos 3 caracteres")
                return
            }
            heading.innerText("Buscando…")
            Dispatch.asyncAfter(0.4) { [weak self] in
                guard let self, self.request == token else { return }
                searchCharge(term: query, costType: self.form.costType,
                    currentCodeIds: self.form.currentSOCMasters + self.lines.map { $0.item.i },
                    accountId: self.form.accountId) { [weak self] _, results in
                    guard let self, self.request == token else { return }
                    self.show(results, title: "Resultados")
                }
            }
        } else if let department {
            heading.innerText("Cargando servicios…")
            API.custSOCV1.getSOCs(depid: department) { [weak self] response in
                guard let self, self.request == token else { return }
                guard let response, response.status == .ok, let codes = response.data else {
                    self.heading.innerText("No se pudo cargar el departamento")
                    return
                }
                self.show(codes.map(self.service), title: socDeps.first { $0.id == department }?.name ?? "Servicios")
            }
        } else {
            show((socsfaves + socsgeneral).map(service), title: "Favoritos y recientes")
        }
    }

    private func service(_ code: CustSOCQuick) -> SearchChargeResponse {
        let price: Int64
        switch form.costType {
        case .cost_a: price = code.pricea
        case .cost_b: price = code.priceb
        case .cost_c: price = code.pricec
        }
        return .init(t: .service, i: code.id, u: "", n: code.name, b: "", m: "",
                     p: price, a: code.avatar, reqSeries: nil)
    }

    private func show(_ items: [SearchChargeResponse], title: String) {
        heading.innerText(items.isEmpty ? "Sin resultados" : "\(title) · \(items.count)")
        for item in items {
            let card = Div().custom("background", "linear-gradient(145deg, #263446, #182331)").custom("padding", "12px")
                .custom("border-radius", "12px").custom("box-shadow", "0 4px 12px rgba(0,0,0,0.2), inset 0 0 0 1px var(--tc-crystal-border)")
                .custom("display", "flex").custom("flex-direction", "column").custom("gap", "9px")
                .custom("cursor", "pointer").onClick { [weak self] in self?.choose(item) }
            if item.a.isEmpty {
                card.appendChild(Div(String(item.n.prefix(2)).uppercased())
                    .custom("background", "#fff6da").custom("color", "#895b00")
                    .custom("display", "grid").custom("place-items", "center")
                    .custom("border-radius", "9px").fontSize(30.px).height(106.px))
            } else {
                let image = Img().width(100.percent).height(106.px).objectFit(.contain)
                image.load(item.t == .service ? "contenido/thump_\(item.a)" : "https://intratc.co/cdn/\(pDir)/thump_\(item.a)")
                card.appendChild(image)
            }
            card.appendChild(Div(item.n).custom("font-weight", "600").custom("flex", "1"))
            card.appendChild(Div("$" + item.p.formatMoney).custom("color", "#ffd26a"))
            card.appendChild(action(item.t == .service ? "+ Agregar" : "Seleccionar"))
            cards.appendChild(card)
        }
    }

    private func secondaryButton(_ label: String) -> Button {
        Button(label).custom("background", "#252c3b").custom("color", "var(--tc-crystal-ink)")
            .custom("border", "1px solid var(--tc-crystal-border)").custom("border-radius", "8px")
            .custom("min-width", "32px").custom("min-height", "32px").custom("cursor", "pointer")
    }

    private func action(_ label: String) -> Button {
        Button(label).custom("background", "#ffbf16").custom("color", "#15191f")
            .custom("width", "100%").custom("padding", "12px").custom("border", "0")
            .custom("border-radius", "8px").custom("font-weight", "700").custom("cursor", "pointer")
    }

    private func choose(_ item: SearchChargeResponse) {
        guard !finished, !loading else { return }
        switch item.t {
        case .product, .inventory:
            form.confirmProduct(item)
            return
        case .service: break
        default: return
        }
        if let index = lines.firstIndex(where: { $0.item.i == item.i && $0.adjustable }) {
            change(index, by: 1)
            return
        }
        loading = true
        heading.innerText("Cargando " + item.n + "…")
        API.custAPIV1.loadServiceActionItems(id: item.i) { [weak self] response in
            guard let self, !self.finished else { return }
            self.loading = false
            self.heading.innerText("Selecciona otro servicio")
            guard let response, response.status == .ok, let details = response.data else {
                showError(.generalError, "No se pudo cargar el servicio.")
                return
            }
            if self.form.socCanLoadAction && !details.saleAction.isEmpty {
                self.form.configureSelection(item) { [weak self] charge in
                    guard let self else { return }
                    self.lines.append(Line(item: item, details: details, configured: charge))
                    self.renderCart()
                }
            } else {
                self.lines.append(Line(item: item, details: details, configured: nil))
                self.renderCart()
            }
        }
    }

    private func change(_ index: Int, by delta: Int) {
        guard lines.indices.contains(index) else { return }
        lines[index].count += delta
        if lines[index].count <= 0 { lines.remove(at: index) }
        renderCart()
    }

    private func renderCart() {
        rows.innerHTML = ""
        summary.innerHTML = ""
        if lines.isEmpty && cart.products.isEmpty {
            rows.appendChild(Div("Elige un servicio o busca un producto.").custom("color", "var(--tc-crystal-muted)"))
            return
        }
        for (index, line) in lines.enumerated() {
            let row = Div().custom("padding", "12px 0").custom("border-bottom", "1px solid var(--tc-crystal-border)")
            row.appendChild(Div(line.configured?.description ?? line.item.n).custom("font-weight", "600"))
            let controls = Div().custom("display", "flex").custom("align-items", "center")
                .custom("gap", "8px").custom("margin-top", "10px")
            controls.appendChild(secondaryButton(line.adjustable ? "−" : "×").attribute("aria-label", "Quitar")
                .onClick { [weak self] in self?.change(index, by: -1) })
            controls.appendChild(Div(line.adjustable ? String(line.count) : line.units.formatMoney))
            if line.adjustable {
                controls.appendChild(secondaryButton("+").attribute("aria-label", "Aumentar cantidad")
                    .onClick { [weak self] in self?.change(index, by: 1) })
            }
            controls.appendChild(Div("$" + line.total.formatMoney).custom("margin-left", "auto"))
            row.appendChild(controls)
            rows.appendChild(row)
        }
        for (index, product) in cart.products.enumerated() {
            rows.appendChild(Div {
                Div(product.name).custom("font-weight", "600")
                Div {
                    self.secondaryButton("×").attribute("aria-label", "Quitar producto")
                        .onClick { [weak self] in self?.cart.remove(at: index) }
                    Span("\(product.quantity) × $\(product.price.formatMoney)")
                    Span("$" + product.total.formatMoney).custom("margin-left", "auto")
                }
                .display(.flex).alignItems(.center).custom("gap", "8px").marginTop(10.px)
            }.custom("padding", "12px 0").custom("border-bottom", "1px solid var(--tc-crystal-border)"))
        }
        let total = lines.reduce(Int64(0)) { $0 + $1.total } + cart.products.reduce(Int64(0)) { $0 + $1.total }
        summary.appendChild(Div("Total   $" + total.formatMoney).fontSize(19.px)
            .custom("font-weight", "700").custom("margin-bottom", "14px"))
        summary.appendChild(action("Agregar cargos")
            .onClick { [weak self] in self?.submit() })
    }

    private func submit() {
        guard !loading, !finished else { return }
        finished = true
        let charges = lines.map { ($0.charge(), $0.details.codeType) }
        remove()
        form.applySelection(charges)
        for product in cart.products { product.apply() }
    }

    private func close() {
        finished = true
        remove()
    }

    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        request = UUID()
        $term.removeAllListeners()
    }
}

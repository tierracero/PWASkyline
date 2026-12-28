import Foundation
import TCFundamentals
import TCFireSignal
import Web

final class SelectPriceView: Div {
    nonisolated override class var name: String { "div" }

    /// All prices, including the callback value, are in cents.
    struct Tiers {
        let pricea: Int64
        let priceb: Int64
        let pricec: Int64
    }

    private let tiers: Tiers
    private let serviceId: UUID
    private let authorizationContext: CustComponents.ChangePriceAuthorizationContext
    private let callback: (Int64) -> Void
    private lazy var customPrice = InputText()
        .placeholder("0.00")
        .class(.textFiledBlackDark)
        .width(100.percent)
        .fontSize(16.px)
        .onFocus { field in field.select() }

    init(
        tiers: Tiers,
        serviceId: UUID,
        authorizationContext: CustComponents.ChangePriceAuthorizationContext,
        callback: @escaping (Int64) -> Void
    ) {
        self.tiers = tiers
        self.serviceId = serviceId
        self.authorizationContext = authorizationContext
        self.callback = callback
        super.init()
    }

    required init() {
        fatalError("Use init(tiers:serviceId:authorizationContext:callback:)")
    }

    @DOM override var body: DOM.Content {
        VPopUp(.fitContent(w: 460)) {
            VHeader("Seleccionar precio", icon: "icon-money.png") {
            } onClose: {
                self.remove()
            }
            VBodyGrid {
                VGrid(.full) {
                    VBox(.standard) {
                        if custCatchHerk > 1 {
                            self.option("Precio público", self.tiers.pricea)
                            self.option("Medio mayoreo", self.tiers.priceb)
                            self.option("Mayoreo", self.tiers.pricec)
                        }
                        UField("Precio personalizado", required: false) {
                            self.customPrice
                        }
                        .marginBottom(12.px)
                        Button("Aplicar precio")
                            .class(Class(TCCrystalSurfaceClass.goodButton))
                            .width(100.percent)
                            .onClick { self.applyCustomPrice() }
                    }
                }
            }
        }
    }

    override func buildUI() {
        super.buildUI()
        TCTripBetaTheme.apply(to: self)
        TCCrystalSurfaceTheme.apply(to: self, variant: .addCharge)
        position(.absolute)
        width(100.percent)
        height(100.percent)
        left(0.px)
        top(0.px)
    }

    private func option(_ title: String, _ cents: Int64) -> Button {
        Button(title + "   $" + cents.formatMoney)
            .class(.uibtn)
            .width(100.percent)
            .padding(all: 12.px)
            .marginBottom(10.px)
            .fontSize(17.px)
            .onClick { [weak self] in self?.selectPrice(cents) }
    }

    private func selectPrice(_ cents: Int64) {
        callback(cents)
        remove()
    }

    private func applyCustomPrice() {
        let text = customPrice.text.replace(from: ",", to: "")
        guard let value = Float(text), value.isFinite, abs(value) < Float(Int64.max) / 100 else {
            showError(.generalError, "Ingrese un precio válido")
            customPrice.select()
            return
        }
        let cents = value.toCents
        if custCatchHerk >= authorizationContext.minimumHerk(config: configStoreProcessing) {
            selectPrice(cents)
            return
        }

        addToDom(CustTaskAuthRequestWaitView(
            type: .service,
            id: serviceId,
            requestedPrice: cents,
            reason: "",
            authorizationContext: authorizationContext,
            callback: { [weak self] authorized in
                if authorized {
                    self?.selectPrice(cents)
                } else {
                    self?.remove()
                }
            }
        ))
    }
}

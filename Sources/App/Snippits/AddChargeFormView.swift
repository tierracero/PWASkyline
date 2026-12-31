//
//  AddChargeFormView.swift
//
//
//  Created by Victor Cantu on 7/2/22.
//

import Foundation
import TCFundamentals
import TCFireSignal
import Web

class AddChargeFormView: Div {
    
    nonisolated override class var name: String { "div" }

    let accountId: UUID?
    
    let allowManualCharges: Bool
    
    let allowWarrantyCharges: Bool
    
    let socCanLoadAction: Bool
    
    let currentSOCMasters: [UUID]
    
    /// cost_a, cost_b, cost_c
    let costType: CustAcctCostTypes

    let authorizationContext: CustComponents.ChangePriceAuthorizationContext
    
    private var addPoc: ((
        _ pocid: UUID,
        _ isWarenty: Bool,
        _ internalWarenty: Bool?
    ) -> ())
    
    private var addSoc: ((
        _ soc: ChargeObject,
        _ codeType: SOCCodeType,
        _ isWarenty: Bool,
        _ internalWarenty: Bool?
    ) -> ())

    private var addItem: ((
        _ item: SearchChargeResponse,
        _ warenty: SoldObjectWarenty?
    ) -> ())

    init(
        accountId: UUID?,
        allowManualCharges: Bool,
        allowWarrantyCharges: Bool,
        socCanLoadAction: Bool,
        /// cost_a, cost_b, cost_c
        costType: CustAcctCostTypes,
        authorizationContext: CustComponents.ChangePriceAuthorizationContext,
        currentSOCMasters: [UUID],
        addPoc: @escaping ((
            _ pocid: UUID,
            _ isWarenty: Bool,
            _ internalWarenty: Bool?
        ) -> ()),
        addSoc: @escaping ((
            _ soc: ChargeObject,
            _ codeType: SOCCodeType,
            _ isWarenty: Bool,
            _ internalWarenty: Bool?
        ) -> ()),
        addItem: @escaping ((
            _ item: SearchChargeResponse,
            _ warenty: SoldObjectWarenty?
        ) -> ())
    ) {
        self.accountId = accountId
        self.allowManualCharges = allowManualCharges
        self.allowWarrantyCharges = allowWarrantyCharges
        self.socCanLoadAction = socCanLoadAction
        self.costType = costType
        self.authorizationContext = authorizationContext
        self.currentSOCMasters = currentSOCMasters
        self.addPoc = addPoc
        self.addSoc = addSoc
        self.addItem = addItem
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }
    
    var canAutoLoad = true
    
    /// Last term that was serch. Used to avoid un necesary call back when input has not changed
    var lastSearchTerm = ""
    
    /// Term to search POC or SOC
    @State var searchTerm = ""
    /// Name of the charge
    @State var name = "Cargo General"
    /// Number of units
    @State var amount = "1"
    /// Price customer will be billed
    @State var price = "0.00"
    
    private var priceTiers: SelectPriceView.Tiers?

    /// Add my cost view is visible
    @State var addInternalCostIsHidden: Bool = true
    /// My cost amount
    @State var costAmount = "0.00"
    
    @State var processAsWarenty: Bool = false
    
    @State var processAsInternalWarenty: Bool? = nil
    
    var fiscCode = ""
    
    var fiscUnit = ""
    
    var productionTime: Int64 = 0
    
    var codeType: SOCCodeType = .charge
    
    @State var actionItems: [CustSaleActionItem] = []
    
    var serviceAction: [CustSaleActionDecoder] = []
    
    @State var actionItemsRefrence: [UUID:CustSaleActionObjectConstructor] = [:]
    
    ///product, service, manual
    var chargeType: ChargeType = .manual

    var billingType: BillingType = .charge
    
    /// the UUID If its a POC or SOC
    @State var chargeId: UUID? = nil
    
    @State var saleActions: UUID? = nil
    
    lazy var searchTermInput = InputText(self.$searchTerm)
        .placeholder("Modelo / SKU / SOC / POC")
        .width(100.percent)
        .class(.textFiledBlackDark)
        .fontSize(16.px)
        .disabled(self.$chargeId.map{ $0 != nil })
        .onFocus { tf in tf.select() }
        .onKeyUp { tf in
            self.search()
        }
    
    lazy var resultBox = Div()
        
    lazy var resultBoxContainer = Div{
        Div{
            self.resultBox 
        }
    }
    .backgroundColor(.transparentBlack)
    .position(.absolute)

    lazy var amountInput = InputText(self.$amount)
        .placeholder("Cantidad")
        .custom("width", "calc(100% - 16px)")
        .class(.textFiledBlackDark)
        .fontSize(16.px)
        .disabled(self.$actionItems.map{ $0.count > 0 })
        .onFocus { tf in tf.select() }
    
    lazy var nameInput = InputText(self.$name)
        .placeholder("Descripción")
        .custom("width", "calc(100% - 16px)")
        .class(.textFiledBlackDark)
        .fontSize(16.px)
        .disabled(self.$chargeId.map{ $0 != nil })
        .onFocus { tf in tf.select() }
    
    lazy var salePriceInput = InputText(self.$price)
        .placeholder("0.00")
        .custom("width", "calc(100% - 16px)")
        .class(.textFiledBlackDark)
        .fontSize(16.px)
        .disabled(self.$chargeId.map{ $0 != nil })
        .onFocus { tf in tf.select() }
    
    lazy var costAmountInput = InputText(self.$costAmount) 
        .placeholder("0.00")
        .custom("width", "calc(100% - 16px)")
        .class(.textFiledBlackDark)
        .fontSize(16.px)
        .disabled(self.$chargeId.map{ $0 != nil })
        .onFocus { tf in tf.select() }
    
    private func selectPrice() {
        guard let chargeId, let priceTiers else { return }
        addToDom(SelectPriceView(
            tiers: priceTiers,
            serviceId: chargeId,
            authorizationContext: authorizationContext
        ) { [weak self] cents in
            guard let self, self.chargeId == chargeId else { return }
            self.price = cents.formatMoney.replace(from: ",", to: "").replace(from: "$", to: "")
        })
    }

    lazy var actionView = Div {
        
    }
    
    func configureSelection(_ item: SearchChargeResponse, completion: @escaping (ChargeObject) -> Void) {
        let editor = AddChargeFormView(
            accountId: accountId,
            allowManualCharges: false,
            allowWarrantyCharges: allowWarrantyCharges,
            socCanLoadAction: socCanLoadAction,
            costType: costType,
            authorizationContext: authorizationContext,
            currentSOCMasters: currentSOCMasters,
            addPoc: addPoc,
            addSoc: { charge, _, _, _ in completion(charge) }, addItem: addItem
        )
        addToDom(editor)
        editor.loadSOC(soc: item)
    }

    func applySelection(_ charges: [(ChargeObject, SOCCodeType)]) {
        for (charge, type) in charges {
            addSoc(charge, type, charge.isWarenty, charge.internalWarenty)
        }
    }

    func confirmProduct(_ product: SearchChargeResponse) {
        if product.t == .inventory {
            addItem(product, nil)
        } else {
            addPoc(product.i, false, nil)
        }
    }

    @DOM override var body: DOM.Content {
        chargePopup
    }

    private lazy var chargePopup: VPopUp = {
        VPopUp(.custome(w: 600, h: 330)) {

            VHeader("Ingresar cargo", icon: "icon-money.png") {

            } onClose: {
                self.remove()
            }

            VBodyGrid {

                // MARK: Action View Container
                Div {
                    VBox {
                        UTitle("Acciones del servicio")
                        UMinorTitle("Complete la configuración requerida antes de agregar el cargo.")
                            .marginTop(4.px)

                        self.actionView
                            .marginTop(12.px)
                    }
                    .height(100.percent)
                    .overflow(.auto)
                }
                .custom("flex", "1 1 320px")
                .custom("min-width", "0")
                .hidden(self.$actionItems.map{ $0.isEmpty })

                // MARK: Standard View Container
                Div {
                    
                    VBox(.standard) {
                    
                        /// Modelo / SKU / SOC / POC
                        UField("SKU / UPC", required: false) {
                                self.searchTermInput
                        }
                        .marginBottom(12.px)
                        
                        self.resultBox
                            .width(100.percent)
                            .zIndex(1)
                        
                        /// Description
                        UField("Descripción", required: false) {
                            self.nameInput
                        }
                        .marginBottom(12.px)
                        
                        Div{

                            VGrid(.oneForth) {
                                /// Amount  
                                UField("Cantidad", required: false) {
                                    self.amountInput
                                }
                            }

                            VGrid(.oneForth) {
                                /// `My Cost`
                                UField("Costo interno", required: false) {
                                    Div {
                                        self.costAmountInput
                                    }
                                }
                            }

                            VGrid(.oneForth) {
                                Span{
                                    ///
                                    Div{
                                        Img()
                                            .src("/skyline/media/random.png")
                                            .height(12.px)
                                            .marginRight(7.px)
                                        
                                        Span("C.P.")
                                            .fontSize(14.px)
                                    }
                                    .custom("width", "fit-content")
                                    .padding(all: 7.px)
                                    .marginLeft(0.px)
                                    .marginTop(7.px)
                                    .class(.uibtn)
                                    .float(.right)
                                    .onClick { _ in
                                        self.selectPrice()
                                    }
                                }
                                .hidden(self.$chargeId.map { $0 == nil })
                            } .height(35.px)


                            VGrid(.oneForth) {
                                /// Sale Price
                                UField("Precio", required: true) {
                                    self.salePriceInput
                                }                                
                            }

                        }
                        .display(.grid)
                        .custom("grid-template-columns", "repeat(12, minmax(0, 1fr))")
                        .custom("gap", "12px")
                        .marginBottom(12.px)

                        Div().class(.clear)
                        
                        Div{
                            
                            if self.allowWarrantyCharges {
                                
                                    Div{
                                        
                                        InputCheckbox().toggle(self.$processAsWarenty)
                                            .marginRight(7.px)
                                            .float(.left)
                                        
                                        Div("Agregar como garantía")
                                            .color(self.$processAsWarenty.map{ $0 ? .white : .gray })
                                            .marginTop(3.px)
                                            .fontSize(22.px)
                                            .float(.left)
                                        
                                        Div().clear(.both)
                                        
                                        Div {
                                            
                                            InputRadio()
                                                .id(.init("internalWarenty"))
                                                .name("typeOfWarentie")
                                                .width(18.px)
                                                .height(18.px)
                                                .marginRight(7.px)
                                                .onClick { input in
                                                    self.processAsInternalWarenty = true
                                                }
                                            
                                            Label("Garantía interna")
                                                .for("internalWarenty")
                                                .marginRight(12.px)
                                            
                                            InputRadio()
                                                .id(.init("exteralWarenty"))
                                                .name("typeOfWarentie")
                                                .width(18.px)
                                                .height(18.px)
                                                .marginRight(7.px)
                                                .onClick { input in
                                                    self.processAsInternalWarenty = false
                                                }
                                            
                                            Label("Garantía externa")
                                                .for("exteralWarenty")
                                                
                                            
                                        }
                                        .hidden(self.$processAsWarenty.map{ !$0 })
                                        
                                    }
                                .float(.left)
                            }
                            
                            ULargeButton("Agregar")
                            .float(.right)
                            .onClick {
                                self.addChargeToOrder()
                            }
                        }
                        
                        Div().class(.clear)
                        
                    }
                    .position(.relative)
                    .onClick {
                        self.searchTerm = ""
                        self.resultBox.innerHTML = ""
                    }
                }
                .custom("flex", "1 1 400px")
                .custom("min-width", "0")

            }
            .id(.init("VBodyGrid"))
            .custom("align-items", "flex-start")
            .custom("flex-wrap", "wrap")
            .display(.flex)
        }
    }()
    
    override func buildUI() {
        super.buildUI()

        TCTripBetaTheme.apply(to: self)
        TCCrystalSurfaceTheme.apply(to: self, variant: .addCharge)

        position(.absolute)
        height(100.percent)
        width(100.percent)
        left(0.px)
        top(0.px)
        onClick {
            self.searchTerm = ""
            self.resultBox.innerHTML = ""
        }
        
        $processAsWarenty.listen {
            if $0 {
                self.price = 0.formatMoney
            }
            else {
                self.processAsInternalWarenty = true
                self.price = (self.priceTiers?.pricea ?? 0).formatMoney
            }
            
        }
        
        
    }
    
    func search(){
        
        let term = searchTerm.purgeSpaces
        
        Dispatch.asyncAfter(0.4) {
            
            if term != self.searchTerm.purgeSpaces {
                return
            }
            
            if term.count < 3 {
                if term.count == 0 {
                    self.resultBox.innerHTML = ""
                }
                return
            }
            
            if term == self.lastSearchTerm {
                return
            }
            // TODO: fix searchChargeCatch not to load  only linked  socs or remove it compleatly
            /*
            if let payload = searchChargeCatch[term] {
                print("💾 in catch")
                self.searchTermProcess(payload:payload)
                return
            }
            */
            self.searchTermInput.class(.isLoading)
            
            searchCharge(
                term: term,
                costType: self.costType,
                currentCodeIds: self.currentSOCMasters,
                accountId: self.accountId
            ) { term, resp in
                self.searchTermInput.removeClass(.isLoading)
                //searchChargeCatch[term] = resp
                self.searchTermProcess(payload: resp)
            }
        }
        
    }
    
    func searchTermProcess(payload: [SearchChargeResponse]){
        
        resultBox.innerHTML = ""
        
        if WebApp.shared.window.location.hostname == "localhost"  {
            print("🟢 payload ")
            print(payload.count)
            payload.forEach { item in
                print(item)
            }
        }

        if payload.count == 1, canAutoLoad {
            
            guard let charge = payload.first else {
                return
            }
            
            if self.processAsWarenty {
                guard let _ = self.processAsInternalWarenty else {
                    showError(.requiredField, "Seleccione el tipo de garantia")
                    return
                }
            }
            
            switch charge.t {
            case .product:
                self.addPoc(charge.i, self.processAsWarenty, self.processAsInternalWarenty)
                self.remove()
            case .service:
                self.loadSOC(soc: charge)
            case .manual:
                break
            case .rental:
                break
            case .inventory:
                
                var warenty: SoldObjectWarenty? = nil

                if self.processAsWarenty, let processAsInternalWarenty = self.processAsInternalWarenty {
                    warenty = processAsInternalWarenty ? .internal : .external
                }

                self.addItem(charge, warenty)

                self.remove()
                
            }

            canAutoLoad = false
           
            return

        }
        
        payload.forEach { data in
            
            resultBox.appendChild(
                
                SearchChargeView(data: data, costType: self.costType, callback: { charge in
                    
                    if self.processAsWarenty {
                        guard let _ = self.processAsInternalWarenty else {
                            showError(.requiredField, "Seleccione el tipo de garantia")
                            return
                        }
                    }
                    
                    /// We will load proper view depending if its a service or a product.
                    switch charge.t {
                    case .product:
                        self.addPoc(charge.i, self.processAsWarenty, self.processAsInternalWarenty)
                        self.remove()
                    case .service:
                        self.loadSOC(soc: charge)
                    case .manual:
                        break
                    case .rental:
                        break
                    case .inventory:
                        break
                    }
                    
                }).margin(all: 3.px)
            )
        }
    }
    
    private var serviceLoadID = UUID()

    func loadSOC(soc: SearchChargeResponse){
        
        do {
            let data = try JSONEncoder().encode(soc)
            if let str = String(data: data, encoding: .utf8){
                print(str)
            }
        } catch  {}
        
        
        self.searchTerm = ""
        
        self.resultBox.innerHTML = ""
        
        self.addInternalCostIsHidden = true
        
        loadingView.show()
        
        self.chargeType = .service
        self.chargeId = soc.i
        self.name = soc.n
        self.price = soc.p.formatMoney
        
        let loadID = UUID()
        serviceLoadID = loadID
        API.custAPIV1.loadServiceActionItems(
            id: soc.i
        ) { resp in
            guard self.serviceLoadID == loadID else { return }
            
            do {
                let data = try JSONEncoder().encode(resp)
                if let str = String(data: data, encoding: .utf8){
                    print(str)
                }
                
            } catch  {}
        
            loadingView.hide()
            
            guard let resp else {
                showError(.comunicationError, .serverConextionError)
                return
            }
            
            guard resp.status == .ok else {
                showError(.generalError, resp.msg)
                return
            }

            guard let soc = resp.data else {
                showError(.unexpectedResult, .unexpenctedMissingPayload)
                return
            }
            
            self.fiscCode = soc.fiscCode
            
            self.fiscUnit = soc.fiscUnit
            
            self.productionTime = soc.productionTime
            
            self.codeType = soc.codeType
            
            self.priceTiers = .init(pricea: soc.pricea, priceb: soc.priceb, pricec: soc.pricec)

            self.costAmount = soc.cost.formatMoney
            
            if self.socCanLoadAction {
                
                self.actionItemsRefrence.removeAll()
                self.actionView.innerHTML = ""
                self.actionItems = soc.saleAction
                self.serviceAction = soc.serviceAction
                guard !soc.saleAction.isEmpty else {
                    self.amountInput.select()
                    return
                }
                    
                self.chargePopup.resizeCustomPanel(width: 800, height: 550)

                self.actionItems.forEach { item in
                    
                    let action = CustSaleActionObjectConstructor(
                        custSaleAction: item.id,
                        name: item.name,
                        productionTime: item.productionTime,
                        workforceLevel: item.workforceLevel,
                        productionLevel: item.productionLevel,
                        objects: item.objects.map{
                            .init(
                                id: $0.id,
                                type: $0.type,
                                title: $0.title,
                                help: $0.help,
                                placeholder: $0.placeholder,
                                value: "",
                                options: $0.options,
                                isRequired: $0.isRequired,
                                customerMessage: $0.customerMessage
                            )
                        }
                    )
                    
                    self.actionItemsRefrence[action.id] = action
                    
                    self.actionView.appendChild(ActionItemView(
                        constructoreid: action.id,
                        item: item,
                        callback: { constructor in
                            self.actionItemsRefrence[constructor.id] = constructor
                            
                            print(self.actionItemsRefrence)
                            
                        })
                    )
                }
            }
            
        }
    }
    
    func addChargeToOrder() {
        // CustOrderCreateCharges actionItemsRefrence
        
        if !allowManualCharges {
            guard let _ = chargeId else {
                showAlert(.alerta, "Seleccione producto o servicio.")
                return
            }
        }
        
        
        if processAsWarenty {
            guard let _ = processAsInternalWarenty else {
                showError(.requiredField, "Seleccione el tipo de garantia")
                return
            }
        }
        
        var actionRequieredIsEmpty = false
        
        self.actionItemsRefrence.forEach { id, action in
            
            action.objects.forEach { object in
                if object.isRequired && object.value.isEmpty {
                    showError(.requiredField, .requierdValid("\(action.name): \(object.title)"))
                    actionRequieredIsEmpty = true
                }
            }
        }
        
        if actionRequieredIsEmpty {
            return
        }
        
        guard var amountFloat = Float(self.amount.replace(from: ",", to: "")) else {
            showError(.generalError, "Ingrese una cantidad valida")
            return
        }
        
        guard let priceFloat = Float(self.price.replace(from: ",", to: "")) else {
            showError(.generalError, "Ingrese una precio valida")
            return
        }
        
        let costFloat = Float(self.costAmount.replace(from: ",", to: ""))
        
        if self.codeType == .adjustment{
            amountFloat = 1
        }
        
        //codeType
        self.addSoc(
            .init(
                refid: .init(),
                id: chargeId,
                fiscCode: self.fiscCode,
                fiscUnit: self.fiscUnit,
                code: "",
                units: amountFloat.toCents,
                price: priceFloat.toCents,
                description: self.name,
                type: self.chargeType,
                billingType: self.codeType == .adjustment ? .adjustment : self.billingType,
                cost: Float(costFloat ?? 0).toCents,
                productionTime: self.productionTime,
                ids: [],
                saleAction: self.actionItemsRefrence.map{ $1 },
                serviceAction: self.serviceAction,
                isWarenty: self.processAsWarenty,
                internalWarenty: self.processAsInternalWarenty,
                generateRepositionOrder: nil
            ),
            self.codeType,
            self.processAsWarenty,
            self.processAsInternalWarenty
        )
        
        
        self.remove()
        
    }
    

    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        $searchTerm.removeAllListeners()
        $name.removeAllListeners()
        $amount.removeAllListeners()
        $price.removeAllListeners()
        $addInternalCostIsHidden.removeAllListeners()
        $costAmount.removeAllListeners()
        $processAsWarenty.removeAllListeners()
        $processAsInternalWarenty.removeAllListeners()
        $actionItems.removeAllListeners()
        $actionItemsRefrence.removeAllListeners()
        $chargeId.removeAllListeners()
        $saleActions.removeAllListeners()
    }
}

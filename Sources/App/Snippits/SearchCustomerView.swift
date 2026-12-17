//
//  SearchCustomerView.swift
//  
//
//  Created by Victor Cantu on 6/1/22.
//

import Foundation
import TCFundamentals
import Web
import TCFireSignal

class SearchCustomerView: Div {
    
    nonisolated override class var name: String { "div" }
    
    private var callback: ((_ term: String,_ account: [CustAcctSearch]) -> ())
    
    init(
        callback: @escaping ((_ term: String, _ account: [CustAcctSearch]) -> ())
    ) {
        self.callback = callback
        
        super.init()
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }
    
    @State var term = ""
    
    @State var accounts: [CustAcctSearch] = []

    private var pendingSearchRequests = 0

    private var hasCompleted = false

    @State private var highlightedAccountId: UUID? = nil

    private let resultsListId = "customer-search-results-\(UUID().uuidString)"

    private var resultRows: [UUID: VBox] = [:]

    lazy var seachCustomerField = InputText(self.$term)
        .placeholder("Ingrese teléfono")
        .width(100.percent)
        .height(48.px)
        .fontSize(18.px)
        .class(.textFiledLight)
        .attribute("role", "combobox")
        .attribute("aria-autocomplete", "list")
        .attribute("aria-controls", resultsListId)
        .attribute("aria-expanded", "false")
        .onKeyDown { [weak self] _, event in
            guard let self, !event.isComposing else { return }
            switch event.code {
            case "ArrowUp", "ArrowDown":
                event.preventDefault()
                event.stopPropagation()
                self.moveHighlightedAccount(by: event.code == "ArrowDown" ? 1 : -1)
            case "Enter", "NumpadEnter":
                event.preventDefault()
                event.stopPropagation()
                guard !event.repeat else { return }
                if let account = self.accounts.first(where: { $0.id == self.highlightedAccountId }) {
                    self.selectAccount(account)
                } else {
                    self.searchCustomer()
                }
            default:
                break
            }
        }

    private lazy var resultsList = Div {
        ForEach(self.$accounts) { account in
            self.resultCard(account)
        }
    }
    .attribute("aria-label", "Resultados de clientes")
    .custom("box-sizing", "border-box")
    .custom("padding", "0 7px")
    .id(Id(resultsListId))
    .height(100.percent)
    .overflow(.auto)
    .hidden(self.$accounts.map { $0.isEmpty })
    .display(self.$accounts.map { $0.isEmpty ? .none : .block })
    
    @DOM override var body: DOM.Content {
        
        VPopUp(.fitContent(w: 560)) {

            VHeader("Buscar Cliente", icon: "icon_user.png") {
                USmallButton("Crear Cuenta")
                    .fontSize(13.px)
                    .opacity(0.8)
                    .onClick {
                        self.completeSearch(term: self.term.purgeSpaces, accounts: [])
                    }
            } onClose: {
                self.remove()
            }

            VBodyGrid {
                VGrid(.full) {
                    VBox(.raised) {

                        UMinorTitle("Ingrese teléfono, nombre de empresa, o nombre y apellido.")
                            .custom("line-height", "1.5")

                        Div {

                            UField("Teléfono, empresa o nombre", required: false) {
                                self.seachCustomerField
                            }
                            .custom("width", "calc(100% - 112px)")
                            .float(.left)

                            Div()
                            .height(35.px)
                            .width(10.px)
                            .float(.left)

                            Div {

                                ULargeButton("Buscar")
                                    .class(Class(TCCrystalSurfaceClass.goodButton))
                                    .marginTop(24.px)
                                    .onClick(self.searchCustomer)
                                    .icon(
                                        Img()
                                        .src("/skyline/media/zoom.png")
                                        .class(.iconWhite)
                                    )
                            }
                            .width(90.px)
                            .float(.left)

                            Div().clear(.both)

                        }
                        .marginTop(7.px)

                        Div {
                            // public func noResult(label: State<String>, button buttonLabel: String, buttonAcction: @escaping () -> Void)
                            Table().noResult(label: self.$term.map{ text in

                                    if let _ = Int64(text) {
                                        if text.count < 5 {
                                            return "Buscar cliente, usa flechas ⬆️ ⬇️ y ENTER para navegar"
                                        }
                                    }
                                    else{
                                        if text.count < 4 {
                                            return "Buscar cliente, usa flechas ⬆️ ⬇️ y ENTER para navegar"
                                        }
                                    }

                                    return "∅ No hay resultados, ENTER para crear cuenta."
                                    
                                }, button: "Crear Cuenta"
                            ) {
                                self.searchCustomer()
                            }
                            .hidden(self.$accounts.map{ !$0.isEmpty })

                            self.resultsList

                        }
                        .class(.roundDarkBlue)
                        .marginTop(7.px)
                        .height(200.px)

                        Div().clear(.both)

                    }
                }
            }
        }
    }
    
    override func buildUI() {
        
        width(100.percent)
        height(100.percent)
        top(0.px)
        left(0.px)
        position(.absolute)
        
        super.buildUI()

        TCCrystalSurfaceTheme.apply(to: self, variant: .customerSearch)

        self.$accounts.listen { [weak self] accounts in
            guard let self else { return }
            self.resultRows.removeAll()
            self.highlightedAccountId = accounts.first?.id
            self.seachCustomerField.attribute("aria-expanded", accounts.isEmpty ? "false" : "true")
        }

        self.$highlightedAccountId.listen { [weak self] _ in
            self?.updateHighlightedAccount()
        }
        
        self.$term.listen { [weak self] searchTerm in
            guard let self else { return }

            self.accounts = []

            let term = searchTerm.purgeSpaces
            
            if term.isEmpty {
                return
            }
            
            if let _ = Int64(term) {
                if term.count < 5 {
                    return
                }
            }
            else{
                if term.count < 4 {
                    return
                }
            }
            
            Dispatch.asyncAfter(0.3) { [weak self] in
                guard let self, self.isInDOM, !self.hasCompleted,
                      term == self.term.purgeSpaces else {
                    return
                }

                self.beginSearchLoading()

                searchAccount(term: term) { [weak self] searchedTerm, accounts in
                    guard let self else { return }

                    self.endSearchLoading()

                    guard self.isInDOM, !self.hasCompleted,
                          searchedTerm == self.term.purgeSpaces else {
                        return
                    }
                    self.accounts = accounts
                }

            }


        }

    }
    
    func searchCustomer(){
        guard !hasCompleted else { return }
        
        term = term.purgeSpaces
        
        if term.isEmpty {
            return
        }
        
        if let _ = Int64(term) {
            if term.count < 5 {
                showError(.invalidFormat, "Si busca por telefono, debera ingrear 5 digitos por lo menos")
                return
            }
        }
        else{
            if term.count < 4 {
                showError(.invalidFormat, "Busqueda debe incluir por lo menos 4 caracteres")
                return
            }
        }

        loadingView.show()

        beginSearchLoading()

        searchAccount(term: term) { term, resp in
            self.endSearchLoading()
            loadingView.hide()

            self.completeSearch(term: term, accounts: resp)
        }

    }

    private func resultCard(_ account: CustAcctSearch) -> VBox {

        let businessName = account.businessName.purgeSpaces
        
        let personalName = "\(account.firstName) \(account.lastName)".purgeSpaces
        
        let contact = [account.mobile, account.email]
            .filter { !$0.purgeSpaces.isEmpty }
            .joined(separator: " · ")

        let card = VBox(.interactive) {


            if !businessName.isEmpty {

                Div{
                    UTitle(businessName)
                    .color(.white)
                    .float(.left)

                    Div{
                        UMinorTitle(account.folio)
                        UMinorTitle(contact)
                    }
                    .float(.right)

                    Div().clear(.both)

                }

            }
            else {

                Div{
                    UTitle(personalName)
                    .color(.white)
                    .float(.left)

                    Div{
                        UMinorTitle(account.folio)
                        UMinorTitle(contact)
                    }
                    .float(.right)

                    Div().clear(.both)

                }

            }

        }
        .attribute("aria-selected", highlightedAccountId == account.id ? "true" : "false")
        .id(Id(resultRowId(account.id)))
        .custom("padding", "3px 7px")
        .custom("margin", "7px 0")
        .attribute("role", "option")
        .backgroundColor(self.$highlightedAccountId.map {
            $0 == account.id ? .init(r: 37, g: 44, b: 59) : .backGroundGraySlate
        })
        .border(width: .thin, style: .solid, color: self.$highlightedAccountId.map {
            $0 == account.id ? .lightBlueText : .backGroundGraySlate
        })
        .onFocus { [weak self] in
            self?.highlightedAccountId = account.id
        }
        .onClick { [weak self] in self?.selectAccount(account) }
        .onKeyDown { [weak self] _, event in
            guard let self, !event.isComposing else { return }
            switch event.code {
            case "ArrowUp", "ArrowDown":
                event.preventDefault()
                event.stopPropagation()
                self.highlightedAccountId = account.id
                self.moveHighlightedAccount(by: event.code == "ArrowDown" ? 1 : -1)
            case "Enter", "NumpadEnter", "Space":
                event.preventDefault()
                event.stopPropagation()
                guard !event.repeat else { return }
                self.selectAccount(account)
            default:
                break
            }
        }

        resultRows[account.id] = card
        return card
    }

    private func resultRowId(_ id: UUID) -> String {
        "\(resultsListId)-\(id.uuidString)"
    }

    private func moveHighlightedAccount(by direction: Int) {

        guard isInDOM, !hasCompleted, !accounts.isEmpty else { return }
        
        let index: Int
        
        if let current = accounts.firstIndex(where: { $0.id == highlightedAccountId }) {
            index = min(max(current + direction, 0), accounts.count - 1)
        } else {
            index = direction > 0 ? 0 : accounts.count - 1
        }

        highlightedAccountId = accounts[index].id
        
        seachCustomerField.focus(preventScroll: true)

        guard let row = resultRows[accounts[index].id] else { return }
        
        let rowBounds = row.boundingClientRect
        
        let listBounds = resultsList.boundingClientRect
        
        let scrollTop = resultsList.domElement.object?["scrollTop"].number ?? 0
        
        if rowBounds.top < listBounds.top {
            resultsList.domElement.scrollTop = max(0, scrollTop + rowBounds.top - listBounds.top).jsValue
        }
        else if rowBounds.bottom > listBounds.bottom {
            resultsList.domElement.scrollTop = (scrollTop + rowBounds.bottom - listBounds.bottom).jsValue
        }
    }

    private func updateHighlightedAccount() {
        seachCustomerField.attribute("aria-activedescendant", highlightedAccountId.map { resultRowId($0) } ?? "")
        for (id, row) in resultRows {
            row.attribute("aria-selected", id == highlightedAccountId ? "true" : "false")
        }
    }

    private func selectAccount(_ account: CustAcctSearch) {
        guard isInDOM, accounts.contains(where: { $0.id == account.id }) else { return }
        completeSearch(term: term.purgeSpaces, accounts: [account])
    }

    private func completeSearch(term: String, accounts: [CustAcctSearch]) {
        guard !hasCompleted else { return }
        hasCompleted = true
        callback(term, accounts)
        remove()
    }

    private func beginSearchLoading() {
        pendingSearchRequests += 1
        seachCustomerField.class(.isLoading)
    }

    private func endSearchLoading() {
        pendingSearchRequests = max(0, pendingSearchRequests - 1)
        if pendingSearchRequests == 0 {
            seachCustomerField.removeClass(.isLoading)
        }
    }

    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        hasCompleted = true
        highlightedAccountId = nil
        resultRows.removeAll()
        pendingSearchRequests = 0
        seachCustomerField.removeClass(.isLoading)
        $term.removeAllListeners()
        $accounts.removeAllListeners()
        $highlightedAccountId.removeAllListeners()
    }
}

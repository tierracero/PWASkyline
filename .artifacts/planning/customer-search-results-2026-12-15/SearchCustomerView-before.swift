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

    lazy var seachCustomerField = InputText(self.$term)
        .placeholder("Ingrese teléfono")
        .width(100.percent)
        .height(48.px)
        .fontSize(18.px)
        .class(.textFiledLight)
        .onKeyUp { input, event in
            if event.code == "Enter" || event.code ==  "NumpadEnter" {
                self.searchCustomer()
            }
        }
    
    @DOM override var body: DOM.Content {
        
        VPopUp(.fitContent(w: 560)) {

            VTitle("Buscar Cliente", icon: "icon_user.png") {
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

                            Table().noResult(label: "Buscar cliente, usa flechas ⬆️ ⬇️ y ENTER para navegar")
                            .hidden(self.$accounts.map{ !$0.isEmpty })

                            Div {
                                ForEach(self.$accounts) { account in
                                    Div()
                                }
                            }
                            .height(100.percent)
                            .overflow(.auto)
                            .hidden(self.$accounts.map{ !$0.isEmpty })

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
        
        self.$term.listen { searchTerm in
            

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
            
            Dispatch.asyncAfter(0.3) {

                let counter = searchTerm.purgeSpaces

                guard term == counter else {
                    return
                }

                self.beginSearchLoading()

                searchAccount(term: term) { searchedTerm, accounts in

                    self.endSearchLoading()

                guard term == counter else {
                    return
                }
                    self.accounts = accounts
                }

            }


        }

    }
    
    func searchCustomer(){
        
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

            self.callback(term, resp)

            self.remove()
        }
        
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
        pendingSearchRequests = 0
        seachCustomerField.removeClass(.isLoading)
        $term.removeAllListeners()
    }
}

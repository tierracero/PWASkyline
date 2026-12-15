//
//  PDVPrintEngine.swift
//  
//
//  Created by Victor Cantu on 3/20/23.
//


import Foundation
import TCFundamentals
import Web

class PDVPrintEngine: Div {
    
    let custAcct: CustAcct?
    let custSale: CustSale
    let custPOCInventory: [CustPOCInventorySoldObject]
    let custPurchesOrder: [CustSaleAdditinalManager]
    let custPickUpOrder: [CustSaleAdditinalManager]
    let pocs: [String:CustPOCQuick]
    let inventory: [String:CustPOCInventorySoldObject]
    let charges: [CustAcctChargesQuick]
    // TODO: also make available for other forms of print other than miniprinter
    let cardex: [CustPOCCardex]
    
    init(
        custAcct: CustAcct?,
        custSale: CustSale,
        custPOCInventory: [CustPOCInventorySoldObject],
        custPurchesOrder: [CustSaleAdditinalManager],
        custPickUpOrder: [CustSaleAdditinalManager],
        pocs: [String:CustPOCQuick],
        inventory: [String:CustPOCInventorySoldObject],
        charges: [CustAcctChargesQuick],
        cardex: [CustPOCCardex]
    ) {
        self.custAcct = custAcct
        self.custSale = custSale
        self.custPOCInventory = custPOCInventory
        self.custPurchesOrder = custPurchesOrder
        self.custPickUpOrder = custPickUpOrder
        self.pocs = pocs
        self.inventory = inventory
        self.charges = charges
        self.cardex = cardex
    }

    required init() {
        fatalError("init() has not been implemented")
    }
    
    nonisolated override class var name: String { "div" }
    
    /// [ CustPOC.id : CustPOCCardex ]
    var cardexRefrence: [UUID:CustPOCCardex] = [:]
    
    lazy var orderImg = Img()

    /// The printable CSS width used by the existing 80 mm thermal-printer flow.
    /// For a 58 mm roll, use approximately 220 px instead.
    /// Keep the outer canvas constrained; a 400 px canvas is wider than the
    /// paper and causes the browser print frame to clip both sides of the
    /// receipt.
    private let miniPrinterWidth = 300.px
    
    lazy var chargesData = Table{
        Tr{
            Td("Description")
            Td("Unis").width(50.px)
            Td("CUni").width(70.px)
            Td("STotal").width(70.px)
        }
    }
        .width(100.percent)
        .tableLayout(.fixed)
        .overflowWrap(.anywhere)
        .wordBreak(.breakWord)
    
    var logo = "/skyline/media/logoTierraCeroLongBlack.svg"
    
    var createdAt = ""
    
    var fontSizeTile = 22.px
    
    var fontSizeSubTitle = 18.px
    
    var fontSizeBody = 16.px
    
    lazy var storeData = Div{
        Strong(custCatchUrl)
            .fontSize(16.px)
            Div().clear(.both)

        Strong("Orden de Venta \(self.custSale.folio)")
            .fontSize(16.px)
            Div().clear(.both)

        Div(getDate(self.custSale.createdAt).formatedLong)

        Div().clear(.both)

        if let profile = fiscalProfiles.first {

            Span("\(profile.rfc) \(profile.razon)")
            .fontSize(14.px)

            Div().clear(.both)

        }
    }

    lazy var purchaseOrdersDiv = Div()
    
    lazy var transferOrdersDiv = Div()
    
    lazy var qrInternal = Div()
        .marginBottom(7.px)
        .marginTop(12.px)
        .id(Id(stringLiteral: "qrInternal"))
    
    @DOM override var body: DOM.Content {
        
        switch configStore.printPdv.document {
        case .letter:
            H1("Documento no soportado")
        case .halfLetter:
            H1("Documento no soportado")
        case .miniprinter:
            Div{
                
                Div{
                    Img()
                        .src(self.logo)
                        .maxWidth(200.px)
                        .maxHeight(70.px)

                    self.storeData
                    
                }
                .align(.center)
                
                Br()
                
                if let custAcct = self.custAcct {
                    
                    Div{
                        
                        Div{
                            Span("# Cuenta")
                                .fontSize(self.fontSizeSubTitle)
                        }
                        .width(50.percent)
                        .float(.left)
                        
                        Div{
                            Span(custAcct.folio)
                                .fontSize(self.fontSizeSubTitle)
                        }
                        .width(50.percent)
                        .float(.left)
                        
                        Div().clear(.both).height(7.px)
                        
                        Div("Cliente")
                            .fontSize(self.fontSizeBody)
                        
                        Div("\(custAcct.businessName) \(custAcct.fiscalRfc) \(custAcct.fiscalRazon) \(custAcct.firstName) \(custAcct.lastName)".purgeSpaces)
                            .fontSize(self.fontSizeSubTitle)
                        
                        Div().clear(.both).height(7.px)
                        
                    }
                }
                
                self.chargesData
                
                Div{
                    Svg()
                        .id(Id(stringLiteral: "barcode"))
                        .maxWidth(100.percent)
                        .custom("height", "auto")
                }
                .align(.center)
                Div{
                    self.qrInternal
                }
                .margin(all: 7.px)
                .align(.center)
                
                Br()
                
                self.purchaseOrdersDiv
                
                Br()
                
                self.transferOrdersDiv
                
            }
            .width(self.miniPrinterWidth)
            .maxWidth(100.percent)
            .custom("box-sizing", "border-box")
            .custom("overflow-wrap", "anywhere")
            .wordBreak(.breakWord)
        case .pdf:
            H1("Documento no soportado")
        }
        
    }
    
    override func buildUI() {
        super.buildUI()
        
        if let _logo = custWebFilesLogos?.logoIndexMain.avatar {
            if !_logo.isEmpty {
                logo = "https://\(custCatchUrl)\(skylineUrlPatch)/contenido/\(_logo)"
            }
        }
        
        cardexRefrence = Dictionary(uniqueKeysWithValues: cardex.map{ item in ( item.pocId, item ) })
        
        stores.forEach { storeid, store in
            
            if custSale.custStore ==  storeid {
                
                self.storeData.appendChild(
                    Small {
                        
                        Span("SUC:").marginRight(3.px)
                        Strong(store.name).marginRight(3.px)
                        Span(store.telephone).marginRight(3.px)
                        Br()
                        Span(store.street).marginRight(3.px)
                        Span(store.colony).marginRight(3.px)
                        Span(store.city).marginRight(3.px)
                        Br()
                        Span(store.schedulea).marginRight(3.px)
                        Span(store.scheduleb).marginRight(3.px)
                        Span(store.schedulec).marginRight(3.px)
                        Br()
                    }
                        .fontSize(16.px)
                )
            }
            
        }
        
        var itemsWithInventory: [ UUID : [CustPOCInventorySoldObject] ] = [:]
        
        var itemsWithNoInventory: [ UUID : [CustPOCInventorySoldObject] ] = [:]
        
        var granTotal: Int64 = 0
        
        custPOCInventory.forEach { item in
            
            if let _ = item.custStoreSecciones {
                
                if let _ = itemsWithInventory[item.POC] {
                    itemsWithInventory[item.POC]?.append(item)
                }
                else{
                    itemsWithInventory[item.POC] = [item]
                }
                
            }
            else{
                
                if let _ = itemsWithNoInventory[item.POC] {
                    itemsWithNoInventory[item.POC]?.append(item)
                }
                else{
                    itemsWithNoInventory[item.POC] = [item]
                }
                
            }
        }
        
        itemsWithInventory.forEach { id, items in
            
            guard let poc = pocs[id.uuidString.uppercased()] else {
                return
            }
            
            var units = items.count
            
            var total: Int64 = 0
            
            items.forEach { item in
                total += (item.soldPrice ?? 0)
            }
            
            granTotal += total
            
            var ticketCode = "\(poc.brand) \(poc.model)"
            
            if !poc.upc.isEmpty {
                ticketCode = poc.upc
            }
            
            chargesData.appendChild(
                Tr{
                    Td("\(ticketCode) \(poc.name)".purgeSpaces)
                    Td(units.toString)
                    Td((total / items.count.toInt64).formatMoney)
                    Td(total.formatMoney)
                }
            )
            
            if let cardexInfo = cardexRefrence[id] {
                chargesData.appendChild(
                    Tr{
                        Td("Cardex".purgeSpaces)
                        Td(cardexInfo.initialUnits.toString)
                        Td(cardexInfo.processedUnits.toString)
                        Td(cardexInfo.finalUnits.toString)
                    }.color(.gray)
                )
            }
            
        }
        
        itemsWithNoInventory.forEach { id, items in
        
            guard let poc = pocs[id.uuidString.uppercased()] else {
                return
            }
            
            let units = items.count
            
            var soldPrice: Int64 = 0
            
            var total:Int64 = 0
            
            items.forEach { item in
                total += (item.soldPrice ?? 0)
                soldPrice = (item.soldPrice ?? 0)
            }
            
            granTotal += total
            
            chargesData.appendChild(
                Tr{
                    Td("\(poc.brand) \(poc.model) \(poc.name) ** EN PEDIDO **".purgeSpaces)
                    Td(units.toString)
                    Td(soldPrice.formatMoney)
                    Td(total.formatMoney)
                }
            )
            
        }
        
        charges.forEach { obj in
            
           let stotal = obj.billingType.signedAmount((obj.price * obj.cuant) / 100)
            
           granTotal += stotal
           
           chargesData.appendChild(
               Tr {
                   Td(obj.name)
                   Td(obj.cuant.fromCents.toString)
                   Td(obj.billingType.signedAmount(obj.price).formatMoney)
                   Td(stotal.formatMoney)
               }
           )
        }
        
        let costTax = calcSubTotal(
            substractedTaxCalculation: true,
            units: 100 * 10000,
            cost: granTotal * 10000,
            discount: 0,
            retenidos: [],
            trasladados: [
                .init(
                    type: .iva,
                    factor: .tasa,
                    taza: "0.160000"
                )
            ]
        )

        let subTotal = costTax.subTotal / (10000).toInt64

        let tax =  granTotal - subTotal

        chargesData.appendChild(Tr {
            Td("").colSpan(2)
            Td("Sub T.")
            Td( subTotal.formatMoney )
        } )

        chargesData.appendChild( Tr{
            Td("").colSpan(2)
            Td("IVA")
            Td( tax.formatMoney )
        } )
        
        chargesData.appendChild( Tr{
            Td("").colSpan(2)
            Td("Total")
            Td(granTotal.formatMoney)
        })
        
        custPurchesOrder.forEach { order in
            
            let view = Div {

                Div().height(48.px)
                
                Img()
                    .src(self.logo)
                    .maxWidth(200.px)
                    .maxHeight(70.px)
                Br()
                
                Strong("Orden de Compra \(order.folio)")
                    .fontSize(18.px)
                
                Br()
                
            }
                .align(.center)
            
            stores.forEach { storeid, store in
                
                if order.custStore ==  storeid {
                    
                    view.appendChild(
                        Small {
                            
                            Span("SUC:").marginRight(3.px)
                            Strong(store.name).marginRight(3.px)
                            Span(store.telephone).marginRight(3.px)
                            Br()
                            Span(store.street).marginRight(3.px)
                            Span(store.colony).marginRight(3.px)
                            Span(store.city).marginRight(3.px)
                            Br()
                            Strong("Horarios").marginRight(3.px)
                            Br()
                            Span(store.schedulea).marginRight(3.px)
                            Br()
                            Span(store.scheduleb).marginRight(3.px)
                            Br()
                            Span(store.schedulec).marginRight(3.px)
                            Br()
                        }
                            .fontSize(14.px)
                    )
                }
            }
            
            lazy var itemsTable = Table{
                Tr{
                    Td("Unis").width(50.px)
                    Td("Description")
                }
            }
                .width(100.percent)
                .tableLayout(.fixed)
                .overflowWrap(.anywhere)
                .wordBreak(.breakWord)
            
            if let data = order.items.replace(from: " ", to: "").data(using: .utf8) {
                
                do {
                    let items = try JSONDecoder().decode( [ String : [String] ].self, from: data)
                    
                    items.forEach { pocid, pocids in
                        
                        guard let poc = pocs[pocid.uppercased()] else {
                            return
                        }
                        
                        var units = pocids.count
                        
                        itemsTable.appendChild(
                            Tr{
                                Td(units.toString)
                                Td("\(poc.brand) \(poc.model) \(poc.name)".purgeSpaces)
                            }
                        )
                        
                    }
                    
                }
                catch {
                    print("❌  ❌  ❌  ❌  ❌  ❌  ❌  ❌  ❌  ❌  ❌  ❌  ")
                    print(error)
                }
                
            }
            
            view.appendChild(itemsTable)
            
            view.appendChild(Div{
                Div("Cliente: \(order.firstName) \(order.lastName)")
                Div("ID: \(order.idNumber)")
            })
            
            view.appendChild(Div{
                Svg()
                    .id(Id(stringLiteral: "BC_\(order.id.uuidString.uppercased())"))
            }
            .align(.center))
            
            view.appendChild(Div()
                .marginBottom(7.px)
                .marginTop(12.px)
                .id(Id(stringLiteral: "QR_\(order.id.uuidString.uppercased())")))
            
            self.purchaseOrdersDiv.appendChild(view)
            
        }
    }
}

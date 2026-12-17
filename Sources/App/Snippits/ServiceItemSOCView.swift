//
//  ServiceItemSOCView.swift
//  
//
//  Created by Victor Cantu on 4/1/23.
//

import Foundation
import TCFundamentals
import TCFireSignal
import Web

class ServiceItemSOCView: Div {
    
    nonisolated override class var name: String { "div" }
    
    let soc: CustSOCQuick
    @State var favorite = false
    @State var saving = false
    var favoriteChanged: ((Bool) -> Void)?
    
    private var callback: ((
        _ update: @escaping (
            _ title: String,
            _ subTitle: String,
            _ price: Int64,
            _ avatar: String, _ favorite: Bool
        ) -> ()
    ) -> ())
    
    init(
        soc: CustSOCQuick,
        callback: @escaping ((
            _ update:  @escaping (
                _ title: String,
                _ subTitle: String,
                _ price: Int64,
                _ avatar: String, _ favorite: Bool
            ) -> ()
        ) -> ())
    ) {
        self.soc = soc
        self.callback = callback
        
        super.init()
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }
    
    lazy var avatar = Img()
    
    @State var name = ""
    
    @State var price: Int64 = 0
    
    @DOM override var body: DOM.Content {
        avatar
            .src("/skyline/media/512.png")
            .borderRadius(all: 12.px)
            .marginRight(7.px)
            .objectFit(.cover)
            .height(50.px)
            .width(50.px)
            .float(.left)
        
        Button(self.$favorite.map { $0 ? "★" : "☆" })
            .attribute("type", "button")
            .attribute("aria-label", "Cambiar servicio favorito")
            .attribute("title", "Marcar o desmarcar como favorito")
            .disabled(self.$saving)
            .color(self.$favorite.map { $0 ? .init(r: 242, g: 184, b: 56) : .init(r: 150, g: 160, b: 178) })
            .backgroundColor(.transparent)
            .custom("border", "0")
            .fontSize(26.px)
            .width(40.px)
            .float(.left)
            .cursor(.pointer)
            .onClick { [weak self] _, event in
                event.stopPropagation()
                self?.toggleFavorite()
            }

        Div(self.$name)
            .custom("width", "calc(100% - 242px)")
            .class(.oneLineText)
            .marginRight(7.px)
            .float(.left)
        
        Div{
            Div(self.$price.map{ $0.formatMoney })
                .class(.oneLineText)
                .marginTop(12.px)
                .color(.white)
        }
        .class(.oneLineText)
        .width(130.px)
        .align(.right)
        .float(.left)
        
        Div().class(.clear)
        
    }
    
    private func toggleFavorite() {
        guard !saving else { return }
        let next = !favorite
        let session = custCatchID
        saving = true
        API.custSOCV1.isFavorite(socId: soc.id, isFavorite: next) { response in
            self.saving = false
            guard session == custCatchID else { return }
            guard let response else {
                showError(.comunicationError, .serverConextionError)
                return
            }
            guard response.status == .ok else {
                showError(.generalError, response.msg)
                return
            }
            self.favorite = next
            self.favoriteChanged?(next)
            API.custSOCV1.refreshSOCLists()
        }
    }

    override func buildUI() {
        super.buildUI()
        
        onClick {
            
            guard !self.saving else { return }
            self.callback { name, subTitle, price, avatar, favorite in
                self.favorite = favorite
                
                self.name = name
                
                self.price = price
                
                self.avatar
                    .load("contenido/thump_\(avatar)")
                
            }
            
        }
        
        self.price = soc.pricea
    }
    override func didAddToDOM() {
        super.didAddToDOM()
        self.class(.rowItem, .hiddeToolItem)
        
        name = soc.name
        favorite = soc.isFavorite
        
        if !soc.avatar.isEmpty {
            avatar.load("conetnido/thump_\(soc.avatar)")
        }
        
    }
    
    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        $favorite.removeAllListeners()
        $saving.removeAllListeners()
        $name.removeAllListeners()
        $price.removeAllListeners()
    }
    
}


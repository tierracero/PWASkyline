//
//  StartServiceOrderEquipmentView.swift
//  
//
//  Created by Victor Cantu on 4/6/23.
//

import Foundation
import TCFundamentals
import TCFireSignal
import Web

class StartServiceOrderEquipmentView: Div {
    
    nonisolated override class var name: String { "div" }
    
    @State var equipment: EquipmentObject?
    
    var refid: UUID

    private var callback: ((
        _ equipment: EquipmentObject
    ) -> ())
    
    init(
        equipment: EquipmentObject?,
        callback: @escaping ((
            _ equipment: EquipmentObject
        ) -> ())
    ) {
        self.equipment = equipment
        self.callback = callback
        
        self.refid = equipment?.refid ?? .init()
        
        super.init()

        if let equipment {
            self._idTag1 = equipment.IDTag1
            self._idTag2 = equipment.IDTag2
            self._tag1 = equipment.tag1
            self._tag2 = equipment.tag2
            self._tag3 = equipment.tag3
            self._tag4 = equipment.tag4
            self._tag5 = equipment.tag5
            self._tag6 = equipment.tag6
            self._tag7 = equipment.tag7
            self._tag8 = equipment.tag8
            self._tag9 = equipment.tag9
            self._tag10 = equipment.tag10
            self._selectTag1 = equipment.selectTag1
            self._selectTag2 = equipment.selectTag2
            self._selectTag3 = equipment.selectTag3
            self._selectTag4 = equipment.selectTag4
            self._selectTag5 = equipment.selectTag5
            self._selectTag6 = equipment.selectTag6
            self._selectTag7 = equipment.selectTag7
            self._selectTag8 = equipment.selectTag8
            self._selectTag9 = equipment.selectTag9
            self._selectTag10 = equipment.selectTag10
            self._descr = equipment.tagDescr
            self._checkTag1 = equipment.tagCheck1
            self._checkTag2 = equipment.tagCheck2
            self._checkTag3 = equipment.tagCheck3
            self._checkTag4 = equipment.tagCheck4
            self._checkTag5 = equipment.tagCheck5
            self._checkTag6 = equipment.tagCheck6
            self._checkTag7 = equipment.tagCheck7
            self._checkTag8 = equipment.tagCheck8
            self._checkTag9 = equipment.tagCheck9
            self._checkTag10 = equipment.tagCheck10
        }
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }
    
    @State var selectEquipmentField = ""
    
    @State var _idTag1: String = ""
    @State var _idTag2: String = ""
    private lazy var subcategoryFields: ServiceOrderSubcategoryFields = {
        let fields = ServiceOrderSubcategoryFields(initialEquipment: self.equipment)
        fields.onSelectionChange = { [weak self, weak fields] in
            guard let self, let fields else { return }
            if fields.selectedKey.isEmpty, fields.selected?.rawValue == self.equipment?.systemSubcategory { return }
            self.resetAdditionalEquipmentOptions()
        }
        return fields
    }()

    @State var _tag1: String = ""
    @State var _tag2: String = ""
    @State var _tag3: String = ""
    @State var _tag4: String = ""
    @State var _tag5: String = ""
    @State var _tag6: String = ""
    @State var _tag7: String = ""
    @State var _tag8: String = ""
    @State var _tag9: String = ""
    @State var _tag10: String = ""
    @State var _selectTag1: String = ""
    @State var _selectTag2: String = ""
    @State var _selectTag3: String = ""
    @State var _selectTag4: String = ""
    @State var _selectTag5: String = ""
    @State var _selectTag6: String = ""
    @State var _selectTag7: String = ""
    @State var _selectTag8: String = ""
    @State var _selectTag9: String = ""
    @State var _selectTag10: String = ""
    @State var _descr: String = ""
    @State var _checkTag1: Bool = false
    @State var _checkTag2: Bool = false
    @State var _checkTag3: Bool = false
    @State var _checkTag4: Bool = false
    @State var _checkTag5: Bool = false
    @State var _checkTag6: Bool = false
    @State var _checkTag7: Bool = false
    @State var _checkTag8: Bool = false
    @State var _checkTag9: Bool = false
    @State var _checkTag10: Bool = false
    
    lazy var idTag1 = InputText(self.$_idTag1)
        .autocomplete(.off)
        .placeholder(configServiceTags.idTagPlaceholder)
        .class(.textFiledLightLarge)
        .custom("width", "calc(100% - 10px)")
        .onFocus {
            self.selectEquipmentField = "idTag1"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    lazy var idTag2 = InputText(self.$_idTag2)
        .autocomplete(.off)
        .placeholder(configServiceTags.secondIDTagPlaceholder)
        .class(.textFiledLightLarge)
        .custom("width", "calc(100% - 10px)")
        .onFocus {
            self.selectEquipmentField = "idTag2"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    var tag3CurrentSeleccionList: [UUID] = []
    var tag1CurrentSeleccionList: [UUID] = []
    var tag2CurrentSeleccionList: [UUID] = []
    
    @State var curOrderManagerBrand: [CustOrderManagerBrand] = []
    
    @State var curOrderManagerType: [CustOrderManagerType] = []
    
    @State var curOrderManagerModel: [CustOrderManagerModel] = []
    
    /// Brand
    @State var tag1PreSelctedItemID: UUID? = nil
    @State var tag1SelctedItemID: UUID? = nil
    
    /// Type eg:  X Box Play station iPhone Celular iPad Tablet Refrigerador...
    @State var tag3isDisabeld = true
    @State var tag3PreSelctedItemID: UUID? = nil
    @State var tag3SelctedItemID: UUID? = nil
    
    /// Model
    @State var tag2isDisabeld = true
    @State var tag2PreSelctedItemID: UUID? = nil
    @State var tag2SelctedItemID: UUID? = nil
    
    lazy var tag1Label = Label(serviceFieldLabel(configServiceTags.tag1Name, configServiceTags.tag1Required))
        .float(.right)
        .color(self.$selectEquipmentField.map{ configServiceTags.tag1Required ? .goldenRod : $0 == "tag1" ? .black : .gray })
        .fontSize(self.$selectEquipmentField.map{ $0 == "tag1" ? 18.px : 14.px })
    
    lazy var tag1 = InputText(self.$_tag1)
        .autocomplete(.off)
        .placeholder(configServiceTags.tag1Placeholder)
        .class(.textFiledLightLarge)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag1"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    lazy var tag1Results =  Div{
        Table {
            Tr{
                Td{
                    Span("Aun no hay registros")
                        .color(.gray)
                        .marginBottom(7.px)
                    
                    Div().class(.clear)
                    
                    Span{
                        Img()
                            .src("/skyline/media/add.png")
                            .height(18.px)
                            .padding(all: 3.px)
                            .paddingRight(12.px)
                            
                        
                        Label("Agregar")
                            .fontSize(32.px)
                            .color(.black)
                            .cursor(.pointer)
                    }
                    .cursor(.pointer)
                    .onClick {
                        self.addOrderManagerBrand()
                    }
                }
                .verticalAlign(.middle)
                .align(.center)
            
            }
        }
        .width(100.percent)
        .height(130.px)
    }
    .maxHeight(300.px)
    .overflow(.auto)
    
    lazy var tag1ResultsView = Div{
        self.tag1Results
        Div(" + Agregar ")
            .padding(all: 12.px)
            .fontWeight(.bolder)
            .fontSize(24.px)
            .color(.black)
            .cursor(.pointer)
            .marginTop(7.px)
            .align(.center)
            .cursor(.pointer)
            .onClick(self.addOrderManagerBrand)
        
    }
    .border(width: .medium, style: .solid, color: .lightGray)
    .boxShadow(h: 2.px, v: 2.px, blur: 12.px, color: .gray)
    .backgroundColor(.init(r: 255, g: 255, b: 255, a: 0.8))
    .padding(v: 7.px, h: 3.px)
    .borderRadius(all: 12.px)
    .position(.absolute)
    .width(323.px)
    .hidden(true)
    .zIndex(1)
    
    lazy var tag2Label = Label(serviceFieldLabel(configServiceTags.tag2Name, configServiceTags.tag2Required))
        .fontSize(self.$selectEquipmentField.map{ $0 == "tag2" ? 18.px : 14.px })
        .color(self.$selectEquipmentField.map{ configServiceTags.tag2Required ? .goldenRod : $0 == "tag2" ? .black : .gray })
        .float(.right)

    lazy var tag2 = InputText(self.$_tag2)
        .placeholder(configServiceTags.tag2Placeholder)
        .class(.textFiledLightLarge)
        .width(100.percent)
        .autocomplete(.off)
        .onFocus {
            self.selectEquipmentField = "tag2"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    lazy var tag2Results = Div {
        Table {
            Tr{
                Td{
                    Span("Aun no hay registros")
                        .color(.gray)
                        .marginBottom(7.px)
                    
                    Div().class(.clear)
                    
                    Span{
                        Img()
                            .src("/skyline/media/add.png")
                            .height(18.px)
                            .padding(all: 3.px)
                            .paddingRight(12.px)
                            
                        
                        Label("Agregar")
                            .fontSize(32.px)
                            .color(.black)
                            .cursor(.pointer)
                    }
                    .cursor(.pointer)
                    .onClick {
                        self.addOrderManagerModel()
                    }
                }
                .verticalAlign(.middle)
                .align(.center)
            }
        }
        .width(100.percent)
        .height(130.px)
    }
        .maxHeight(300.px)
        .overflow(.auto)
    
    
    lazy var tag2ResultsView = Div{
        self.tag2Results
        
        Div(" + Agregar")
            .padding(all: 12.px)
            .fontWeight(.bolder)
            .fontSize(24.px)
            .color(.black)
            .cursor(.pointer)
            .marginTop(7.px)
            .align(.center)
            .cursor(.pointer)
            .onClick{
                self.addOrderManagerModel()
            }
    }
    .border(width: .medium, style: .solid, color: .lightGray)
    .boxShadow(h: 2.px, v: 2.px, blur: 12.px, color: .gray)
    .backgroundColor(.init(r: 255, g: 255, b: 255, a: 0.8))
    .padding(v: 7.px, h: 3.px)
    .borderRadius(all: 12.px)
    .position(.absolute)
    .width(323.px)
    .hidden(true)
    .zIndex(1)
    
    lazy var tag3Label = Label(serviceFieldLabel(configServiceTags.tag3Name, configServiceTags.tag3Required))
        .fontSize(self.$selectEquipmentField.map{ $0 == "tag3" ? 18.px : 14.px })
        .color(self.$selectEquipmentField.map{ configServiceTags.tag3Required ? .goldenRod : $0 == "tag3" ? .black : .gray })
        .float(.right)
    
    lazy var tag3 = InputText(self.$_tag3)
        .placeholder(configServiceTags.tag3Placeholder)
        .class(.textFiledLightLarge)
        .width(100.percent)
        .autocomplete(.off)
        .onFocus {
            self.selectEquipmentField = "tag3"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    lazy var tag3Results = Div{
        Table {
            Tr{
                Td{
                    Span("Aun no hay registros")
                        .color(.gray)
                        .marginBottom(7.px)
                    
                    Div().class(.clear)
                    
                    Span{
                        Img()
                            .src("/skyline/media/add.png")
                            .height(18.px)
                            .padding(all: 3.px)
                            .paddingRight(12.px)
                            
                        
                        Label("Agregar")
                            .fontSize(32.px)
                            .color(.black)
                            .cursor(.pointer)
                    }
                    .cursor(.pointer)
                    .onClick {
                        self.addOrderManagerType()
                    }
                }
                .verticalAlign(.middle)
                .align(.center)
            }
        }
        .width(100.percent)
        .height(130.px)
    }
    .maxHeight(300.px)
    .overflow(.auto)
    
    lazy var tag3ResultsView = Div{
        
        self.tag3Results
        
        Div(" + Agregar ")
            .padding(all: 12.px)
            .fontWeight(.bolder)
            .fontSize(24.px)
            .color(.black)
            .cursor(.pointer)
            .marginTop(7.px)
            .align(.center)
            .cursor(.pointer)
            .onClick(self.addOrderManagerType)
    }
    .border(width: .medium, style: .solid, color: .lightGray)
    .boxShadow(h: 2.px, v: 2.px, blur: 12.px, color: .gray)
    .backgroundColor(.init(r: 255, g: 255, b: 255, a: 0.8))
    .padding(v: 7.px, h: 3.px)
    .borderRadius(all: 12.px)
    .position(.absolute)
    .width(323.px)
    .hidden(true)
    .zIndex(1)
    
    lazy var tag4 = InputText(self.$_tag4)
        .autocomplete(.off)
        .placeholder(configServiceTags.tag4Placeholder)
        .class(.textFiledLightLarge)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag4"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    lazy var tag5 = InputText(self.$_tag5)
        .autocomplete(.off)
        .placeholder(configServiceTags.tag5Placeholder)
        .class(.textFiledLightLarge)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag5"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    lazy var tag6 = InputText(self.$_tag6)
        .autocomplete(.off)
        .placeholder(configServiceTags.tag6Placeholder)
        .class(.textFiledLightLarge)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag6"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    lazy var descr = TextArea(self.$_descr)
        .height(90.px)
        .placeholder(configServiceTags.tagDescrPlaceholder)
        .class(.textFiledLightLarge)
        .width(100.percent)
        .custom("width", "calc(100% - 10px)")
    
    lazy var checkTag1 = InputCheckbox().toggle(self.$_checkTag1)
    
    lazy var checkTag2 = InputCheckbox().toggle(self.$_checkTag2)

    lazy var checkTag3 = InputCheckbox().toggle(self.$_checkTag3)
    
    lazy var checkTag4 = InputCheckbox().toggle(self.$_checkTag4)
    
    lazy var checkTag5 = InputCheckbox().toggle(self.$_checkTag5)
    
    lazy var checkTag6 = InputCheckbox().toggle(self.$_checkTag6)
    lazy var checkTag7 = InputCheckbox().toggle(self.$_checkTag7)
    lazy var checkTag8 = InputCheckbox().toggle(self.$_checkTag8)
    lazy var checkTag9 = InputCheckbox().toggle(self.$_checkTag9)
    lazy var checkTag10 = InputCheckbox().toggle(self.$_checkTag10)
    
    @DOM override var body: DOM.Content {
        
        Div{
            
            /// Header
            Div{
                
                Img()
                    .closeButton(.uiView1)
                    .onClick{
                        self.remove()
                    }
                
                H2(self.$equipment.map{ ($0 == nil) ? "Agregar \(configServiceTags.typeOfServiceObject.description) Adicional" : "Editar \(configServiceTags.typeOfServiceObject.description) Adicional" })
                    .color(.lightBlueText)
                
                Div().class(.clear)
                
            }
            .marginBottom(7.px)
            
            H2("Datos del orden")
                .color(.lightBlueText)
            
            self.subcategoryFields.width(100.percent)
            ForEach(self.subcategoryFields.$selectedKey.map { [$0] }) { key in
                self.equipmentFields(serviceTagsForEquipment(key))
            }

            Div{
                Div(self.$equipment.map{ ($0 == nil) ? "Agregar" : "Guardar Cambios"})
                    .onClick {
                        self.addEquipment()
                    }
                    .class(.uibtnLargeOrange)
            }
            .align(.right)
            
        }
        .custom("left", "calc(50% - 250px)")
        .custom("top", "calc(50% - 350px)")
        .borderRadius(all: 24.px)
        .backgroundColor(.white)
        .position(.absolute)
        .padding(all: 12.px)
        .overflow(.auto)
        .height(650.px)
        .width(500.px)
        
    }
    
    private func equipmentFields(_ configServiceTags: ConfigServiceTags) -> Div {
        Div {
            /// `idTag1`
            Label(serviceFieldLabel(configServiceTags.idTagName, configServiceTags.idTagRequired))
                .float(.right)
                .color(self.$selectEquipmentField.map{ configServiceTags.idTagRequired ? .goldenRod : $0 == "idTag1" ? .black : .gray })
                .fontSize(self.$selectEquipmentField.map{ $0 == "idTag1" ? 18.px : 14.px })

            Div().class(.clear)

            self.idTag1.placeholder(configServiceTags.idTagPlaceholder)

            Div().class(.clear)

            /// `idTag2`
            Div{
                Label(configServiceTags.secondIDTagName)
                    .float(.right)
                    .color(self.$selectEquipmentField.map{ $0 == "idTag2" ? .black : .gray })
                    .fontSize(self.$selectEquipmentField.map{ $0 == "idTag2" ? 18.px : 14.px })

                Div().class(.clear)

                self.idTag2.placeholder(configServiceTags.secondIDTagPlaceholder)

            }.hidden(!configServiceTags.secondIDTagRequiered)
            Div().class(.clear)

            Div {
                if configServiceTags.selectBrandModelMode == .selector {

                    ///`tag1`
                    Div{

                        Div{

                            Label("*").color(.red)
                                .float(.right)
                                .fontWeight(.bolder)
                                .fontSize(self.$selectEquipmentField.map{ $0 == "tag2" ? 18.px : 14.px })

                            self.tag1Label
                        }

                        Div().class(.clear)

                        self.tag1
                            .onBlur({
                                Dispatch.asyncAfter(0.3) {
                                    if let id = self.tag1SelctedItemID {
                                        orderManagerBrand.forEach { brand in
                                            if brand.id == id {
                                                self._tag1 = brand.name
                                            }
                                        }
                                    }
                                }

                            })
                            .onKeyUp({ tf, event in
                                print(event.key)

                                let key = event.key

                                if (key == "ArrowUp") {

                                    if let id = self.tag1PreSelctedItemID {

                                        var cc = 0
                                        var curentSelected = 0

                                        self.tag1CurrentSeleccionList.forEach { _id in
                                            if id == _id {
                                                curentSelected += cc
                                            }
                                            cc += 1
                                        }

                                        print("current selected [up] \(curentSelected)")

                                        if curentSelected == 0 { return }

                                        self.tag1PreSelctedItemID = self.tag1CurrentSeleccionList[(curentSelected - 1)]

                                    }

                                    return
                                }

                                if (key == "ArrowDown") {

                                    if let id = self.tag1PreSelctedItemID {

                                        var cc = 0
                                        var curentSelected = 0

                                        self.tag1CurrentSeleccionList.forEach { _id in
                                            if id == _id {
                                                curentSelected += cc
                                            }
                                            cc += 1
                                        }

                                        print("current selected [down] \(curentSelected)")

                                        if (curentSelected + 1) == self.tag1CurrentSeleccionList.count { return }

                                        self.tag1PreSelctedItemID = self.tag1CurrentSeleccionList[(curentSelected + 1)]

                                    }

                                    return
                                }

                                if ignoredKeys.contains(key) { return }

                                if (key == "Enter" || key == "NumpadEnter") {

                                    if let id = self.tag1PreSelctedItemID {

                                        orderManagerBrand.forEach { brand in
                                            if brand.id == id {
                                                if self.tag1SelctedItemID != brand.id {
                                                    /// change name to selected TYPE
                                                    self._tag1 = brand.name
                                                    self.tag1SelctedItemID = nil
                                                    self.tag1SelctedItemID = brand.id
                                                    self._tag3 = ""
                                                }

                                                // Preforme Focus Acctions
                                                self.tag3.select()
                                                self.tag3Focus()
                                            }
                                        }

                                    }

                                    return
                                }

                                /// if any other key
                                self.tag1SelctedItemID = nil

                                self.tag1Focus()

                            })
                            .onClick({ _, event in
                                self.tag1Focus()
                                event.stopPropagation()
                            })

                        self.tag1ResultsView

                    }

                    Div().class(.clear)

                    ///`tag3`
                    Div{

                        Div{

                            Label("*").color(.red)
                                .float(.right)
                                .fontWeight(.bolder)
                                .fontSize(self.$selectEquipmentField.map{ $0 == "tag2" ? 18.px : 14.px })

                            self.tag3Label
                        }

                        Div().class(.clear)

                        self.tag3
                            .opacity(0.3)
                            .disabled(true)
                            .onBlur({

                                Dispatch.asyncAfter(0.3) {
                                    if let id = self.tag3SelctedItemID {
                                        orderManagerType.forEach { type in
                                            if type.id == id {
                                                self._tag3 = type.name
                                            }
                                        }
                                    }
                                }

                            })
                            .onKeyUp({ tf, event in
                                print(event.key)

                                let key = event.key

                                if (key == "ArrowUp") {

                                    if let id = self.tag3PreSelctedItemID {

                                        var cc = 0
                                        var curentSelected = 0

                                        self.tag3CurrentSeleccionList.forEach { _id in
                                            if id == _id {
                                                curentSelected += cc
                                            }
                                            cc += 1
                                        }

                                        print("current selected [up] \(curentSelected)")

                                        if curentSelected == 0 { return }

                                        self.tag3PreSelctedItemID = self.tag3CurrentSeleccionList[(curentSelected - 1)]

                                    }

                                    return
                                }

                                if (key == "ArrowDown") {

                                    if let id = self.tag3PreSelctedItemID {

                                        var cc = 0
                                        var curentSelected = 0

                                        self.tag3CurrentSeleccionList.forEach { _id in
                                            if id == _id {
                                                curentSelected += cc
                                            }
                                            cc += 1
                                        }

                                        print("current selected [down] \(curentSelected)")

                                        if (curentSelected + 1) == self.tag3CurrentSeleccionList.count { return }

                                        self.tag3PreSelctedItemID = self.tag3CurrentSeleccionList[(curentSelected + 1)]

                                    }

                                    return
                                }

                                if ignoredKeys.contains(key) { return }

                                if (key == "Enter" || key == "NumpadEnter") {

                                    if let id = self.tag3PreSelctedItemID {

                                        orderManagerType.forEach { type in
                                            if type.id == id {

                                                if self.tag3SelctedItemID != type.id {
                                                    /// change name to selected TYPE
                                                    self._tag3 = type.name
                                                    self.tag3SelctedItemID = nil
                                                    self.tag3SelctedItemID = type.id
                                                    self._tag2 = ""
                                                }

                                                // Preforme Focus Acctions
                                                self.tag2.select()
                                                self.tag2Focus()
                                            }
                                        }

                                    }

                                    return
                                }

                                /// if any other key
                                self.tag3SelctedItemID = nil

                                self.tag3Focus()

                            })
                            .onClick({ _, event in
                                self.tag3Focus()
                                event.stopPropagation()
                            })

                        self.tag3ResultsView

                    }

                    Div().class(.clear)

                    ///`tag2`
                    Div{
                        Div{
                            Label("*").color(.red)
                                .float(.right)
                                .fontWeight(.bolder)
                                .fontSize(self.$selectEquipmentField.map{ $0 == "tag2" ? 18.px : 14.px })

                            self.tag2Label
                        }

                        Div().class(.clear)

                        self.tag2
                            .opacity(0.3)
                            .disabled(true)
                            .onBlur({

                                Dispatch.asyncAfter(0.3) {
                                    if let id = self.tag2SelctedItemID {
                                        orderManagerModel.forEach { model in
                                            if model.id == id {
                                                self._tag2 = model.name
                                            }
                                        }
                                    }
                                }

                            })
                            .onKeyUp({ tf, event in
                                print(event.key)

                                let key = event.key

                                if (key == "ArrowUp") {

                                    if let id = self.tag2PreSelctedItemID {

                                        var cc = 0
                                        var curentSelected = 0

                                        self.tag2CurrentSeleccionList.forEach { _id in
                                            if id == _id {
                                                curentSelected += cc
                                            }
                                            cc += 1
                                        }

                                        print("current selected [up] \(curentSelected)")

                                        if curentSelected == 0 { return }

                                        self.tag2PreSelctedItemID = self.tag2CurrentSeleccionList[(curentSelected - 1)]

                                    }

                                    return
                                }

                                if (key == "ArrowDown") {

                                    if let id = self.tag2PreSelctedItemID {

                                        var cc = 0
                                        var curentSelected = 0

                                        self.tag2CurrentSeleccionList.forEach { _id in
                                            if id == _id {
                                                curentSelected += cc
                                            }
                                            cc += 1
                                        }

                                        print("current selected [down] \(curentSelected)")

                                        if (curentSelected + 1) == self.tag2CurrentSeleccionList.count { return }

                                        self.tag2PreSelctedItemID = self.tag2CurrentSeleccionList[(curentSelected + 1)]

                                    }

                                    return
                                }

                                if ignoredKeys.contains(key) { return }

                                if (key == "Enter" || key == "NumpadEnter") {

                                    if let id = self.tag2PreSelctedItemID {

                                        orderManagerModel.forEach { brand in
                                            if brand.id == id {
                                                /// change name to selected TYPE
                                                self._tag2 = brand.name
                                                //self.tag3SelctedItem = type.name
                                                self.tag2SelctedItemID = nil
                                                self.tag2SelctedItemID = brand.id
                                            }
                                        }

                                        self.tag1ResultsView.hidden(true)
                                        self.tag3ResultsView.hidden(true)
                                        self.tag2ResultsView.hidden(true)

                                    }

                                    return
                                }

                                /// if any other key
                                self.tag2SelctedItemID = nil

                                self.tag2Focus()

                            })
                            .onClick({ _, event in

                                self.selectEquipmentField = "tag2"
                                self.tag1ResultsView.hidden(true)
                                self.tag3ResultsView.hidden(true)
                                self.tag2ResultsView.hidden(false)

                                event.stopPropagation()
                            })

                        self.tag2ResultsView
                    }

                    Div().class(.clear)

                }
                else {

                    ///`tag1`
                    Div{

                        self.tag1Label

                        Div().class(.clear)

                        self.tag1

                    }.hidden(!configServiceTags.tag1)

                    Div().class(.clear)

                    ///`tag3`
                    Div{
                        self.tag3Label

                        Div().class(.clear)

                        self.tag3

                    }.hidden(!configServiceTags.tag3)

                    Div().class(.clear)

                    ///`tag2`
                    Div{
                        self.tag2Label

                        Div().class(.clear)

                        self.tag2
                    }
                    .hidden(!configServiceTags.tag2)

                    Div().class(.clear)

                }
            }
            .hidden(self.subcategoryFields.$isClassic.map { !$0 })

            ///`tag4`
            Div{
                Label(serviceFieldLabel(configServiceTags.tag4Name, configServiceTags.tag4Required))
                    .float(.right)
                    .color(self.$selectEquipmentField.map{ configServiceTags.tag4Required ? .goldenRod : $0 == "tag4" ? .black : .gray })
                    .fontSize(self.$selectEquipmentField.map{ $0 == "tag4" ? 18.px : 14.px })

                Div().class(.clear)
                self.tag4.placeholder(configServiceTags.tag4Placeholder)
            }.hidden(!configServiceTags.tag4)
            Div().class(.clear)

            ///`tag5`
            Div{
                Label(serviceFieldLabel(configServiceTags.tag5Name, configServiceTags.tag5Required))
                    .float(.right)
                    .color(self.$selectEquipmentField.map{ configServiceTags.tag5Required ? .goldenRod : $0 == "tag5" ? .black : .gray })
                    .fontSize(self.$selectEquipmentField.map{ $0 == "tag5" ? 18.px : 14.px })

                Div().class(.clear)
                self.tag5.placeholder(configServiceTags.tag5Placeholder)
            }.hidden(!configServiceTags.tag5)
            Div().class(.clear)

            ///`tag6`
            Div{
                Label(serviceFieldLabel(configServiceTags.tag6Name, configServiceTags.tag6Required))
                    .float(.right)
                    .color(self.$selectEquipmentField.map{ configServiceTags.tag6Required ? .goldenRod : $0 == "tag6" ? .black : .gray })
                    .fontSize(self.$selectEquipmentField.map{ $0 == "tag6" ? 18.px : 14.px })

                Div().class(.clear)
                self.tag6.placeholder(configServiceTags.tag6Placeholder)
            }.hidden(!configServiceTags.tag6)
            extraServiceText(configServiceTags.tag7Name, configServiceTags.tag7Placeholder, self.$_tag7, required: configServiceTags.tag7Required).hidden(!configServiceTags.tag7)
            extraServiceText(configServiceTags.tag8Name, configServiceTags.tag8Placeholder, self.$_tag8, required: configServiceTags.tag8Required).hidden(!configServiceTags.tag8)
            extraServiceText(configServiceTags.tag9Name, configServiceTags.tag9Placeholder, self.$_tag9, required: configServiceTags.tag9Required).hidden(!configServiceTags.tag9)
            extraServiceText(configServiceTags.tag10Name, configServiceTags.tag10Placeholder, self.$_tag10, required: configServiceTags.tag10Required).hidden(!configServiceTags.tag10)
            serviceChoiceField(configServiceTags.selectTag1, self.$_selectTag1)
            serviceChoiceField(configServiceTags.selectTag2, self.$_selectTag2)
            serviceChoiceField(configServiceTags.selectTag3, self.$_selectTag3)
            serviceChoiceField(configServiceTags.selectTag4, self.$_selectTag4)
            serviceChoiceField(configServiceTags.selectTag5, self.$_selectTag5)
            serviceChoiceField(configServiceTags.selectTag6, self.$_selectTag6)
            serviceChoiceField(configServiceTags.selectTag7, self.$_selectTag7)
            serviceChoiceField(configServiceTags.selectTag8, self.$_selectTag8)
            serviceChoiceField(configServiceTags.selectTag9, self.$_selectTag9)
            serviceChoiceField(configServiceTags.selectTag10, self.$_selectTag10)
            Div().class(.clear)

            H2("Descripcion de la orden")
                .color(.lightBlueText)

            self.descr.placeholder(configServiceTags.tagDescrPlaceholder)

            Div().class(.clear)

            /// Quick Checks
            Div{
                /// checkTag1
                Div{
                    Div{
                        self.checkTag1
                    }
                    .width(70.px)
                    .float(.left)

                    Div(configServiceTags.checkTag1Name)
                    .class( .oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                }
                .hidden(!configServiceTags.checkTag1)
                .class(.oneHalf)

                /// checkTag2
                Div{
                    Div{
                        self.checkTag2
                    }
                    .width(70.px)
                    .float(.left)

                    Div(configServiceTags.checkTag2Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag2)
                .class(.oneHalf)

                /// checkTag3
                Div{
                    Div{
                        self.checkTag3
                    }
                    .width(70.px)
                    .float(.left)
                    Div(configServiceTags.checkTag3Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag3)
                .class(.oneHalf)

                /// checkTag4
                Div{
                    Div{
                        self.checkTag4
                    }
                    .width(70.px)
                    .float(.left)

                    Div(configServiceTags.checkTag4Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag4)
                .class(.oneHalf)

                /// checkTag5
                Div{
                    Div{
                        self.checkTag5
                    }
                    .width(70.px)
                    .float(.left)
                    Div(configServiceTags.checkTag5Name)
                    .class( .oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag5)
                .class(.oneHalf)

                /// checkTag6
                Div{
                    Div{
                        self.checkTag6
                    }
                    .width(70.px)
                    .float(.left)
                    Div(configServiceTags.checkTag6Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag6)
                .class(.oneHalf)
                /// checkTag7
                Div{
                    Div{
                        self.checkTag7
                    }
                    .width(70.px)
                    .float(.left)
                    Div(configServiceTags.checkTag7Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag7)
                .class(.oneHalf)
                /// checkTag8
                Div{
                    Div{
                        self.checkTag8
                    }
                    .width(70.px)
                    .float(.left)
                    Div(configServiceTags.checkTag8Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag8)
                .class(.oneHalf)
                /// checkTag9
                Div{
                    Div{
                        self.checkTag9
                    }
                    .width(70.px)
                    .float(.left)
                    Div(configServiceTags.checkTag9Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag9)
                .class(.oneHalf)
                /// checkTag10
                Div{
                    Div{
                        self.checkTag10
                    }
                    .width(70.px)
                    .float(.left)
                    Div(configServiceTags.checkTag10Name)
                    .class(.oneLineText)
                    .custom("width", "calc(100% - 70px)")
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag10)
                .class(.oneHalf)

            }

            Div().class(.clear)
        }
    }

    override func buildUI() {
        height(100.percent)
        position(.absolute)
        width(100.percent)
        left(0.px)
        top(0.px)
        
        if configServiceTags.selectBrandModelMode == .selector {
            
            self.$tag1SelctedItemID.listen {
                if let _ = $0 {
                    self.tag3isDisabeld = false
                    self.tag1.class(.isOk)
                }
                else{
                    self.tag3isDisabeld = true
                    self._tag3 = ""
                    self.tag3SelctedItemID = nil
                    self.tag1.removeClass(.isOk)
                }
            }
            
            self.$tag3SelctedItemID.listen {
                
                if let _ = $0 {
                    self.tag2isDisabeld = false
                    self.tag3.class(.isOk)
                }
                else {
                    
                    self.tag2isDisabeld = true
                    self._tag2 = ""
                    self.tag2SelctedItemID = nil
                    self.tag3.removeClass(.isOk)
                }
            }
            
            self.$tag2SelctedItemID.listen {
                if let _ = $0 {
                    self.tag2.class(.isOk)
                }
                else{
                    self.tag2.removeClass(.isOk)
                }
            }
            
            $tag3isDisabeld.listen {
                if $0 {
                    self.tag3.disabled(true)
                    self.tag3.opacity(0.3)
                }
                else{
                    self.tag3.disabled(false)
                    self.tag3.opacity(1.0)
                }
            }
            
            $tag2isDisabeld.listen {
                if $0 {
                    self.tag2.disabled(true)
                    self.tag2.opacity(0.3)
                }
                else{
                    self.tag2.disabled(false)
                    self.tag2.opacity(1.0)
                }
            }
        }
         
        
    }
    
    /// brand
    func addOrderManagerBrand(){
        
        self.tag1ResultsView.hidden(true)
        
        let view = AddOrderManagerBrand(
            term: self._tag1
        ){ brand in
            
            /// add to local catch
            orderManagerBrand.append(brand)
            /// change name to selected TYPE
            self._tag1 = brand.name
            
            /// Clear Current Data
            self.tag1SelctedItemID = nil
            
            /// load new data
            self.tag1SelctedItemID = brand.id
            
            // Preforme Focus Acctions
            self.tag3.select()
            self.tag3Focus()
            
        }
        
        addToDom(view)
        
        view.termInput.select()
    }
    /// type
    func addOrderManagerType(){
        
        self.tag3ResultsView.hidden(true)
        
        guard let brandId = self.tag1SelctedItemID else {
            showError(.generalError, "No se pudo cargar el id de la marca")
            return
        }
        
        let view = AddOrderManagerType(
            brandId: brandId,
            term: self._tag3
        ) { type in
            /// add to local catch
            orderManagerType.append(type)
            /// change name to selected TYPE
            
            print("nde type added")
            
            print(type)
            
            self._tag3 = type.name
            
            self.tag3SelctedItemID = nil
            
            self.tag3SelctedItemID = type.id
            
            // Preforme Focus Acctions
            self.tag2.select()
            self.tag2Focus()
        }
        
        addToDom(view)
        
        view.termInput.select()
        
    }
    /// model
    func addOrderManagerModel(){
        
        self.tag2ResultsView.hidden(true)
        
        guard let typeId = self.tag3SelctedItemID else{
            showError(.unexpectedResult, "No se localizo \(configServiceTags.tag3Name) seleccionado, Contacte a Soporte TC")
            return
        }
        
        guard let brandId = self.tag1SelctedItemID else{
            showError(.unexpectedResult, "No se localizo \(configServiceTags.tag3Name) seleccionado, Contacte a Soporte TC")
            return
        }
        
        var brandName = ""
        
        orderManagerBrand.forEach { brand in
            if brandId == brand.id {
                brandName = brand.name
            }
        }
        
        let view = AddOrderManagerModel(
            term: self._tag2,
            typeId: typeId,
            brandId: brandId,
            brandName: brandName
        ){ model in
            /// add to local catch
            orderManagerModel.append(model)
            /// change name to selected TYPE
            self._tag2 = model.name
            
            self.tag2SelctedItemID = nil
            
            self.tag2SelctedItemID = model.id
            
        }
        
        addToDom(view)
        
        view.termInput.select()
    }
    
    /// brand
    func tag1Focus(){
        
        self.selectEquipmentField = "tag1"
        
        if orderManagerBrand.isEmpty {
            
            /// No brands  available  to `TYPE`
            self.tag1ResultsView.hidden(true)
            self.tag2ResultsView.hidden(true)
            self.tag3ResultsView.hidden(true)
            self.addOrderManagerBrand()
            
            return
        }
        else {
            
            self.tag1Results.innerHTML = ""
            
            self.tag1CurrentSeleccionList.removeAll()
            
            /// This means their has already been a selection  on bulr will default back is selction remaind valid
            if let _ = tag1SelctedItemID {
                self._tag1 = ""
            }
            
            /// Strat filtering proces is applied
            if self._tag1.isEmpty{
                self.curOrderManagerBrand = orderManagerBrand
            }
            else {
                /// term to search
                let term = self._tag1.purgeSpaces.pseudo
                
                /// Refrecne to avoid duplicate results
                var included:[UUID] = []
                
                self.curOrderManagerBrand.removeAll()
                
                ///prase results with `PREFIX`
                orderManagerBrand.forEach { type in
                    if type.pseudo.hasPrefix(term){
                        included.append(type.id)
                        self.curOrderManagerBrand.append(type)
                    }
                }
                
                ///prase results with `CONTAINS` && not in `included` list
                orderManagerBrand.forEach { type in
                    if type.pseudo.contains(term) && !included.contains(type.id){
                        included.append(type.id)
                        self.curOrderManagerBrand.append(type)
                    }
                }
                
            }
            
            if let id = self.tag1SelctedItemID {
                
                /// Verify is the id that has been selected is included in the list to be viewed
                var idIsIncluded = false
                self.curOrderManagerBrand.forEach { brand in
                    if brand.id == id {
                        idIsIncluded = true
                    }
                }
                
                if idIsIncluded{
                    self.tag1PreSelctedItemID = id
                }
                else{
                    self.tag1PreSelctedItemID = self.curOrderManagerBrand.first?.id
                }
                
            }
            else {
                self.tag1PreSelctedItemID = self.curOrderManagerBrand.first?.id
            }
            
            self.curOrderManagerBrand.forEach { brand in
            
                self.tag1CurrentSeleccionList.append(brand.id)
                
                let view = OrderManagerItem(
                    id: brand.id,
                    name: brand.name,
                    preSelectID: self.$tag1PreSelctedItemID
                ){ id, name in
                    
                    if self.tag1SelctedItemID != id {
                        /// change name to selected TYPE
                        self._tag1 = name
                        self.tag1SelctedItemID = nil
                        self.tag1SelctedItemID = id
                        self._tag3 = ""
                    }
                    
                    // Preform Focus Accion
                    self.tag3.select()
                    
                    Dispatch.asyncAfter(0.25) {
                        self.tag3Focus()
                    }
                }
                
                self.tag1Results.appendChild(view)
            }
            
            self.tag1ResultsView.hidden(false)
            self.tag2ResultsView.hidden(true)
            self.tag3ResultsView.hidden(true)
            
        }
        
    }
    /// type
    func tag3Focus(){
        
        self.selectEquipmentField = "tag3"
        
        /// Empty the id of the viewd list
        self.tag3CurrentSeleccionList.removeAll()
        
        /// Empty the viewed list
        self.curOrderManagerType.removeAll()
        
        /// List preloader
        var _curOrderManagerType: [CustOrderManagerType] = []
        
        guard let brandId = self.tag1SelctedItemID else {
            showError(.generalError, "Seleccione \(configServiceTags.idTagName.uppercased())")
            return
        }
        
        orderManagerType.forEach { type in
            if type.custOrderManagerBrand != brandId {
                return
            }
            _curOrderManagerType.append(type)
        }
        
        if _curOrderManagerType.isEmpty {
            self.tag1ResultsView.hidden(true)
            self.tag3ResultsView.hidden(true)
            self.tag2ResultsView.hidden(true)
            self.addOrderManagerType()
            return
        }
        
        self.tag3Results.innerHTML = ""
        
        /// This means their has already been a selection  on bulr will default back is selction remaind valid
        if let _ = tag3SelctedItemID {
            self._tag3 = ""
        }
        
        if self._tag3.isEmpty {
            curOrderManagerType = _curOrderManagerType
        }
        else{
            /// term to search
            let term = self._tag3.purgeSpaces.pseudo
            /// Refrecne to avoid duplicate results
            var included:[UUID] = []
            ///prase results with `PREFIX`
            _curOrderManagerType.forEach { type in
                if type.pseudo.hasPrefix(term){
                    included.append(type.id)
                    self.curOrderManagerType.append(type)
                }
            }
            ///prase results with `CONTAINS` && not in `included` list
            _curOrderManagerType.forEach { type in
                if type.pseudo.contains(term) && !included.contains(type.id){
                    included.append(type.id)
                    self.curOrderManagerType.append(type)
                }
            }
            
        }
        
        if let id = self.tag3SelctedItemID {
            
            /// Verify is the id that has been selected is included in the list to be viewed
            var idIsIncluded = false
            self.curOrderManagerType.forEach { type in
                if type.id == id {
                    idIsIncluded = true
                }
            }
            
            if idIsIncluded{
                self.tag3PreSelctedItemID = id
            }
            else{
                self.tag3PreSelctedItemID = curOrderManagerType.first?.id
            }
            
        }
        else {
            self.tag3PreSelctedItemID = curOrderManagerType.first?.id
        }
        
        self.curOrderManagerType.forEach { type in
        
            self.tag3CurrentSeleccionList.append(type.id)
            
            let view = OrderManagerItem(
                id: type.id,
                name: type.name,
                preSelectID: self.$tag3PreSelctedItemID
            ){ id, name in
                
                if self.tag3SelctedItemID != id {
                    /// change name to selected TYPE
                    self._tag3 = name
                    // self.tag3SelctedItem = type.name
                    self.tag3SelctedItemID = nil
                    self.tag3SelctedItemID = id
                    self._tag2 = ""
                }
                // Preform Focus Accion
                self.tag2.select()
                
                Dispatch.asyncAfter(0.25) {
                    self.tag2Focus()
                }
            }
            
            self.tag3Results.appendChild(view)
        }
        
        self.tag1ResultsView.hidden(true)
        self.tag3ResultsView.hidden(false)
        self.tag2ResultsView.hidden(true)
        
    }
    /// model
    func tag2Focus(){
        
        self.selectEquipmentField = "tag2"
        
        self.curOrderManagerModel.removeAll()
        
        /// Pre resutls, loads all  the `Models` of the `Brands` no filtering aplied till next step
        var _curOrderManagerModel: [CustOrderManagerModel] = []
        
        guard let typeId = self.tag3SelctedItemID else {
            showError(.generalError, "Seleccione tipo objeto")
            return
        }
        
        /// Populate `curOrderManagerBrand` base on the id of the select `TYPE`
        orderManagerModel.forEach { model in
            if typeId != model.custOrderTypeManager { return }
            _curOrderManagerModel.append(model)
        }
        
        if _curOrderManagerModel.isEmpty {
            /// No brands  available  to `TYPE`
            self.tag1ResultsView.hidden(true)
            self.tag2ResultsView.hidden(true)
            self.tag3ResultsView.hidden(true)
            self.addOrderManagerModel()
            
            return
        }
        else {
            
            self.tag2Results.innerHTML = ""
            
            self.tag2CurrentSeleccionList.removeAll()
            
            /// This means their has already been a selection  on bulr will default back is selction remaind valid
            if let _ = tag2SelctedItemID {
                self._tag2 = ""
            }
            
            /// Strat filtering proces is applied
            if self._tag2.isEmpty {
                curOrderManagerModel = _curOrderManagerModel
            }
            else{
               
                /// term to search
                let term = self._tag2.purgeSpaces.pseudo
                /// Refrecne to avoid duplicate results
                var included:[UUID] = []
                ///prase results with `PREFIX`
                _curOrderManagerModel.forEach { type in
                    if type.pseudo.hasPrefix(term){
                        included.append(type.id)
                        self.curOrderManagerModel.append(type)
                    }
                }
                ///prase results with `CONTAINS` && not in `included` list
                _curOrderManagerModel.forEach { type in
                    if type.pseudo.contains(term) && !included.contains(type.id){
                        included.append(type.id)
                        self.curOrderManagerModel.append(type)
                    }
                }
                
            }
            
            if let id = self.tag2SelctedItemID {
                
                /// Verify is the id that has been selected is included in the list to be viewed
                var idIsIncluded = false
                self.curOrderManagerModel.forEach { brand in
                    if brand.id == id {
                        idIsIncluded = true
                    }
                }
                
                if idIsIncluded{
                    self.tag2PreSelctedItemID = id
                }
                else{
                    self.tag2PreSelctedItemID = self.curOrderManagerModel.first?.id
                }
                
            }
            else {
                self.tag2PreSelctedItemID = self.curOrderManagerModel.first?.id
            }
            
            self.curOrderManagerModel.forEach { model in
            
                self.tag2CurrentSeleccionList.append(model.id)
                
                let view = OrderManagerItem(
                    id: model.id,
                    name: model.name,
                    preSelectID: self.$tag2PreSelctedItemID
                ){ id, name in
                    /// change name to selected TYPE
                    self._tag2 = name
                    self.tag2SelctedItemID = nil
                    self.tag2SelctedItemID = id
                    
                    self.tag1ResultsView.hidden(true)
                    self.tag2ResultsView.hidden(true)
                    self.tag3ResultsView.hidden(true)
                    
                }
                
                self.tag2Results.appendChild(view)
            }
            
            self.tag1ResultsView.hidden(true)
            self.tag3ResultsView.hidden(true)
            self.tag2ResultsView.hidden(false)
            
        }
    }
    
    private func resetAdditionalEquipmentOptions() {
        _idTag2 = ""
        _tag4 = ""
        _tag5 = ""
        _tag6 = ""
        _tag7 = ""
        _tag8 = ""
        _tag9 = ""
        _tag10 = ""
        _selectTag1 = ""
        _selectTag2 = ""
        _selectTag3 = ""
        _selectTag4 = ""
        _selectTag5 = ""
        _selectTag6 = ""
        _selectTag7 = ""
        _selectTag8 = ""
        _selectTag9 = ""
        _selectTag10 = ""
        _checkTag1 = false
        _checkTag2 = false
        _checkTag3 = false
        _checkTag4 = false
        _checkTag5 = false
        _checkTag6 = false
        _checkTag7 = false
        _checkTag8 = false
        _checkTag9 = false
        _checkTag10 = false
    }

    func addEquipment(){

        guard subcategoryFields.validateSelection() else { return }

        
        if _descr.isEmpty {
            showError(.requiredField, .requierdValid("Description"))
            return
        }
        
        let item = EquipmentObject(
            type: .equipment,
            relId: nil,
            systemSubcategory: subcategoryFields.selected?.rawValue ?? equipment?.systemSubcategory ?? "",
            refid: refid,
            IDTag1: _idTag1,
            IDTag2: _idTag2,
            tag1: subcategoryFields.selected == nil ? _tag1 : subcategoryFields.submittedBrand,
            tag2: subcategoryFields.selected == nil ? _tag2 : subcategoryFields.model,
            tag3: subcategoryFields.selected?.description ?? _tag3,
            tag4: _tag4,
            tag5: _tag5,
            tag6: _tag6,
            tag7: _tag7,
            tag8: _tag8,
            tag9: _tag9,
            tag10: _tag10,
            selectTag1: _selectTag1,
            selectTag2: _selectTag2,
            selectTag3: _selectTag3,
            selectTag4: _selectTag4,
            selectTag5: _selectTag5,
            selectTag6: _selectTag6,
            selectTag7: _selectTag7,
            selectTag8: _selectTag8,
            selectTag9: _selectTag9,
            selectTag10: _selectTag10,
            tagCheck1: _checkTag1,
            tagCheck2: _checkTag2,
            tagCheck3: _checkTag3,
            tagCheck4: _checkTag4,
            tagCheck5: _checkTag5,
            tagCheck6: _checkTag6,
            tagCheck7: _checkTag7,
            tagCheck8: _checkTag8,
            tagCheck9: _checkTag9,
            tagCheck10: _checkTag10,
            tagDescr: _descr
        )
        guard validateServiceEquipment(item) else { return }
        callback(item)
        
        self.remove()
    }
    

    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        $equipment.removeAllListeners()
        $selectEquipmentField.removeAllListeners()
        $_idTag1.removeAllListeners()
        $_idTag2.removeAllListeners()
        $_tag1.removeAllListeners()
        $_tag2.removeAllListeners()
        $_tag3.removeAllListeners()
        $_tag4.removeAllListeners()
        $_tag5.removeAllListeners()
        $_tag6.removeAllListeners()
        $_tag7.removeAllListeners()
        $_tag8.removeAllListeners()
        $_tag9.removeAllListeners()
        $_tag10.removeAllListeners()
        $_selectTag1.removeAllListeners()
        $_selectTag2.removeAllListeners()
        $_selectTag3.removeAllListeners()
        $_selectTag4.removeAllListeners()
        $_selectTag5.removeAllListeners()
        $_selectTag6.removeAllListeners()
        $_selectTag7.removeAllListeners()
        $_selectTag8.removeAllListeners()
        $_selectTag9.removeAllListeners()
        $_selectTag10.removeAllListeners()
        $_descr.removeAllListeners()
        $_checkTag1.removeAllListeners()
        $_checkTag2.removeAllListeners()
        $_checkTag3.removeAllListeners()
        $_checkTag4.removeAllListeners()
        $_checkTag5.removeAllListeners()
        $_checkTag6.removeAllListeners()
        $_checkTag7.removeAllListeners()
        $_checkTag8.removeAllListeners()
        $_checkTag9.removeAllListeners()
        $_checkTag10.removeAllListeners()
        $curOrderManagerBrand.removeAllListeners()
        $curOrderManagerType.removeAllListeners()
        $curOrderManagerModel.removeAllListeners()
        $tag1PreSelctedItemID.removeAllListeners()
        $tag1SelctedItemID.removeAllListeners()
        $tag3isDisabeld.removeAllListeners()
        $tag3PreSelctedItemID.removeAllListeners()
        $tag3SelctedItemID.removeAllListeners()
        $tag2isDisabeld.removeAllListeners()
        $tag2PreSelctedItemID.removeAllListeners()
        $tag2SelctedItemID.removeAllListeners()
    }
}

/// The subcategory supplies Tipo and can also supply a fixed Marca.
final class ServiceOrderSubcategoryFields: Div {

    nonisolated override class var name: String { "div" }

    private let initialSubcategory: String
    private var subcategories: [any SystemSubcategory] = []

    @State var isClassic = false
    @State private var showsManagedFields = false
    @State private var brandIsFixed = false
    @State private var brand = ""
    @State var model = ""

    private(set) var selected: (any SystemSubcategory)?
    var submittedBrand: String { selected?.tag1 ?? brand }

    private let statusLabel = Div("No se pudieron cargar las subcategorías. Recarga la página.").hidden(true)
    @State private var hasChoices = false
    private var records: [String: CustComponents.SystemSubcategoryRecord] = [:]
    @State var selectedKey = ""
    private let pickerOnly: Bool
    var onSelectionChange: (() -> Void)?
    func tags(for key: String) -> ConfigServiceTags? {
        guard !isClassic, !key.isEmpty, let record = records[key], record.active else { return nil }
        return record.tags
    }
    @State private var selectedLabel = "Selecciona una subcategoría"
    @State private var brandRequired = false
    @State private var brandLabel = "Marca"
    @State private var modelRequired = false
    @State private var modelLabel = "Modelo"
    @State private var brandPlaceholder = ""
    @State private var modelPlaceholder = ""

    init(initialEquipment: EquipmentObject?, pickerOnly: Bool = false) {
        self.pickerOnly = pickerOnly
        initialSubcategory = initialEquipment?.systemSubcategory ?? ""
        super.init()
        brand = initialEquipment?.tag1 ?? ""
        model = initialEquipment?.tag2 ?? ""
        if pickerOnly {
            $brand.listen { [weak self] _ in self?.model = "" }
        }
    }

    required convenience init() {
        self.init(initialEquipment: nil)
    }

    @DOM override var body: DOM.Content {
        statusLabel

        Div {

            Div {
                Label("Subcategoría")
            }

            Button {

                Span {
                    Img()
                        .src(self.$selectedKey.map { [weak self] _ in
                            guard let item = self?.selected else { return "/skyline/media/dropDown.png" }
                            return "/skyline/SystemSubcategoryIcons/\(item.icon)"
                        })
                        .hidden(self.$selectedKey.map { $0.isEmpty })
                        .custom("filter", "brightness(0) invert(1)")
                        .custom("object-fit", "contain")
                        .attribute("alt", "")
                        .height(36.px)
                        .width(36.px)
                    Span(self.$selectedLabel)
                        .custom("overflow-wrap", "anywhere")
                        .custom("white-space", "normal")
                }
                .justifyContent(.center)
                .custom("gap", "12px")
                .alignItems(.center)
                .display(.flex)

            }
                .attribute("type", "button")
                .class(.uibtnLarge)
                .width(100.percent)
                .custom("box-sizing", "border-box")
                .hidden(self.$hasChoices.map { !$0 })
                .onClick { [weak self] in self?.openSubcategoryPicker() }

            Div("No hay subcategorías activas.")
                .hidden(self.$hasChoices)

            if !self.pickerOnly {
                Div {
                    Label(self.$brandLabel)
                        .color(self.$brandRequired.map { $0 ? .goldenRod : .black })
                    InputText(self.$brand)
                        .placeholder(self.$brandPlaceholder)
                        .class(.textFiledBlackDark)
                        .width(100.percent)
                        .readonly(self.$brandIsFixed)

                    Label(self.$modelLabel)
                        .color(self.$modelRequired.map { $0 ? .goldenRod : .black })
                    InputText(self.$model)
                        .placeholder(self.$modelPlaceholder)
                        .class(.textFiledBlackDark)
                        .width(100.percent)
                }
                .hidden(self.$selectedKey.map { $0.isEmpty })
            }
        }
        .hidden(self.$showsManagedFields.map { !$0 })
    }

    override func didAddToDOM() {
        super.didAddToDOM()

        let key = selectedKey.isEmpty ? initialSubcategory : selectedKey
        
        guard let settings = CatchControler.shared.serviceOrderSettings else {
            statusLabel.hidden(false)
            isClassic = false
            showsManagedFields = false
            selected = nil
            return
        }

        statusLabel.hidden(true)

        isClassic = settings.systemCategories == .classic
        
        showsManagedFields = !isClassic
        
        records = settings.subcategoryConfigs
        
        subcategories = settings.systemCategories.subcategories.filter {
            settings.subcategoryConfigs[$0.rawValue]?.active == true
        }

        hasChoices = !subcategories.isEmpty
        
        if isClassic || !subcategories.contains(where: { $0.rawValue == key }) {
            if brandIsFixed { brand = "" }
            brandIsFixed = false
            selected = nil
            if !selectedKey.isEmpty {
                onSelectionChange?()
                selectedKey = ""
            }
            selectedLabel = "Selecciona una subcategoría"
            if showsManagedFields { openSubcategoryPicker() }
        } else {
            select(key)
        }
    }

    private func openSubcategoryPicker() {

        guard !subcategories.isEmpty else { return }

        let picker = ServiceOrderSubcategoryPicker(
            subcategories: subcategories
        ) { [weak self] key in
            self?.select(key)
        }
        addToDom(picker, presentation: .glass)
    }

    private func select(_ key: String) {
        let previous = selected
        guard let record = records[key], let item = subcategories.first(where: { $0.rawValue == key }) else { return }
        selected = item
        selectedLabel = item.description
        brandRequired = record.tags.tag1Required
        brandLabel = serviceFieldLabel(record.tags.tag1Name, record.tags.tag1Required)
        modelRequired = record.tags.tag2Required
        modelLabel = serviceFieldLabel(record.tags.tag2Name, record.tags.tag2Required)
        brandPlaceholder = record.tags.tag1Placeholder
        modelPlaceholder = record.tags.tag2Placeholder
        if pickerOnly && previous?.rawValue != key {
            brand = ""
            model = ""
        }
        brandIsFixed = selected?.tag1 != nil
        if let fixedBrand = selected?.tag1 {
            brand = fixedBrand
        } else if previous?.tag1 != nil {
            brand = ""
        }
        if !pickerOnly, let previous, previous.rawValue != key {
            model = ""
        }
        if selectedKey != key {
            onSelectionChange?()
            selectedKey = key
        }
    }

    private weak var brandInput: InputText?
    private weak var modelInput: InputText?

    func focusBrandOrModel() {
        let input = brandIsFixed ? modelInput : brandInput
        input?.focus(preventScroll: false)
    }

    private func catalogList(_ names: [String], in list: DataList) {
        list.innerHTML = ""
        var seen = Set<String>()
        for name in names where seen.insert(name).inserted {
            list.appendChild(Option(name).value(name))
        }
    }

    private func matchingModels() -> [String] {
        guard let type = selected?.description, !type.isEmpty else { return [] }
        let key = submittedBrand.purgeSpaces.pseudo
        guard !key.isEmpty else { return [] }
        let brands = Set(orderManagerBrand.filter { $0.name.purgeSpaces.pseudo == key }.map { $0.id })
        let typeKey = type.purgeSpaces.pseudo
        let types = Set(orderManagerType.filter {
            brands.contains($0.custOrderManagerBrand) && $0.name.purgeSpaces.pseudo == typeKey
        }.map { $0.id })
        return orderManagerModel.filter {
            brands.contains($0.custOrderBrandManager) && types.contains($0.custOrderTypeManager)
        }.map { $0.name }
    }

    private func addCatalogBrand() {
        let view = AddOrderManagerBrand(term: submittedBrand) { [weak self] item in
            orderManagerBrand.append(item)
            guard let self else { return }
            if !self.brandIsFixed { self.brand = item.name }
            Web.Dispatch.async { [weak self] in self?.modelInput?.focus() }
        }
        if brandIsFixed { view.termInput.readonly(true) }
        addToDom(view)
        view.termInput.select()
    }

    private func addCatalogModel() {
        guard let typeName = selected?.description, !typeName.isEmpty else { return }
        let key = submittedBrand.purgeSpaces.pseudo
        guard let item = orderManagerBrand.first(where: { $0.name.purgeSpaces.pseudo == key }) else {
            showError(.generalError, "Primero agregue la marca al catálogo.")
            if brandIsFixed {
                addCatalogBrand()
            } else {
                brandInput?.focus()
            }
            return
        }
        let type = orderManagerType.first {
            $0.custOrderManagerBrand == item.id && $0.name.purgeSpaces.pseudo == typeName.purgeSpaces.pseudo
        }
        let view = AddOrderManagerModel(
            term: model, typeId: type?.id, typeName: typeName,
            brandId: item.id, brandName: item.name
        ) { [weak self] item in
            orderManagerModel.append(item)
            self?.model = item.name
        }
        addToDom(view)
        view.termInput.select()
    }

    func brandField(_ tags: ConfigServiceTags) -> Div {
        let listID = UUID().uuidString
        let list = DataList().id(Id(stringLiteral: listID))
        let input = InputText(self.$brand)
            .placeholder(tags.tag1Placeholder)
            .class(.textFiledBlackDark)
            .width(95.percent)
            .readonly(self.$brandIsFixed)
        brandInput = input
        input.attribute("data-equipment-brand", "true")
        if brandIsFixed {
            input.attribute("tabindex", "-1")
        } else if tags.selectBrandModelMode == .selector {
            input.attribute("data-equipment-list", listID).autocomplete(.off)
                .onFocus { [weak self] in
                    self?.catalogList(orderManagerBrand.map { $0.name }, in: list)
                }
        }
        return Div {
            Label(serviceFieldLabel(tags.tag1Name, tags.tag1Required)).color(tags.tag1Required ? .goldenRod : .gray)
            input
            list
            Button("+ Agregar")
                .attribute("type", "button")
                .id(Id(stringLiteral: listID + "-add"))
                .hidden(true)
                .onClick { [weak self] in self?.addCatalogBrand() }
        }.hidden(!tags.tag1 && !brandIsFixed)
    }

    func modelField(_ tags: ConfigServiceTags) -> Div {
        let listID = UUID().uuidString
        let list = DataList().id(Id(stringLiteral: listID))
        let hasType = !(selected?.description.isEmpty ?? true)
        let input = InputText(self.$model)
            .placeholder(tags.tag2Placeholder)
            .class(.textFiledBlackDark)
            .width(95.percent)
        modelInput = input
        input.attribute("data-equipment-model", "true")
        if tags.tag1 || brandIsFixed {
            input.disabled($brand.map { !hasType || $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        }
        if tags.selectBrandModelMode == .selector {
            input.attribute("data-equipment-list", listID).autocomplete(.off)
                .onFocus { [weak self] in
                    guard let self else { return }
                    self.catalogList(self.matchingModels(), in: list)
                }
        }
        return Div {
            Label(serviceFieldLabel(tags.tag2Name, tags.tag2Required)).color(tags.tag2Required ? .goldenRod : .white)
            input
            list
            Button("+ Agregar")
                .attribute("type", "button")
                .id(Id(stringLiteral: listID + "-add"))
                .hidden(true)
                .onClick { [weak self] in self?.addCatalogModel() }
        }.marginTop(4.px)
    }

    func validateSelection() -> Bool {
        guard CatchControler.shared.serviceOrderSettings != nil else {
            showError(.generalError, "No se ha cargado la configuración de subcategorías.")
            return false
        }
        guard isClassic || selected != nil else {
            showError(.requiredField, .requierdValid("Subcategoría"))
            return false
        }
        return true
    }

    static func recordedSubcategory(key: String, type: String) -> (any SystemSubcategory)? {
        // A backfilled Other key can belong to historical equipment with a custom type.
        guard !key.isEmpty, key != "other" || type == "Otro" else { return nil }
        let matches = SystemCategories.allCases.flatMap { $0.subcategories }.filter { $0.rawValue == key }
        if matches.count == 1 { return matches.first }
        return matches.first { $0.description == type }
    }
}

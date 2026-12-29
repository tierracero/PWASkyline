//
//  OrderView+EquipmentView.swift
//
//
//  Created by Victor Cantu on 10/19/23.
//

import Foundation
import TCFundamentals
import Web

extension OrderView {
    
    class EquipmentView: Div {
        
        nonisolated override class var name: String { "div" }
        
        var orderView: OrderView
        var status: State<CustFolioStatus>
        var isReady: State<Bool>
        var isPicked: State<Bool>
        private var equipmentTags: ConfigServiceTags { serviceTagsForEquipment(equipment.systemSubcategory) }
        var equipment: CustOrderLoadFolioEquipments
        private var recordedSubcategory: (any SystemSubcategory)? {
            guard equipment.type == .equipment, let settings = CatchControler.shared.serviceOrderSettings,
                  settings.systemCategories != .classic, settings.subcategoryConfigs[equipment.systemSubcategory]?.active == true else { return nil }
            return settings.systemCategories.subcategories.first { $0.rawValue == equipment.systemSubcategory }
        }

        var hideControls: Bool
        
        init(
            orderView: OrderView,
            status: State<CustFolioStatus>,
            isReady: State<Bool>,
            isPicked: State<Bool>,
            equipment: CustOrderLoadFolioEquipments,
            hideControls: Bool
        ) {
            self.orderView = orderView
            self.status = status
            self.isReady = isReady
            self.isPicked = isPicked
            self.equipment = equipment
            self.hideControls = hideControls
            
            super.init()
            
        }
        
        required init() {
            fatalError("init() has not been implemented")
        }
        
        let unWorkableStatus: [CustFolioStatus] = [
            .canceled,
            .pending,
            .finalize,
            .archive,
            .collection
        ]
        
        let oparationalStatus: [CustFolioStatus] = [
            CustFolioStatus.active,
            CustFolioStatus.pendingSpare,
            CustFolioStatus.sideStatus
        ]
        
        @State var editMode = false
        
        @State var isDisabled = true
        
        var workedBy: UUID? = nil
        var deliveredBy: UUID? = nil
        
        @State var isReadyDisabled: Bool = false
        @State var pendingPickupDisabled: Bool = false
        
        @State var descriptionIsHidden: Bool = true
        
        ///Name of the Equpment
        var name = ""
        
        /**  `` General Input Items `` */
        
        @State var selectEquipmentField = ""
        
        @State var _idTag1: String = ""
        
        @State var _idTag2: String = ""
        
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
        
        @State var diagnostic: String = ""
        
        @State var resolution: String = ""
        
        @State var equipmentStatus: CustFolioObjectsStatus = .unfixed
        
        @State var warrantyCard: String? = nil

        var pendingSpareEvent: UUID? = nil
        
        var idTag1: InputText {
            InputText(self.$_idTag1)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.idTagPlaceholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "idTag1"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var idTag2: InputText {
            InputText(self.$_idTag2)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.secondIDTagPlaceholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "idTag2"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var tag1: InputText {
            InputText(self.$_tag1)
                .readonly(recordedSubcategory?.tag1 != nil)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.tag1Placeholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "tag1"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var tag2: InputText {
            InputText(self.$_tag2)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.tag2Placeholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "tag2"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var tag3: InputText {
            InputText(self.$_tag3)
                .readonly(recordedSubcategory != nil)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.tag3Placeholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "tag3"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var tag4: InputText {
            InputText(self.$_tag4)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.tag4Placeholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "tag4"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var tag5: InputText {
            InputText(self.$_tag5)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.tag5Placeholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "tag5"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var tag6: InputText {
            InputText(self.$_tag6)
                .autocomplete(.off)
                .placeholder(self.equipmentTags.tag6Placeholder)
                .class(.textFiledBlackDark)
                .width(93.percent)
                .onFocus {
                    self.selectEquipmentField = "tag6"
                }
                .onBlur {
                    self.selectEquipmentField = ""
                }
        }

        var descr: TextArea {
            TextArea(self.$_descr)
                .placeholder(self.equipmentTags.tagDescrPlaceholder)
                .custom("width","calc(100% - 18px)")
                .class(.textFiledBlackDark)
                .width(93.percent)
                .fontSize(20.px)
                .height(100.px)
                .hidden(self.$editMode.map{!$0})
        }

        var diagnosticTextArea: TextArea {
            TextArea(self.$diagnostic)
                .placeholder(self.equipmentTags.tagDescrPlaceholder)
                .custom("width","calc(100% - 18px)")
                .class(.textFiledBlackDark)
                .width(93.percent)
                .fontSize(20.px)
                .height(100.px)
                .hidden(self.$editMode.map{!$0})
        }

        var resolutionTextArea: TextArea {
            TextArea(self.$resolution)
                .placeholder(self.equipmentTags.tagDescrPlaceholder)
                .custom("width","calc(100% - 18px)")
                .class(.textFiledBlackDark)
                .width(93.percent)
                .fontSize(20.px)
                .height(100.px)
                .hidden(self.$editMode.map{!$0})
        }

        var checkTag1: InputCheckbox {
            InputCheckbox(self.$_checkTag1)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag1Name)
        }

        var checkTag2: InputCheckbox {
            InputCheckbox(self.$_checkTag2)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag2Name)
        }

        var checkTag3: InputCheckbox {
            InputCheckbox(self.$_checkTag3)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag3Name)
        }

        var checkTag4: InputCheckbox {
            InputCheckbox(self.$_checkTag4)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag4Name)
        }

        var checkTag5: InputCheckbox {
            InputCheckbox(self.$_checkTag5)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag5Name)
        }

        var checkTag6: InputCheckbox {
            InputCheckbox(self.$_checkTag6)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag6Name)
        }

        var checkTag7: InputCheckbox {
            InputCheckbox(self.$_checkTag7)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag7Name)
        }

        var checkTag8: InputCheckbox {
            InputCheckbox(self.$_checkTag8)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag8Name)
        }

        var checkTag9: InputCheckbox {
            InputCheckbox(self.$_checkTag9)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag9Name)
        }

        var checkTag10: InputCheckbox {
            InputCheckbox(self.$_checkTag10)
                .disabled(self.$isDisabled)
                .attribute("aria-label", self.equipmentTags.checkTag10Name)
        }

        /**  `` /General Input Items `` */
        
        @DOM override var body: DOM.Content {
            ForEach(CatchControler.shared.$equipmentSettingsRevision.map { [$0] }) { _ in
                self.equipmentContent
            }.custom("display", "contents")
        }

        @DOM private var equipmentContent: DOM.Content {
            
            Div{
                // IDTag1
                Div{
                    
                    Label(serviceFieldLabel(self.equipmentTags.idTagName, self.equipmentTags.idTagRequired))
                        .color(self.equipmentTags.idTagRequired ? .goldenRod : .gray)
                        .fontSize(13.px)
                    
                    Div(self.$_idTag1.map{ $0.isEmpty ? self.equipmentTags.idTagPlaceholder : $0 })
                        .class(.textFiledBlackDarkReadMode, .oneLineText)
                        .color(self.$_idTag1.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                        .hidden(self.$editMode)
                    
                    self.idTag1
                        .hidden(self.$editMode.map{ !$0 })
                        
                }
                
                // IDTag2
                Div {
                    Label(self.equipmentTags.secondIDTagName).color(.gray)
                        .color(.gray)
                        .fontSize(13.px)
                      
                    Div(self.$_idTag2.map{ $0.isEmpty ? self.equipmentTags.secondIDTagPlaceholder : $0 })
                        .class(.textFiledBlackDarkReadMode, .oneLineText)
                        .color(self.$_idTag2.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                        .hidden(self.$editMode)
                    
                    self.idTag2
                        .hidden(self.$editMode.map{ !$0 })
                }
                .marginTop(1.px)
                .hidden(!self.equipmentTags.secondIDTagRequiered)
                
                Div {
                    // Tag1
                    Div {
                        Label(serviceFieldLabel(self.equipmentTags.tag1Name, self.equipmentTags.tag1Required))
                            .color(self.equipmentTags.tag1Required ? .goldenRod : .gray)
                            .fontSize(13.px)
                      
                        Div(self.$_tag1.map{ $0.isEmpty ? self.equipmentTags.tag1Placeholder : $0 })
                            .class(.textFiledBlackDarkReadMode, .oneLineText)
                            .color(self.$_tag1.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                            .hidden(self.$editMode)

                        self.tag1
                            .hidden(self.$editMode.map{ !$0 })
                    }
                    .marginTop(1.px)
                    .hidden(!self.equipmentTags.tag1)

                    // Tag2
                    Div {
                        Label(serviceFieldLabel(self.equipmentTags.tag2Name, self.equipmentTags.tag2Required))
                            .color(self.equipmentTags.tag2Required ? .goldenRod : .gray)
                            .fontSize(13.px)

                        Div(self.$_tag2.map{ $0.isEmpty ? self.equipmentTags.tag2Placeholder : $0 })
                            .class(.textFiledBlackDarkReadMode, .oneLineText)
                            .color(self.$_tag2.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                            .hidden(self.$editMode)

                        self.tag2
                            .hidden(self.$editMode.map{ !$0 })
                    }
                    .marginTop(1.px)
                    .hidden(!self.equipmentTags.tag2)
                }
                .class(Class(TCOrderViewClass.equipmentBrandModel))
                .display(self.equipmentTags.tag1 || self.equipmentTags.tag2 ? .grid : .none)

                // Tag3
                Div {
                    Label(serviceFieldLabel(self.recordedSubcategory == nil ? self.equipmentTags.tag3Name : "Tipo", self.equipmentTags.tag3Required))
                        .color(self.equipmentTags.tag3Required ? .goldenRod : .gray)
                        .fontSize(13.px)
                      
                    Div(self.$_tag3.map{ $0.isEmpty ? self.equipmentTags.tag3Placeholder : $0 })
                        .class(.textFiledBlackDarkReadMode, .oneLineText)
                        .color(self.$_tag3.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                        .hidden(self.$editMode)
                    
                    self.tag3
                        .hidden(self.$editMode.map{ !$0 })
                }
                .marginTop(1.px)
                .hidden(!self.equipmentTags.tag3)
                
                // Tag4
                Div {
                    Label(serviceFieldLabel(self.equipmentTags.tag4Name, self.equipmentTags.tag4Required))
                        .color(self.equipmentTags.tag4Required ? .goldenRod : .gray)
                        .fontSize(13.px)
                      
                    Div(self.$_tag4.map{ $0.isEmpty ? self.equipmentTags.tag4Placeholder : $0 })
                        .class(.textFiledBlackDarkReadMode, .oneLineText)
                        .color(self.$_tag4.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                        .hidden(self.$editMode)
                    
                    self.tag4
                        .hidden(self.$editMode.map{ !$0 })
                }
                .marginTop(1.px)
                .hidden(!self.equipmentTags.tag4)
                
                // Tag5
                Div {
                    Label(serviceFieldLabel(self.equipmentTags.tag5Name, self.equipmentTags.tag5Required))
                        .color(self.equipmentTags.tag5Required ? .goldenRod : .gray)
                        .fontSize(13.px)
                      
                    Div(self.$_tag5.map{ $0.isEmpty ? self.equipmentTags.tag5Placeholder : $0 })
                        .class(.textFiledBlackDarkReadMode, .oneLineText)
                        .color(self.$_tag5.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                        .hidden(self.$editMode)
                    
                    self.tag5
                        .hidden(self.$editMode.map{ !$0 })
                }
                .marginTop(1.px)
                .hidden(!self.equipmentTags.tag5)
                
                // Tag6
                Div {
                    Label(serviceFieldLabel(self.equipmentTags.tag6Name, self.equipmentTags.tag6Required))
                        .color(self.equipmentTags.tag6Required ? .goldenRod : .gray)
                        .fontSize(13.px)
                      
                    Div(self.$_tag6.map{ $0.isEmpty ? self.equipmentTags.tag6Placeholder : $0 })
                        .class(.textFiledBlackDarkReadMode, .oneLineText)
                        .color(self.$_tag6.map{ $0.isEmpty ? .grayContrast : .goldenRod })
                        .hidden(self.$editMode)
                    
                    self.tag6
                        .hidden(self.$editMode.map{ !$0 })
                }
                .marginTop(1.px)
                .hidden(!self.equipmentTags.tag6)
                extraServiceText(self.equipmentTags.tag7Name, self.equipmentTags.tag7Placeholder, self.$_tag7, required: self.equipmentTags.tag7Required, editing: self.$editMode).hidden(!self.equipmentTags.tag7)
                extraServiceText(self.equipmentTags.tag8Name, self.equipmentTags.tag8Placeholder, self.$_tag8, required: self.equipmentTags.tag8Required, editing: self.$editMode).hidden(!self.equipmentTags.tag8)
                extraServiceText(self.equipmentTags.tag9Name, self.equipmentTags.tag9Placeholder, self.$_tag9, required: self.equipmentTags.tag9Required, editing: self.$editMode).hidden(!self.equipmentTags.tag9)
                extraServiceText(self.equipmentTags.tag10Name, self.equipmentTags.tag10Placeholder, self.$_tag10, required: self.equipmentTags.tag10Required, editing: self.$editMode).hidden(!self.equipmentTags.tag10)
                serviceChoiceField(self.equipmentTags.selectTag1, self.$_selectTag1, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag2, self.$_selectTag2, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag3, self.$_selectTag3, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag4, self.$_selectTag4, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag5, self.$_selectTag5, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag6, self.$_selectTag6, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag7, self.$_selectTag7, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag8, self.$_selectTag8, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag9, self.$_selectTag9, editing: self.$editMode)
                serviceChoiceField(self.equipmentTags.selectTag10, self.$_selectTag10, editing: self.$editMode)
                
            }
            .class(Class(TCOrderViewClass.equipmentMeta))
            .height(100.percent)
            .width(35.percent)
            .overflow(.auto)
            .float(.left)
            
            Div{
                
                Div{
                    
                    Div{
                    
                        /// checkTag1
                        Div{
                            Div{
                                self.checkTag1
                            }
                            .width(24.px)
                            .float(.left)
                            
                            Div(self.equipmentTags.checkTag1Name)
                                .color(.white)
                                .class( .oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)
                        }
                        .hidden(!self.equipmentTags.checkTag1)
                        .class(.oneHalf)
                        
                        /// checkTag2
                        Div{
                            Div{
                                self.checkTag2
                            }
                            .width(24.px)
                            .float(.left)
                            
                            Div(self.equipmentTags.checkTag2Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)
                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag2)
                        .class(.oneHalf)
                        
                        /// checkTag3
                        Div{
                            Div{
                                self.checkTag3
                            }
                            .width(24.px)
                            .float(.left)
                            Div(self.equipmentTags.checkTag3Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)
                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag3)
                        .class(.oneHalf)
                        
                        /// checkTag4
                        Div{
                            Div{
                                self.checkTag4
                            }
                            .width(24.px)
                            .float(.left)
                            
                            Div(self.equipmentTags.checkTag4Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)
                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag4)
                        .class(.oneHalf)
                        
                        /// checkTag5
                        Div{
                            Div{
                                self.checkTag5
                            }
                            .width(24.px)
                            .float(.left)
                            
                            Div(self.equipmentTags.checkTag5Name)
                                .color(.white)
                                .class( .oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)
                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag5)
                        .class(.oneHalf)
                        
                        /// checkTag6
                        Div{
                            Div{
                                self.checkTag6
                            }
                            .width(24.px)
                            .float(.left)
                            
                            Div(self.equipmentTags.checkTag6Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)
                            
                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag6)
                        .class(.oneHalf)
                        /// checkTag7
                        Div{
                            Div{
                                self.checkTag7
                            }
                            .width(24.px)
                            .float(.left)

                            Div(self.equipmentTags.checkTag7Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)

                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag7)
                        .class(.oneHalf)
                        /// checkTag8
                        Div{
                            Div{
                                self.checkTag8
                            }
                            .width(24.px)
                            .float(.left)

                            Div(self.equipmentTags.checkTag8Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)

                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag8)
                        .class(.oneHalf)
                        /// checkTag9
                        Div{
                            Div{
                                self.checkTag9
                            }
                            .width(24.px)
                            .float(.left)

                            Div(self.equipmentTags.checkTag9Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)

                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag9)
                        .class(.oneHalf)
                        /// checkTag10
                        Div{
                            Div{
                                self.checkTag10
                            }
                            .width(24.px)
                            .float(.left)

                            Div(self.equipmentTags.checkTag10Name)
                                .color(.white)
                                .class(.oneLineText)
                                .custom("width", "calc(100% - 24px)")
                                .float(.left)

                            Div().class(.clear)
                        }
                        .hidden(!self.equipmentTags.checkTag10)
                        .class(.oneHalf)
                        
                        Div().class(.clear)

                        // MARK: DIO AND RES)
                        Div{
                            Div("+ Agregar Diagnostico")
                                .class(Class(TCOrderViewClass.diagnosisAction))
                                .custom("width", "calc(100.0% - 23px)")
                                .textAlign(.center)
                                .class(.uibtnLarge)
                                .hidden(self.$diagnostic.map{ !$0.isEmpty })
                                .onClick {
                                    addToDom(ConfirmationView(
                                        type: .yesNo,
                                        title: "Agregar Diagnostico",
                                        message: "Que prococo la situación o problema actual.",
                                        comments: .required,
                                        callback: { isConfirmed, comment in
                                            
                                            loadingView.show()
                                            
                                            API.custOrderV1.addEquipmentDiagnostic(
                                                equipmentId: self.equipment.id,
                                                comment: comment
                                            ) { resp in
                                                    loadingView.hide()
                                                    
                                                    guard let resp else {
                                                        showError(.comunicationError, "No se pudo comunicar con el servir para obtener usuario")
                                                        return
                                                    }
                                                    
                                                    guard resp.status == .ok else {
                                                        showError(.generalError, resp.msg)
                                                        return
                                                    }
                                                    
                                                    self.diagnostic = comment
                                                    
                                                    self.equipment.diagnostic = comment
                                                    
                                                    var cc = 0
                                                    equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                                        if  eq.id  == self.equipment.id {
                                                            equipmentsCatch[self.orderView.order.id]![cc] = self.equipment
                                                        }
                                                        cc += 1
                                                    })
                                                    
                                                }
                                        })
                                    )
                                }
                            
                            Div("DIAGNOSTICO:")
                                .hidden(self.$diagnostic.map{ $0.isEmpty })
                                .color(.gray)
                            
                            Div(self.$diagnostic)
                                .hidden(self.$diagnostic.map{ $0.isEmpty })
                                .marginBottom(3.px)
                                .color(.gray)
                                .fontSize(18.px)
                                .float(.left)
                        }
                        .hidden(self.$editMode.map{$0})
                        
                        Div().marginBottom(3.px)
                        
                        Div{
                            
                            Div("+ Agregar Resolucion")
                                .class(Class(TCOrderViewClass.diagnosisAction))
                                .custom("width", "calc(100.0% - 23px)")
                                .textAlign(.center)
                                .class(.uibtnLarge)
                                .hidden(self.$resolution.map{ !$0.isEmpty })

                                .onClick {
                                    addToDom(ConfirmationView(
                                        type: .yesNo,
                                        title: "Agregar Resolucion",
                                        message: "Como fue resuelto o concluido",
                                        comments: .required,
                                        callback: { isConfirmed, comment in
                                            
                                            loadingView.show()
                                            
                                            API.custOrderV1.addEquipmentResolution(
                                                equipmentId: self.equipment.id,
                                                comment: comment) { resp in
                                                    loadingView.hide()
                                                    
                                                    guard let resp else {
                                                        showError(.comunicationError, "No se pudo comunicar con el servir para obtener usuario")
                                                        return
                                                    }
                                                    
                                                    guard resp.status == .ok else {
                                                        showError(.generalError, resp.msg)
                                                        return
                                                    }
                                                    
                                                    self.resolution = comment
                                                    
                                                    self.equipment.resolution = comment
                                                    
                                                    var cc = 0
                                                    equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                                        if  eq.id  == self.equipment.id {
                                                            equipmentsCatch[self.orderView.order.id]![cc] = self.equipment
                                                        }
                                                        cc += 1
                                                    })
                                                    
                                                }
                                        })
                                    )
                                }
                            
                            Div("RESOLUCIOM:")
                                .hidden(self.$resolution.map{ $0.isEmpty })
                                .marginBottom(3.px)
                                .color(.gray)
                            
                            Div(self.$resolution)
                                .hidden(self.$resolution.map{ $0.isEmpty })
                                .marginBottom(3.px)
                                .color(.gray)
                                .fontSize(18.px)
                                .float(.left)
                            
                        }
                        .hidden(self.$editMode.map{$0})
                        
                        Span("Diagnostico")
                            .hidden(self.$editMode.map{!$0})
                            .marginBottom(7.px)
                            .color(.yellowTC)
                        
                        self.diagnosticTextArea
                        
                        Span("Resolucion")
                            .hidden(self.$editMode.map{!$0})
                            .marginBottom(7.px)
                            .color(.yellowTC)
                        
                        self.resolutionTextArea
                        
                        
                    }
                    .class(Class(TCOrderViewClass.equipmentChecks))
                    .height(100.percent)
                    .width(60.percent)
                    .overflow(.auto)
                    .float(.left)
                    
                    /// Description
                    Div{

                        Div {

                            Label("Descripcion")
                            .color(.white)
                            
                            Div(self.$_descr)
                                .hidden(self.$editMode.map{$0})
                                .marginBottom(7.px)
                                .color(.goldenRod)
                                .fontSize(22.px)

                            Span("Descripcion")
                                .hidden(self.$editMode.map{!$0})
                                .marginBottom(7.px)
                                .color(.yellowTC)
                            
                            self.descr

                        }
                        .backgroundColor(.init(r: 29, g: 32, b: 30))
                        .class(.roundDarkBlue)
                        .height(98.percent)

                    }
                    .class(Class(TCOrderViewClass.equipmentDiagnosis))
                    .height(99.percent)
                    .width(40.percent)
                    .overflow(.auto)
                    .float(.left)
                }
                .class(Class(TCOrderViewClass.equipmentOverview))
                .custom("height", "calc(100% - 60px) !important")
                
                Div{
                    /*
                    /// Ready Toggle
                    Div{
                        Label("Preparado")
                            .color(.lightGray)
                            .fontSize(14.px)
                        
                        Div().class(.clear).marginTop(1.px)
                        
                        Div{
                            InputCheckbox().toggleRental(self.isReady, self.$isReadyDisabled){ isCheked in
                                ///Flag isReady as TRUE
                                if !isCheked {
                                    
                                    if custCatchHerk >= configStoreProcessing.restrictOrderClosing {
                                        
                                        loadingView.show()
                                        
                                        API.custOrderV1.equipmentReadyStatus(
                                            accountid: self.orderView.order.custAcct,
                                            orderid: self.orderView.order.id,
                                            orderFolio: self.orderView.order.folio,
                                            equipmentid: self.equipment.id,
                                            name: self.name,
                                            isReady: true
                                        ) { resp in
                                            
                                            loadingView.hide()
                                            
                                            guard let resp else {
                                                showError(.comunicationError, .serverConextionError)
                                                return
                                            }
                                            guard resp.status == .ok else{
                                                showError(.generalError, resp.msg)
                                                return
                                            }
                                            
                                            self.isReady.wrappedValue = true
                                            
                                            var cc = 0
                                            equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                                if eq.id  == self.equipment.id {
                                                    equipmentsCatch[self.orderView.order.id]![cc].workedBy = custCatchID
                                                }
                                                cc += 1
                                            })
                                            
                                            cc = 0
                                            self.orderView.equipments.forEach { eq in
                                                if eq.id  == self.equipment.id {
                                                    self.orderView.equipments[cc].workedBy = custCatchID
                                                }
                                                cc += 1
                                            }
                                            
                                        }
                                        
                                    }
                                    else{
                                        addToDom(
                                            ConfirmView(type: .yesNo, title: "Confirme", message: "Marcar como: PREPARADO", callback: { confirmed,_ in
                                            if confirmed {
                                                loadingView.show()
                                                API.custOrderV1.equipmentReadyStatus(
                                                    accountid: self.orderView.order.custAcct,
                                                    orderid: self.orderView.order.id,
                                                    orderFolio: self.orderView.order.folio,
                                                    equipmentid: self.equipment.id,
                                                    name: self.name,
                                                    isReady: true
                                                ){ resp in
                                                    
                                                    loadingView.hide()
                                                    
                                                    guard let resp = resp else {
                                                        showError(.comunicationError, .serverConextionError)
                                                        return
                                                    }
                                                    guard resp.status == .ok else{
                                                        showError(.generalError    , resp.msg)
                                                        return
                                                    }
                                                    
                                                    self.isReady.wrappedValue = true
                                                    
                                                    var cc = 0
                                                    equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                                        if eq.id  == self.equipment.id {
                                                            equipmentsCatch[self.orderView.order.id]![cc].workedBy = custCatchID
                                                        }
                                                        cc += 1
                                                    })
                                                    
                                                    cc = 0
                                                    self.orderView.equipments.forEach { eq in
                                                        if eq.id  == self.equipment.id {
                                                            self.orderView.rentals[cc].workedBy = custCatchID
                                                        }
                                                        cc += 1
                                                    }
                                                    
                                                    
                                                }
                                            }
                                        }))
                                    }
                                }
                                
                                /// Flag isReady as FALSE
                                else{
                                    /// Validad if user has permition to remove isReady flag
                                    if custCatchHerk >= configStoreProcessing.restrictOrderClosing {
                                        addToDom(ConfirmView(type: .yesNo, title: "Confirme", message: "Marcar como: NO preparado", callback: { confirmed, _ in
                                            if confirmed {
                                                loadingView.show()
                                                API.custOrderV1.equipmentReadyStatus(
                                                    accountid: self.orderView.order.custAcct,
                                                    orderid: self.orderView.order.id,
                                                    orderFolio: self.orderView.order.folio,
                                                    equipmentid: self.equipment.id,
                                                    name: self.name,
                                                    isReady: false
                                                ){ resp in
                                                    loadingView.hide()
                                                    
                                                    guard let resp = resp else {
                                                        showError(.comunicationError, .serverConextionError)
                                                        return
                                                    }
                                                    guard resp.status == .ok else{
                                                        showError(.generalError    , resp.msg)
                                                        return
                                                    }
                                                    
                                                    self.isReady.wrappedValue = false
                                                    
                                                    var cc = 0
                                                    rentalsCatch[self.orderView.order.id]?.forEach({ rental in
                                                        if rental.id  == self.equipment.id {
                                                            rentalsCatch[self.orderView.order.id]![cc].workedBy = nil
                                                        }
                                                        cc += 1
                                                    })
                                                    
                                                    cc = 0
                                                    self.orderView.rentals.forEach { rental in
                                                        if rental.id  == self.equipment.id {
                                                            self.orderView.rentals[cc].workedBy = nil
                                                        }
                                                        cc += 1
                                                    }
                                                }
                                            }
                                        }))
                                    }
                                    else{
                                        showAlert(.alerta, "No tiene permiso de  realizar esta accion, contatce a un \(getUsernameRoles(configStoreProcessing.restrictOrderClosing).description)")
                                    }
                                }
                                 
                            }
                        }
                        .align(.center)
                    }
                    .position(.relative)
                    .marginRight(7.px)
                    .marginLeft(7.px)
                    .float(.left)
                    .top(-7.px)
                    
                    /// PickUp Toggle
                    Div{
                        Label("Entregado")
                            .color(.lightGray)
                            .fontSize(14.px)
                        
                        Div().class(.clear).marginTop(1.px)
                        
                        Div{
                            InputCheckbox().toggleRental(self.isPicked, self.$pendingPickupDisabled){ isCheked in // self.pendingPickup = true
                                
                                ///Flag isReady as TRUE
                                if !isCheked {
                                    
                                    if custCatchHerk >= configStoreProcessing.restrictOrderClosing {
                                        
                                        loadingView.show()
                                        
                                        API.custOrderV1.equipmentPickedStatus(
                                            accountid: self.orderView.order.custAcct,
                                            orderid: self.orderView.order.id,
                                            orderFolio: self.orderView.order.folio,
                                            equipmentid: self.equipment.id,
                                            name: self.name,
                                            pickedUp: true
                                        ){ resp in
                                            
                                            loadingView.hide()
                                            
                                            guard let resp = resp else {
                                                showError(.comunicationError, .serverConextionError)
                                                return
                                            }
                                            
                                            guard resp.status == .ok else{
                                                showError( .generalError, resp.msg)
                                                return
                                            }
                                            
                                            guard let payload = resp.data else {
                                                showError( .unexpectedResult, .unexpenctedMissingPayload)
                                                return
                                            }
                                            
                                            self.isPicked.wrappedValue = true
                                            
                                            //self.orderView.accountView.loadOrders()
                                            self.orderView.order.pendingPickup = payload.pendingPickup
                                            orderCatch[self.orderView.order.id]?.pendingPickup = payload.pendingPickup
                                            
                                            var cc = 0
                                            equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                                if eq.id == self.equipment.id {
                                                    equipmentsCatch[self.orderView.order.id]![cc].deliveredBy = custCatchID
                                                }
                                                cc += 1
                                            })
                                            
                                            cc = 0
                                            self.orderView.equipments.forEach { eq in
                                                if eq.id  == self.equipment.id {
                                                    self.orderView.equipments[cc].deliveredBy = custCatchID
                                                }
                                                cc += 1
                                            }
                                            
                                            OrderCatchControler.shared.updateParameter(self.orderView.order.id, .pendingPickup(payload.pendingPickup))
                                            
                                            self.orderView.status = payload.status
                                            
                                            //OrderCatchControler.shared.updateParameter(self.orderView.order.id, .orderStatus(payload.status))
                                            
                                            
                                        }
                                    }
                                    else{
                                        addToDom(ConfirmView(type: .yesNo, title: "Confirme", message: "Marcar como: ENTREGADO", callback: { confirmed, _ in
                                            if confirmed {
                                                loadingView.show()
                                                API.custOrderV1.equipmentPickedStatus(
                                                    accountid: self.orderView.order.custAcct,
                                                    orderid: self.orderView.order.id,
                                                    orderFolio: self.orderView.order.folio,
                                                    equipmentid: self.equipment.id,
                                                    name: self.name,
                                                    pickedUp: true
                                                ) { resp in
                                                    
                                                    loadingView.hide()
                                                    
                                                    guard let resp = resp else {
                                                        showError(.comunicationError, .serverConextionError)
                                                        return
                                                    }
                                                    
                                                    guard resp.status == .ok else {
                                                        showError(.generalError, resp.msg)
                                                        return
                                                    }
                                                    
                                                    guard let payload = resp.data else {
                                                        showError( .unexpectedResult, .unexpenctedMissingPayload)
                                                        return
                                                    }
                                                    
                                                    //self.orderView.accountView.loadOrders()
                                                    self.orderView.order.pendingPickup = payload.pendingPickup
                                                    orderCatch[self.orderView.order.id]?.pendingPickup = payload.pendingPickup
                                                    self.orderView.status = payload.status
                                                    
                                                    self.isPicked.wrappedValue = true
                                                    
                                                    var cc = 0
                                                    equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                                        if eq.id  == self.equipment.id {
                                                            equipmentsCatch[self.orderView.order.id]![cc].deliveredBy = custCatchID
                                                        }
                                                        cc += 1
                                                    })
                                                    
                                                    cc = 0
                                                    self.orderView.rentals.forEach { eq in
                                                        if eq.id  == self.equipment.id {
                                                            self.orderView.equipments[cc].deliveredBy = custCatchID
                                                        }
                                                        cc += 1
                                                    }
                                                    
                                                    OrderCatchControler.shared.updateParameter(self.orderView.order.id, .pendingPickup(payload.pendingPickup))
                                                    
                                                }
                                            }
                                        }))
                                    }
                                }
                                /// Flag isReady as FALSE
                                else{
                                    /// Validad if user has permition to remove isReady flag
                                    if custCatchHerk >= configStoreProcessing.restrictOrderClosing {
                                        
                                        if self.orderView.equipments.contains(where: { $0.type == .assetItem }),
                                           CustFolioStatus.inactiveStatusList.contains(self.orderView.status) {
                                            showError(.generalError, "Una orden cerrada con activos no puede quedar pendiente de entrega.")
                                            return
                                        }
                                        addToDom(ConfirmView(type: .yesNo, title: "Confirme", message: "Marcar como: NO entregado", callback: { confirmed, _ in
                                            
                                            if confirmed {
                                                
                                                loadingView.show()
                                                
                                                API.custOrderV1.equipmentPickedStatus(
                                                    accountid: self.orderView.order.custAcct,
                                                    orderid: self.orderView.order.id,
                                                    orderFolio: self.orderView.order.folio,
                                                    equipmentid: self.equipment.id,
                                                    name: self.name,
                                                    pickedUp: false
                                                ) { resp in
                                                    loadingView.hide()
                                                    
                                                    guard let resp = resp else {
                                                        showError(.comunicationError, .serverConextionError)
                                                        return
                                                    }
                                                    guard resp.status == .ok else{
                                                        showError(.generalError, resp.msg)
                                                        return
                                                    }
                                                    
                                                    guard let payload = resp.data else {
                                                        showError( .unexpectedResult, .unexpenctedMissingPayload)
                                                        return
                                                    }
                                                    
                                                    self.isPicked.wrappedValue = false
                                                    
                                                    self.orderView.order.pendingPickup = payload.pendingPickup
                                                    //self.orderView.accountView.loadOrders()
                                                    orderCatch[self.orderView.order.id]?.pendingPickup = payload.pendingPickup
                                                    
                                                    var cc = 0
                                                    equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                                        if eq.id  == self.equipment.id {
                                                            equipmentsCatch[self.orderView.order.id]![cc].deliveredBy = nil
                                                        }
                                                        cc += 1
                                                    })
                                                    
                                                    cc = 0
                                                    self.orderView.equipments.forEach { eq in
                                                        if eq.id  == self.equipment.id {
                                                            self.orderView.equipments[cc].deliveredBy = nil
                                                        }
                                                        cc += 1
                                                    }
                                                    
                                                    OrderCatchControler.shared.updateParameter(self.orderView.order.id, .pendingPickup(payload.pendingPickup))
                                                    
                                                    self.orderView.status = payload.status
                                                    
                                                }
                                            }
                                        }))
                                    }
                                    else{
                                        showAlert(.alerta, "No tiene permiso de  realizar esta accion, contatce a un \(getUsernameRoles(configStoreProcessing.restrictOrderClosing).description)")
                                    }
                                }
                            }
                        }
                        .align(.center)
                        
                    }
                    .position(.relative)
                    .float(.left)
                    .top(-7.px)
                    */
                    Img()
                        .src("/skyline/media/cross.png")
                        .hidden(self.$editMode.map{!$0})
                        .marginRight(12.px)
                        .marginTop(7.px)
                        .cursor(.pointer)
                        .height(32.px)
                        .float(.right)
                        .onClick { img, event in
                            
                            self.editMode = false
                            
                            self._idTag1 = self.equipment.IDTag1
                            self._idTag2 = self.equipment.IDTag2
                            self._tag1 = self.equipment.tag1
                            self._tag2 = self.equipment.tag2
                            self._tag3 = self.equipment.tag3
                            self._tag4 = self.equipment.tag4
                            self._tag5 = self.equipment.tag5
                            self._tag6 = self.equipment.tag6
                            self._tag7 = self.equipment.tag7
                            self._tag8 = self.equipment.tag8
                            self._tag9 = self.equipment.tag9
                            self._tag10 = self.equipment.tag10
                            self._selectTag1 = self.equipment.selectTag1
                            self._selectTag2 = self.equipment.selectTag2
                            self._selectTag3 = self.equipment.selectTag3
                            self._selectTag4 = self.equipment.selectTag4
                            self._selectTag5 = self.equipment.selectTag5
                            self._selectTag6 = self.equipment.selectTag6
                            self._selectTag7 = self.equipment.selectTag7
                            self._selectTag8 = self.equipment.selectTag8
                            self._selectTag9 = self.equipment.selectTag9
                            self._selectTag10 = self.equipment.selectTag10
                            self._descr = self.equipment.tagDescr
                            self._checkTag1 = self.equipment.tagCheck1
                            self._checkTag2 = self.equipment.tagCheck2
                            self._checkTag3 = self.equipment.tagCheck3
                            self._checkTag4 = self.equipment.tagCheck4
                            self._checkTag5 = self.equipment.tagCheck5
                            self._checkTag6 = self.equipment.tagCheck6
                            self._checkTag7 = self.equipment.tagCheck7
                            self._checkTag8 = self.equipment.tagCheck8
                            self._checkTag9 = self.equipment.tagCheck9
                            self._checkTag10 = self.equipment.tagCheck10
                            self.diagnostic = self.equipment.diagnostic ?? ""
                            self.resolution = self.equipment.resolution ?? ""
                            
                        }
                        
                    Img()
                        .src(self.$editMode.map{ $0 ? "/skyline/media/diskette.png" : "/skyline/media/pencil.png"})
                        .marginRight(7.px)
                        .marginTop(7.px)
                        .cursor(.pointer)
                        .height(32.px)
                        .float(.right)
                        .onClick { img, event in
                            
                            /// Edit mode is on  qwill try to save
                            if self.editMode {
                                
                                var canSave = false
                                
                                if self._idTag1 != self.equipment.IDTag1 { canSave =  true }
                                if self._idTag2 != self.equipment.IDTag2 { canSave =  true }
                                if self._tag1 != self.equipment.tag1 { canSave =  true }
                                if self._tag2 != self.equipment.tag2 { canSave =  true }
                                if self._tag3 != self.equipment.tag3 { canSave =  true }
                                if self._tag4 != self.equipment.tag4 { canSave =  true }
                                if self._tag5 != self.equipment.tag5 { canSave =  true }
                                if self._tag6 != self.equipment.tag6 { canSave =  true }
                                if self._tag7 != self.equipment.tag7 { canSave =  true }
                                if self._tag8 != self.equipment.tag8 { canSave =  true }
                                if self._tag9 != self.equipment.tag9 { canSave =  true }
                                if self._tag10 != self.equipment.tag10 { canSave =  true }
                                if self._selectTag1 != self.equipment.selectTag1 { canSave =  true }
                                if self._selectTag2 != self.equipment.selectTag2 { canSave =  true }
                                if self._selectTag3 != self.equipment.selectTag3 { canSave =  true }
                                if self._selectTag4 != self.equipment.selectTag4 { canSave =  true }
                                if self._selectTag5 != self.equipment.selectTag5 { canSave =  true }
                                if self._selectTag6 != self.equipment.selectTag6 { canSave =  true }
                                if self._selectTag7 != self.equipment.selectTag7 { canSave =  true }
                                if self._selectTag8 != self.equipment.selectTag8 { canSave =  true }
                                if self._selectTag9 != self.equipment.selectTag9 { canSave =  true }
                                if self._selectTag10 != self.equipment.selectTag10 { canSave =  true }
                                if self._descr != self.equipment.tagDescr { canSave =  true }
                                if self._checkTag1 != self.equipment.tagCheck1 { canSave =  true }
                                if self._checkTag2 != self.equipment.tagCheck2 { canSave =  true }
                                if self._checkTag3 != self.equipment.tagCheck3 { canSave =  true }
                                if self._checkTag4 != self.equipment.tagCheck4 { canSave =  true }
                                if self._checkTag5 != self.equipment.tagCheck5 { canSave =  true }
                                if self._checkTag6 != self.equipment.tagCheck6 { canSave =  true }
                                if self._checkTag7 != self.equipment.tagCheck7 { canSave =  true }
                                if self._checkTag8 != self.equipment.tagCheck8 { canSave =  true }
                                if self._checkTag9 != self.equipment.tagCheck9 { canSave =  true }
                                if self._checkTag10 != self.equipment.tagCheck10 { canSave =  true }
                                if self.diagnostic != self.equipment.diagnostic { canSave = true }
                                if self.resolution != self.equipment.resolution { canSave = true }
                                
                                guard canSave else {
                                    self.editMode = false
                                    return
                                }
                                
                                if self.equipment.type == .equipment, let field = self.equipmentTags.missingRequiredField(
                                    identifier: self._idTag1,
                                    tags: [self._tag1, self._tag2,
                                           self._tag3,
                                           self._tag4, self._tag5, self._tag6, self._tag7, self._tag8, self._tag9, self._tag10],
                                    choices: [self._selectTag1, self._selectTag2, self._selectTag3, self._selectTag4, self._selectTag5,
                                              self._selectTag6, self._selectTag7, self._selectTag8, self._selectTag9, self._selectTag10]
                                ) {
                                    showError(.requiredField, .requierdValid(field))
                                    return
                                }
                                loadingView.show()

                                var _diagnostic: String? = nil
                                
                                if !self.diagnostic.isEmpty {
                                    _diagnostic = self.diagnostic
                                }
                                
                                var _resolution: String? = nil
                                
                                if !self.resolution.isEmpty {
                                    _resolution = self.resolution
                                }
                                
                                API.custOrderV1.saveFolioObjectDetail(
                                    id: self.equipment.id,
                                    IDTag1: self._idTag1,
                                    IDTag2: self._idTag2,
                                    tag1: self._tag1,
                                    tag2: self._tag2,
                                    tag3: self._tag3,
                                    tag4: self._tag4,
                                    tag5: self._tag5,
                                    tag6: self._tag6,
                                    tag7: self._tag7,
                                    tag8: self._tag8,
                                    tag9: self._tag9,
                                    tag10: self._tag10,
                                    selectTag1: self._selectTag1,
                                    selectTag2: self._selectTag2,
                                    selectTag3: self._selectTag3,
                                    selectTag4: self._selectTag4,
                                    selectTag5: self._selectTag5,
                                    selectTag6: self._selectTag6,
                                    selectTag7: self._selectTag7,
                                    selectTag8: self._selectTag8,
                                    selectTag9: self._selectTag9,
                                    selectTag10: self._selectTag10,
                                    tagCheck1: self._checkTag1,
                                    tagCheck2: self._checkTag2,
                                    tagCheck3: self._checkTag3,
                                    tagCheck4: self._checkTag4,
                                    tagCheck5: self._checkTag5,
                                    tagCheck6: self._checkTag6,
                                    tagCheck7: self._checkTag7,
                                    tagCheck8: self._checkTag8,
                                    tagCheck9: self._checkTag9,
                                    tagCheck10: self._checkTag10,
                                    diagnostic: _diagnostic,
                                    resolution: _resolution,
                                    tagDescr: self._descr
                                ) { resp in
                                    
                                    loadingView.hide()
                                    
                                    guard let resp else {
                                        showError(.comunicationError, .serverConextionError)
                                        return
                                    }
                                    
                                    guard resp.status == .ok else {
                                        showError(.generalError, resp.msg)
                                        return
                                    }
                                    
                                    self.equipment.IDTag1 = self._idTag1
                                    self.equipment.IDTag2 = self._idTag2
                                    self.equipment.tag1 = self._tag1
                                    self.equipment.tag2 = self._tag2
                                    self.equipment.tag3 = self._tag3
                                    self.equipment.tag4 = self._tag4
                                    self.equipment.tag5 = self._tag5
                                    self.equipment.tag6 = self._tag6
                                    self.equipment.tag7 = self._tag7
                                    self.equipment.tag8 = self._tag8
                                    self.equipment.tag9 = self._tag9
                                    self.equipment.tag10 = self._tag10
                                    self.equipment.selectTag1 = self._selectTag1
                                    self.equipment.selectTag2 = self._selectTag2
                                    self.equipment.selectTag3 = self._selectTag3
                                    self.equipment.selectTag4 = self._selectTag4
                                    self.equipment.selectTag5 = self._selectTag5
                                    self.equipment.selectTag6 = self._selectTag6
                                    self.equipment.selectTag7 = self._selectTag7
                                    self.equipment.selectTag8 = self._selectTag8
                                    self.equipment.selectTag9 = self._selectTag9
                                    self.equipment.selectTag10 = self._selectTag10
                                    self.equipment.tagDescr = self._descr
                                    self.equipment.tagCheck1 = self._checkTag1
                                    self.equipment.tagCheck2 = self._checkTag2
                                    self.equipment.tagCheck3 = self._checkTag3
                                    self.equipment.tagCheck4 = self._checkTag4
                                    self.equipment.tagCheck5 = self._checkTag5
                                    self.equipment.tagCheck6 = self._checkTag6
                                    self.equipment.tagCheck7 = self._checkTag7
                                    self.equipment.tagCheck8 = self._checkTag8
                                    self.equipment.tagCheck9 = self._checkTag9
                                    self.equipment.tagCheck10 = self._checkTag10
                                    self.equipment.diagnostic = _diagnostic
                                    self.equipment.resolution = _resolution
                                    
                                    var cc = 0
                                    equipmentsCatch[self.orderView.order.id]?.forEach({ eq in
                                        if  eq.id  == self.equipment.id {
                                            equipmentsCatch[self.orderView.order.id]![cc] = self.equipment
                                        }
                                        cc += 1
                                    })
                                    
                                    self.editMode = false

                                }
                                
                                return
                            }
                            
                            self.editMode = true
                        }
                    
                    Div{
                        Div{
                            ///  Pendiente consumible
                            Div{
                                Img()
                                    .src("/skyline/media/icon_delegate.png")
                                    .marginRight(7.px)
                                    .marginLeft(12.px)
                                    .marginTop(7.px)
                                    .height(24.px)
                                  
                                if custCatchAccountType != .entrepreneur {

                                    Div{
                                        Div("Pendiente")
                                        Div("Insumo")
                                    }
                                    .textAlign(.center)
                                    .marginRight(7.px)
                                    .fontSize(16.px)
                                    .float(.right)
                                    
                                }
                            }
                            .marginRight(12.px)
                            .hidden(self.$equipmentStatus.map{ $0 != .onwork })
                            .class(.uibtn)
                            .float(.right)
                            .onClick { _ in
                                
                                addToDom(SendToPendingConsumable(
                                    orderId: self.orderView.order.id,
                                    equipmentId: self.equipment.id,
                                    lastCommunicationMethod: self.orderView.lastCommunicationMethod,
                                    callback: { newDate, manager in
                                        
                                        self.orderView.dueDate = newDate
                                        
                                        self.pendingSpareEvent = manager.id
                                        
                                        self.equipment.pendingSpare = manager
                                        
                                        self.equipmentStatus = .pendingConsumable
                                     
                                        OrderCatchControler.shared.updateParameter(self.orderView.order.id, .orderStatus(.pendingSpare))
                                        
                                        var equipments: [CustOrderLoadFolioEquipments] = []
                                        
                                        equipmentsCatch[self.orderView.order.id]?.forEach { equipment in
                                         
                                            if equipment.id == self.equipment.id {
                                                var updatedEquipment = equipment
                                                updatedEquipment.pendingSpareEvent = manager.id
                                                updatedEquipment.pendingSpare = manager
                                                updatedEquipment.status = .pendingConsumable
                                                equipments.append(updatedEquipment)
                                            }
                                            else {
                                                equipments.append(equipment)
                                            }
                                        }
                                        
                                        equipmentsCatch[self.orderView.order.id] = equipments
                                        
                                    }
                                ))
                                
                            }
                        
                            ///  Confirm Purchase
                            Div{
                                Img()
                                    .src("/skyline/media/checkmark2.png")
                                    .marginRight(7.px)
                                    .marginLeft(12.px)
                                    .marginTop(7.px)
                                    .height(24.px)
                                
                                Div{
                                    Div("Confirmar")
                                    Div("Compra")
                                }
                                .textAlign(.center)
                                .marginRight(7.px)
                                .fontSize(16.px)
                                .float(.right)
                            }
                            .hidden(self.$equipmentStatus.map{ $0 != .pendingConsumable })
                            .marginRight(12.px)
                            .class(.uibtn)
                            .float(.right)
                            .onClick { _ in
                                
                                guard let maneger = self.equipment.pendingSpare else {
                                    showError(.unexpectedResult, "No se localizo id de la peticion, refresque. Si el error continua contacte a Soporte TC")
                                    return
                                }
                                
                                let view = ContinueFromPendingConsumable(
                                    orderId: self.orderView.order.id,
                                    equipmentId: self.equipment.id,
                                    maneger: maneger,
                                    lastCommunicationMethod: self.orderView.lastCommunicationMethod
                                ) { status in
                                    self.pendingSpareEvent = nil
                                    self.equipmentStatus = .onwork
                                    
                                   var equipments: [CustOrderLoadFolioEquipments] = []
                                   
                                   equipmentsCatch[self.orderView.order.id]?.forEach { equipment in
                                    
                                       if equipment.id == self.equipment.id {
                                           var updatedEquipment = equipment
                                           updatedEquipment.pendingSpareEvent = nil
                                           updatedEquipment.status = .onwork
                                           equipments.append(updatedEquipment)
                                       }
                                       else {
                                           equipments.append(equipment)
                                       }
                                   }
                                   
                                   equipmentsCatch[self.orderView.order.id] = equipments
                                   
                                    
                                    if self.status.wrappedValue != status {
                                       
                                        self.status.wrappedValue = status
                                        
                                        OrderCatchControler.shared.updateParameter(self.orderView.order.id, .orderStatus(status))
                                        
                                    }
                                    
                                    
                                }
                                
                                addToDom(view)
                            }
                            
                            ///  Cancel Purchase
                            Div{
                                Img()
                                    .src("/skyline/media/cross.png")
                                    .marginRight(7.px)
                                    .marginLeft(12.px)
                                    .marginTop(7.px)
                                    .height(24.px)
                                
                                Div{
                                    Div("Cancelar")
                                    Div("Compra")
                                }
                                .textAlign(.center)
                                .marginRight(7.px)
                                .fontSize(16.px)
                                .float(.right)
                            }
                            .hidden(self.$equipmentStatus.map{ $0 != .pendingConsumable })
                            .marginRight(7.px)
                            .class(.uibtn)
                            .float(.right)
                            .onClick { _ in
                                self.deletePurchase()
                            }
                        }
                        .hidden(self.$editMode.map{$0})
                    }
                    .hidden(self.status.map{ ![
                        CustFolioStatus.active,
                        CustFolioStatus.pendingSpare,
                        CustFolioStatus.sideStatus
                    ].contains($0) })
                    .float(.right)
                    
                    Div{
                        
                        Div{
                            Img()
                                .src("/skyline/media/bar_qr_white.png")
                                .marginLeft(7.px)
                                .marginTop(9.px)
                                .height(20.px)
                        }
                        .float(.left)
                        Div{
                            Div().height(5.px)
                            Span(self.$warrantyCard.map{ $0 ?? "Tarjeta Servicio" })
                            
                        }
                        .float(.left)

                        Div().clear(.both)
                        
                    }
                    .height(38.px)
                    .class(.uibtn)
                    .float(.right)
                    .hidden(self.$warrantyCard.map{ $0 != nil })
                    .onClick {
                        self.addwarrantyCard()
                    }

                    Div {
                        Span(self.$warrantyCard.map{ $0 ?? "" })
                    }
                    .hidden(self.$warrantyCard.map{ $0 == nil })
                    .height(38.px)
                    .class(.uibtn)
                    .float(.right)
                    

                }
                .class(Class(TCOrderViewClass.equipmentWorkflow))
                .backgroundColor(r: 35, g: 39, b: 47)
                .borderRadius(12.px)
                .padding(all: 3.px)
                .marginLeft(7.px)
                .custom("height", "55px !important")
                
            }
            .class(Class(TCOrderViewClass.equipmentDetails))
            .height(100.percent)
            .width(65.percent)
            .overflow(.auto)
            .float(.left)
            
        }
        
        override func buildUI() {
            super.buildUI()

            self.class(Class(TCOrderViewClass.equipment))

            height(100.percent)
            width(100.percent)
            
            self.$editMode.listen {
                self.isDisabled = !$0
            }
            
            self.isReady.listen {
                if $0 {
                    self.pendingPickupDisabled = false
                }
                else {
                    self.pendingPickupDisabled = true
                }
            }
            
            self.isPicked.listen {
                if !$0 {
                    self.isReadyDisabled = false
                }
                else {
                    self.isReadyDisabled = true
                }
            }
            
            self.status.listen {
                
                if !self.unWorkableStatus.contains($0) {
                    /// cheke if it has been prepared
                    if let _ = self.equipment.workedBy {
                        
                        if custCatchHerk < configStoreProcessing.restrictOrderClosing {
                            self.isReadyDisabled = true
                        }
                        else{
                            self.isReadyDisabled = false
                        }
                        
                        if let _ = self.equipment.deliveredBy {
                            if custCatchHerk < configStoreProcessing.restrictOrderClosing {
                                self.pendingPickupDisabled = true
                            }
                            else{
                                self.pendingPickupDisabled = false
                            }
                        }
                    }
                    else {
                        
                        if $0 == .active {
                            self.equipmentStatus = .onwork
                        }
                        
                        self.isReadyDisabled = false
                        self.pendingPickupDisabled = true
                    }
                }
                
            }
            
            _idTag1 = equipment.IDTag1
            
            _idTag2 = equipment.IDTag2
            
            _tag1 = equipment.tag1
            
            _tag2 = equipment.tag2
            
            _tag3 = equipment.tag3
            
            _tag4 = equipment.tag4
            
            _tag5 = equipment.tag5
            
            _tag6 = equipment.tag6
            _tag7 = equipment.tag7
            _tag8 = equipment.tag8
            _tag9 = equipment.tag9
            _tag10 = equipment.tag10
            _selectTag1 = equipment.selectTag1
            _selectTag2 = equipment.selectTag2
            _selectTag3 = equipment.selectTag3
            _selectTag4 = equipment.selectTag4
            _selectTag5 = equipment.selectTag5
            _selectTag6 = equipment.selectTag6
            _selectTag7 = equipment.selectTag7
            _selectTag8 = equipment.selectTag8
            _selectTag9 = equipment.selectTag9
            _selectTag10 = equipment.selectTag10
            
            _descr = equipment.tagDescr
            
            _checkTag1 = equipment.tagCheck1
            
            _checkTag2 = equipment.tagCheck2
            
            _checkTag3 = equipment.tagCheck3
            
            _checkTag4 = equipment.tagCheck4
            
            _checkTag5 = equipment.tagCheck5
            
            _checkTag6 = equipment.tagCheck6
            _checkTag7 = equipment.tagCheck7
            _checkTag8 = equipment.tagCheck8
            _checkTag9 = equipment.tagCheck9
            _checkTag10 = equipment.tagCheck10
            
            diagnostic = equipment.diagnostic ?? ""
            
            resolution = equipment.resolution ?? ""

            warrantyCard = equipment.warrantyCard
            
            equipmentStatus = equipment.status
            
            self.workedBy = self.equipment.workedBy
            self.deliveredBy = self.equipment.deliveredBy
            
            /// cheke if it has been prepared
            if let workedBy = self.equipment.workedBy {
                self.workedBy = workedBy
                self.isReady.wrappedValue = true
                if custCatchHerk < configStoreProcessing.restrictOrderClosing {
                    self.isReadyDisabled = true
                }
            }
            else {
                self.isReady.wrappedValue = false
            }
            
            if let deliveredBy = self.equipment.deliveredBy {
                self.deliveredBy = deliveredBy
                self.isPicked.wrappedValue = true
                if custCatchHerk < configStoreProcessing.restrictOrderClosing {
                    self.pendingPickupDisabled = true
                }
            }
            else {
                self.isPicked.wrappedValue = false
            }
            
            if unWorkableStatus.contains(self.status.wrappedValue) {
                self.isReadyDisabled = true
                if self.isPicked.wrappedValue {
                    self.pendingPickupDisabled = true
                }
            }
            
            var nameCount = 0
            
            if !_tag1.isEmpty {
                name = _tag1
                nameCount += 1
            }
            
            if !_tag2.isEmpty {
                name += " \(_tag2)"
                nameCount += 1
            }
            if !_tag3.isEmpty && nameCount < 2 {
                name += " \(_tag3)"
                nameCount += 1
            }
            if !_tag4.isEmpty && nameCount < 2 {
                name += " \(_tag4)"
            }
            
        }
        
        func addwarrantyCard() {

            let view = AddWarrantyCard(
                loadType: .order(
                    orderId: self.orderView.order.id,
                    equipmentId: self.equipment.id
                )
            ) { cardCode in
            
                self.warrantyCard = cardCode

                var warrantyCards = self.orderView.order.warrantyCards
                if !warrantyCards.contains(cardCode) {
                    warrantyCards.append(cardCode)
                }

                self.orderView.order.warrantyCards = warrantyCards
                
                OrderCatchControler.shared.updateParameter(
                    self.orderView.order.id,
                    .warrantyCards(warrantyCards)
                )
            }
            
            addToDom(view)
            
        }

        func deletePurchase() {

            addToDom(ConfirmView(
                type: .yesNo,
                title: "Eliminar Compra",
                message: "Confirme que no se comprara insumo/refaccion.",
                requiersComment: true,
                callback: { isConfirmed, comment in
                    
                    guard let managerId = self.pendingSpareEvent else {
                        showError(.unexpectedResult, "No se localizo id de la peticion, refresque. Si el error continua contacte a Soporte TC")
                        return
                    }
                    
                    loadingView.show()
                    
                    API.custOrderV1.pendingConsumableContinue(
                        hasPurchase: false,
                        orderId: self.orderView.order.id,
                        equipmentId: self.equipment.id,
                        managerId: managerId,
                        vendorId: nil,
                        documentId: nil,
                        documentFolio: "",
                        comment: comment,
                        sendComm: false,
                        lastCommunicationMethod: self.orderView.lastCommunicationMethod
                    ) { resp in
                        
                        loadingView.hide()
                        
                        guard let resp else {
                            showError(.comunicationError, .unexpenctedMissingPayload)
                            return
                        }
                        
                        guard resp.status == .ok else {
                            showError(.generalError, resp.msg)
                            return
                        }
                        
                        guard let payload = resp.data else {
                            showError(.unexpectedResult, .unexpenctedMissingPayload)
                            return
                        }
                        
                        self.pendingSpareEvent = nil
                        
                        self.equipmentStatus = .onwork
                        
                        if self.status.wrappedValue != payload.orderStatus {
                            
                            self.status.wrappedValue = payload.orderStatus
                            
                            orderCatch[self.orderView.order.id]?.status = payload.orderStatus
                            
                            OrderCatchControler.shared.updateParameter(self.orderView.order.id, .orderStatus(payload.orderStatus))
                            
                        }
                        
                        var equipments: [CustOrderLoadFolioEquipments] = []
                        
                        equipmentsCatch[self.orderView.order.id]?.forEach { equipment in
                        
                            if equipment.id == self.equipment.id {
                                var updatedEquipment = equipment
                                updatedEquipment.pendingSpareEvent = nil
                                updatedEquipment.status = .onwork
                                equipments.append(updatedEquipment)
                            }
                            else {
                                equipments.append(equipment)
                            }
                        }
                        
                        equipmentsCatch[self.orderView.order.id] = equipments
                        
                    }
                    
                }
            ))
        }

        override func didRemoveFromDOM() {
            super.didRemoveFromDOM()
            $editMode.removeAllListeners()
            $isDisabled.removeAllListeners()
            $isReadyDisabled.removeAllListeners()
            $pendingPickupDisabled.removeAllListeners()
            $descriptionIsHidden.removeAllListeners()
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
            $diagnostic.removeAllListeners()
            $resolution.removeAllListeners()
            $equipmentStatus.removeAllListeners()
        }
    }
}

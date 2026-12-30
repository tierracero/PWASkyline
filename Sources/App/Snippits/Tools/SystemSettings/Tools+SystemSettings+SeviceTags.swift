//
//  Tools+SystemSettings+SeviceTags.swift
//  
//
//  Created by Victor Cantu on 9/9/23.
//

import Foundation
import TCFundamentals
import TCFireSignal
import Web
import DOM


extension ToolsView.SystemSettings {
    
    final class SeviceTags: Div {
        nonisolated override class var name: String { "div" }

        private var settings: CustComponents.GetConfigsResponse
        private var busy = false
        private var canChangeCategory: Bool {
            settings.canChangeSystemCategory == true || WebApp.shared.window.location.hostname == "localhost"
        }
        private var panel = Div()
        @State private var selectedItems: [String] = []

        init(settings: CustComponents.GetConfigsResponse) {
            self.settings = settings
        }

        required init() { fatalError("Use init(settings:)") }

        override func buildUI() {
            super.buildUI()
            displaySettings()
        }

        private func clearPanel() {
            panel.remove()
            panel = Div().padding(all: 12.px).color(.white)
            selectedItems = []
            appendChild(panel)
        }

        private func displaySettings() {
            clearPanel()
            
            if !settings.systemConfigured {
                panel.appendChild(H1("Etiquetas de servicio"))
                showSetup(.classic)
                return
            }
            
            let mode = settings.systemCategories

            panel.appendChild(Div {

                H1(mode.description).color(.darkGoldenRod)
                .float(.right)

                H1("Etiquetas de servicio")

            })

            if canChangeCategory {
                panel.appendChild(Button("Cambiar categoría").class(.uibtnLargeOrange).onClick { [weak self] in
                    guard let self, !self.busy else { return }
                    self.clearPanel()
                    self.showSetup(mode)
                })
            } else {
                panel.appendChild(Div("Categoría fija"))
            }

            if mode == .classic {
                panel.appendChild(Div("El modo clásico conserva las etiquetas actuales y no tiene subcategorías."))
                return
            }

            let subcategoryGrid = Div()
                .display(.grid)
                .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
                .custom("gap", "7px")
            panel.appendChild(subcategoryGrid)

            for item in mode.subcategories {

                guard let record = settings.subcategoryConfigs[item.rawValue] else { continue }

                //let row = Div().padding(all: 12.px).marginBottom(7.px)

                @State var isActive = record.active

                $isActive.listen {
                    if !$0 {
                        API.custAPIV1.suspendSystemSubcategory(configId: record.configId, callback: self.didWrite)
                    }
                    else {
                        API.custAPIV1.activateSystemSubcategory(configId: record.configId, callback: self.didWrite)
                    }
                }

                let row = Div {

                    Div {
                        self.subcategoryIcon(item)
                        H2(item.description)
                            .custom("flex", "1")
                            .custom("min-width", "0")
                            .custom("overflow-wrap", "anywhere")

                        Div {
                            InputCheckbox().toggle($isActive)
                        }
                        .custom("flex-shrink", "0")
                        .onClick { _, event in
                            event.stopPropagation()
                        }
                    }
                    .display(.flex)
                    .alignItems(.center)
                    .custom("gap", "10px")
                    .cursor(.pointer)
                    .onClick { [weak self] in
                        self?.edit(item, record.tags)
                    }


                }
                .padding(all: 12.px)
                .backgroundColor(.init(r: 37, g: 44, b: 59))
                
                subcategoryGrid.appendChild(row)
            }
        }

        private func showSetup(_ mode: SystemCategories) {
            
            let select = Select(mode.rawValue)
            .class(.textFiledBlackDark)
            .width(95.percent)
            .fontSize(24.px)
            .height(32.px)
            
            for category in SystemCategories.allCases {
                select.appendChild(Option(category.description).value(category.rawValue).selected(category == mode))
            }

            select.onChange { [weak self] _, field in
                guard let self, !self.busy, let next = SystemCategories(rawValue: field.value) else { return }
                self.clearPanel()
                self.panel.appendChild(H1("Etiquetas de servicio"))
                self.showSetup(next)
            }

            panel.appendChild(Div{

                Div{
                    H2("Categoría del sistema")
                }
                .width(50.percent)

                Div{
                    select
                }
                .width(50.percent)
            }
            .display(.flex)
            .alignItems(.center))

            if canChangeCategory {
                panel.appendChild(Div("Puedes volver a cambiar la categoría."))
                if settings.systemConfigured {
                    panel.appendChild(Button("Volver sin cambiar").class(.uibtnLarge).onClick { [weak self] in
                        guard let self, !self.busy else { return }
                        self.displaySettings()
                    })
                    if mode == settings.systemCategories { return }
                    panel.appendChild(Div("Si ya configuraste esta categoría, se recuperarán sus etiquetas y estados. La selección solo se aplica a subcategorías nuevas."))
                }
            } else {
                panel.appendChild(Div("La categoría no se puede cambiar después de guardarla."))
            }
            
            if mode == .classic {
                panel.appendChild(Div("Clásico conserva las etiquetas actuales sin crear subcategorías."))
            } else {
                panel.appendChild(Div("Selecciona las subcategorías activas. Las demás quedarán suspendidas."))
                selectedItems = mode.subcategories.filter { $0.rawValue == "other" }.map { $0.rawValue }

                let tiles = Div()
                    .display(.grid)
                    .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
                    .custom("gap", "10px")
                    .marginTop(10.px)
                    .marginBottom(12.px)

                for item in mode.subcategories {
                    tiles.appendChild(subcategoryButton(item))
                }
                panel.appendChild(tiles)
            }
            panel.appendChild(Div {
                Button("Confirmar categoría").class(.uibtnLargeOrange).onClick { [weak self] in
                    self?.confirmCategorie(mode)
                }
            }.align(.right))
        }

        private func subcategoryIcon(_ item: any SystemSubcategory) -> Img {
            Img()
                .src("/skyline/SystemSubcategoryIcons/\(item.icon)")
                .attribute("alt", "")
                .width(48.px)
                .height(48.px)
                .custom("object-fit", "contain")
                .custom("filter", "brightness(0) invert(1)")
                .custom("flex-shrink", "0")
        }

        private func subcategoryButton(_ item: any SystemSubcategory) -> Button {
            let key = item.rawValue
            let required = key == "other"

            let tile = Button {
                self.subcategoryIcon(item)

                Span(item.description)
                    .fontSize(14.px)
                    .custom("line-height", "1.15")
                    .custom("white-space", "normal")
                    .custom("overflow-wrap", "anywhere")
            }
            .attribute("type", "button")
            .attribute("aria-pressed", selectedItems.contains(key) ? "true" : "false")
            .disabled(required)
            .display(.flex)
            .flexDirection(.column)
            .alignItems(.center)
            .justifyContent(.center)
            .custom("gap", "8px")
            .custom("box-sizing", "border-box")
            .width(100.percent)
            .custom("min-height", "120px")
            .padding(all: 8.px)
            .custom("border", "2px solid transparent")
            .borderColor(self.$selectedItems.map {
                $0.contains(key) ? .init(r: 82, g: 184, b: 236) : .init(r: 102, g: 112, b: 133)
            })
            .backgroundColor(self.$selectedItems.map {
                $0.contains(key) ? .init(r: 33, g: 70, b: 92) : .init(r: 37, g: 44, b: 59)
            })
            .color(.white)
            .custom("border-radius", "10px")
            .textAlign(.center)
            .cursor(required ? .default : .pointer)

            tile.onClick { [weak self, weak tile] in
                guard let self, !self.busy, !required else { return }
                if self.selectedItems.contains(key) {
                    self.selectedItems = self.selectedItems.filter { $0 != key }
                } else {
                    self.selectedItems = self.selectedItems + [key]
                }
                tile?.attribute("aria-pressed", self.selectedItems.contains(key) ? "true" : "false")
            }
            return tile
        }

        private func confirmCategorie(_ mode: SystemCategories) {
            guard !busy else { return }
            let keys = mode.subcategories.map { $0.rawValue }.filter {
                $0 == "other" || selectedItems.contains($0)
            }
            let confirmation = ConfirmationView(
                type: .yesNo,
                title: canChangeCategory ? "¿Usar la categoría \(mode.description)?" : "¿Fijar la categoría \(mode.description)?",
                message: canChangeCategory ? "Puedes volver a cambiar la categoría." : "Esta elección es permanente."
            ) { [weak self] isConfirmed, _ in
                guard isConfirmed, let self, self.beginWrite() else { return }
                API.custAPIV1.saveSystemCategorie(systemCategorie: mode, subcatagories: keys, callback: self.didLoad)
            }
            addToDom(confirmation, presentation: .glass)
        }

        private func edit(_ item: any SystemSubcategory, _ tags: ConfigServiceTags) {
            guard !busy else { return }

            clearPanel()

            panel.appendChild(ServiceTagEditor(
                item: item,
                configServiceTags: tags,
                onCancel: { [weak self] in
                    guard let self, !self.busy else { return }
                    self.displaySettings()
                }
            ) { [weak self] updated in

                guard let self, self.beginWrite() else { return }

                API.custAPIV1.saveSystemSubcategory(
                    config: self.settings.systemCategories,
                    subcategory: item.rawValue,
                    tags: updated,
                    callback: self.didWrite
                    )
            })
        }

        private func confirmReset(_ label: String, _ id: UUID) {
            guard !busy else { return }
            let confirmation = ConfirmationView(
                type: .yesNo,
                title: "¿Restablecer y suspender \(label)?",
                message: "Se perderán las etiquetas personalizadas. Podrás volver a activar la subcategoría con sus valores originales."
            ) { [weak self] isConfirmed, _ in
                guard isConfirmed, let self, self.beginWrite() else { return }
                API.custAPIV1.removeSystemSubcategory(configId: id, callback: self.didWrite)
            }
            addToDom(confirmation, presentation: .glass)
        }

        private func beginWrite() -> Bool {
            guard !busy else { return false }
            busy = true
            loadingView.show()
            return true
        }

        private func didWrite(_ response: APIResponse?) {
            guard response?.status == .ok else {
                busy = false
                loadingView.hide()
                showError(.generalError, response?.msg ?? "No se pudo confirmar el cambio.")
                return
            }
            CatchControler.shared.clearServiceOrderSettings()
            API.custAPIV1.getConfigs(callback: didLoad)
        }

        private func didLoad(_ response: APIResponseGeneric<CustComponents.GetConfigsResponse>?) {
            busy = false
            loadingView.hide()
            guard response?.status == .ok, let confirmed = response?.data else {
                clearPanel()
                panel.appendChild(Div(response?.msg ?? "No se pudo confirmar la configuración."))
                panel.appendChild(Button("Volver a cargar").class(.uibtnLarge).onClick { [weak self] in
                    guard let self, self.beginWrite() else { return }
                    API.custAPIV1.getConfigs(callback: self.didLoad)
                })
                return
            }
            configServiceTags = confirmed.configServiceTags
            CatchControler.shared.cacheServiceOrderSettings(
                category: confirmed.systemCategories,
                records: confirmed.subcategoryConfigs
            )
            settings = confirmed
            displaySettings()
            if confirmed.systemConfigured { showSuccess(.operacionExitosa, "Configuración actualizada") }
        }
    }

    final class ServiceTagEditor: Div {
        
        nonisolated override class var name: String { "div" }
        
        var item: any SystemSubcategory

        /// object, helth, food, delivery, service, product
        @State var typeOfServiceObject: ConfigTypeOfServiceObject

        /// IMEI or Serial Number
        @State var idTagName: String
        /// Description of text
        @State var idTagDescr: String
        /// Example text for tag
        @State var idTagPlaceholder: String

        /// Secondery ID tag
        @State var secondIDTagRequiered: Bool
        /// Poliza de garantia
        @State var secondIDTagName: String
        /// Description of text
        @State var secondIDTagDescr: String
        /// Example text for tag
        @State var secondIDTagPlaceholder: String

        /// Use special interface  for  tag1 (brand)  and tag2 (model) input
        @State var selectBrandModelMode: String
        private let onCancel: () -> Void
        private let onSave: (ConfigServiceTags) -> Void

        @State var tag1: Bool
        @State var tag1Name: String
        @State var tag1Placeholder: String

        @State var tag2: Bool
        @State var tag2Name: String
        @State var tag2Placeholder: String


        @State var tag4: Bool
        @State var tag4Name: String
        @State var tag4Placeholder: String

        @State var tag5: Bool
        @State var tag5Name: String
        @State var tag5Placeholder: String

        @State var tag6: Bool
        @State var tag6Name: String
        @State var tag6Placeholder: String

        @State var tag7: Bool
        @State var tag7Name: String
        @State var tag7Placeholder: String
        
        @State var tag8: Bool
        @State var tag8Name: String
        @State var tag8Placeholder: String
        
        @State var tag9: Bool
        @State var tag9Name: String
        @State var tag9Placeholder: String

        @State var tag10: Bool
        @State var tag10Name: String
        @State var tag10Placeholder: String

        @State var checkTag1: Bool
        @State var checkTag1Name: String

        @State var checkTag2: Bool
        @State var checkTag2Name: String

        @State var checkTag3: Bool
        @State var checkTag3Name: String

        @State var checkTag4: Bool
        @State var checkTag4Name: String

        @State var checkTag5: Bool
        @State var checkTag5Name: String

        @State var checkTag6: Bool
        @State var checkTag6Name: String

        @State var checkTag7: Bool
        @State var checkTag7Name: String

        @State var checkTag8: Bool
        @State var checkTag8Name: String

        @State var checkTag9: Bool
        @State var checkTag9Name: String

        @State var checkTag10: Bool
        @State var checkTag10Name: String

        let evidenceIn1: ServiceEvidenceSlotEditor

        let evidenceIn2: ServiceEvidenceSlotEditor
        
        let evidenceIn3: ServiceEvidenceSlotEditor
        
        let evidenceIn4: ServiceEvidenceSlotEditor
        
        let evidenceIn5: ServiceEvidenceSlotEditor
        
        let evidenceIn6: ServiceEvidenceSlotEditor
        
        let evidenceIn7: ServiceEvidenceSlotEditor
        
        let evidenceIn8: ServiceEvidenceSlotEditor
        
        let evidenceIn9: ServiceEvidenceSlotEditor
        
        let evidenceIn10: ServiceEvidenceSlotEditor
        
        let evidenceOut1: ServiceEvidenceSlotEditor
        
        let evidenceOut2: ServiceEvidenceSlotEditor
        
        let evidenceOut3: ServiceEvidenceSlotEditor
        
        let evidenceOut4: ServiceEvidenceSlotEditor
        
        let evidenceOut5: ServiceEvidenceSlotEditor
        
        let evidenceOut6: ServiceEvidenceSlotEditor
        
        let evidenceOut7: ServiceEvidenceSlotEditor
        
        let evidenceOut8: ServiceEvidenceSlotEditor
        
        let evidenceOut9: ServiceEvidenceSlotEditor
        
        let evidenceOut10: ServiceEvidenceSlotEditor

        let selectTag1: ServiceSelectorEditor
        
        let selectTag2: ServiceSelectorEditor
        
        let selectTag3: ServiceSelectorEditor
        
        let selectTag4: ServiceSelectorEditor
        
        let selectTag5: ServiceSelectorEditor
        
        let selectTag6: ServiceSelectorEditor
        
        let selectTag7: ServiceSelectorEditor
        
        let selectTag8: ServiceSelectorEditor
        
        let selectTag9: ServiceSelectorEditor
        
        let selectTag10: ServiceSelectorEditor

        @State var tagDescrName: String
        @State var tagDescrPlaceholder: String

        @State var additionalMainTags: [ConfigOrderTags]

        @State var serviceMap: [String]

        @State var sideStatus: [ConfigServiceTagsSideStatus]

        @State var idTagRequired: Bool
        @State var tag1Required: Bool
        @State var tag2Required: Bool
        @State var tag3Required: Bool
        @State var tag4Required: Bool
        @State var tag5Required: Bool
        @State var tag6Required: Bool
        @State var tag7Required: Bool
        @State var tag8Required: Bool
        @State var tag9Required: Bool
        @State var tag10Required: Bool
        @State var equipmentImage: String
        @State var diagnosticResolutionActions: Bool

        init(
            item: any SystemSubcategory,
            configServiceTags: ConfigServiceTags,
            onCancel: @escaping () -> Void,
            onSave: @escaping (ConfigServiceTags) -> Void
        ) {
            self.item = item
            self.onCancel = onCancel
            self.onSave = onSave
            self.typeOfServiceObject = configServiceTags.typeOfServiceObject
            self.idTagName = configServiceTags.idTagName
            self.idTagDescr = configServiceTags.idTagDescr
            self.idTagPlaceholder = configServiceTags.idTagPlaceholder
            self.secondIDTagRequiered = configServiceTags.secondIDTagRequiered
            self.secondIDTagName = configServiceTags.secondIDTagName
            self.secondIDTagDescr = configServiceTags.secondIDTagDescr
            self.secondIDTagPlaceholder = configServiceTags.secondIDTagPlaceholder
            self.selectBrandModelMode = configServiceTags.selectBrandModelMode.rawValue
            self.tag1 = configServiceTags.tag1
            self.tag1Name = configServiceTags.tag1Name
            self.tag1Placeholder = configServiceTags.tag1Placeholder
            self.tag2 = configServiceTags.tag2
            self.tag2Name = configServiceTags.tag2Name
            self.tag2Placeholder = configServiceTags.tag2Placeholder
            self.tag4 = configServiceTags.tag4
            self.tag4Name = configServiceTags.tag4Name
            self.tag4Placeholder = configServiceTags.tag4Placeholder
            self.tag5 = configServiceTags.tag5
            self.tag5Name = configServiceTags.tag5Name
            self.tag5Placeholder = configServiceTags.tag5Placeholder
            self.tag6 = configServiceTags.tag6
            self.tag6Name = configServiceTags.tag6Name
            self.tag6Placeholder = configServiceTags.tag6Placeholder
            self.tag7 = configServiceTags.tag7
            self.tag7Name = configServiceTags.tag7Name
            self.tag7Placeholder = configServiceTags.tag7Placeholder
            self.tag8 = configServiceTags.tag8
            self.tag8Name = configServiceTags.tag8Name
            self.tag8Placeholder = configServiceTags.tag8Placeholder
            self.tag9 = configServiceTags.tag9
            self.tag9Name = configServiceTags.tag9Name
            self.tag9Placeholder = configServiceTags.tag9Placeholder
            self.tag10 = configServiceTags.tag10
            self.tag10Name = configServiceTags.tag10Name
            self.tag10Placeholder = configServiceTags.tag10Placeholder
            self.checkTag1 = configServiceTags.checkTag1
            self.checkTag1Name = configServiceTags.checkTag1Name
            self.checkTag2 = configServiceTags.checkTag2
            self.checkTag2Name = configServiceTags.checkTag2Name
            self.checkTag3 = configServiceTags.checkTag3
            self.checkTag3Name = configServiceTags.checkTag3Name
            self.checkTag4 = configServiceTags.checkTag4
            self.checkTag4Name = configServiceTags.checkTag4Name
            self.checkTag5 = configServiceTags.checkTag5
            self.checkTag5Name = configServiceTags.checkTag5Name
            self.checkTag6 = configServiceTags.checkTag6
            self.checkTag6Name = configServiceTags.checkTag6Name
            self.checkTag7 = configServiceTags.checkTag7
            self.checkTag7Name = configServiceTags.checkTag7Name
            self.checkTag8 = configServiceTags.checkTag8
            self.checkTag8Name = configServiceTags.checkTag8Name
            self.checkTag9 = configServiceTags.checkTag9
            self.checkTag9Name = configServiceTags.checkTag9Name
            self.checkTag10 = configServiceTags.checkTag10
            self.checkTag10Name = configServiceTags.checkTag10Name
            self.evidenceIn1 = ServiceEvidenceSlotEditor(1, configServiceTags.fileEvidenceIn1)
            self.evidenceIn2 = ServiceEvidenceSlotEditor(2, configServiceTags.fileEvidenceIn2)
            self.evidenceIn3 = ServiceEvidenceSlotEditor(3, configServiceTags.fileEvidenceIn3)
            self.evidenceIn4 = ServiceEvidenceSlotEditor(4, configServiceTags.fileEvidenceIn4)
            self.evidenceIn5 = ServiceEvidenceSlotEditor(5, configServiceTags.fileEvidenceIn5)
            self.evidenceIn6 = ServiceEvidenceSlotEditor(6, configServiceTags.fileEvidenceIn6)
            self.evidenceIn7 = ServiceEvidenceSlotEditor(7, configServiceTags.fileEvidenceIn7)
            self.evidenceIn8 = ServiceEvidenceSlotEditor(8, configServiceTags.fileEvidenceIn8)
            self.evidenceIn9 = ServiceEvidenceSlotEditor(9, configServiceTags.fileEvidenceIn9)
            self.evidenceIn10 = ServiceEvidenceSlotEditor(10, configServiceTags.fileEvidenceIn10)
            self.evidenceOut1 = ServiceEvidenceSlotEditor(1, configServiceTags.fileEvidenceOut1)
            self.evidenceOut2 = ServiceEvidenceSlotEditor(2, configServiceTags.fileEvidenceOut2)
            self.evidenceOut3 = ServiceEvidenceSlotEditor(3, configServiceTags.fileEvidenceOut3)
            self.evidenceOut4 = ServiceEvidenceSlotEditor(4, configServiceTags.fileEvidenceOut4)
            self.evidenceOut5 = ServiceEvidenceSlotEditor(5, configServiceTags.fileEvidenceOut5)
            self.evidenceOut6 = ServiceEvidenceSlotEditor(6, configServiceTags.fileEvidenceOut6)
            self.evidenceOut7 = ServiceEvidenceSlotEditor(7, configServiceTags.fileEvidenceOut7)
            self.evidenceOut8 = ServiceEvidenceSlotEditor(8, configServiceTags.fileEvidenceOut8)
            self.evidenceOut9 = ServiceEvidenceSlotEditor(9, configServiceTags.fileEvidenceOut9)
            self.evidenceOut10 = ServiceEvidenceSlotEditor(10, configServiceTags.fileEvidenceOut10)
            self.selectTag1 = ServiceSelectorEditor(1, configServiceTags.selectTag1)
            self.selectTag2 = ServiceSelectorEditor(2, configServiceTags.selectTag2)
            self.selectTag3 = ServiceSelectorEditor(3, configServiceTags.selectTag3)
            self.selectTag4 = ServiceSelectorEditor(4, configServiceTags.selectTag4)
            self.selectTag5 = ServiceSelectorEditor(5, configServiceTags.selectTag5)
            self.selectTag6 = ServiceSelectorEditor(6, configServiceTags.selectTag6)
            self.selectTag7 = ServiceSelectorEditor(7, configServiceTags.selectTag7)
            self.selectTag8 = ServiceSelectorEditor(8, configServiceTags.selectTag8)
            self.selectTag9 = ServiceSelectorEditor(9, configServiceTags.selectTag9)
            self.selectTag10 = ServiceSelectorEditor(10, configServiceTags.selectTag10)
            self.tagDescrName = configServiceTags.tagDescrName
            self.tagDescrPlaceholder = configServiceTags.tagDescrPlaceholder
            self.additionalMainTags = configServiceTags.additionalMainTags
            self.serviceMap = configServiceTags.serviceMap
            self.sideStatus = configServiceTags.sideStatus
            self.idTagRequired = configServiceTags.idTagRequired
            self.tag1Required = configServiceTags.tag1Required
            self.tag2Required = configServiceTags.tag2Required
            self.tag3Required = configServiceTags.tag3Required
            self.tag4Required = configServiceTags.tag4Required
            self.tag5Required = configServiceTags.tag5Required
            self.tag6Required = configServiceTags.tag6Required
            self.tag7Required = configServiceTags.tag7Required
            self.tag8Required = configServiceTags.tag8Required
            self.tag9Required = configServiceTags.tag9Required
            self.tag10Required = configServiceTags.tag10Required
            self.equipmentImage = configServiceTags.image.rawValue
            self.diagnosticResolutionActions = configServiceTags.diagnosticResolutionActions
        }

        required init() {
          fatalError("init() has not been implemented")
        }
        
        lazy var typeOfServiceObjectSelect = Select()
            .class(.textFiledBlackDark)
            .width(95.percent)
            .onChange { _, select in
                if let type = ConfigTypeOfServiceObject(rawValue: select.text) {
                    self.typeOfServiceObject = type
                }
            }

        /// IMEI or Serial Number
        lazy var idTagNameField: InputText = InputText(self.$idTagName)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Identificador Primario [SERIE]")

        /// Description of text
        lazy var idTagDescrField: InputText = InputText(self.$idTagDescr)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texo descriptivo")
            
        /// Example text for tag
        lazy var idTagPlaceholderField: InputText = InputText(self.$idTagPlaceholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto ejemplo")
            

        /// Secondery ID tag
        lazy var secondIDTagRequieredCheckbox = InputCheckbox().toggle(self.$secondIDTagRequiered)
        
        /// Poliza de garantia
        lazy var secondIDTagNameField: InputText = InputText(self.$secondIDTagName)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Identificador Secundario [POLISA]")
            .color(self.$secondIDTagRequiered.map{  !$0 ? .gray : .white })
            .disabled(self.$secondIDTagRequiered.map{  !$0 })
            
        /// Description of text
        lazy var secondIDTagDescrField: InputText = InputText(self.$secondIDTagDescr)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto descriptivo")
            .color(self.$secondIDTagRequiered.map{  !$0 ? .gray : .white })
            .disabled(self.$secondIDTagRequiered.map{  !$0 })
            
        /// Example text for tag
        lazy var secondIDTagPlaceholderField: InputText = InputText(self.$secondIDTagPlaceholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto ejemplo")
            .color(self.$secondIDTagRequiered.map{  !$0 ? .gray : .white })
            .disabled(self.$secondIDTagRequiered.map{  !$0 })
            

        /// Use special interface  for  tag1 (brand)  and tag2 (model) input
        lazy var brandModeSelect = Select(self.$selectBrandModelMode)
            .class(.textFiledBlackDark)
            .attribute("aria-label", "Marca y modelo")
            .width(100.percent)


        lazy var tag1Checkbox = InputCheckbox().toggle(self.$tag1)
        lazy var tag1NameField: InputText = InputText(self.$tag1Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 1 [MARCA]")
            
        lazy var tag1PlaceholderField: InputText = InputText(self.$tag1Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")


        lazy var tag2Checkbox = InputCheckbox().toggle(self.$tag2)
        lazy var tag2NameField: InputText = InputText(self.$tag2Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 2 [MODELO]")

        lazy var tag2PlaceholderField: InputText = InputText(self.$tag2Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")
            

        lazy var tag4Checkbox = InputCheckbox().toggle(self.$tag4)
        lazy var tag4NameField: InputText = InputText(self.$tag4Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 4 [Color / Observaciones]")
            
        lazy var tag4PlaceholderField: InputText = InputText(self.$tag4Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayudo")
            

        lazy var tag5Checkbox = InputCheckbox().toggle(self.$tag5)
        lazy var tag5NameField: InputText = InputText(self.$tag5Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 5")
            
        lazy var tag5PlaceholderField: InputText = InputText(self.$tag5Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")
            

        lazy var tag6Checkbox = InputCheckbox().toggle(self.$tag6)
        lazy var tag6NameField: InputText = InputText(self.$tag6Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 6")
            
        lazy var tag6PlaceholderField: InputText = InputText(self.$tag6Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")
            
        lazy var tag7Checkbox = InputCheckbox().toggle(self.$tag7)
        lazy var tag7NameField: InputText = InputText(self.$tag7Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 7")
            
        lazy var tag7PlaceholderField: InputText = InputText(self.$tag7Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")
            
        lazy var tag8Checkbox = InputCheckbox().toggle(self.$tag8)
        lazy var tag8NameField: InputText = InputText(self.$tag8Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 8")
            
        lazy var tag8PlaceholderField: InputText = InputText(self.$tag8Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")
            
        lazy var tag9Checkbox = InputCheckbox().toggle(self.$tag9)
        lazy var tag9NameField: InputText = InputText(self.$tag9Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 9")
            
        lazy var tag9PlaceholderField: InputText = InputText(self.$tag9Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")
            
        lazy var tag10Checkbox = InputCheckbox().toggle(self.$tag10)
        lazy var tag10NameField: InputText = InputText(self.$tag10Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Campo 10")
            
        lazy var tag10PlaceholderField: InputText = InputText(self.$tag10Placeholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Texto de ayuda")
            

        lazy var checkTag1Checkbox = InputCheckbox().toggle(self.$checkTag1)
        lazy var checkTag1NameField: InputText = InputText(self.$checkTag1Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Uno")
            

        lazy var checkTag2Checkbox = InputCheckbox().toggle(self.$checkTag2)
        lazy var checkTag2NameField: InputText = InputText(self.$checkTag2Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Dos")
            

        lazy var checkTag3Checkbox = InputCheckbox().toggle(self.$checkTag3)
        lazy var checkTag3NameField: InputText = InputText(self.$checkTag3Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Tress")
            

        lazy var checkTag4Checkbox = InputCheckbox().toggle(self.$checkTag4)
        lazy var checkTag4NameField: InputText = InputText(self.$checkTag4Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Four")
            

        lazy var checkTag5Checkbox = InputCheckbox().toggle(self.$checkTag5)
        lazy var checkTag5NameField: InputText = InputText(self.$checkTag5Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Cinco")
            

        lazy var checkTag6Checkbox = InputCheckbox().toggle(self.$checkTag6)
        lazy var checkTag6NameField: InputText = InputText(self.$checkTag6Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Seis")
            

        lazy var checkTag7Checkbox = InputCheckbox().toggle(self.$checkTag7)
        lazy var checkTag7NameField: InputText = InputText(self.$checkTag7Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Siete")


        lazy var checkTag8Checkbox = InputCheckbox().toggle(self.$checkTag8)
        lazy var checkTag8NameField: InputText = InputText(self.$checkTag8Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Ocho")


        lazy var checkTag9Checkbox = InputCheckbox().toggle(self.$checkTag9)
        lazy var checkTag9NameField: InputText = InputText(self.$checkTag9Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Nueve")


        lazy var checkTag10Checkbox = InputCheckbox().toggle(self.$checkTag10)
        lazy var checkTag10NameField: InputText = InputText(self.$checkTag10Name)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Chekbox Diez")


        lazy var tagDescrNameField: InputText = InputText(self.$tagDescrName)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Descripcion De la Orden")
            
        lazy var tagDescrPlaceholderField: InputText = InputText(self.$tagDescrPlaceholder)
            .onFocus { tf in tf.select() }
            .class(.textFiledBlackDark)
            .width(95.percent)
            .placeholder("Testo de ayuda para descripcion de la orden")
        
        //lazy var additionalMainTags: [ConfigOrderTags]
        
        //lazy var serviceMap: [String]

        //lazy var sideStatus: [ConfigServiceTagsSideStatus]
        
        lazy var diagnosticResolutionActionsCheckbox = InputCheckbox().toggle(self.$diagnosticResolutionActions)

        fileprivate func sectionContainer(_ label: String, field: BaseElement) -> Div {
            Div {
                Div {
                    Label(label)
                }
                .width(60.percent)
                .float(.left)

                Div {
                    field
                    .float(.right)
                }
                .width(40.percent)
                .float(.left)

                Div().clear(.both)
            }
        }

        @DOM override var body: DOM.Content {

            H1("Configuración \(self.item.description.uppercased)")
                .color(.goldenRod)

            Div().clear(.both).height(12.px)

            // MARK: Main Behavior
            Div {

                H2("Manejo de Marca y modelo")
                .color(.darkGoldenRod)

                Div().height(7.px)

                Div {

                    // MARK: Brand and Model Managet
                    Div{
                        
                        Div {
                            Div(self.$selectBrandModelMode.map { ConfigSelectBrandModelMode(rawValue: $0)?.helpText ?? "" })
                            self.brandModeSelect
                        }
                        .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
                        .custom("align-items", "center")
                        .custom("display", "grid")
                        .custom("gap", "12px")
                        .marginBottom(7.px)
                        Div {
                            Label("Herramineta de la Orden")
                            Select(self.$equipmentImage)
                                .class(.textFiledBlackDark)
                                .attribute("aria-label", "Imagen de la orden")
                                .width(100.percent)
                                .body {
                                    Option(CustStorePrintDocumentImage.none.description)
                                        .value(CustStorePrintDocumentImage.none.rawValue)
                                        .selected(self.equipmentImage == CustStorePrintDocumentImage.none.rawValue)
                                    Option(CustStorePrintDocumentImage.pinpattern.description)
                                        .value(CustStorePrintDocumentImage.pinpattern.rawValue)
                                        .selected(self.equipmentImage == CustStorePrintDocumentImage.pinpattern.rawValue)
                                    Option(CustStorePrintDocumentImage.location.description)
                                        .value(CustStorePrintDocumentImage.location.rawValue)
                                        .selected(self.equipmentImage == CustStorePrintDocumentImage.location.rawValue)
                                }
                        }
                        .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
                        .custom("align-items", "center")
                        .custom("display", "grid")
                        .custom("gap", "12px")
                        .marginBottom(12.px)
                    }
                    .padding(all: 3.px)

                }
                .width(50.percent)
                .float(.left)

                Div {
                    Div {
                        self.sectionContainer("Tipo de objeto", field: self.typeOfServiceObjectSelect)
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

            }

            Div().clear(.both).height(7.px)

            Div {

                Div {
                    Div {

                        /* MARK: idTag */
                        Div{

                            Div{
                                H2("Identificador Primario")
                                .color(.darkGoldenRod)
                            }
                            Div().clear(.both).height(12.px)

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$idTagRequired))
                            Div().clear(.both).height(7.px)

                            self.sectionContainer("Tipo de identificador primario", field: self.idTagNameField)
                            Div().clear(.both).height(12.px)

                            /* MARK: idTagDescrField */
                            self.sectionContainer("Descripcion de  Identificador Primario", field: self.idTagDescrField)
                            Div().clear(.both).height(12.px)

                            /* MARK: idTagPlaceholderField */
                            self.sectionContainer("Texto de ayuda Identifocador Primario", field: self.idTagPlaceholderField)
                            Div().clear(.both).height(12.px)

                        }

                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div {
                    Div{

                        /* MARK: idTag2 */
                        Div{
                            Div{
                                self.secondIDTagRequieredCheckbox
                                .float(.right)
                                H2("Identificador Secundario")
                                .color(.darkGoldenRod)
                            }
                            Div().clear(.both).height(7.px)
                            
                            self.sectionContainer("Tipo de identificador secundario", field: self.secondIDTagNameField)
                            
                            Div().clear(.both).height(12.px)

                            /* MARK: idTagDescrField */
                            self.sectionContainer("Descripcion de  Identificador Secundario", field: self.secondIDTagDescrField)
                            
                            Div().clear(.both).height(12.px)

                            /* MARK: idTagPlaceholderField */
                            self.sectionContainer("Texto de ayuda Identifocador Secundario", field: self.secondIDTagPlaceholderField)
                            Div().clear(.both).height(12.px)

                        }
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div().clear(.both)

            }

            Div().clear(.both).height(7.px)

            // Fields
            Div {

                Div{
                    H2("Campos de formulario")
                    .color(.darkGoldenRod)
                }

                Div().clear(.both).height(7.px)

                Div {
                    Div {
                        /* MARK: Tag1 */
                        Div{

                            Div{
                                self.tag1Checkbox
                                .float(.right)
                                H3("Campo 1")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag1Required))
                                .hidden(self.$tag1.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag1NameField
                                    .color(self.$tag1.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag1.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag1PlaceholderField
                                    .color(self.$tag1.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag1.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }

                        Div().clear(.both).height(12.px)

                        /* MARK: Tag2 */
                        Div{

                            Div{
                                self.tag2Checkbox
                                .float(.right)
                                H3("Campo 2")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag2Required))
                                .hidden(self.$tag2.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag2NameField
                                    .color(self.$tag2.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag2.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag2PlaceholderField
                                    .color(self.$tag2.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag2.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }

                        Div().clear(.both).height(12.px)

                        /* MARK: Tag3 */
                        Div{

                            Div{
                                InputCheckbox().toggle(true, true)
                                .float(.right)
                                H3("Campo 3")
                            }

                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(true))
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: InputText("Tipo")
                                .class(.textFiledBlackDark)
                                .width(95.percent)
                                .disabled(true)
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: InputText("Que se va a tarbajar")
                                .class(.textFiledBlackDark)
                                .width(95.percent)
                                .disabled(true)
                            )

                            Div().clear(.both).height(3.px)

                        }
                        .opacity(0.5)

                        Div().clear(.both).height(12.px)

                        /* MARK: Tag4 */
                        Div{

                            Div{
                                self.tag4Checkbox
                                .float(.right)
                                H3("Campo 4")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag4Required))
                                .hidden(self.$tag4.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag4NameField
                                    .color(self.$tag4.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag4.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag4PlaceholderField
                                    .color(self.$tag4.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag4.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)

                        /* MARK: Tag5 */
                        Div{

                            Div{
                                self.tag5Checkbox
                                .float(.right)
                                H3("Campo 5")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag5Required))
                                .hidden(self.$tag5.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag5NameField
                                    .color(self.$tag5.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag5.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag5PlaceholderField
                                    .color(self.$tag5.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag5.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div {
                    Div {
                        /* MARK: Tag6 */
                        Div{

                            Div{
                                self.tag6Checkbox
                                .float(.right)
                                H3("Campo 6")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag6Required))
                                .hidden(self.$tag6.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag6NameField
                                    .color(self.$tag6.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag6.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag6PlaceholderField
                                    .color(self.$tag6.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag6.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        /* MARK: Tag7 */
                        Div{

                            Div{
                                self.tag7Checkbox
                                .float(.right)
                                H3("Campo 7")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag7Required))
                                .hidden(self.$tag7.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag7NameField
                                    .color(self.$tag7.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag7.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag7PlaceholderField
                                    .color(self.$tag7.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag7.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        /* MARK: Tag8 */
                        Div{

                            Div{
                                self.tag8Checkbox
                                .float(.right)
                                H3("Campo 8")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag8Required))
                                .hidden(self.$tag8.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag8NameField
                                    .color(self.$tag8.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag8.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag8PlaceholderField
                                    .color(self.$tag8.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag8.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        /* MARK: Tag9 */
                        Div{

                            Div{
                                self.tag9Checkbox
                                .float(.right)
                                H3("Campo 9")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag9Required))
                                .hidden(self.$tag9.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag9NameField
                                    .color(self.$tag9.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag9.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag9PlaceholderField
                                    .color(self.$tag9.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag9.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        /* MARK: Tag10 */
                        Div{

                            Div{
                                self.tag10Checkbox
                                .float(.right)
                                H3("Campo 10")
                            }
                            Div().clear(.both).height(7.px)

                            /* MARK:  NAME*/

                            self.sectionContainer("Obligatorio", field: InputCheckbox().toggle(self.$tag10Required))
                                .hidden(self.$tag10.map { !$0 })
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Nombre del campo",
                                field: self.tag10NameField
                                    .color(self.$tag10.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag10.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                            /* MARK:  PLACEHOLDER*/

                            self.sectionContainer(
                                "Texto de Ayuda",
                                field: self.tag10PlaceholderField
                                    .color(self.$tag10.map{  !$0 ? .gray : .white })
                                    .disabled(self.$tag10.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div().clear(.both)
            }

            Div().clear(.both).height(7.px)

            // Checkboxes
            Div {

                Div{
                    H2("Checkboxes")
                    .color(.darkGoldenRod)
                }
                Div().clear(.both).height(7.px)
                        
                Div {
                    Div {
                        /* MARK: Checkboxs One */
                        Div{

                            Div{
                                self.checkTag1Checkbox
                                .float(.right)
                                H3("Checkbox Uno")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag1NameField
                                    .color(self.$checkTag1.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag1.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)

                        /* MARK: Checkboxs Two*/
                        Div{

                            Div{
                                self.checkTag2Checkbox
                                .float(.right)
                                H3("Checkbox Dos")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag2NameField
                                    .color(self.$checkTag2.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag2.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)

                        /* MARK: Checkboxs Three*/
                        Div{

                            Div{
                                self.checkTag3Checkbox
                                .float(.right)
                                H3("Checkbox Tres")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag3NameField
                                    .color(self.$checkTag3.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag3.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)

                        /* MARK: Checkboxs Four*/
                        Div{

                            Div{
                                self.checkTag4Checkbox
                                .float(.right)
                                H3("Checkbox Cuatro")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag4NameField
                                    .color(self.$checkTag4.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag4.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)

                        /* MARK: Checkboxs Five*/
                        Div{

                            Div{
                                self.checkTag5Checkbox
                                .float(.right)
                                H3("Checkbox Cinco")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag5NameField
                                    .color(self.$checkTag5.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag5.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div {
                    Div {
                        /* MARK: Checkboxs Seis*/
                        Div{

                            Div{
                                self.checkTag6Checkbox
                                .float(.right)
                                H3("Checkbox Seis")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag6NameField
                                    .color(self.$checkTag6.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag6.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                        /* MARK: Checkboxs Siete*/
                        Div{

                            Div{
                                self.checkTag7Checkbox
                                .float(.right)
                                H3("Checkbox Siete")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag7NameField
                                    .color(self.$checkTag7.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag7.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                        /* MARK: Checkboxs Ocho*/
                        Div{

                            Div{
                                self.checkTag8Checkbox
                                .float(.right)
                                H3("Checkbox Ocho")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag8NameField
                                    .color(self.$checkTag8.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag8.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                        /* MARK: Checkboxs Nueve*/
                        Div{

                            Div{
                                self.checkTag9Checkbox
                                .float(.right)
                                H3("Checkbox Nueve")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag9NameField
                                    .color(self.$checkTag9.map{  !$0 ? .gray : .white })
                                    .disabled(self.$checkTag9.map{  !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                        /* MARK: Checkboxs Diez*/
                        Div{

                            Div{
                                self.checkTag10Checkbox
                                .float(.right)
                                H3("Checkbox Diez")
                            }
                            Div().clear(.both).height(7.px)

                            self.sectionContainer(
                                "Valor del checkbox",
                                field: self.checkTag10NameField
                                    .color(self.$checkTag10.map{ !$0 ? .gray : .white })
                                    .disabled(self.$checkTag10.map{ !$0 })
                            )

                            Div().clear(.both).height(3.px)

                        }
                        Div().clear(.both).height(12.px)
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div().clear(.both)
            }

            Div().clear(.both).height(7.px)

            // Selectors
            Div {

                Div{
                    H2("Seleccionadores")
                    .color(.darkGoldenRod)
                }
                Div().clear(.both).height(7.px)
                        
                Div {
                    Div {
                        self.selectTag1

                        Div().height(7.px)

                        self.selectTag2

                        Div().height(7.px)

                        self.selectTag3

                        Div().height(7.px)

                        self.selectTag4

                        Div().height(7.px)

                        self.selectTag5
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div {
                    Div {
                        self.selectTag6

                        Div().height(7.px)

                        self.selectTag7

                        Div().height(7.px)

                        self.selectTag8

                        Div().height(7.px)

                        self.selectTag9

                        Div().height(7.px)

                        self.selectTag10
                    }
                    .padding(all: 3.px)
                }
                .width(50.percent)
                .float(.left)

                Div().clear(.both)
            }

            Div().clear(.both).height(7.px)


            H2("Evidencia de ingreso").color(.darkGoldenRod)
            Div().clear(.both).height(7.px)
            Div {
                Div { self.evidenceIn1 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceIn2 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceIn3 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceIn4 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div().clear(.both)
            }
            Div().clear(.both).height(7.px)
            Div {
                Div { self.evidenceIn5 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceIn6 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceIn7 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceIn8 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div().clear(.both)
            }
            Div().clear(.both).height(7.px)
            Div {
                Div { self.evidenceIn9 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceIn10 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div().clear(.both)
            }

            H2("Evidencia de entrega").color(.darkGoldenRod)
            Div().clear(.both).height(7.px)
            Div {
                Div { self.evidenceOut1 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceOut2 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceOut3 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceOut4 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div().clear(.both)
            }
            Div().clear(.both).height(7.px)
            Div {
                Div { self.evidenceOut5 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceOut6 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceOut7 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceOut8 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div().clear(.both)
            }
            Div().clear(.both).height(7.px)
            Div {
                Div { self.evidenceOut9 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div { self.evidenceOut10 }
                    .padding(all: 3.px)
                    .width(24.percent)
                    .float(.left)
                Div().clear(.both)
            }

            // MARK: Campo de Descripcíon
            Div{
                H2("Campo de Descripcíon")
                .color(.darkGoldenRod)
            }

            Div().clear(.both).height(12.px)

            /* MARK: Description  Area */
            Div{
                /* MARK:  NAME*/

                self.sectionContainer(
                    "Nombre del campo",
                    field: self.tagDescrNameField
                        .color(self.$tag1.map{  !$0 ? .gray : .white })
                        .disabled(self.$tag1.map{  !$0 })
                )

                Div().clear(.both).height(3.px)

                /* MARK:  PLACEHOLDER*/

                self.sectionContainer("Texto de Ayuda", field: self.tagDescrPlaceholderField)

                Div().clear(.both).height(3.px)

            }

            Div().clear(.both).height(48.px)

            Div {

                Div("Volver")
                    .custom("box-shadow", "1px 1px 28px #000000")
                    .class(.uibtnLarge)
                    .marginRight(7.px)
                    .float(.left)
                    .onClick {
                        self.onCancel()
                    }
                Div("Guardar etiquetas")
                    .custom("box-shadow", "1px 1px 28px #000000")
                    .class(.uibtnLargeOrange)
                    .float(.left)
                    .onClick {
                        self.saveData()
                    }

            }
            .position(.absolute)
            .bottom(12.px)
            .right(12.px)

        }
        
        override func buildUI() {
            super.buildUI()
            
            for mode in ConfigSelectBrandModelMode.allCases {
                brandModeSelect.appendChild(Option(mode.description).value(mode.rawValue).selected(mode.rawValue == selectBrandModelMode))
            }

            ConfigTypeOfServiceObject.allCases.forEach { item in
                typeOfServiceObjectSelect.appendChild(Option(item.description).value(item.rawValue).selected(item == typeOfServiceObject))
            }


        }
        

        func saveData() {

            // ID Tag One
            if idTagName.isEmpty {
                showError(.requiredField, .requierdValid(""), .short)
                idTagNameField.select()
                return
            }

            if idTagDescr.isEmpty {
                showError(.requiredField, .requierdValid(""), .short)
                idTagDescrField.select()
                return
            }

            if idTagPlaceholder.isEmpty {
                showError(.requiredField, .requierdValid(""), .short)
                idTagPlaceholderField.select()
                return
            }

            // ID Tag Two
            if secondIDTagRequiered {

                if secondIDTagName.isEmpty {
                    showError(.requiredField, .requierdValid(""), .short)
                    secondIDTagNameField.select()
                    return
                }

                if secondIDTagDescr.isEmpty {
                    showError(.requiredField, .requierdValid(""), .short)
                    secondIDTagDescrField.select()
                    return
                }

                if secondIDTagPlaceholder.isEmpty {
                    showError(.requiredField, .requierdValid(""), .short)
                    secondIDTagPlaceholderField.select()
                    return
                }
            }

            // Tag One
            if tag1 {

                if tag1Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo Uno"), .short)
                    tag1NameField.select()
                    return
                }

                if tag1Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo Uno"), .short)
                    tag1PlaceholderField.select()
                    return
                }

            }

            // Tag Two
            if tag2 {

                if tag2Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo Dos"), .short)
                    tag2NameField.select()
                    return
                }

                if tag2Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo Dos"), .short)
                    tag2PlaceholderField.select()
                    return
                }

            }

            // Tag Four
            if tag4 {

                if tag4Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo Cuatro"), .short)
                    tag4NameField.select()
                    return
                }

                if tag4Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo Cuatro"), .short)
                    tag4PlaceholderField.select()
                    return
                }

            }

            // Tag Five
            if tag5 {

                if tag5Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo Cinco"), .short)
                    tag5NameField.select()
                    return
                }

                if tag5Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo Cinco"), .short)
                    tag5PlaceholderField.select()
                    return
                }

            }

            // Tag Six
            if tag6 {

                if tag6Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo Seis"), .short)
                    tag6NameField.select()
                    return
                }

                if tag6Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo Seis"), .short)
                    tag6PlaceholderField.select()
                    return
                }

            }
            if tag7 {

                if tag7Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo 7"), .short)
                    tag7NameField.select()
                    return
                }

                if tag7Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo 7"), .short)
                    tag7PlaceholderField.select()
                    return
                }

            }
            if tag8 {

                if tag8Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo 8"), .short)
                    tag8NameField.select()
                    return
                }

                if tag8Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo 8"), .short)
                    tag8PlaceholderField.select()
                    return
                }

            }
            if tag9 {

                if tag9Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo 9"), .short)
                    tag9NameField.select()
                    return
                }

                if tag9Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo 9"), .short)
                    tag9PlaceholderField.select()
                    return
                }

            }
            if tag10 {

                if tag10Name.isEmpty {
                    showError(.requiredField, .requierdValid("Nombre de Campo 10"), .short)
                    tag10NameField.select()
                    return
                }

                if tag10Placeholder.isEmpty {
                    showError(.requiredField, .requierdValid("Texto de ayuda Campo 10"), .short)
                    tag10PlaceholderField.select()
                    return
                }

            }

            // Checkbox One
            if checkTag1 && checkTag1Name.isEmpty{
                showError(.requiredField, .requierdValid("Nombre Checkbox Uno"), .short)
                checkTag1NameField.select()
                return
            }

            // Checkbox Two
            if checkTag2 && checkTag2Name.isEmpty {
                showError(.requiredField, .requierdValid("Nombre Checkbox Dos"), .short)
                checkTag2NameField.select()
                return
            }

            // Checkbox Three
            if checkTag3 && checkTag3Name.isEmpty{
                showError(.requiredField, .requierdValid("Nombre Checkbox Tres"), .short)
                checkTag3NameField.select()
                return
            }

            // Checkbox Four
            if checkTag4 && checkTag4Name.isEmpty {
                showError(.requiredField, .requierdValid("Nombre Checkbox Cuatro"), .short)
                checkTag4NameField.select()
                return
            }

            // Checkbox Five
            if checkTag5 && checkTag5Name.isEmpty {
                showError(.requiredField, .requierdValid("Nombre Checkbox Cinco"), .short)
                checkTag5NameField.select()
                return
            }

            // Checkbox Six
            if checkTag6 && checkTag6Name.isEmpty{
                showError(.requiredField, .requierdValid("Nombre Checkbox Seis"), .short)
                checkTag6NameField.select()
                return
            }

            // Checkbox Siete
            if checkTag7 && checkTag7Name.isEmpty{
                showError(.requiredField, .requierdValid("Nombre Checkbox Siete"), .short)
                checkTag7NameField.select()
                return
            }

            // Checkbox Ocho
            if checkTag8 && checkTag8Name.isEmpty{
                showError(.requiredField, .requierdValid("Nombre Checkbox Ocho"), .short)
                checkTag8NameField.select()
                return
            }

            // Checkbox Nueve
            if checkTag9 && checkTag9Name.isEmpty{
                showError(.requiredField, .requierdValid("Nombre Checkbox Nueve"), .short)
                checkTag9NameField.select()
                return
            }

            // Checkbox Diez
            if checkTag10 && checkTag10Name.isEmpty{
                showError(.requiredField, .requierdValid("Nombre Checkbox Diez"), .short)
                checkTag10NameField.select()
                return
            }

            guard selectTag1.validateSettings() else { return }
            guard selectTag2.validateSettings() else { return }
            guard selectTag3.validateSettings() else { return }
            guard selectTag4.validateSettings() else { return }
            guard selectTag5.validateSettings() else { return }
            guard selectTag6.validateSettings() else { return }
            guard selectTag7.validateSettings() else { return }
            guard selectTag8.validateSettings() else { return }
            guard selectTag9.validateSettings() else { return }
            guard selectTag10.validateSettings() else { return }
            guard let brandMode = ConfigSelectBrandModelMode(rawValue: selectBrandModelMode) else {
                showError(.invalidFormat, "Seleccione el modo de marca y modelo")
                return
            }
            let tags = ConfigServiceTags(
                typeOfServiceObject: typeOfServiceObject,
                idTagName: idTagName,
                idTagDescr: idTagDescr,
                idTagPlaceholder: idTagPlaceholder,
                secondIDTagRequiered: secondIDTagRequiered,
                secondIDTagName: secondIDTagName,
                secondIDTagDescr: secondIDTagDescr,
                secondIDTagPlaceholder: secondIDTagPlaceholder,
                useBrandModelMode: brandMode == .selector,
                selectBrandModelMode: brandMode,
                tag1: tag1,
                tag1Name: tag1Name,
                tag1Placeholder: tag1Placeholder,
                tag2: tag2,
                tag2Name: tag2Name,
                tag2Placeholder: tag2Placeholder,
                tag3: true,
                tag3Name: "Tipo",
                tag3Placeholder: item.description,
                tag4: tag4,
                tag4Name: tag4Name,
                tag4Placeholder: tag4Placeholder,
                tag5: tag5,
                tag5Name: tag5Name,
                tag5Placeholder: tag5Placeholder,
                tag6: tag6,
                tag6Name: tag6Name,
                tag6Placeholder: tag6Placeholder,
                tag7: tag7,
                tag7Name: tag7Name,
                tag7Placeholder: tag7Placeholder,
                tag8: tag8,
                tag8Name: tag8Name,
                tag8Placeholder: tag8Placeholder,
                tag9: tag9,
                tag9Name: tag9Name,
                tag9Placeholder: tag9Placeholder,
                tag10: tag10,
                tag10Name: tag10Name,
                tag10Placeholder: tag10Placeholder,
                checkTag1: checkTag1,
                checkTag1Name: checkTag1Name,
                checkTag2: checkTag2,
                checkTag2Name: checkTag2Name,
                checkTag3: checkTag3,
                checkTag3Name: checkTag3Name,
                checkTag4: checkTag4,
                checkTag4Name: checkTag4Name,
                checkTag5: checkTag5,
                checkTag5Name: checkTag5Name,
                checkTag6: checkTag6,
                checkTag6Name: checkTag6Name,
                checkTag7: checkTag7,
                checkTag7Name: checkTag7Name,
                checkTag8: checkTag8,
                checkTag8Name: checkTag8Name,
                checkTag9: checkTag9,
                checkTag9Name: checkTag9Name,
                checkTag10: checkTag10,
                checkTag10Name: checkTag10Name,
                fileEvidenceIn1: evidenceIn1.settings,
                fileEvidenceIn2: evidenceIn2.settings,
                fileEvidenceIn3: evidenceIn3.settings,
                fileEvidenceIn4: evidenceIn4.settings,
                fileEvidenceIn5: evidenceIn5.settings,
                fileEvidenceIn6: evidenceIn6.settings,
                fileEvidenceIn7: evidenceIn7.settings,
                fileEvidenceIn8: evidenceIn8.settings,
                fileEvidenceIn9: evidenceIn9.settings,
                fileEvidenceIn10: evidenceIn10.settings,
                fileEvidenceOut1: evidenceOut1.settings,
                fileEvidenceOut2: evidenceOut2.settings,
                fileEvidenceOut3: evidenceOut3.settings,
                fileEvidenceOut4: evidenceOut4.settings,
                fileEvidenceOut5: evidenceOut5.settings,
                fileEvidenceOut6: evidenceOut6.settings,
                fileEvidenceOut7: evidenceOut7.settings,
                fileEvidenceOut8: evidenceOut8.settings,
                fileEvidenceOut9: evidenceOut9.settings,
                fileEvidenceOut10: evidenceOut10.settings,
                selectTag1: selectTag1.settings,
                selectTag2: selectTag2.settings,
                selectTag3: selectTag3.settings,
                selectTag4: selectTag4.settings,
                selectTag5: selectTag5.settings,
                selectTag6: selectTag6.settings,
                selectTag7: selectTag7.settings,
                selectTag8: selectTag8.settings,
                selectTag9: selectTag9.settings,
                selectTag10: selectTag10.settings,
                tagDescrName: tagDescrName,
                tagDescrPlaceholder: tagDescrPlaceholder,
                additionalMainTags: additionalMainTags,
                serviceMap: serviceMap,
                sideStatus: sideStatus,
                diagnosticResolutionActions: diagnosticResolutionActions,
                image: CustStorePrintDocumentImage(rawValue: equipmentImage) ?? .none,
                idTagRequired: idTagRequired,
                tag1Required: tag1Required,
                tag2Required: tag2Required,
                tag3Required: tag3Required,
                tag4Required: tag4Required,
                tag5Required: tag5Required,
                tag6Required: tag6Required,
                tag7Required: tag7Required,
                tag8Required: tag8Required,
                tag9Required: tag9Required,
                tag10Required: tag10Required
            )
            onSave(tags)
        }

        override func didRemoveFromDOM() {
            super.didRemoveFromDOM()
            $typeOfServiceObject.removeAllListeners()
            $idTagName.removeAllListeners()
            $idTagDescr.removeAllListeners()
            $idTagPlaceholder.removeAllListeners()
            $secondIDTagRequiered.removeAllListeners()
            $secondIDTagName.removeAllListeners()
            $secondIDTagDescr.removeAllListeners()
            $secondIDTagPlaceholder.removeAllListeners()
            $selectBrandModelMode.removeAllListeners()
            $tag1.removeAllListeners()
            $tag1Name.removeAllListeners()
            $tag1Placeholder.removeAllListeners()
            $tag2.removeAllListeners()
            $tag2Name.removeAllListeners()
            $tag2Placeholder.removeAllListeners()
            $tag4.removeAllListeners()
            $tag4Name.removeAllListeners()
            $tag4Placeholder.removeAllListeners()
            $tag5.removeAllListeners()
            $tag5Name.removeAllListeners()
            $tag5Placeholder.removeAllListeners()
            $tag6.removeAllListeners()
            $tag6Name.removeAllListeners()
            $tag6Placeholder.removeAllListeners()
            $tag7.removeAllListeners()
            $tag7Name.removeAllListeners()
            $tag7Placeholder.removeAllListeners()
            $tag8.removeAllListeners()
            $tag8Name.removeAllListeners()
            $tag8Placeholder.removeAllListeners()
            $tag9.removeAllListeners()
            $tag9Name.removeAllListeners()
            $tag9Placeholder.removeAllListeners()
            $tag10.removeAllListeners()
            $tag10Name.removeAllListeners()
            $tag10Placeholder.removeAllListeners()
            $checkTag1.removeAllListeners()
            $checkTag1Name.removeAllListeners()
            $checkTag2.removeAllListeners()
            $checkTag2Name.removeAllListeners()
            $checkTag3.removeAllListeners()
            $checkTag3Name.removeAllListeners()
            $checkTag4.removeAllListeners()
            $checkTag4Name.removeAllListeners()
            $checkTag5.removeAllListeners()
            $checkTag5Name.removeAllListeners()
            $checkTag6.removeAllListeners()
            $checkTag6Name.removeAllListeners()
            $checkTag7.removeAllListeners()
            $checkTag7Name.removeAllListeners()
            $checkTag8.removeAllListeners()
            $checkTag8Name.removeAllListeners()
            $checkTag9.removeAllListeners()
            $checkTag9Name.removeAllListeners()
            $checkTag10.removeAllListeners()
            $checkTag10Name.removeAllListeners()
            $tagDescrName.removeAllListeners()
            $tagDescrPlaceholder.removeAllListeners()
            $additionalMainTags.removeAllListeners()
            $serviceMap.removeAllListeners()
            $sideStatus.removeAllListeners()
            $idTagRequired.removeAllListeners()
            $tag1Required.removeAllListeners()
            $tag2Required.removeAllListeners()
            $tag3Required.removeAllListeners()
            $tag4Required.removeAllListeners()
            $tag5Required.removeAllListeners()
            $tag6Required.removeAllListeners()
            $tag7Required.removeAllListeners()
            $tag8Required.removeAllListeners()
            $tag9Required.removeAllListeners()
            $tag10Required.removeAllListeners()
            $equipmentImage.removeAllListeners()
            $diagnosticResolutionActions.removeAllListeners()
        }
    }
}

final class ServiceEvidenceSlotEditor: Div {
    nonisolated override class var name: String { "div" }
    private let position: Int
    @State private var enabled: Bool
    @State private var required: Bool
    @State private var title: String

    init(_ position: Int, _ slot: ServiceFileEvidenceSlot?) {
        self.position = position
        self.enabled = slot?.enabled ?? false
        self.required = slot?.required ?? false
        self.title = slot?.name ?? ""
        super.init()
    }

    required init() { fatalError("Use init(_:_:)" ) }

    var settings: ServiceFileEvidenceSlot {
        .init(name: title, enabled: enabled, required: required)
    }

    @DOM override var body: DOM.Content {

        Div {

            Div {

                Div {

                    InputCheckbox()
                    .toggle(self.$enabled)
                    .float(.right)

                    Div {
                        H3("Evidencia \(self.position)")
                        .marginTop(7.px)
                    }
                    .float(.left)

                    Div().clear(.both)

                }

                Div().clear(.both).height(7.px)

                Div {
                    Label("Obligatorio")
                    InputCheckbox().toggle(self.$required).float(.right)
                    Div().clear(.both).height(7.px)
                }.hidden(self.$enabled.map { !$0 })

                Div {
                    Label("Nombre").width(30.percent).float(.left)
                    InputText(self.$title)
                        .class(.textFiledBlackDark)
                        .placeholder("Nombre")
                        .width(66.percent)
                        .float(.left)
                    Div().clear(.both)
                }.hidden(self.$enabled.map { !$0 })

                Div().clear(.both).height(3.px)

            }
            .padding(all: 3.px)

        }
        .class(.roundDarkBlue)

    }
}

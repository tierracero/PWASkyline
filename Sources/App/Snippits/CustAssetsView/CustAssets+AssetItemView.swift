//
// CustAssets+AssetItemView.swift
//

import Foundation
import TCFundamentals
import TCFireSignal
import Web

extension CustAssetsView {

    final class AssetItemView: Div {

        nonisolated override class var name: String { "div" }

        private enum ItemTab: Equatable {
            case map
            case kardex
        }

        private struct MapCoordinate: Hashable {
            let latitude: Double
            let longitude: Double
        }

        private struct MapHistoryLocation: Encodable {
            let latitude: Double
            let longitude: Double
            let createdAt: Int64
            let eventId: UUID

            var coordinate: MapCoordinate {
                MapCoordinate(latitude: latitude, longitude: longitude)
            }
        }

        private static let maxMapLocations = 10

        let itemId: HybridIdentifier

        let onLoaded: ((CustCommercialAssetsItem) -> Void)?

        init(
            itemId: HybridIdentifier,
            onLoaded: ((CustCommercialAssetsItem) -> Void)? = nil
        ) {
            self.itemId = itemId
            self.onLoaded = onLoaded
            super.init()
        }

        required init() {
            fatalError("init() has not been implemented")
        }

        var assetItemId: UUID?

        @State private var title = "Cargando unidad…"

        @State private var activeTab: ItemTab = .map

        @State private var avatar = ""

        @State private var serviceCard = ""

        @State var department: CustAssetDeps? = nil

        @State var categorie: CustAssetCats? = nil

        @State private var itemName = ""
        @State private var serial = ""
        @State private var currentCost = "0.00"
        @State private var selectedSectionId = ""
        @State private var selectedSubSectionId = ""
        @State private var isBusy = false
        @State private var canStartServiceOrder = false

        private var blockedActions = false
        private var orderAvailabilityRequest = UUID()

        private var loadedPayload: CustAssetsComponents.GetAssetItemResponse?
        private var sections: [CustCommercialAssetsSection] = []
        private var subSections: [CustCommercialAssetsSubSection] = []
        private var editorGeneration = UUID()
        private var isLoadingItem = false
        private var isSaving = false
        private var isHydratingEditor = false

        private lazy var sectionSelect = USelectField(self.$selectedSectionId)
            .width(100.percent)
            .disabled(self.$isBusy.map { $0 || self.blockedActions })

        private lazy var subSectionSelect = USelectField(self.$selectedSubSectionId)
            .width(100.percent)
            .disabled(self.$isBusy.map { $0 || self.blockedActions })

        @State private var noteCount = 0

        /// active, unavailable, inactive, merm, returned, transit, tomerm
        @State var status: CustCommercialAssetsItemStatus = .unavailable

        private var kardexLoaded = false
        private var kardexResponse: CustAssetsComponents.GetAssetItemKardexResponse?
        private var isLoadingKardexHistory = false
        private var kardexHistoryComplete = false
        private var historyRequest = UUID()
        private var historyLocations: [MapHistoryLocation] = []
        private var assetLocationMap: JSObject?
        private var mapRequest = UUID()

        private lazy var contentView = Div()
            .id(.init("assetItemContent_\(callKey(7))"))
            .height(100.percent)
            .custom("min-height", "0")

        private lazy var notesGrid = Div()
            .class(.roundGrayBlackDark)
            .custom("min-height", "0")
            .custom("box-sizing", "border-box")
            .custom("line-height", "1.35")
            .fontSize(14.px)
            .height(100.percent)
            .overflow(.auto)

        private let mapId = "asset_item_map_" + callKey(32)

        private lazy var mapContainer = Div()
            .id(.init(mapId))
            .height(100.percent)
            .custom("min-height", "280px")
            .custom("border-radius", "10px")
            .custom("overflow", "hidden")
            .custom("background", "rgba(3, 18, 32, 0.68)")

        private lazy var kardexGrid = Div()
            .custom("min-height", "0")
            .height(100.percent)
            .overflow(.auto)


        @DOM override var body: DOM.Content {
            VPopUp(.full) {

                VHeader(self.$title, icon: "commertial_assets_icon.png") {
                    USmallTitle("Detalle de inventario")
                } onClose: {
                    self.remove()
                }

                VBodyGrid {
                    VGrid(.full) {
                        self.contentView
                    }
                    .height(100.percent)
                    .custom("min-height", "0")
                    .custom("grid-template-rows", "minmax(0, 1fr)")
                    .custom("align-content", "stretch")
                }
                .custom("grid-template-rows", "minmax(0, 1fr)")
                .custom("align-content", "stretch")
            }
        }

        override func buildUI() {
            super.buildUI()
            TCCrystalSurfaceTheme.apply(to: self, variant: .assets)
            position(.absolute)
            width(100.percent)
            height(100.percent)
            left(0.px)
            top(0.px)

            $selectedSectionId.listen { [weak self] _ in
                guard let self, self.isInDOM, !self.isHydratingEditor else { return }
                self.selectedSubSectionId = ""
                self.refreshSubSectionOptions()
            }
        }

        override func didAddToDOM() {
            super.didAddToDOM()
            load()
        }

        func load() {
            guard isInDOM, !isLoadingItem, !isSaving else { return }
            isLoadingItem = true
            isBusy = true
            editorGeneration = UUID()
            orderAvailabilityRequest = UUID()
            canStartServiceOrder = false
            historyRequest = UUID()
            isLoadingKardexHistory = false
            mapRequest = UUID()
            let generation = editorGeneration
            let sessionId = custCatchID
            let identifier: HybridIdentifier = assetItemId.map { .id($0) } ?? itemId

            loadingView.show()

            API.custAssetsV1.getAssetItem(itemId: identifier) { [weak self] response in
                loadingView.hide()
                guard let self, self.acceptsEditor(generation, sessionId: sessionId) else { return }
                self.isLoadingItem = false

                guard let response else {
                    self.isBusy = false
                    showError(.comunicationError, .serverConextionError)
                    if self.loadedPayload == nil {
                        self.renderError("No fue posible consultar la unidad.")
                    }
                    return
                }

                guard response.status == .ok else {
                    self.isBusy = false
                    showError(.generalError, response.msg)
                    if self.loadedPayload == nil {
                        self.renderError(response.msg)
                    }
                    return
                }

                guard let payload = response.data else {
                    self.isBusy = false
                    showError(.unexpectedResult, .unexpenctedMissingPayload)
                    if self.loadedPayload == nil {
                        self.renderError("El servidor no devolvió el detalle de la unidad.")
                    }
                    return
                }
                self.assetItemId = payload.item.id
                self.loadedPayload = payload
                self.blockedActions = payload.item.serviceOrder != nil || payload.item.serviceTrip != nil ||
                    payload.item.currentLocation == .subaccount
                self.isHydratingEditor = true
                self.itemName = payload.item.name
                self.serial = payload.item.serial ?? ""
                let cost = payload.item.currentCost
                let cents = cost.magnitude % 100
                self.currentCost = "\(cost < 0 ? "-" : "")\(cost.magnitude / 100).\(cents < 10 ? "0" : "")\(cents)"
                self.selectedSectionId = payload.item.section?.uuidString ?? ""
                self.selectedSubSectionId = payload.item.subSection?.uuidString ?? ""
                self.isHydratingEditor = false
                self.sections = payload.section.map { [$0] } ?? []
                self.subSections = payload.subSection.map { [$0] } ?? []
                self.refreshSectionOptions()
                self.title = "Activo \(payload.department?.assetType.description ?? "N/D") | \(payload.item.name)"
                self.avatar = payload.item.avatar ?? ""
                self.serviceCard = payload.item.serviceCard.last ?? ""
                self.status = payload.item.status
                self.department = payload.department
                self.categorie = payload.categorie
                self.render(payload)
                self.onLoaded?(payload.item)
                self.refreshOrderAvailability(payload, generation: generation, sessionId: sessionId)
                self.loadLocationOptions(payload, generation: generation, sessionId: sessionId)
                if self.acceptsEditor(generation, sessionId: sessionId), self.activeTab == .kardex {
                    self.loadKardex()
                }
            }
        }

        private func render(_ payload: CustAssetsComponents.GetAssetItemResponse) {
            clearMap()
            contentView.innerHTML = ""
            notesGrid.innerHTML = ""
            kardexGrid.innerHTML = ""
            kardexLoaded = false
            kardexResponse = nil
            historyRequest = UUID()
            isLoadingKardexHistory = false
            kardexHistoryComplete = false
            historyLocations = []

            renderNotes(payload.notes)

            let editor = VGrid(.full) {
                VGrid(.oneThird) {
                    self.mediaColumn(payload)
                }

                VGrid(.twoThirds) {
                    self.dataColumn(payload)
                }

                VGrid(.oneThird) {

                    VBox(.raised) {
                        UTitle(self.$noteCount.map { "Notas (\($0))" })
                            .fontSize(18.px)
                            .class(.oneLineText)
                        self.notesGrid
                    }
                    .custom("grid-template-rows", "auto minmax(0, 1fr)")
                    .custom("row-gap", "7px")
                    .padding(all: 8.px)
                    .custom("min-height", "0")
                    .height(100.percent)
                    .display(.grid)
                }
                .height(100.percent)
                .custom("min-height", "0")
                .custom("grid-template-rows", "minmax(0, 1fr)")
                .custom("align-content", "stretch")

                VGrid(.twoThirds) {
                    self.activityColumn()
                }
                .custom("grid-template-rows", "minmax(0, 1fr)")
                .custom("align-content", "stretch")
                .custom("min-height", "0")
                .height(100.percent)
            }
            .custom("grid-template-rows", "auto minmax(0, 1fr)")
            .custom("align-content", "stretch")
            .custom("min-height", "0")
            .height(100.percent)
            //.backgroundColor(.backGroundGraySlate)

            contentView.appendChild(editor)
            loadMap(payload.item)
            loadKardexHistory()
        }

        private func mediaColumn(_ payload: CustAssetsComponents.GetAssetItemResponse) -> Div {
            VGrid(.full) {
                VGrid(.half) {
                    VBox(.raised) {
                        UTitle("Fotos y videos")

                        CustAssetsAvatarUploader(
                            avatar: self.$avatar,
                            destination: .assetItem,
                            itemId: payload.item.id,
                            allowUpload: !self.blockedActions,
                            images: payload.images.map {
                                .init(
                                    fileId: $0.id,
                                    file: $0.file,
                                    avatar: $0.isAvatar && !self.avatar.purgeSpaces.isEmpty ? self.avatar : $0.avatar,
                                    type: $0.type
                                )
                            }
                        )
                        .marginTop(8.px)

                    }
                }

                VGrid(.half) {
                    self.readOnlyField("Departamento", payload.department?.name)
                    self.readOnlyField("Categoría", payload.categorie?.name)
                    self.readOnlyField("Tipo de ubicación", payload.item.currentLocation.description)
                    self.readOnlyField("Estado", payload.item.status.description.capitalized)
                }

            }
        }

        private func dataColumn(_ payload: CustAssetsComponents.GetAssetItemResponse) -> Div {
            let item = payload.item

            return VBox(.raised) {

                UTitle("Datos de la unidad") 

                VGrid(.full) { 
                    VGrid(.oneForth) {
                        self.readOnlyField("Folio", item.folio)
                    }

                    VGrid(.oneForth) {
                        UField("Nombre", required: true) {
                            UTextField(self.$itemName)
                                .width(100.percent)
                                .disabled(self.$isBusy.map { $0 || self.blockedActions })
                        }
                    }

                    VGrid(.oneForth) {
                        UField("Serie", required: false) {
                            UTextField(self.$serial)
                                .placeholder("Opcional")
                                .width(100.percent)
                                .disabled(self.$isBusy.map { $0 || self.blockedActions })
                        }
                    }

                    VGrid(.oneForth) {

                        self.readOnlyField("Estado", item.status.description)

                    }

                    VGrid(.full) {
                        UField("Último comentario", required: false) {
                            Div(item.lastComment.isEmpty ? "Sin comentarios" : item.lastComment)
                                .whiteSpace(.preWrap)
                                .color(.white)
                        }
                    }

                    VGrid(.oneForth) {
                        self.readOnlyField("Folio de compra", item.purchasFiscalDocumentFolio)
                    }

                    VGrid(.oneForth) {

                        UField( "Tarjetas de servicio", required: false) {

                            Div {
                                Img()
                                    .src("/skyline/media/bar_qr_white.png")
                                    .marginLeft(7.px)
                                    .marginTop(7.px)
                                    .height(20.px)
                                    .cursor(.pointer)
                                    .onClick {
                                        self.addwarrantyCard()
                                    }
                            }
                            .float(.right)

                            USubTitle(self.$serviceCard.map{ $0.isEmpty ? "--" :  $0 })
                                .class(.oneLineText)
                        }

                    }

                    VGrid(.oneForth) {
                        self.readOnlyField("Tipo de Ubicación", payload.location.description)
                    }

                    VGrid(.oneForth) {
                        self.readOnlyField("Nombre de ubicación", payload.location.name)
                    }

                    VGrid(.oneForth) {
                        UField("Ubicación", required: false) {
                            self.sectionSelect
                        }
                    }

                    VGrid(.oneForth) {
                        UField("Sección", required: false) {
                            self.subSectionSelect
                        }
                    }


                    VGrid(.oneForth) {
                        self.readOnlyField("Costo de adquisición", payload.item.acquisitionCost.formatMoney)
                    }

                    VGrid(.oneForth) {
                        UField("Costo actual", required: true) {
                            UTextField(self.$currentCost)
                                .placeholder("0.00")
                                .width(100.percent)
                                .disabled(self.$isBusy.map { $0 || self.blockedActions })
                        }
                    }


                }
                .marginTop(10.px)

                if payload.order != nil || payload.trip != nil {
                    UTitle("Proceso relacionado")
                    VGrid(.half) {
                        if let order = payload.order {
                            self.readOnlyField("Orden de servicio", order.folio)
                            self.readOnlyField("Estado de la orden", order.status.description)
                            self.readOnlyField(
                                "Detalle de la orden",
                                order.smallDescription.isEmpty ? order.description : order.smallDescription
                            )
                        }

                        if let trip = payload.trip {
                            self.readOnlyField("Viaje", trip.folio)
                            self.readOnlyField("Nombre del viaje", trip.name)
                            self.readOnlyField("Estado del viaje", trip.status.description)
                        }
                    }
                    .marginTop(10.px)
                }

                Div {

                    ULargeButton("Crear orden de servicio")
                        .class(Class(TCCrystalSurfaceClass.goodButton))
                        .hidden(self.$canStartServiceOrder.map { !$0 })
                        .disabled(self.$isBusy)
                        .onClick { self.startassetServiceOrder() }

                    if !self.blockedActions {
                        ULargeButton("Guardar Cambios")
                            .class(Class(TCCrystalSurfaceClass.goodButton))
                            .disabled(self.$isBusy)
                            .onClick { self.saveChanges() }
                    }
                }
                .custom("gap", "10px")
                .display(.flex)
                .custom("justify-content", "flex-end")
                .marginTop(10.px)
            }
        }

        private func acceptsEditor(_ generation: UUID, sessionId: UUID) -> Bool {
            isInDOM && editorGeneration == generation && custCatchID == sessionId
        }

        private func refreshSectionOptions() {
            sectionSelect.innerHTML = ""
            sectionSelect.appendChild(Option("Sin ubicación").value("").selected(selectedSectionId.isEmpty))
            for section in sections {
                sectionSelect.appendChild(
                    Option(section.name).value(section.id.uuidString).selected(section.id.uuidString == selectedSectionId)
                )
            }
            if !selectedSectionId.isEmpty, !sections.contains(where: { $0.id.uuidString == selectedSectionId }) {
                sectionSelect.appendChild(
                    Option(loadedPayload?.section?.name ?? "Ubicación actual")
                        .value(selectedSectionId).selected(true)
                )
            }
            refreshSubSectionOptions()
        }

        private func refreshSubSectionOptions() {
            let available = subSections.filter { $0.commercialAssetsLocationId.uuidString == selectedSectionId }
            subSectionSelect.innerHTML = ""
            subSectionSelect.appendChild(Option("Sin sección").value("").selected(selectedSubSectionId.isEmpty))
            for section in available {
                subSectionSelect.appendChild(
                    Option(section.name).value(section.id.uuidString).selected(section.id.uuidString == selectedSubSectionId)
                )
            }
            if !selectedSubSectionId.isEmpty, !available.contains(where: { $0.id.uuidString == selectedSubSectionId }) {
                subSectionSelect.appendChild(
                    Option(loadedPayload?.subSection?.name ?? "Sección actual")
                        .value(selectedSubSectionId).selected(true)
                )
            }
        }

        private func loadLocationOptions(
            _ payload: CustAssetsComponents.GetAssetItemResponse,
            generation: UUID,
            sessionId: UUID
        ) {
            guard acceptsEditor(generation, sessionId: sessionId) else { return }
            let scope: (CustCommercialAssetsLocationLinkedType, UUID)
            if let section = payload.section {
                scope = (section.linkType, section.linkedTo)
            } else if let section = payload.subSection {
                scope = (section.linkType, section.linkedTo)
            } else {
                switch payload.location {
                case .store(let store): scope = (.store, store.id)
                case .warehouse(let store): scope = (.warehose, store.id)
                case .account(let account): scope = (.customer, account.id)
                case .subaccount(let account): scope = (.customer, account.custAcct)
                case .user:
                    isBusy = false
                    return
                }
            }

            if scope.0 == .customer {
                API.custAssetsV1.listStoreArchitecture(relationId: scope.1) { [weak self] response in
                    guard let self, self.acceptsEditor(generation, sessionId: sessionId) else { return }
                    guard let response else {
                        self.isBusy = false
                        showError(.comunicationError, .serverConextionError)
                        return
                    }
                    guard response.status == .ok else {
                        self.isBusy = false
                        showError(.generalError, response.msg)
                        return
                    }
                    guard let data = response.data else {
                        self.isBusy = false
                        showError(.unexpectedResult, .unexpenctedMissingPayload)
                        return
                    }
                    self.applyLocationOptions(data.locations, subSections: data.subLocations, scope: scope)
                }
                return
            }

            API.custAPIV1.loadStore(storeId: scope.1) { [weak self] response in
                guard let self, self.acceptsEditor(generation, sessionId: sessionId) else { return }
                guard let response else {
                    self.isBusy = false
                    showError(.comunicationError, .serverConextionError)
                    return
                }
                guard response.status == .ok else {
                    self.isBusy = false
                    showError(.generalError, response.msg)
                    return
                }
                guard let store = response.data?.store, store.id == scope.1 else {
                    self.isBusy = false
                    showError(.unexpectedResult, .unexpenctedMissingPayload)
                    return
                }
                let type: CustAssetsComponents.InitiateAssetItemViewType = scope.0 == .warehose ? .warehose(store) : .store(store)
                API.custAssetsV1.getAssetsSection(type: type) { [weak self] response in
                    guard let self, self.acceptsEditor(generation, sessionId: sessionId) else { return }
                    guard let response else {
                        self.isBusy = false
                        showError(.comunicationError, .serverConextionError)
                        return
                    }
                    guard response.status == .ok else {
                        self.isBusy = false
                        showError(.generalError, response.msg)
                        return
                    }
                    guard let data = response.data else {
                        self.isBusy = false
                        showError(.unexpectedResult, .unexpenctedMissingPayload)
                        return
                    }
                    self.applyLocationOptions(data.sections, subSections: data.subSections, scope: scope)
                }
            }
        }

        private func applyLocationOptions(
            _ sections: [CustCommercialAssetsSection],
            subSections: [CustCommercialAssetsSubSection],
            scope: (CustCommercialAssetsLocationLinkedType, UUID)
        ) {
            self.sections = sections.filter { $0.linkType == scope.0 && $0.linkedTo == scope.1 }
            let sectionIds = Set(self.sections.map { $0.id })
            self.subSections = subSections.filter {
                $0.linkType == scope.0 && $0.linkedTo == scope.1 && sectionIds.contains($0.commercialAssetsLocationId)
            }
            refreshSectionOptions()
            isBusy = false
        }

        private func saveChanges() {
            guard isInDOM, !isBusy, !blockedActions, let payload = loadedPayload else { return }
            let name = itemName.purgeSpaces.purgeHtml
            guard !name.isEmpty else {
                showError(.requiredField, .requierdValid("Nombre"))
                return
            }
            guard let cost = parseCurrentCost() else {
                showError(.generalError, "Ingrese un costo actual válido, sin negativos y con hasta dos decimales.")
                return
            }
            let section = UUID(uuidString: selectedSectionId)
            let subSection = UUID(uuidString: selectedSubSectionId)
            guard selectedSectionId.isEmpty || section != nil,
                  selectedSubSectionId.isEmpty || subSection != nil else {
                showError(.requiredField, .requierdValid("Ubicación / Sección"))
                return
            }
            if section != payload.item.section || subSection != payload.item.subSection {
                guard section == nil || sections.contains(where: { $0.id == section }),
                      subSection == nil || subSections.contains(where: {
                          $0.id == subSection && $0.commercialAssetsLocationId == section
                      }) else {
                    showError(.requiredField, .requierdValid("Ubicación / Sección"))
                    return
                }
            }
            guard subSection == nil || section != nil else {
                showError(.requiredField, .requierdValid("Ubicación"))
                return
            }

            let normalizedSerial = serial.purgeSpaces.purgeHtml
            let generation = editorGeneration
            let sessionId = custCatchID
            isBusy = true
            isSaving = true
            loadingView.show()
            API.custAssetsV1.updateAssettem(
                assetItemId: payload.item.id,
                section: section,
                subSection: subSection,
                currentCost: cost,
                serial: normalizedSerial.isEmpty ? nil : normalizedSerial,
                name: name
            ) { [weak self] response in
                loadingView.hide()
                guard let self, self.acceptsEditor(generation, sessionId: sessionId) else { return }
                self.isSaving = false
                guard let response else {
                    self.isBusy = false
                    showError(.comunicationError, .serverConextionError)
                    return
                }
                guard response.status == .ok else {
                    self.isBusy = false
                    showError(.generalError, response.msg)
                    return
                }
                // Successful no-op updates intentionally have no audit-note payload.
                showSuccess(.operacionExitosa, "Unidad actualizada")
                self.load()
            }
        }

        private func parseCurrentCost() -> Int64? {
            let value = currentCost.trimmingCharacters(in: .whitespacesAndNewlines)
                .replace(from: ",", to: "").replace(from: "$", to: "")
            let parts = value.split(separator: ".", omittingEmptySubsequences: false)
            guard !value.isEmpty, parts.count <= 2, parts.contains(where: { !$0.isEmpty }) else { return nil }
            let whole = parts[0].isEmpty ? "0" : String(parts[0])
            let fraction = parts.count == 2 ? String(parts[1]) : ""
            guard whole.allSatisfy({ $0 >= "0" && $0 <= "9" }),
                  fraction.count <= 2,
                  fraction.allSatisfy({ $0 >= "0" && $0 <= "9" }),
                  let units = Int64(whole),
                  let fractionalUnits = Int64(fraction.isEmpty ? "0" : fraction) else {
                return nil
            }
            let cents = fraction.count == 1 ? fractionalUnits * 10 : fractionalUnits
            let scaled = units.multipliedReportingOverflow(by: 100)
            guard !scaled.overflow else { return nil }
            let total = scaled.partialValue.addingReportingOverflow(cents)
            return total.overflow ? nil : total.partialValue
        }

        private func activityColumn() -> Div {
            VBox(.raised) {
                Div {

                    self.tabButton("Mapa", tab: .map)
                    .float(.left)
                    self.tabButton("Kardex", tab: .kardex)
                    .float(.left)
                }
                .custom("justify-content", "space-between")
                .custom("align-items", "center")
                .custom("gap", "10px")

                Div {
                    self.mapContainer
                }
                .hidden(self.$activeTab.map { $0 != .map })
                .custom("min-height", "0")
                .height(100.percent)
                .marginTop(10.px)

                Div {
                    self.kardexGrid
                }
                .hidden(self.$activeTab.map { $0 != .kardex })
                .custom("min-height", "0")
                .height(100.percent)
                .marginTop(10.px)
                .onClick {
                    self.loadKardex()
                }
            }
            .custom("grid-template-rows", "auto minmax(0, 1fr)")
            .custom("min-height", "0")
            .height(100.percent)
            .display(.grid)
        }

        private func renderNotes(_ notes: [CustGeneralNotes]) {
            noteCount = notes.count

            if notes.isEmpty {
                notesGrid.appendChild(emptyState("No hay notas registradas para esta unidad."))
                return
            }

            for (index, note) in notes.sorted(by: { $0.createdAt > $1.createdAt }).enumerated() {
                notesGrid.appendChild(noteView(note, isEven: index.isEven))
            }
        }

        private func noteView(_ note: CustGeneralNotes, isEven: Bool) -> Div {
            QuickMessageObject(isEven: isEven, note: note, allowsPriorityChanges: false)
                .custom("white-space", "pre-wrap")
                .custom("overflow-wrap", "anywhere")
        }

        private func tabButton(_ title: String, tab: ItemTab) -> Div {
            Div(title)
                .padding(v: 7.px, h: 12.px)
                .cursor(.pointer)
                .fontWeight(.bold)
                .color(self.$activeTab.map { $0 == tab ? .white : .gray })
                .backgroundColor(self.$activeTab.map {
                    $0 == tab ? .init(r: 37, g: 90, b: 124, a: 0.82) : .transparent
                })
                .custom("border", "1px solid rgba(102, 184, 236, 0.24)")
                .custom("border-radius", "8px")
                .onClick {
                    self.activeTab = tab

                    if tab == .kardex {
                        self.loadKardex()
                    } else {
                        self.loadKardexHistory()
                    }
                }
        }

        private func readOnlyField(_ label: String, _ value: String?) -> Div {
            UField(label, required: false) {
                USubTitle(value?.isEmpty == false ? value! : "—")
                    .class(.oneLineText)
            }
        }

        private func loadMap(_ item: CustCommercialAssetsItem) {
            clearMap()

            guard let latitude = item.latitude, let longitude = item.longitude,
                  MapView.hasValidCoordinates(latitude: latitude, longitude: longitude) else {
                mapContainer.appendChild(
                    emptyState("No hay coordenadas registradas para esta unidad.")
                )
                return
            }

            let request = mapRequest
            let generation = editorGeneration
            let sessionId = custCatchID
            AssetItemMapBridge.install(in: self)
            mapContainer.appendChild(emptyState("Cargando mapa…"))

            API.v1.jwt { [weak self] token in
                guard let self, self.acceptsEditor(generation, sessionId: sessionId),
                      self.mapRequest == request, self.assetItemId == item.id else { return }
                self.mapContainer.innerHTML = ""
                guard let token,
                      let createMap = JSObject.global["createAssetItemLocationMap"].function,
                      let map = createMap(self.mapId, token, latitude, longitude).object else {
                    self.mapContainer.appendChild(
                        emptyState("No fue posible cargar el mapa.")
                    )
                    return
                }

                self.assetLocationMap = map
                self.applyMapHistory()
            }
        }

        private func clearMap() {
            mapRequest = UUID()
            if let assetLocationMap { _ = assetLocationMap.destroy?() }
            assetLocationMap = nil
            mapContainer.innerHTML = ""
        }

        private func applyMapHistory() {
            guard kardexHistoryComplete, let assetLocationMap,
                  let data = try? JSONEncoder().encode(Array(historyLocations.reversed())),
                  let json = String(data: data, encoding: .utf8) else { return }
            _ = assetLocationMap.setHistory?(json)
        }

        private func loadKardex() {
            if !kardexLoaded {
                if let kardexResponse {
                    renderKardex(kardexResponse)
                } else {
                    kardexGrid.innerHTML = ""
                    kardexGrid.appendChild(UMinorTitle("Cargando kardex…"))
                }
            }
            loadKardexHistory()
        }

        private func loadKardexHistory() {
            guard isInDOM, !isLoadingItem, let assetItemId,
                  !isLoadingKardexHistory, !kardexHistoryComplete else { return }
            isLoadingKardexHistory = true
            historyRequest = UUID()
            historyLocations = []
            loadKardexPage(
                assetItemId: assetItemId, page: 0, previousEventId: nil,
                request: historyRequest, generation: editorGeneration, sessionId: custCatchID
            )
        }

        private func loadKardexPage(
            assetItemId: UUID,
            page: Int,
            previousEventId: UUID?,
            request: UUID,
            generation: UUID,
            sessionId: UUID
        ) {
            API.custAssetsV1.getAssetItemKardex(assetItemId: assetItemId, page: page) { [weak self] response in
                guard let self, self.acceptsEditor(generation, sessionId: sessionId),
                      self.historyRequest == request, self.assetItemId == assetItemId else { return }

                guard let response else {
                    self.failKardexHistory("No fue posible consultar el kardex.")
                    return
                }
                guard response.status == .ok else {
                    self.failKardexHistory(response.msg)
                    return
                }
                guard let payload = response.data, payload.page == page,
                      payload.events.last?.id != previousEventId || page == 0,
                      !payload.hasMore || !payload.events.isEmpty else {
                    self.failKardexHistory("No fue posible consultar el historial de ubicaciones.")
                    return
                }

                if page == 0 {
                    self.kardexResponse = payload
                    if self.activeTab == .kardex { self.renderKardex(payload) }
                }
                self.retainLatestLocations(payload.events)

                // Kardex pages are oldest first; scan every page before publishing the latest nine.
                if payload.hasMore {
                    self.loadKardexPage(
                        assetItemId: assetItemId, page: page + 1,
                        previousEventId: payload.events.last?.id,
                        request: request, generation: generation, sessionId: sessionId
                    )
                } else {
                    self.isLoadingKardexHistory = false
                    self.kardexHistoryComplete = true
                    self.applyMapHistory()
                }
            }
        }

        private func retainLatestLocations(_ events: [CustAssetsComponents.CustCommercialAssetsItemKardexObject]) {
            let current = loadedPayload.flatMap { payload -> MapCoordinate? in
                guard let latitude = payload.item.latitude, let longitude = payload.item.longitude else { return nil }
                return MapCoordinate(latitude: latitude, longitude: longitude)
            }
            var unique = Dictionary(uniqueKeysWithValues: historyLocations.map { ($0.coordinate, $0) })
            for event in events {
                guard let latitude = event.latitude, let longitude = event.longitude,
                      MapView.hasValidCoordinates(latitude: latitude, longitude: longitude) else { continue }
                let location = MapHistoryLocation(
                    latitude: latitude, longitude: longitude, createdAt: event.createdAt, eventId: event.id
                )
                guard location.coordinate != current else { continue }
                if let existing = unique[location.coordinate], !Self.isNewer(location, than: existing) { continue }
                unique[location.coordinate] = location
            }
            historyLocations = Array(unique.values.sorted { Self.isNewer($0, than: $1) }.prefix(Self.maxMapLocations - 1))
        }

        private static func isNewer(_ lhs: MapHistoryLocation, than rhs: MapHistoryLocation) -> Bool {
            lhs.createdAt == rhs.createdAt
                ? lhs.eventId.uuidString > rhs.eventId.uuidString
                : lhs.createdAt > rhs.createdAt
        }

        private func failKardexHistory(_ message: String) {
            isLoadingKardexHistory = false
            historyLocations = []
            if kardexResponse == nil {
                kardexGrid.innerHTML = ""
                kardexGrid.appendChild(emptyState(message))
            }
        }

        private func renderKardex(_ payload: CustAssetsComponents.GetAssetItemKardexResponse) {
            kardexLoaded = true
            kardexGrid.innerHTML = ""
            guard !payload.events.isEmpty else {
                kardexGrid.appendChild(emptyState("No hay movimientos registrados para esta unidad."))
                return
            }

            if !payload.currentStateMatchesLatestEvent {
                kardexGrid.appendChild(
                    UMinorTitle("El estado actual difiere del último evento registrado.")
                        .color(.orange)
                        .marginBottom(8.px)
                )
            }
            payload.events.forEach { event in
                kardexGrid.appendChild(kardexEventView(event))
            }
        }

        private func kardexEventView(_ event: CustAssetsComponents.CustCommercialAssetsItemKardexObject) -> Div {
            VBox(.raised) {
                Div {
                    Div {
                        USubTitle(event.eventType.description)
                            .class(.oneLineText)

                        UMinorTitle(getDate(event.createdAt).formatedLong)
                            .class(.oneLineText)
                            .marginTop(2.px)
                    }
                    .custom("min-width", "0")

                    if let latitude = event.latitude, let longitude = event.longitude,
                       MapView.hasValidCoordinates(latitude: latitude, longitude: longitude) {
                        USmallButton {
                            Img()
                                .src(TCOrderViewIcon.map.source)
                                .attribute("aria-hidden", "true")
                                .width(22.px)
                                .height(22.px)
                        }
                        .attribute("type", "button")
                        .attribute("title", "Ver ubicación en mapa")
                        .attribute("aria-label", "Ver ubicación en mapa")
                        .width(34.px)
                        .height(34.px)
                        .padding(all: 5.px)
                        .display(.inlineFlex)
                        .custom("align-items", "center")
                        .custom("justify-content", "center")
                        .custom("flex", "0 0 auto")
                        .onClick {
                            addToDom(
                                MapView(latitude: latitude, longitude: longitude),
                                presentation: .interactive
                            )
                        }
                    }
                }
                .display(.flex)
                .custom("align-items", "flex-start")
                .custom("justify-content", "space-between")
                .custom("gap", "10px")

                Div {
                    self.detail("Tipo de ubicación", event.toLinkedTo?.description ?? event.toLinkType?.description)
                    self.detail("Ubicación", event.toLinkedTo?.name)
                    self.detail("Estado", event.toStatus?.description.capitalized)
                    self.detail("Realizado por", event.performedByUser.username)
                    self.detail("Archivos", event.images.isEmpty ? "—" : String(event.images.count))
                }
                .display(.grid)
                .custom("grid-template-columns", "repeat(auto-fit, minmax(150px, 1fr))")
                .custom("gap", "6px")
                .marginTop(8.px)

                if !event.noteId.activity.isEmpty {
                    Div(event.noteId.activity)
                        .custom("white-space", "pre-wrap")
                        .custom("line-height", "1.45")
                        .marginTop(8.px)
                }

                self.kardexMediaGrid(event.images)
            }
            .marginBottom(8.px)
        }

        private func kardexMediaGrid(_ images: [CustGeneralFiles]) -> Div {
            guard !images.isEmpty else { return Div() }

            let url = ImagePickerTo.order.url(
                url: custCatchUrl,
                pDir: pDir,
                isPreRegistration: false,
                accountType: custCatchAccountType
            )
            let files = images.map {
                MediaViewer.MediaFile(
                    fileId: $0.id,
                    file: $0.file,
                    avatar: $0.avatar,
                    type: $0.type,
                    url: url
                )
            }
            let grid = Div()
                .display(.grid)
                .custom("grid-template-columns", "repeat(auto-fit, minmax(90px, 1fr))")
                .custom("gap", "6px")
                .marginTop(10.px)

            for (index, image) in images.enumerated() {
                let name = image.avatar.isEmpty ? image.file : image.avatar
                let source = name.hasPrefix("/") || name.hasPrefix("https://") || name.hasPrefix("http://") ? name : url + name
                grid.appendChild(
                    Img()
                        .src(source)
                        .attribute("alt", "Evidencia \(index + 1)")
                        .width(100.percent)
                        .height(92.px)
                        .custom("object-fit", "contain")
                        .custom("border", "1px solid rgba(66, 183, 245, 0.28)")
                        .custom("border-radius", "8px")
                        .cursor(.pointer)
                        .onClick {
                            addToDom(
                                MediaViewer(
                                    relid: nil,
                                    type: .content,
                                    url: url,
                                    files: files,
                                    currentView: index,
                                    allowsMediaActions: false
                                ),
                                presentation: .interactive
                            )
                        }
                )
            }

            return grid
        }

        private func detail(_ label: String, _ value: String?) -> Div {
            Div {
                UMinorTitle(label)
                Div(value?.isEmpty == false ? value! : "—")
                    .class(.oneLineText)
                    .marginTop(2.px)
                    .attribute("title", value ?? "")
            }
            .padding(all: 8.px)
            .custom("border", "1px solid rgba(66, 183, 245, 0.18)")
            .custom("border-radius", "8px")
            .custom("background", "rgba(5, 17, 27, 0.42)")
            .custom("min-width", "0")
        }

        private func renderError(_ message: String) {
            contentView.innerHTML = ""
            contentView.appendChild(
                VBox(.raised) {
                    USubTitle("No se pudo cargar la unidad")
                    UMinorTitle(message).marginTop(5.px)
                }
            )
        }

        func addwarrantyCard() {

            guard !blockedActions else { return }

            guard let assetItemId else {
                showAlert(.alerta, "No se ha cargado id del activo")
                return
            }

            let view = AddWarrantyCard(
                loadType:.asset(assetId: assetItemId)
            ) { cardCode in
            
                self.serviceCard = cardCode

            }

            addToDom(view)
            
        }

        func startassetServiceOrder() {
            guard canStartServiceOrder, !isBusy, let payload = loadedPayload else { return }
            addToDom(CustAssetItemCreateOrder(payload: payload) { [weak self] orderId in
                guard let self, self.isInDOM else { return }
                self.load()
                OrderCatchControler.shared.loadFolio(orderid: orderId) {
                    account, order, notes, payments, charges, pocs, files, contracts,
                    equipments, rentals, transferOrder, orderHighPriorityNote,
                    accountHighPriorityNote, tasks, route, loadFromCatch in
                    let overview = AccoutOverview(id: .id(order.custAcct))
                    overview.loadOrder(
                        account: account, order: order, notes: notes, payments: payments,
                        charges: charges, pocs: pocs, files: files, contracts: contracts,
                        equipments: equipments, rentals: rentals,
                        transferOrder: transferOrder,
                        orderHighPriorityNote: orderHighPriorityNote,
                        accountHighPriorityNote: accountHighPriorityNote,
                        tasks: tasks, orderRoute: route, loadFromCatch: loadFromCatch
                    )
                    minViewAcctRefrence[order.custAcct] = overview
                    addToDom(overview)
                }
            })
        }

        private func refreshOrderAvailability(
            _ payload: CustAssetsComponents.GetAssetItemResponse,
            generation: UUID,
            sessionId: UUID
        ) {
            canStartServiceOrder = false
            let item = payload.item
            guard !blockedActions, item.status == .active,
                  payload.asset.status == .active,
                  let accountId = item.owningAccount,
                  let currentStoreId = item.currentLocationId,
                  item.currentLocation == .store || item.currentLocation == .warehouse else { return }
            let requestId = UUID()
            orderAvailabilityRequest = requestId
            API.custAPIV1.loadStore(storeId: currentStoreId) { [weak self] locationResponse in
                guard let self, self.acceptsEditor(generation, sessionId: sessionId),
                      self.orderAvailabilityRequest == requestId,
                      locationResponse?.status == .ok,
                      locationResponse?.data?.config.operationType == .internal else { return }
                API.custAccountV1.load(id: .id(accountId)) { [weak self] accountResponse in
                    guard let self, self.acceptsEditor(generation, sessionId: sessionId),
                          self.orderAvailabilityRequest == requestId,
                          accountResponse?.status == .ok,
                          accountResponse?.data?.custAcct.id == accountId else { return }
                    self.canStartServiceOrder = true
                }
            }
        }
        
        override func didRemoveFromDOM() {
            editorGeneration = UUID()
            orderAvailabilityRequest = UUID()
            historyRequest = UUID()
            isLoadingKardexHistory = false
            clearMap()
            super.didRemoveFromDOM()
            $title.removeAllListeners()
            $activeTab.removeAllListeners()
            $avatar.removeAllListeners()
            $itemName.removeAllListeners()
            $serial.removeAllListeners()
            $currentCost.removeAllListeners()
            $selectedSectionId.removeAllListeners()
            $selectedSubSectionId.removeAllListeners()
            $isBusy.removeAllListeners()
            $canStartServiceOrder.removeAllListeners()
        }

    }

}

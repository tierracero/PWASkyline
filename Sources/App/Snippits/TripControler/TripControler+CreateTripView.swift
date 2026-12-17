//
// TripControler+CreateTripView.swift
//

import Foundation
import TCFundamentals
import TCFireSignal
import Web

class CreateTripView: Div {
    
    nonisolated override class var name: String { "div" }

    let account: CustAcctSearch

    var operadors: [CustCommercialTripOperador]

    var insurances: [CustCommercialTripInsurance]

    var permits: [CustCommercialTripPermit]

    var vehicals: [CustCommercialTripVehical]

    var trailers: [CustCommercialTripTrailer]
    
    var merchendises: [FiscalMercanciaBase]
    
    var baseLocationsOrigin: [FiscalLocationBase] = []

    var baseLocationsDestination: [FiscalLocationBase] = []

    private let callback: (
        _ result: API.custCommercialTrips.GetTripResponse
    ) -> Void

    init(
        account: CustAcctSearch,
        operadors: [CustCommercialTripOperador],
        insurances: [CustCommercialTripInsurance],
        permits: [CustCommercialTripPermit],
        vehicals: [CustCommercialTripVehical],
        trailers: [CustCommercialTripTrailer],
        merchendises: [FiscalMercanciaBase],
        locations: [FiscalLocationBase],
        callback: @escaping (
            _ result: API.custCommercialTrips.GetTripResponse
        ) -> Void
    ) {
        self.account = account
        self.operadors = operadors
        self.insurances = insurances
        self.permits = permits
        self.vehicals = vehicals
        self.trailers = trailers
        self.merchendises = merchendises
        self.callback = callback
        
        super.init()

        locations.forEach { location in 
            if location.placementType == .origen {
                baseLocationsOrigin.append(location)
            }
            else {
                baseLocationsDestination.append(location)
            }
        }

    }

    required init() {
        fatalError("init() has not been implemented")
    }

    @State var operador: CustCommercialTripOperador? = nil

    @State var permit: CustCommercialTripPermit? = nil

    @State var vehical: CustCommercialTripVehical? = nil

    @State var trailerOne: CustCommercialTripTrailer? = nil

    @State var trailerTwo: CustCommercialTripTrailer? = nil

    @State var civilInsurance: CustCommercialTripInsurance? = nil

    @State var ambientInsurance: CustCommercialTripInsurance? = nil

    @State var payloadInsurance: CustCommercialTripInsurance? = nil

    @State var merchendise: [FiscalMercanciaItem] = []

    @State var profiles: [FiscalComponents.Profile] = fiscalProfiles

    @State var profile: FiscalComponents.Profile? = fiscalProfiles.first

    @State var fiscalProfileListener = fiscalProfiles.first?.id.uuidString ?? ""

    @State var origin: CustCommercialTripsComponents.TripLocation? = nil

    @State var destination: CustCommercialTripsComponents.TripLocation? = nil

    @State private var additionalDestinations: [CustCommercialTripsComponents.TripLocation] = []

    @State var balance: String = ""

    @State var odometerInitial = ""

    @State var odometerFinal = ""

    @State var requierTrailer: Bool = false

    @State var autoForm: Bool = true 

    @State private var isLoadingAssets = false
    private var assetSearchRequest = 0
    private var assetPicker: SearchComertialAsset?
    private var assetEditor: AddCartaPorteMerchendise?

    @DOM override var body: DOM.Content {
        VPopUp(.full) {

            VHeader("Crear Nuevo Viaje", icon: "icon_route.png") {

                USmallButton("Crear Viaje")
                    .custom("background", "var(--tc-beta-orange)")
                    .custom("color", "#151719")
                    .onClick {
                        self.createTrip()
                    }
            } onClose: {
                self.remove()
            }

            VBodyGrid {

                VGrid(.full) {
                    VBox(.raised) {

                        VGrid(.half){

                            H1("Cliente")
                            .color(.orange)

                            H2(self.account.businessName)
                                .margin(all: 0.px)
                                .fontSize(22.px)
                                .color(.white)

                            Div("Cuenta \(self.account.folio) · RFC \(self.account.fiscalRfc)")
                                .marginTop(4.px)
                                .class(.oneLineText)
                                .color(.gray)
                                
                        }
                        .overflow(.hidden)

                        self.issuerView


                        VGrid(.oneForth){

                            Div{

                                    UField("Costo del viaje") {
                                        UTextField(self.$balance)
                                            .placeholder("0.00")
                                            .onFocus { field in
                                                field.select()
                                            }
                                    }
                            }

                            Div{
                                UField("Odómetro inicial", required: false) {
                                    UTextField(self.$odometerInitial)
                                        .placeholder("Opcional")
                                        .onFocus { field in
                                            field.select()
                                        }
                                }

                            }

                            Div{
                                
                                UField("Odómetro final", required: false) {
                                    UTextField(self.$odometerFinal)
                                        .placeholder("Opcional")
                                        .onFocus { field in
                                            field.select()
                                        }
                                }
                            }

                        }

                    }
                    // Let the existing .half/.oneForth/.oneForth children
                    // resolve against the shared 12-column VGrid system.
                    .class(Class(TCTripBetaClass.grid))
                    .custom("gap", "24px")
                }

                VGrid(.twoThirds) {

                    VBox {
                        Div {
                            self.componentTitle(
                                "Ruta del viaje",
                                icons: ["icon_destination.png"]
                            )
                            self.addDestinationButton
                        }
                        .display(.flex)
                        .custom("align-items", "center")
                        .custom("justify-content", "space-between")
                        .custom("flex-wrap", "wrap")
                        .custom("gap", "10px")

                        self.routeGrid
                    }

                    VBox {
                        Div {

                            USmallButton("Agregar mercancía")
                                .marginRight(7.px)
                                .float(.right)
                                .onClick {
                                    self.addMerchendise()
                                }
                                
                            if self.account.isConcessionaire {
                                self.searchAssetButton()
                                .float(.right)
                                .display(self.$origin.map {

                                    guard let origin = $0 else {
                                        return .none
                                    }

                                    guard origin.locationType == .store ||  origin.locationType == .warehouse || origin.locationType == .subaccount else {
                                        return .none
                                    }

                                    return .block

                                })
                                .hidden(self.$origin.map {

                                    guard let origin = $0 else {
                                        return true
                                    }

                                    guard origin.locationType == .store ||  origin.locationType == .warehouse || origin.locationType == .subaccount else {
                                        return true
                                    }

                                    return false

                                })
                            }

                            self.componentTitle(
                                "Mercancía a trasladar",
                                icons: ["icon_merchandise.png"]
                            )
                            .float(.left)


                        }

                        Div().clear(.both)

                        self.mercaciaGrid
                    }

                }

                VGrid(.oneThird) {
                    self.operadorPanel
                    self.vehicalPanel
                    self.insurancePanel
                    self.trailerPanel
                }
            
            }
        }
    }
    
    override func didAddToDOM() {
        super.didAddToDOM()

        self.selectOperador()

    }

    override func buildUI() {
        super.buildUI()

        TCTripBetaTheme.apply(to: self)
        TCCrystalSurfaceTheme.apply(to: self, variant: .trip)
        
        position(.fixed)
        height(100.percent)
        width(100.percent)
        left(0.px)
        top(0.px)

        fiscalProfileSelect.innerHTML = ""

        profiles.forEach { profile in
            fiscalProfileSelect.appendChild(
                Option("\(profile.razon) · \(profile.rfc)")
                    .value(profile.id.uuidString)
                    .selected(profile.id == self.profile?.id)
            )
        }

        $fiscalProfileListener.listen { profileId in
            self.profile = self.profiles.first {
                $0.id.uuidString == profileId
            }
        }

        $vehical.listen { item in

            self.requierTrailer = item?.requierTrailer ?? false

            if !self.requierTrailer {
                self.trailerOne = nil
                self.trailerTwo = nil
            }

        }

        $origin.listen { _ in
            self.invalidateAssetSelection()
            self.merchendise.removeAll { $0.merchandiseType == .commercialAsset }
            self.renderRoute()
        }

        $destination.listen { _ in
            self.renderRoute()
        }

        $additionalDestinations.listen { _ in
            self.renderRoute()
        }

        renderRoute()

        $merchendise.listen { merchendise in
            self.mercaciaGrid.innerHTML = ""

            merchendise.forEach { item in
                self.mercaciaGrid.appendChild(
                    CartaPorteMerchendise(merchadise: item) { id in
                        self.merchendise.removeAll { $0.id == id }
                    }
                )
            }
        }

    }

    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        invalidateAssetSelection()

        $operador.removeAllListeners()
        $permit.removeAllListeners()
        $vehical.removeAllListeners()
        $trailerOne.removeAllListeners()
        $trailerTwo.removeAllListeners()
        $civilInsurance.removeAllListeners()
        $ambientInsurance.removeAllListeners()
        $payloadInsurance.removeAllListeners()
        $merchendise.removeAllListeners()
        $profiles.removeAllListeners()
        $profile.removeAllListeners()
        $fiscalProfileListener.removeAllListeners()
        $origin.removeAllListeners()
        $destination.removeAllListeners()
        $additionalDestinations.removeAllListeners()
        $balance.removeAllListeners()
        $odometerInitial.removeAllListeners()
        $odometerFinal.removeAllListeners()
        $requierTrailer.removeAllListeners()
        $isLoadingAssets.removeAllListeners()
    }

    private func componentTitle(_ title: String, icons: [String]) -> Div {
        Div {
            ForEach(icons) { icon in
                Img()
                    .src("/skyline/media/\(icon)")
                    .class(.iconBlue)
                    .height(24.px)
            }

            UTitle(title)
        }
        .display(.flex)
        .custom("align-items", "center")
        .custom("gap", "7px")
        .custom("min-width", "0")
    }

    lazy var fiscalProfileSelect = USelectField(self.$fiscalProfileListener)
        .width(100.percent)
        .custom("min-height", "38px")
        .attribute("aria-label", "Seleccionar perfil fiscal")

    lazy var issuerView = VGrid(.oneForth) {
        Div {

            Div {
                H1("Perfil Fiscal")
                    .color(.orange)
            }

            Div {

                Img()
                    .src("/skyline/media/fiscal_icon.png")
                    .marginRight(7.px)
                    .class(.iconBlue)
                    .height(28.px)
                    .float(.left)

                Div {

                    UMinorTitle("Perfil de Facturación")

                    Div(self.$profile.map { $0?.razon ?? "" })
                        .class(.oneLineText)
                        .fontSize(15.px)
                        .color(.white)

                    Div(self.$profile.map { $0?.rfc ?? "" })
                        .class(.oneLineText)
                        .fontSize(14.px)
                        .color(.gray)
                }
                .float(.left)

                Div().clear(.both)

            }

        }

        UField("Cambiar perfil", required: false) {
            self.fiscalProfileSelect
        }
        .hidden(self.$profiles.map{ $0.count < 2 })
        .display(self.$profiles.map{ ($0.count < 2) ? .none : .block })
    }

    private var selectedDestinations: [CustCommercialTripsComponents.TripLocation] {
        [destination].compactMap { $0 } + additionalDestinations
    }

    private var selectedLocations: [CustCommercialTripsComponents.TripLocation] {
        [origin].compactMap { $0 } + selectedDestinations
    }

    private var assetLocations: [CustCommercialTripsComponents.TripLocation] {
        selectedLocations.filter { location in
            guard location.locationId != nil else { return false }
            switch location.locationType {
            case .store, .warehouse, .subaccount: return true
            default: return false
            }
        }
    }

    private var assetDestinations: [CustCommercialTripsComponents.TripLocation] {
        assetLocations.filter { $0.placementType == .destino }
    }

    private lazy var addDestinationButton = USmallButton("Agregar Destino")
        .class(Class(TCCrystalSurfaceClass.goodButton))
        .custom("margin-left", "auto")
        .display(.none)
        .onClick {
            self.selectLocation(.destino, appendingDestination: true)
        }

    private func renderRoute() {
        let canAddDestination = origin != nil && destination != nil
        addDestinationButton.hidden(!canAddDestination)
        addDestinationButton.display(canAddDestination ? .inlineFlex : .none)
        routeGrid.custom(
            "grid-template-columns",
            additionalDestinations.isEmpty ? "repeat(2, minmax(0, 1fr))" : "minmax(0, 1fr)"
        )
        renderLocationSlot(origin, placementType: .origen, container: originLocationSlot)
        renderLocationSlot(destination, placementType: .destino, container: destinationLocationSlot)
        additionalLocationSlots.innerHTML = ""
        additionalDestinations.forEach { item in
            let slot = Div().custom("min-width", "0")
            renderLocationSlot(item, placementType: .destino, container: slot, isAdditional: true)
            additionalLocationSlots.appendChild(slot)
        }
    }

    private func renderLocationSlot(
        _ item: CustCommercialTripsComponents.TripLocation?,
        placementType: TipoUbicacion,
        container: Div,
        isAdditional: Bool = false
    ) {
        container.innerHTML = ""

        guard let item else {
            container.appendChild(locationPlaceholder(for: placementType))
            return
        }

        container.appendChild(
            CartaPorteUbicacion(
                placement: fiscalLocationItem(from: item),
                canRemove: isAdditional || additionalDestinations.isEmpty,
                edit: { _ in
                    self.manageLocationItem(item, isEditing: true)
                }
            ) { _ in
                if isAdditional {
                    self.removeAdditionalDestination(matching: item)
                } else {
                    self.clearLocation(placementType, matching: item)
                }
            }
        )
    }

    private func locationPlaceholder(for placementType: TipoUbicacion) -> Div {

        let isOrigin = (placementType == .origen)

        let title = isOrigin ? "Seleccionar Origen" : "Seleccionar Destino"

        let icon = isOrigin ? "icon_origin.png" : "icon_destination.png"

        return Div {
            Img()
                .src("/skyline/media/\(icon)")
                .class(.iconBlue)
                .height(34.px)

            Div(title)
                .fontSize(16.px)
                .fontWeight(.bold)
                .custom("color", "var(--tc-crystal-ink)")

            Div("Elige una ubicación registrada o crea una nueva")
                .fontSize(14.px)
                .custom("color", "var(--tc-crystal-muted)")
        }
        .display(.flex)
        .custom("flex-direction", "column")
        .custom("align-items", "center")
        .custom("justify-content", "center")
        .custom("gap", "7px")
        .custom("min-height", "136px")
        .custom("box-sizing", "border-box")
        .custom("background", "var(--tc-crystal-surface)")
        .custom("border", "1px dashed var(--tc-crystal-blue)")
        .borderRadius(all: 10.px)
        .margin(all: 7.px)
        .cursor(.pointer)
        .onClick {
            self.selectLocation(placementType)
        }
    }

    lazy var originLocationSlot = Div()
        .custom("min-width", "0")

    lazy var destinationLocationSlot = Div()
        .custom("min-width", "0")

    private lazy var additionalLocationSlots = Div()
        .custom("display", "contents")

    lazy var routeGrid = Div {
        self.originLocationSlot
        self.destinationLocationSlot
        self.additionalLocationSlots
    }
        .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
        .custom("background", "var(--tc-beta-surface-deep)")
        .border(width: .thin, style: .solid, color: .gray)
        .custom("min-height", "150px")
        .custom("max-height", "360px")
        .custom("margin-top", "12px")
        .borderRadius(all: 10.px)
        .custom("gap", "10px")
        .overflow(.auto)
        .display(.grid)

        // display:grid;grid-template-columns:repeat(2, minmax(0, 1fr));gap:10px;min-height:150px;max-height:360px;margin-top:12px;background:var(--tc-beta-surface-deep);border:thin solid gray;border-radius:10.0px;overflow:auto;


    lazy var mercaciaGrid = Div()
        .custom("min-height", "190px")
        .custom("max-height", "360px")
        .custom("margin-top", "12px")
        .custom("background", "var(--tc-beta-surface-deep)")
        .border(width: .thin, style: .solid, color: .gray)
        .borderRadius(all: 10.px)
        .overflow(.auto)
    
    lazy var operadorPanel = VBox {
        
        Div {

            Div{

                Img()
                    .src("/skyline/media/add.png")
                    .cursor(.pointer)
                    .height(24.px)
                    .onClick {
                        self.selectOperador()
                    }

            }
            .float(.right)

            self.componentTitle(
                "Operador",
                icons: ["icon_operador.png"]
            )
                .float(.left)

        }
        
        Div{

            self.operadorSelectButton

            self.operadorSelectedView

        }
        .overflow(.auto)

    }
    .overflow(.hidden)
    .display(.grid)

    lazy var vehicalPanel = VBox {


        Div {
            Div{
                Img()
                    .src("/skyline/media/add.png")
                    .cursor(.pointer)
                    .height(24.px)
                    .onClick {
                        self.selectVehical()
                    }
            }
            .float(.right)

            self.componentTitle(
                "Vehículo y permiso",
                icons: ["icon_vehical.png", "icon_permition.png"]
            )
                .float(.left)

        }
        
        Div().clear(.both).height(3.px)
        
        Div{

            self.vehicalSelectButton
            self.vehicalSelectedView

        }
        .overflow(.auto)

    }
    .overflow(.hidden)
    .display(.grid)

    lazy var insurancePanel = VBox {
        
        Div {

            self.componentTitle(
                "Pólizas de seguro",
                icons: ["icon_insurance.png"]
            )

        }
        
        Div().clear(.both).height(3.px)
        
        Div {

            Div{
                Img()
                    .src("/skyline/media/add.png")
                    .cursor(.pointer)
                    .height(24.px)
                    .onClick {
                        self.selectInsurance(.civil)
                    }
            }
            .float(.right)

            Label("Civil").color(.white)

        }
        
        self.civilInsuranceSelectButton
        self.civilInsuranceSelectedView

        Div().class(.clear).height(7)

        Div {

            Div{
                Img()
                    .src("/skyline/media/add.png")
                    .cursor(.pointer)
                    .height(24.px)
                    .onClick {
                        self.selectInsurance(.ambient)
                    }
            }
            .float(.right)

            Label("Ambiental").color(.white)

        }
        
        self.ambientInsuranceSelectButton
        self.ambientInsuranceSelectedView

        Div().class(.clear).height(7.px)

        Div {

            Div{
                Img()
                    .src("/skyline/media/add.png")
                    .cursor(.pointer)
                    .height(24.px)
                    .onClick {
                        self.selectInsurance(.payload)
                    }
            }
            .float(.right)

            Label("Carga").color(.white)

        }
        self.payloadInsuranceSelectButton
        self.payloadInsuranceSelectedView
    }
    .overflowX(.hidden)
    .overflowY(.auto)
    .display(.grid)

    lazy var trailerPanel = VBox {

        self.componentTitle(
            "Remolques",
            icons: ["icon_trailer.png"]
        )
        
        Div().clear(.both).height(3.px)

        Table {
            Tr {
                Td {

                    Div("Este vehiculo no requiere remolque")
                    .color(.gray)
                    .fontSize(14.px)

                }
                .verticalAlign(.middle)
                .align(.center)
            }
        }
        .hidden(self.$requierTrailer)

        Div {
            Label("Remolque 1")
                .color(.white)
            self.trailerOneSelectButton
            self.trailerOneSelectedView

            Div().class(.clear).height(8.px)

            Label("Remolque 2")
                .color(.white)
            self.trailerTwoSelectButton
            self.trailerTwoSelectedView
        }
        .hidden(self.$requierTrailer.map { !$0 })
    }
    .overflow(.auto)
    .display(.grid)

    lazy var operadorSelectButton = Table {
        Tr{
            Td {
                Div("Seleccione Operador")
                .padding(all: 5.px)
                .class(.uibtn)
                .onClick {
                    self.selectOperador()
                }
            }
            .verticalAlign(.middle)
            .align(.center)
        }
    }
    .hidden(self.$operador.map { $0 != nil })
    .height(100.percent)
    .width(100.percent)

    lazy var operadorSelectedView = Div {

        Img()
            .src(self.$operador.map { tripAvatarSource($0?.avatar) })
            .width(64.px)
            .height(64.px)
            .borderRadius(all: 8.px)
            .custom("object-fit", "contain")
            .float(.left)
            .marginRight(8.px)

        Div {
            Div("Editar")
            .class(.uibtn)
            .float(.right)
            .onClick {
                guard let item = self.operador else { return }
                self.manageOperador(item)
            }

            Label("Tipo de Operador")
                .color(.white)    
        }
        

        Div(self.$operador.map { $0?.operadorType.description ?? "Seleccione operador" })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")

        Div().clear(.both).height(7)

        Label("Nombre del Operador")
            .color(.white)

        Div(self.$operador.map { $0?.operadorName ?? "Seleccione operador" })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")

        Div().clear(.both).height(7)

        Label("RFC del Operador")
            .color(.white)

        Div(self.$operador.map { $0?.operadorRfc ?? "Seleccione operador" })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")

        Div().class(.clear).height(7.px)

        Label("Licencia del Operador")
            .color(.white)

        Div(self.$operador.map { $0?.operadorLicens ?? "Seleccione operador" })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")

        Div().class(.clear).height(7.px)

        Label("Telefono del Operador")
            .color(.white)

        Div(self.$operador.map { $0?.operadorMobile ?? "Seleccione operador" })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")
    }
    .overflowX(.hidden)
    .overflowY(.auto)
    .hidden(self.$operador.map { $0 == nil })

    lazy var vehicalSelectButton = Table {
        Tr{
            Td {
                Div("Seleccione Vehiculo")
                    .padding(all: 5.px)
                    .class(.uibtn)
                    .onClick {
                        self.selectVehical()
                    }
            }
            .verticalAlign(.middle)
            .align(.center)
        }
    }
    .hidden(self.$vehical.map { $0 != nil })
    .height(100.percent)
    .width(100.percent)
    
    lazy var vehicalSelectedView = Div {

        Img()
            .src(self.$vehical.map { tripAvatarSource($0?.avatar) })
            .width(64.px)
            .height(64.px)
            .borderRadius(all: 8.px)
            .custom("object-fit", "contain")
            .float(.left)
            .marginRight(8.px)

        Div("Editar")
            .class(.uibtn)
            .float(.right)
            .onClick {
                guard let item = self.vehical else { return }
                self.manageVehical(item)
            }

        Label("Placas / Año / Modelo / Marca de Vehiculo")
            .color(.white)

        Div(self.$vehical.map { item in
            guard let item else { return "Seleccione vehiculo" }
            return "\(item.vehicalLicensePlate) / \(item.vehicalYear) / \(item.vehicalModel) / \(item.vehicalMake)"
        })
        .class(.textFiledBlackDark, .oneLineText)
        .custom("width", "calc(100% - 16px)")
        .height(31.px)
        .custom("padding-left", "8px")
        .custom("padding-right", "8px")

        Div().class(.clear).height(8.px)

        Div{
            Label("Tipo de Permiso / Transporte")
            .marginBottom(7.px)
                .color(.white)
                .hidden(self.$permit.map { $0 != nil })
        }
        self.permitSelectButton
        self.permitSelectedView
    }
    .overflowX(.hidden)
    .overflowY(.auto)
    .hidden(self.$vehical.map { $0 == nil })

    lazy var permitSelectButton = Div("Seleccione Permiso / Transporte")
        .padding(all: 5.px)
        .class(.uibtn)
        .hidden(self.$permit.map { $0 != nil })
        .onClick {
            self.selectPermit()
        }

    lazy var permitSelectedView = Div {
        Div{
            Div("Editar")
                .class(.uibtn)
                .float(.right)
                .onClick {
                    guard let item = self.permit else { return }
                    self.managePermit(item)
                }

            Label("Tipo de Permiso / Transporte")
                .color(.white)

        }
            
        Div().class(.clear).height(3.px)

        Div(self.$permit.map { $0?.permitTypeName ?? "Seleccione permiso" })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")

        Div().class(.clear).height(7.px)

        Label("Propietario del Permiso")
            .color(.white)

        Div(self.$permit.map { permit in
            guard let name = permit?.permitName, !name.isEmpty else {
                return "Seleccione permiso"
            }

            return name
        })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")

        Div().class(.clear).height(7.px)

        Label("Numero de Permiso")
            .color(.white)

        Div(self.$permit.map { $0?.permitNumber ?? "Seleccione permiso" })
            .class(.textFiledBlackDark, .oneLineText)
            .custom("width", "calc(100% - 16px)")
            .height(31.px)
            .custom("padding-left", "8px")
            .custom("padding-right", "8px")
    }
    .hidden(self.$permit.map { $0 == nil })

    lazy var civilInsuranceSelectButton = Div {
        Div("Seleccione Polisa Civil")
        .padding(all: 5.px)
        .class(.uibtn)
        .onClick {
            self.selectInsurance(.civil)
        }
    }
    .align(.center)
    .hidden(self.$civilInsurance.map { $0 != nil })

    lazy var civilInsuranceSelectedView = Div {
        Div {

            Div("Editar")
                .class(.uibtn)
                .float(.right)
                .onClick {
                    guard let item = self.civilInsurance else { return }
                    self.manageInsurance(.civil, item: item)
                }

            Label("Polisa Civil")
                .color(.white)
        }

        Div().class(.clear).height(3.px)

        Div(self.$civilInsurance.map { item in
            guard let item else { return "Seleccione polisa" }
            return "\(item.provider) | \(item.policyNumber)"
        })
        .class(.textFiledBlackDark, .oneLineText)
        .custom("width", "calc(100% - 16px)")
        .height(31.px)
        .custom("padding-left", "8px")
        .custom("padding-right", "8px")

    }
    .hidden(self.$civilInsurance.map { $0 == nil })

    lazy var ambientInsuranceSelectButton = Div {
        Div("Seleccione Polisa Ambiental")
        .padding(all: 5.px)
        .class(.uibtn)
        .onClick {
            self.selectInsurance(.ambient)
        }
    }
    .align(.center)
    .hidden(self.$ambientInsurance.map { $0 != nil })

    lazy var ambientInsuranceSelectedView = Div {
        Div {
            Div("Editar")
                .class(.uibtn)
                .float(.right)
                .onClick {
                    guard let item = self.ambientInsurance else { return }
                    self.manageInsurance(.ambient, item: item)
                }
                
            Label("Polisa Ambiental")
                .color(.white)
        }

        Div().class(.clear).height(3.px)

        Div(self.$ambientInsurance.map { item in
            guard let item else { return "Seleccione polisa" }
            return "\(item.provider) | \(item.policyNumber)"
        })
        .class(.textFiledBlackDark, .oneLineText)
        .custom("width", "calc(100% - 16px)")
        .height(31.px)
        .custom("padding-left", "8px")
        .custom("padding-right", "8px")

    }
    .hidden(self.$ambientInsurance.map { $0 == nil })

    lazy var payloadInsuranceSelectButton = Div {
        Div("Seleccione Polisa Carga")
        .padding(all: 5.px)
        .class(.uibtn)
        .hidden(self.$payloadInsurance.map { $0 != nil })
        .onClick {
            self.selectInsurance(.payload)
        }
    }
    .align(.center)

    lazy var payloadInsuranceSelectedView = Div{

        Div {
            Div("Editar")
                .class(.uibtn)
                .float(.right)
                .onClick {
                    guard let item = self.payloadInsurance else { return }
                    self.manageInsurance(.payload, item: item)
                }

            Label("Polisa Carga")
                .color(.white)
        }

        Div().class(.clear).height(3.px)


        Div(self.$payloadInsurance.map { item in
            guard let item else { return "Seleccione polisa" }
            return "\(item.provider) | \(item.policyNumber)"
        })
        .class(.textFiledBlackDark, .oneLineText)
        .custom("width", "calc(100% - 16px)")
        .height(31.px)
        .custom("padding-left", "8px")
        .custom("padding-right", "8px")

    }
    .hidden(self.$payloadInsurance.map { $0 == nil })

    lazy var trailerOneSelectButton = Div("Seleccione Remolque 1")
        .padding(all: 5.px)
        .class(.uibtn)
        .hidden(self.$trailerOne.map { $0 != nil })
        .onClick {
            self.selectTrailer(.one)
        }

    lazy var trailerOneSelectedView = Div {
        Img()
            .src(self.$trailerOne.map { tripAvatarSource($0?.avatar) })
            .width(48.px)
            .height(48.px)
            .borderRadius(all: 8.px)
            .custom("object-fit", "contain")
            .float(.left)
            .marginRight(8.px)

        Div("Editar")
            .class(.uibtn)
            .float(.right)
            .onClick {
                guard let item = self.trailerOne else { return }
                self.manageTrailer(item, placement: .one)
            }

        Div().class(.clear).height(3.px)

        Div(self.$trailerOne.map { item in
            guard let item else { return "Seleccione Remolque 1" }
            return "\(item.name) | \(item.series)"
        })
        .class(.textFiledBlackDark, .oneLineText)
        .custom("width", "calc(100% - 16px)")
        .height(31.px)
        .custom("padding-left", "8px")
        .custom("padding-right", "8px")

    }
    .hidden(self.$trailerOne.map { $0 == nil })

    lazy var trailerTwoSelectButton = Div("Seleccione Remolque 2")
        .padding(all: 5.px)
        .class(.uibtn)
        .hidden(self.$trailerTwo.map { $0 != nil })
        .onClick {
            self.selectTrailer(.two)
        }

    lazy var trailerTwoSelectedView = Div {
        Img()
            .src(self.$trailerTwo.map { tripAvatarSource($0?.avatar) })
            .width(48.px)
            .height(48.px)
            .borderRadius(all: 8.px)
            .custom("object-fit", "contain")
            .float(.left)
            .marginRight(8.px)

        Div("Editar")
            .class(.uibtn)
            .float(.right)
            .onClick {
                guard let item = self.trailerTwo else { return }
                self.manageTrailer(item, placement: .two)
            }

        Div().class(.clear).height(3.px)

        Div(self.$trailerTwo.map { item in
            guard let item else { return "Seleccione Remolque 2" }
            return "\(item.name) | \(item.series)"
        })
        .class(.textFiledBlackDark, .oneLineText)
        .custom("width", "calc(100% - 16px)")
        .height(31.px)
        .custom("padding-left", "8px")
        .custom("padding-right", "8px")

    }
    .hidden(self.$trailerTwo.map { $0 == nil })

    enum TrailerPlacement {
        case one
        case two
    }

    func manageOperador(_ item: CustCommercialTripOperador? = nil) {
        if let item {
            addToDom(TripControlerManageOperator(item: item) { result in
                self.handleOperador(result)
            })
        } else {
            addToDom(TripControlerManageOperator { result in
                self.handleOperador(result)



            })
        }
    }

    func manageVehical(_ item: CustCommercialTripVehical? = nil) {
        if let item {
            addToDom(TripControlerManageVehical(item: item) { result in
                self.handleVehical(result)
            })
        } else {
            addToDom(TripControlerManageVehical { result in
                self.handleVehical(result)
            })
        }
    }

    func managePermit(_ item: CustCommercialTripPermit? = nil) {
        if let item {
            addToDom(TripControlerManagePermit(item: item) { result in
                self.handlePermit(result)
            })
        } else {
            addToDom(TripControlerManagePermit { result in
                self.handlePermit(result)
            })
        }
    }

    func manageInsurance(_ type: ComertialTripInsuranceType, item: CustCommercialTripInsurance? = nil) {
        if let item {
            addToDom(TripControlerManageInsurance(item: item) { result in
                self.handleInsurance(result, selectedType: type)
            })
        } else {
            addToDom(TripControlerManageInsurance(type: type) { result in
                self.handleInsurance(result, selectedType: type)
            })
        }
    }

    func manageTrailer(_ item: CustCommercialTripTrailer? = nil, placement: TrailerPlacement? = nil) {
        if let item {
            addToDom(TripControlerManageTrailer(item: item) { result in
                self.handleTrailer(result, placement: placement)
            })
        } else {
            addToDom(TripControlerManageTrailer { result in
                self.handleTrailer(result, placement: placement)
            })
        }
    }

    /// origen, destino
    func manageDestination(_ placementType: TipoUbicacion, appendingDestination: Bool = false) {
        let currentPlacementCount = appendingDestination ? selectedLocations.count : (placementType == .origen ? 0 : 1)

        addToDom(ManageLocationBase(currentPlacementCount: currentPlacementCount) { [weak self] result in
            guard let self, self.isInDOM else { return }
            self.handleDestination(result, appendingDestination: appendingDestination)
        })
    }

    func manageMerchendise(_ item: FiscalMercanciaBase? = nil) {
        guard origin != nil, destination != nil else {
            showError(.requiredField, "Agregue Origen y Destino antes de agregar mercancia")
            return
        }

        if let item {
            addToDom(TripControlerManageMerchendiseBase(item: item) { result in
                self.handleMerchendiseBase(result)
            })
        } else {
            addToDom(TripControlerManageMerchendiseBase { result in
                self.handleMerchendiseBase(result)
            })
        }
    }

    func configureMerchendise(_ item: FiscalMercanciaBase) {
        addToDom(AddCartaPorteMerchendise(
            locations: selectedLocations.map { fiscalLocationItem(from: $0) },
            merchandise: merchendiseItem(from: item),
            dismissAfterSave: true
        ) { result in
            if let index = self.merchendise.firstIndex(where: { $0.id == result.id }) {
                self.merchendise[index] = result
            } else {
                self.merchendise.append(result)
            }
            self.synchronizeMerchandiseRoute()
        })
    }

    func handleMerchendiseBase(
        _ result: TripControlerManageMerchendiseBase.CallbackType
    ) {
        switch result {
        case .create(let item), .update(let item):
            if let index = merchendises.firstIndex(where: { $0.id == item.id }) {
                merchendises[index] = item
            } else {
                merchendises.append(item)
            }

            configureMerchendise(item)

        case .delete(let id):
            merchendises.removeAll { $0.id == id }
            merchendise.removeAll {
                $0.merchandiseType == .merchandise && ($0.merchandiseId ?? $0.id) == id
            }
        }
    }

    func addLocation(_ item: FiscalLocationBase, appendingDestination: Bool = false) {
        setLocation(tripLocation(from: item), appendingDestination: appendingDestination)
    }

    private func setLocation(
        _ item: CustCommercialTripsComponents.TripLocation,
        appendingDestination: Bool = false,
        replacing previous: CustCommercialTripsComponents.TripLocation? = nil
    ) {
        if let previous, !selectedLocations.contains(where: { isSameLocation($0, as: previous) }) {
            return
        }
        if let previous, previous.placementType != item.placementType {
            showError(.invalidField, "No se puede cambiar el tipo de una ubicación seleccionada.")
            return
        }

        let additionalIndex = previous.flatMap { previous in
            additionalDestinations.firstIndex { isSameLocation($0, as: previous) }
        }
        if appendingDestination || additionalIndex != nil || !additionalDestinations.isEmpty {
            guard origin != nil, destination != nil else { return }
            if appendingDestination || additionalIndex != nil {
                guard item.placementType == .destino else { return }
            }
            let others = selectedLocations.filter { selected in
                if let previous { return !isSameLocation(selected, as: previous) }
                return true
            }
            guard !item.placementId.purgeSpaces.isEmpty,
                  !others.contains(where: {
                      isSameLocation($0, as: item) || $0.placementId.purgeSpaces == item.placementId.purgeSpaces
                  }) else {
                showError(.invalidField, "La ubicación ya está en la ruta o su referencia está duplicada.")
                return
            }
        }

        if let additionalIndex {
            additionalDestinations[additionalIndex] = item
        } else if appendingDestination {
            additionalDestinations.append(item)
        } else {
            switch item.placementType {
            case .origen:
                if isSameLocation(destination, as: item) { destination = nil }
                origin = item
            case .destino:
                if isSameLocation(origin, as: item) { origin = nil }
                destination = item
            }
        }

        synchronizeMerchandiseRoute(replacing: previous, with: item)
    }

    private func clearLocation(
        _ placementType: TipoUbicacion,
        matching item: CustCommercialTripsComponents.TripLocation
    ) {
        guard additionalDestinations.isEmpty else { return }
        switch placementType {
        case .origen:
            guard isSameLocation(origin, as: item) else { return }
            origin = nil
        case .destino:
            guard isSameLocation(destination, as: item) else { return }
            destination = nil
        }
    }

    private func removeAdditionalDestination(matching item: CustCommercialTripsComponents.TripLocation) {
        guard additionalDestinations.contains(where: { isSameLocation($0, as: item) }) else { return }
        invalidateAssetSelection()
        additionalDestinations.removeAll { isSameLocation($0, as: item) }
        synchronizeMerchandiseRoute()
    }

    private func isSameLocation(
        _ selected: CustCommercialTripsComponents.TripLocation?,
        as item: CustCommercialTripsComponents.TripLocation
    ) -> Bool {
        guard let selected,
              selected.locationType == item.locationType,
              selected.locationId == item.locationId else { return false }

        if item.locationId != nil {
            return true
        }

        return selected.placementId == item.placementId
    }

    private func synchronizeMerchandiseRoute(
        replacing previous: CustCommercialTripsComponents.TripLocation? = nil,
        with replacement: CustCommercialTripsComponents.TripLocation? = nil
    ) {
        guard let origin, let destination, !merchendise.isEmpty else { return }

        var updatedMerchandise = merchendise
        for index in updatedMerchandise.indices {
            let destinations = updatedMerchandise[index].merchandiseType == .commercialAsset
                ? assetDestinations : selectedDestinations
            let oldReference = updatedMerchandise[index].to
            let reference = previous?.placementType == .destino && oldReference == previous?.placementId
                ? replacement?.placementId ?? oldReference : oldReference
            let selectedDestination = destinations.first { $0.placementId == reference }
                ?? destinations.first ?? destination
            updatedMerchandise[index].from = origin.placementId
            updatedMerchandise[index].fromStoreName = origin.storeName
            updatedMerchandise[index].to = selectedDestination.placementId
            updatedMerchandise[index].toStoreName = selectedDestination.storeName
        }
        merchendise = updatedMerchandise
    }

    func manageLocationItem(
        _ item: CustCommercialTripsComponents.TripLocation,
        isEditing: Bool = false,
        appendingDestination: Bool = false
    ) {
        addToDom(ManageLocationItem(
            item: fiscalLocationItem(from: item),
            isEditing: isEditing,
            allowsDeletion: { [weak self] in
                guard let self, self.isInDOM else { return false }
                return self.additionalDestinations.isEmpty ||
                    (!self.isSameLocation(self.origin, as: item) && !self.isSameLocation(self.destination, as: item))
            },
            onDelete: { [weak self] id in
                guard let self, self.isInDOM else { return }
                self.handleDestination(.delete(id))
            }
        ) { [weak self] updatedItem in
            guard let self, self.isInDOM else { return }
            self.setLocation(
                self.tripLocation(from: updatedItem),
                appendingDestination: appendingDestination,
                replacing: isEditing ? item : nil
            )
        })
    }

    func configureLocation(_ item: CustCommercialTripsComponents.TripLocation, appendingDestination: Bool = false) {
        manageLocationItem(item, appendingDestination: appendingDestination)
    }

    private func tripLocation(
        from item: FiscalLocationBase,
        existing: CustCommercialTripsComponents.TripLocation? = nil
    ) -> CustCommercialTripsComponents.TripLocation {
        CustCommercialTripsComponents.TripLocation(
            placementType: item.placementType,
            placementId: item.placementId,
            locationType: .location,
            locationId: item.id,
            rfc: item.rfc,
            razon: item.razon,
            uts: item.uts,
            storeName: item.storeName,
            street: item.street,
            number: item.number,
            colonie: item.colonie,
            refrence: item.refrence,
            state: item.state,
            country: item.country,
            zipCode: item.zipCode,
            distance: existing?.distance,
            latitude: item.latitude,
            longitude: item.longitude
        )
    }

    private func tripLocation(from item: FiscalLocationItem) -> CustCommercialTripsComponents.TripLocation {
        CustCommercialTripsComponents.TripLocation(
            placementType: item.placementType,
            placementId: item.placementId,
            locationType: item.locationType,
            locationId: item.locationId,
            rfc: item.rfc,
            razon: item.razon,
            uts: item.uts,
            storeName: item.storeName,
            street: item.street,
            number: item.number,
            colonie: item.colonie,
            refrence: item.refrence,
            state: item.state,
            country: item.country,
            zipCode: item.zipCode,
            distance: item.distance,
            latitude: item.latitude,
            longitude: item.longitude
        )
    }

    // Legacy cards and editors require an item UUID; it is never used as the source ID.
    private func fiscalLocationItem(from item: CustCommercialTripsComponents.TripLocation) -> FiscalLocationItem {
        FiscalLocationItem(
            id: .v7(),
            placementType: item.placementType,
            placementId: item.placementId,
            locationType: item.locationType,
            locationId: item.locationId,
            rfc: item.rfc,
            razon: item.razon,
            uts: item.uts,
            storeName: item.storeName,
            street: item.street,
            number: item.number,
            colonie: item.colonie,
            refrence: item.refrence,
            state: item.state,
            country: item.country,
            zipCode: item.zipCode,
            position: selectedLocations.firstIndex(where: { isSameLocation($0, as: item) })
                ?? (item.placementType == .origen ? 0 : 1),
            comertialTripControlId: nil,
            distance: item.distance,
            latitude: item.latitude,
            longitude: item.longitude
        )
    }

    func merchendiseItem(from item: FiscalMercanciaBase) -> FiscalMercanciaItem {
        return FiscalMercanciaItem(
            id: .v7(),
            merchandiseType: .merchandise,
            merchandiseId: item.id,
            fiscCode: item.fiscCode,
            fiscCodeName: item.fiscCodeName,
            fiscUnit: item.fiscUnit,
            fiscUnitName: item.fiscUnitName,
            description: item.description,
            units: item.units,
            kilograms: item.kilograms,
            isDangerousMatirial: item.isDangerousMatirial,
            dangerousMatirialCode: item.dangerousMatirialCode,
            dangerousMatirialName: item.dangerousMatirialName,
            packagingType: item.packagingType,
            packagingName: item.packagingName,
            comertialTripControlId: nil,
            from: origin?.placementId ?? "",
            fromStoreName: origin?.storeName ?? "",
            to: destination?.placementId ?? "",
            toStoreName: destination?.storeName ?? ""
        )
    }

    func upsertBaseLocation(_ item: FiscalLocationBase) {
        switch item.placementType {
        case .origen:
            baseLocationsDestination.removeAll { $0.id == item.id }

            if let index = baseLocationsOrigin.firstIndex(where: { $0.id == item.id }) {
                baseLocationsOrigin[index] = item
            } else {
                baseLocationsOrigin.append(item)
            }
        case .destino:
            baseLocationsOrigin.removeAll { $0.id == item.id }

            if let index = baseLocationsDestination.firstIndex(where: { $0.id == item.id }) {
                baseLocationsDestination[index] = item
            } else {
                baseLocationsDestination.append(item)
            }
        }
    }

    func handleDestination(_ result: ManageLocationBase.CallbackType, appendingDestination: Bool = false) {
        switch result {
        case .create(let item):
            upsertBaseLocation(item)
            addLocation(item, appendingDestination: appendingDestination)
        case .update(let item):
            upsertBaseLocation(item)

            if let origin, origin.locationType == .location, origin.locationId == item.id {
                setLocation(tripLocation(from: item, existing: origin), replacing: origin)
            }
            else if let destination, destination.locationType == .location, destination.locationId == item.id {
                setLocation(tripLocation(from: item, existing: destination), replacing: destination)
            }
            else if let additional = additionalDestinations.first(where: { $0.locationType == .location && $0.locationId == item.id }) {
                setLocation(tripLocation(from: item, existing: additional), replacing: additional)
            }
        case .delete(let id):
            baseLocationsOrigin.removeAll { $0.id == id }
            baseLocationsDestination.removeAll { $0.id == id }
            if let origin, origin.locationType == .location, origin.locationId == id {
                clearLocation(.origen, matching: origin)
            }
            if let destination, destination.locationType == .location, destination.locationId == id {
                clearLocation(.destino, matching: destination)
            }
            if let additional = additionalDestinations.first(where: { $0.locationType == .location && $0.locationId == id }) {
                removeAdditionalDestination(matching: additional)
            }
        }
    }

    func handleOperador(_ result: TripControlerManageOperator.CallbackType) {
        switch result {
        case .create(let item), .update(let item):
            if let index = operadors.firstIndex(where: { $0.id == item.id }) {
                operadors[index] = item
            } else {
                operadors.append(item)
            }

            operador = item
        case .delete(let id):
            operadors.removeAll { $0.id == id }

            if operador?.id == id {
                operador = nil
            }
        }
    }

    func applyVehicalSelection(_ item: CustCommercialTripVehical) {
        vehical = item
        requierTrailer = item.requierTrailer

        if !item.requierTrailer {
            trailerOne = nil
            trailerTwo = nil
        }

        guard
            let policyNumber = item.insurancePolicy?.purgeSpaces,
            !policyNumber.isEmpty,
            let insurance = insurances.first(where: {
                $0.policyNumber.purgeSpaces.lowercased() == policyNumber.lowercased()
            })
        else {
            return
        }

        switch insurance.type {
        case .civil:
            civilInsurance = insurance
        case .ambient:
            ambientInsurance = insurance
        case .payload:
            payloadInsurance = insurance
        }
    }

    func handleVehical(_ result: TripControlerManageVehical.CallbackType) {
        switch result {
        case .create(let item), .update(let item):
            if let index = vehicals.firstIndex(where: { $0.id == item.id }) {
                vehicals[index] = item
            } else {
                vehicals.append(item)
            }

            applyVehicalSelection(item)
        case .delete(let id):
            vehicals.removeAll { $0.id == id }

            if vehical?.id == id {
                vehical = nil
                trailerOne = nil
                trailerTwo = nil
            }
        }
    }

    func handlePermit(_ result: TripControlerManagePermit.CallbackType) {
        switch result {
        case .create(let item), .update(let item):
            if let index = permits.firstIndex(where: { $0.id == item.id }) {
                permits[index] = item
            } else {
                permits.append(item)
            }

            permit = item
        case .delete(let id):
            permits.removeAll { $0.id == id }

            if permit?.id == id {
                permit = nil
            }
        }
    }

    func handleInsurance(
        _ result: TripControlerManageInsurance.CallbackType,
        selectedType: ComertialTripInsuranceType
    ) {
        switch result {
        case .create(let item), .update(let item):
            if let index = insurances.firstIndex(where: { $0.id == item.id }) {
                insurances[index] = item
            } else {
                insurances.append(item)
            }

            switch selectedType {
            case .civil:
                civilInsurance = item
            case .ambient:
                ambientInsurance = item
            case .payload:
                payloadInsurance = item
            }
        case .delete(let id):
            insurances.removeAll { $0.id == id }

            if civilInsurance?.id == id {
                civilInsurance = nil
            }

            if ambientInsurance?.id == id {
                ambientInsurance = nil
            }

            if payloadInsurance?.id == id {
                payloadInsurance = nil
            }
        }
    }

    func handleTrailer(
        _ result: TripControlerManageTrailer.CallbackType,
        placement: TrailerPlacement?
    ) {
        switch result {
        case .create(let item), .update(let item):
            if let index = trailers.firstIndex(where: { $0.id == item.id }) {
                trailers[index] = item
            } else {
                trailers.append(item)
            }

            switch placement {
            case .one:
                trailerOne = item
            case .two:
                trailerTwo = item
            case nil:
                if trailerOne?.id == item.id {
                    trailerOne = item
                }

                if trailerTwo?.id == item.id {
                    trailerTwo = item
                }
            }
        case .delete(let id):
            trailers.removeAll { $0.id == id }

            if trailerOne?.id == id {
                trailerOne = nil
            }

            if trailerTwo?.id == id {
                trailerTwo = nil
            }
        }
    }

    func selectOperador() {
        addToDom(TripControlerAddElement(
            icon: "icon_operador.png",
            title: "Seleccione Operador",
            items: operadors, 
            titleForItem: { "\($0.operadorType.description): \($0.operadorName)" },
            subtitleForItem: { "RFC \($0.operadorRfc) | Licencia \($0.operadorLicens) | Tel. \($0.operadorMobile)" },
            callback: { item in
                
                self.operador = item

                if self.vehical == nil {
                    Dispatch.asyncAfter(0.2) {
                        self.selectVehical()
                    }
                }
            },
            create: {
                self.manageOperador()
            },
            avatarForItem: { $0.avatar }
        ))
    }

    func selectVehical() {
        addToDom(TripControlerAddElement(
            icon: "icon_vehical.png",
            title: "Seleccione Vehiculo",
            items: vehicals,
            titleForItem: { "\($0.vehicalTypeName) \($0.vehicalType)" },
            subtitleForItem: { "Placas \($0.vehicalLicensePlate) | Año \($0.vehicalYear) | Modelo \($0.vehicalModel) | Marca \($0.vehicalMake) | Peso \($0.vehicalWeight)" },
            callback: { item in

                self.applyVehicalSelection(item)

                if self.permit == nil {
                    Dispatch.asyncAfter(0.2) {
                        self.selectPermit()
                    }
                }

            },
            create: {
                self.manageVehical()
            },
            avatarForItem: { $0.avatar }
        ))
    }

    func selectPermit() {
        addToDom(TripControlerAddElement(
            icon: "icon_permition.png",
            title: "Seleccione Permiso",
            items: permits,
            titleForItem: { $0.permitName.isEmpty ? $0.permitTypeName : $0.permitName },
            subtitleForItem: { "Tipo \($0.permitTypeName) | Permiso \($0.permitNumber)" },
            callback: { item in

                self.permit = item

                if
                self.civilInsurance == nil &&
                self.ambientInsurance == nil &&
                self.payloadInsurance == nil
                {
                    Dispatch.asyncAfter(0.2) {
                        self.selectInsurance(.civil)
                    }
                }
            },
            create: {
                self.managePermit()
            }
        ))
    }

    func selectInsurance(_ type: ComertialTripInsuranceType) {
        addToDom(TripControlerAddElement(
            icon: "icon_insurance.png",
            title: "Seleccione Polisa \(type.description)",
            items: insurances.filter { $0.type == type },
            titleForItem: { $0.provider },
            subtitleForItem: { "Polisa \($0.policyNumber) | Monto \($0.insuredAmount)" },
            callback: { item in
                switch type {
                case .civil:
                    self.civilInsurance = item
                case .ambient:
                    self.ambientInsurance = item
                case .payload:
                    self.payloadInsurance = item
                }

                if self.requierTrailer && self.trailerOne == nil {
                    self.selectTrailer(.one)
                }

            },
            create: {
                self.manageInsurance(type)
            }
        ))
    }

    func selectTrailer(_ placement: TrailerPlacement) {
        addToDom(TripControlerAddElement(
            icon: "icon_trailer.png",
            title: placement == .one ? "Seleccione Remolque 1" : "Seleccione Remolque 2",
            items: trailers,
            titleForItem: { $0.name },
            subtitleForItem: { "\($0.type.description) | Series \($0.series)" },
            callback: { item in
                switch placement {
                case .one:
                    self.trailerOne = item
                case .two:
                    self.trailerTwo = item
                }
            },
            create: {
                self.manageTrailer(placement: placement)
            },
            avatarForItem: { $0.avatar }
        ))
    }

    func selectLocation(_ placementType: TipoUbicacion, appendingDestination: Bool = false) {
        guard !appendingDestination || (origin != nil && destination != nil) else { return }

        let isOrigin = placementType == .origen

        addToDom(TripControlerAddLocation(
            viewType: isOrigin ? .origin : .destination,
            account: account, 
            items: isOrigin ? baseLocationsOrigin : baseLocationsDestination,
            titleForItem: { "\($0.placementId) \($0.storeName)" },
            subtitleForItem: { "\($0.colonie) \($0.state)" },
            callback: { [weak self] item in
                guard let self, self.isInDOM else { return }
                self.configureLocation(item, appendingDestination: appendingDestination)
            },
            create: { [weak self] in
                guard let self, self.isInDOM else { return }
                self.manageDestination(placementType, appendingDestination: appendingDestination)
            }
        ))
    }

    func addMerchendise() {

        guard let origin, destination != nil else {
            showError(.requiredField, "Agregue Origen y Destino antes de agregar mercancia")
            return
        }

        addToDom(TripControlerAddMerchandise(
            account: account,
            origin: origin,
            merchendises: merchendises,
            callback: { item in
                self.configureMerchendise(item)
            },
            create: {
                self.manageMerchendise()
            }
        ))
    }

    func createTrip() {

        guard let operador else {
            showError(.requiredField, "Seleccione operador")
            return
        }

        guard let vehical else {
            showError(.requiredField, "Seleccione vehiculo")
            return
        }

        guard let permit else {
            showError(.requiredField, "Seleccione permiso")
            return
        }

        let expiredInsurance = [
            civilInsurance,
            ambientInsurance,
            payloadInsurance
        ]
        .compactMap { $0 }
        .first {
            $0.expiredAt > 0 && $0.expiredAt <= getNow()
        }

        if let expiredInsurance {
            showError(
                .invalidFormat,
                "La póliza \(expiredInsurance.policyNumber) está vencida"
            )
            return
        }

        if requierTrailer && trailerOne == nil && trailerTwo == nil {
            showError(.requiredField, "Seleccione por lo menos un remolque")
            return
        }

        guard let balance = Double(balance)?.toCents else {
            showError(.requiredField, "Ingrese costo de viaje")
            return
        }

        let odometerInitialValue: Int64?
        if odometerInitial.purgeSpaces.isEmpty {
            odometerInitialValue = nil
        }
        else if let value = Int64(odometerInitial.purgeSpaces), value >= 0 {
            odometerInitialValue = value
        }
        else {
            showError(.invalidFormat, "El odómetro inicial debe ser un número entero válido")
            return
        }

        let odometerFinalValue: Int64?
        if odometerFinal.purgeSpaces.isEmpty {
            odometerFinalValue = nil
        }
        else if let value = Int64(odometerFinal.purgeSpaces), value >= 0 {
            odometerFinalValue = value
        }
        else {
            showError(.invalidFormat, "El odómetro final debe ser un número entero válido")
            return
        }

        if let odometerInitialValue,
           let odometerFinalValue,
           odometerFinalValue < odometerInitialValue {
            showError(.invalidFormat, "El odómetro final no puede ser menor al inicial")
            return
        }

        guard origin != nil, destination != nil else {
            showError(.requiredField, "Agregue Origen y Destino")
            return
        }

        guard !merchendise.isEmpty else {
            showError(.requiredField, "Agregue por lo menos una mercancia")
            return
        }

        if let trailerOne, let trailerTwo, trailerOne.id == trailerTwo.id {
            showError(.requiredField, "Seleccione remolques diferentes")
            return
        }

        let hasDangerousMaterial = merchendise.contains {
            $0.isDangerousMatirial == .si
        }

        let trailerIds = [trailerOne?.id, trailerTwo?.id].compactMap { $0 }

        let tripLocations = selectedLocations
        let placementIds = tripLocations.map { $0.placementId.purgeSpaces }
        guard placementIds.allSatisfy({ !$0.isEmpty }), Set(placementIds).count == placementIds.count else {
            showError(.invalidField, "Cada ubicación de la ruta debe tener una referencia única.")
            return
        }
        synchronizeMerchandiseRoute()
        if let error = ConfirmTripStatusUpdate.assetRouteError(
            merchandise: merchendise,
            locations: tripLocations.map { fiscalLocationItem(from: $0) }
        ) {
            showError(.invalidField, error)
            return
        }

        let tripMerchandise = merchendise.map {
            CustCommercialTripsComponents.TripMerchandise(
                merchandiseType: $0.merchandiseType,
                merchandiseId: $0.merchandiseId ?? $0.id,
                from: $0.from,
                fromStoreName: $0.fromStoreName,
                to: $0.to,
                toStoreName: $0.toStoreName
            )
        }

        loadingView.show()

        API.custCommercialTrips.createTrip(
            accountId: account.id,
            operadorId: operador.id,
            vehicalId: vehical.id,
            permitId: permit.id,
            hasDangerousMaterial: hasDangerousMaterial,
            insuranceCivilId: civilInsurance?.id,
            insuranceAmbientId: ambientInsurance?.id,
            insurancePayloadId: payloadInsurance?.id,
            trailers: trailerIds,
            locations: tripLocations,
            merchandise: tripMerchandise,
            balance: balance,
            fiscalProfile: profile?.id,
            odometerInitial: odometerInitialValue,
            odometerFinal: odometerFinalValue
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

            guard let payload = resp.data else {
                showError(.unexpectedResult, .unexpenctedMissingPayload)
                return
            }
            

            self.callback(payload)
            showSuccess(.operacionExitosa, "Viaje creado")
            self.remove()
        }

    }


    private func searchAssetButton() -> Button {
        let svg = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="rgb(73,185,245)" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="10.5" cy="10.5" r="7.5"/><path d="m16 16 5 5"/></svg>
        """

        let button = USmallButton("")
                        .marginRight(7.px)
                        .float(.right)
                        .onClick {
                            self.searchAsset()
                        }

        button.appendChild(
            Img()
                .src("data:image/svg+xml;base64,\(Data(svg.utf8).base64EncodedString())")
                .attribute("aria-hidden", "true")
                .attribute("alt", "buscar atuvo")
                .height(18.px)
                .width(18.px)
                .float(.left)
        )
        button.appendChild(Div{
            Span("Buscar Activo")
            .marginTop(3.px)
        }.float(.left))

        button.appendChild(Div().clear(.both))

        return button
    }

    func searchAsset() {
        
        guard account.isConcessionaire, !isLoadingAssets else { return }
        guard let origin, destination != nil else {
            showError(.requiredField, "Agregue Origen y Destino antes de buscar activos.")
            return
        }
        guard let locationId = origin.locationId else {
            showError(.requiredField, "El origen debe estar vinculado a una tienda, bodega o subcuenta.")
            return
        }
        guard !assetDestinations.isEmpty else {
            showError(.requiredField, "Agregue un destino del activo vinculado a una tienda, bodega o subcuenta.")
            return
        }

        let currentLocation: CustAssetsComponents.ListAssetItemsType
        switch origin.locationType {
        case .store: currentLocation = .store(storeId: locationId, account: account.id)
        case .warehouse: currentLocation = .warehose(storeId: locationId, account: account.id)
        case .subaccount: currentLocation = .subAccount(subAccount: locationId)
        default:
            showError(.invalidField, "Solo se pueden buscar activos en una tienda, bodega o subcuenta.")
            return
        }
        let expectedStatus: CustCommercialAssetsItemStatus = origin.locationType == .subaccount ? .unavailable : .active
        // Subaccount ownership and physical custody can differ after a trip.
        // Load the account inventory, then match its authoritative physical origin.
        let requestLocation: CustAssetsComponents.ListAssetItemsType = origin.locationType == .subaccount
            ? .account(account: account.id, storeId: nil, loadSubAccounts: nil) : currentLocation

        assetPicker?.remove()
        assetPicker = nil
        assetEditor?.remove()
        assetEditor = nil
        assetSearchRequest += 1
        let request = assetSearchRequest
        isLoadingAssets = true
        loadingView.show()
        API.custAssetsV1.listAssetItems(
            currentLocation: requestLocation,
            departmentId: nil,
            categorieId: nil,
            status: .status(status: expectedStatus)
        ) { [weak self] response in
            guard let self, self.isInDOM, self.assetSearchRequest == request else { return }
            self.finishLoadingAssets()
            guard let response else {
                showError(.comunicationError, .serverConextionError)
                return
            }
            guard response.status == .ok else {
                showError(.generalError, response.msg)
                return
            }
            guard let payload = response.data else {
                showError(.unexpectedResult, .unexpenctedMissingPayload)
                return
            }

            let selectedIds = Set(self.merchendise.filter { $0.merchandiseType == .commercialAsset }.compactMap { $0.merchandiseId })

            guard let picker = SearchComertialAsset(
                account: self.account,
                currentLocation: currentLocation,
                items: payload.items.filter {
                    !selectedIds.contains($0.id) && $0.serviceTrip == nil && $0.serviceOrder == nil &&
                    $0.status == expectedStatus && self.matchesTripAssetOrigin($0, origin: origin)
                },
                callback: { [weak self] item in
                    guard let self, self.isInDOM, self.assetSearchRequest == request else { return }
                    self.assetPicker = nil
                    self.configureCommercialAsset(item, request: request)
                }
            ) else { return }
            self.assetPicker = picker
            addToDom(picker)
        }
    }

    private func matchesTripAssetOrigin(
        _ item: CustCommercialAssetsItem,
        origin: CustCommercialTripsComponents.TripLocation
    ) -> Bool {
        guard let locationId = origin.locationId, item.currentLocationId == locationId else { return false }
        switch origin.locationType {
        case .store, .warehouse:
            return item.currentLocation == .store || item.currentLocation == .warehouse
        case .subaccount:
            return item.currentLocation == .subaccount
        default:
            return false
        }
    }

    private func configureCommercialAsset(_ item: CustCommercialAssetsItem, request: Int) {
        guard !merchendise.contains(where: { $0.merchandiseType == .commercialAsset && $0.merchandiseId == item.id }) else { return }
        guard item.serviceTrip == nil, item.serviceOrder == nil else {
            showError(.invalidField, "El activo ya esta asignado a un viaje o una orden de servicio.")
            return
        }
        guard let origin, matchesTripAssetOrigin(item, origin: origin),
              item.status == (origin.locationType == .subaccount ? .unavailable : .active) else {
            showError(.invalidField, "El activo no está disponible en el origen seleccionado.")
            return
        }
        isLoadingAssets = true
        loadingView.show()
        API.custAssetsV1.getAsset(assetId: item.commercialAssetId) { [weak self] response in
            guard let self, self.isInDOM, self.assetSearchRequest == request else { return }
            self.finishLoadingAssets()
            guard let response else {
                showError(.comunicationError, .serverConextionError)
                return
            }
            guard response.status == .ok else {
                showError(.generalError, response.msg)
                return
            }
            guard let asset = response.data?.item, asset.id == item.commercialAssetId,
                  let origin = self.origin, let destination = self.assetDestinations.first else {
                showError(.unexpectedResult, .unexpenctedMissingPayload)
                return
            }
            let weight = Double(asset.weight.purgeSpaces)
            let kilograms: Int64
            if let weight, weight.isFinite, weight > 0, weight < Double(Int64.max) / 100 {
                kilograms = weight.toCents
            } else {
                kilograms = 0 // The existing editor requires a valid positive weight.
            }
            let merchandise = FiscalMercanciaItem(
                id: .v7(),
                merchandiseType: .commercialAsset,
                merchandiseId: item.id,
                fiscCode: asset.fiscCode,
                fiscCodeName: fiscCodeRefrence[asset.fiscCode] ?? "",
                fiscUnit: asset.fiscUnit,
                fiscUnitName: fiscUnitRefrence[asset.fiscUnit] ?? "",
                description: [item.folio, item.name, item.serial ?? ""].filter { !$0.isEmpty }.joined(separator: " · "),
                units: 100, // One concrete asset item (1.00).
                kilograms: kilograms,
                isDangerousMatirial: .no,
                dangerousMatirialCode: "",
                dangerousMatirialName: "",
                packagingType: "",
                packagingName: "",
                comertialTripControlId: nil,
                from: origin.placementId,
                fromStoreName: origin.storeName,
                to: destination.placementId,
                toStoreName: destination.storeName
            )
            let editor = AddCartaPorteMerchendise(
                locations: self.assetLocations.map { self.fiscalLocationItem(from: $0) },
                merchandise: merchandise,
                dismissAfterSave: true
            ) { [weak self] result in
                guard let self, self.isInDOM, self.assetSearchRequest == request,
                      self.origin != nil, self.destination != nil,
                      !self.merchendise.contains(where: { $0.merchandiseType == .commercialAsset && $0.merchandiseId == item.id }) else { return }
                var result = result
                result.merchandiseType = .commercialAsset
                result.merchandiseId = item.id
                self.merchendise.append(result)
                self.synchronizeMerchandiseRoute()
                self.assetEditor = nil
            }
            self.assetEditor = editor
            addToDom(editor)
        }
    }

    private func finishLoadingAssets() {
        isLoadingAssets = false
        loadingView.hide()
    }

    private func invalidateAssetSelection() {
        assetSearchRequest += 1
        if isLoadingAssets { finishLoadingAssets() }
        assetPicker?.remove()
        assetPicker = nil
        assetEditor?.remove()
        assetEditor = nil
    }

}

//
//  StartServiceOrder.swift
//
//
//  Created by Victor Cantu on 3/2/22.
//

import Foundation
import TCFundamentals
import TCFireSignal
@preconcurrency import LanguagePack
import Web
import XMLHttpRequest

class StartServiceOrder: Div {
    
    nonisolated override class var name: String { "div" }
    
    var custAcct: CustAcctSearch
    
    @State var acctType: CustAcctTypes
    
    private var callback: ((
        _ id: UUID,
        _ shownHighPriorityNotes: [UUID],
        _ files: [String]
    ) -> ())
    
    init(
        custAcct: CustAcctSearch,
        callback: @escaping ((
            _ id: UUID,
            _ shownHighPriorityNotes: [UUID],
            _ files: [String]
        ) -> ())
    ) {
        self.custAcct = custAcct
        self.acctType = custAcct.type
        self.callback = callback
        
        super.init()
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }

    var mapToken = ""

    var smsTokens: [String] = []
    
    @State var currentLocation: AppleMap.Coordinate? = nil

    /// The due date the new order will be prommised
    @State var dueAt: Int64? = nil
    /// How many confirmed date do we have  on the select compromised day
    @State var bookedPromises = "--"
    /// What day does the system sugest
    @State var sugestedPromiseDay = "DD/MM/AAAA"
    /// What hour does the system sugest
    @State var sugestedPromiseHour = "HH:MM"
    /// Date that will be passed to calendar view  variable  Format: ``2022/7/19``
    @State var selectedDateStamp: String = ""
    
    @State var _firstName = ""
    @State var _secondName = ""
    @State var _lastName = ""
    @State var _secondLastName = ""
    @State var _email = ""
    @State var _mobile = ""
    
    @State var _idType = ""
    @State var _idNumberCIC = ""
    @State var _idNumberOCR = ""
    
    @State var _street = ""
    @State var _colony = ""
    @State var _city = ""
    @State var _state = ""
    @State var _country = Countries.mexico.description
    @State var _zip = ""
    @State var searchZipCodeString = ""
    
    @State var _bizName = ""
    @State var _razon = ""
    @State var _rfc = ""
    @State var _contacto1 = ""
    @State var _contacto2 = ""
    
    @State var cardId = ""
    
    /// UUID in string representation
    @State var selectedUserID = ""
    
    /// If service address is requiered
    @State var requierServiceAddress: Bool = false
    
    @State var manualAddressInput: Bool = false
    
    @State var foundAddressByZipCode: Bool = false
    
    var idIsValidated = false
    
    var shownHighPriorityNotes: [UUID] = []
    
    @State var postalCodeResults: [PostalCodesMexicoItem] = []
    
    @State var pinOfDevice: String = ""

    // MARK: pinOfDeviceField
    lazy var pinOfDeviceField = InputText(self.$pinOfDevice)
        .autocomplete(.off)
        .placeholder("PIN de telefono")
        .class(.textFiledBlackDark)
        .custom("width", "calc(100% - 20px)")

    // MARK: pinPatternSelect
    lazy var pinPatternSelect = Select{

        Option("Codigo 3 x 3")
        .value("pinpatern_canvas_3x3.png")

        Option("Codigo 4 x 4")
        .value("pinpatern_canvas_4x4.png")

    }
    .width(95.percent)
    .fontSize(23.px)
    .height(42.px)
    .onChange{ _, select in
        _ = JSObject.global.resetCanvas!()
        _ = JSObject.global.loadImageCanvas!("/skyline/media/\(select.text)")
    }

    // MARK: firstName
    lazy var firstName = InputText(self.$_firstName)
        .autocomplete(.off)
        .placeholder("Primer Nombre")
        .class(.textFiledBlackDark)
        .width(100.percent)
        
    
    // MARK: secondName
    lazy var secondName = InputText(self.$_secondLastName)
        .autocomplete(.off)
        .placeholder("Segundo Nombre")
        .class(.textFiledBlackDark)
        .width(100.percent)
        
    // MARK: lastName
    lazy var lastName = InputText(self.$_lastName)
        .autocomplete(.off)
        .placeholder("Primer Apellido")
        .class(.textFiledBlackDark)
        .width(100.percent)
    
    // MARK: secondLastName
    lazy var secondLastName = InputText(self.$_secondLastName)
        .autocomplete(.off)
        .placeholder("Segundo Apellido")
        .class(.textFiledBlackDark)
        .width(100.percent)
    
    // MARK: mobile
    lazy var mobile = InputText(self.$_mobile)
        .disabled(self.$acctType.map{ $0 == .personal })
        .width(100.percent)
        .class(.textFiledBlackDark)
        .placeholder("Celular")
        .autocomplete(.off)
    
    // MARK: email
    lazy var email = InputText(self.$_email)
        .autocomplete(.off)
        .placeholder("Correo Electronico")
        .class(.textFiledBlackDark)
        .width(100.percent)
    
    // MARK: street
    lazy var street = InputText(self.$_street)
        .autocomplete(.off)
        .placeholder(.streetNumber)
        .class(.textFiledBlackDark)
        .width(100.percent)
    
    // MARK: streetResultField
    lazy var streetResultField = InputText(self.$_street)
        .class(.textFiledBlackDark)
        .placeholder(.streetNumber)
        .width(100.percent)
        .autocomplete(.off)
    
    // MARK: colony
    lazy var colony = InputText(self.$_colony)
        .autocomplete(.off)
        .placeholder(.colony)
        .class(.textFiledBlackDark)
        .width(100.percent)
    
    // MARK: colonyResultSelect
    lazy var colonyResultSelect = Select(self.$_colony)
        .class(.textFiledBlackDark)
        .width(100.percent)
        .height(37.px)
        .body {
            Option("Seleccione Colonia")
                .value("")
        }
    
    // MARK: city
    lazy var city = InputText(self.$_city)
        .class(.textFiledBlackDark)
        .width(100.percent)
        .autocomplete(.off)
        .placeholder(.city)
    
    // MARK: cityResultField
    lazy var cityResultField = InputText(self.$_city)
        .class(.textFiledBlackDark)
        .width(100.percent)
        .autocomplete(.off)
        .placeholder(.city)
        .cursor(.pointer)
        .cursor(.default)
        .disabled(true)
    
    // MARK: state
    lazy var state = InputText(self.$_state)
        .class(.textFiledBlackDark)
        .width(100.percent)
        .placeholder(.state)
        .autocomplete(.off)
    
    // MARK: stateResultField
    lazy var stateResultField = InputText(self.$_state)
        .class(.textFiledBlackDark)
        .placeholder(.state)
        .width(100.percent)
        .autocomplete(.off)
        .cursor(.pointer)
        .cursor(.default)
        .disabled(true)
    
    // MARK: country
    lazy var country = InputText(self.$_country)
        .class(.textFiledBlackDark)
        .placeholder(.country)
        .autocomplete(.off)
        .width(100.percent)
    
    // MARK: countryResultField
    lazy var countryResultField = InputText(self.$_country)
        .class(.textFiledBlackDark)
        .placeholder(.country)
        .autocomplete(.off)
        .width(100.percent)
        .cursor(.pointer)
        .cursor(.default)
        .disabled(true)
    
    // MARK: zip
    lazy var zip = InputText(self.$_zip)
        .placeholder("Codigo Postal")
        .class(.textFiledBlackDark)
        .autocomplete(.off)
        .width(100.percent)
        .onKeyDown({ tf, event in
            guard let _ = Float(event.key) else {
                if !ignoredKeys.contains(event.key) {
                    event.preventDefault()
                }
                return
            }
        })
        .onFocus { tf in
            tf.select()
        }
        .onEnter {
            self.searchPostalCode()
        }
    
    // MARK: zipSearchField
    lazy var zipSearchField = InputText(self.$searchZipCodeString)
        .placeholder("Codigo Postal")
        .class(.textFiledBlackDark)
        .autocomplete(.off)
        .width(120.px)
        .onKeyDown({ tf, event in
            guard let _ = Float(event.key) else {
                if !ignoredKeys.contains(event.key) {
                    event.preventDefault()
                }
                return
            }
        })
        .onFocus { tf in
            tf.select()
        }
        .onEnter {
            self.searchPostalCode()
        }
    
    // MARK: zipResultField
    lazy var zipResultField = InputText(self.$_zip)
        .custom("width", "calc(100% - 18px)")
        .placeholder("Codigo Postal")
        .class(.textFiledBlackDark)
        .autocomplete(.off)
        .cursor(.pointer)
        .cursor(.default)
        .disabled(true)
    
    // MARK: contacto1
    lazy var contacto1 = InputText(self.$_contacto1)
        .autocomplete(.off)
        .placeholder("Nombre Contacto")
        .class(.textFiledBlackDark)
        .custom("width", "calc(100% - 10px)")
    
    // MARK: contacto2
    lazy var contacto2 = InputText(self.$_contacto2)
        .autocomplete(.off)
                .placeholder("Apellido Contacto")
        .class(.textFiledBlackDark)
        .custom("width", "calc(100% - 10px)")
    
    // MARK: rewardsButton
    private lazy var rewardsButton = USmallButton(self.$cardId.map {
        $0.isEmpty ? "Activar Recompensas" : "0 Puntos"
    })
    .icon(
        Img()
            .src("/skyline/media/rewards-level-up.png")
            .alt("")
            .height(28.px)
    )
    .attribute("type", "button")
    .title("Recibirá puntos por cada compra o servicio. Aplican TyC.")
    .fontSize(13.px)
    .fontWeight(.bold)
    .color(.init(r: 255, g: 225, b: 154))
    .border(width: .thin, style: .solid, color: .init(r: 219, g: 169, b: 71))
    .borderRadius(all: 8.px)
    .custom("background", "linear-gradient(180deg, rgb(25, 78, 125), rgb(11, 39, 78))")
    .custom("box-shadow", "inset 0 1px 0 rgba(255, 225, 154, 0.22), 0 0 10px rgba(77, 191, 255, 0.22)")
    .custom("min-height", "34px")
    .custom("padding", "2px 10px 2px 5px")
    .marginRight(7.px)
    .float(.right)
    .disabled(self.$cardId.map { !$0.isEmpty })
    .onClick { [weak self] in
        self?.activateRewards()
    }

    // MARK: dateDay
    lazy var dateDay = Strong(self.$sugestedPromiseDay)
        .class(.textFiledBlackDark)
        .width(100.percent)
        .color(self.$sugestedPromiseDay.map{$0 == "DD/MM/AAAA" ? .lightGray : .orangeRed})
        .onClick {
            self.selectDate()
        }
    
    // MARK: dateHour
    lazy var dateHour = Strong(self.$sugestedPromiseHour)
        .class(.textFiledBlackDark)
        .width(100.percent)
        .color(self.$sugestedPromiseHour.map{$0 == "HH:MM" ? .lightGray : .orangeRed})
        .onClick {
            self.selectDate()
        }
    
    @State private var userSearch = ""
    @State private var userSelectorOpen = false
    @State private var userSearchResults: [String] = []
    @State private var highlightedUserIndex = 0

    // MARK: userSearchField
    private lazy var userSearchField: InputText = InputText(self.$userSearch)
        .placeholder("Buscar usuario...")
        .attribute("aria-label", "Buscar usuario")
        .attribute("autocomplete", "off")
        .width(100.percent)
        .height(38.px)
        .onKeyDown { [weak self] (_: InputText, event: KeyboardEvent) in
            guard let self, !event.isComposing else { return }
            switch event.code {
            case "ArrowDown", "ArrowUp":
                event.preventDefault()
                event.stopPropagation()
                let count = self.userSearchResults.count
                guard count > 0 else { return }
                let step = event.code == "ArrowDown" ? 1 : -1
                self.highlightedUserIndex = (self.highlightedUserIndex + step + count) % count
            case "Enter", "NumpadEnter":
                event.preventDefault()
                event.stopPropagation()
                guard !event.repeat,
                      self.userSearchResults.indices.contains(self.highlightedUserIndex) else { return }
                self.chooseUser(self.userSearchResults[self.highlightedUserIndex])
            case "Escape":
                event.preventDefault()
                event.stopPropagation()
                self.userSelectorOpen = false
                self.userSelectorButton.focus(preventScroll: true)
            default:
                break
            }
        }

    
    // MARK: userSelectorButton
    private lazy var userSelectorButton: Button = Button(self.$selectedUserID.map { id in
        userCathByUUID.values.first(where: { $0.id.uuidString == id })?.username ?? "Seleccione Usuario"
    })
        .attribute("type", "button")
        .attribute("aria-expanded", "false")
        .class(Class(TCTripBetaClass.uiControl))
        .width(100.percent)
        .height(38.px)
        .onClick { [weak self] in
            self?.toggleUserSelector()
        }

    private func toggleUserSelector() {
        userSelectorOpen.toggle()
        guard userSelectorOpen else { return }
        userSearch = ""
        filterUsers()
        Dispatch.asyncAfter(0.05) { [weak self] in
            guard let self, self.userSelectorOpen, self.isInDOM else { return }
            self.userSearchField.focus(preventScroll: true)
        }
    }

    // MARK: selectUser
    lazy var selectUser = Div {

        Div {

            self.userSelectorButton
                .custom("flex", "1 1 0")
                .custom("min-width", "0")

            Button("X")
                .attribute("type", "button")
                .attribute("aria-label", "Quitar usuario")
                .class(Class(TCTripBetaClass.uiSmallButton))
                .custom("flex", "0 0 42px")
                .display(self.$selectedUserID.map { $0.isEmpty ? .none : .block })
                .onClick { [weak self] in self?.chooseUser("") }
        }
        .custom("gap", "8px")
        .display(.flex)

        Div {
            
            self.userSearchField
            
            Div {
                ForEach(self.$userSearchResults) { id in
                    self.userResultButton(id)
                        .attribute("type", "button")
                        .class(Class(TCTripBetaClass.uiControl))
                        .width(100.percent)
                        .custom("text-align", "left")
                        .color(self.$highlightedUserIndex.map { index in
                            self.userSearchResults.indices.contains(index) && self.userSearchResults[index] == id
                                ? .init(r: 73, g: 185, b: 245) : .white
                        })
                        .onClick { [weak self] in self?.chooseUser(id) }
                }
                Div("Sin resultados")
                    .hidden(self.$userSearchResults.map { !$0.isEmpty })
            }
            .custom("max-height", "180px")
            .overflow(.auto)
        }
        .custom("border", "1px solid rgb(36, 90, 124)")
        .custom("background", "rgb(5, 23, 39)")
        .custom("border-radius", "7px")
        .custom("padding", "7px")
        .hidden(self.$userSelectorOpen.map { !$0 })
    }
    .width(100.percent)

    // MARK: userResultButton
    private func userResultButton(_ id: String) -> Button {
        guard let uuid = UUID(uuidString: id), let user = userCathByUUID[uuid] else {
            return Button("").hidden(true)
        }
        let avatar = Img()
            .src("/skyline/media/default_panda.jpeg")
            .attribute("alt", "")
            .width(32.px)
            .height(32.px)
            .borderRadius(50.percent)
            .objectFit(.cover)
            .custom("flex-shrink", "0")
        if !user.avatar.isEmpty {
            avatar.load("https://\(custCatchUrl)\(skylineUrlPatch)/contenido/\(user.avatar)")
        }
        return Button {
            avatar
            Span {
                Span(user.username)
                    .display(.block)
                Span(user.nick)
                    .display(.block)
                    .custom("color", "#a0a8b2")
                    .fontSize(12.px)
                    .hidden(user.nick.isEmpty)
            }
            .custom("min-width", "0")
            .custom("overflow-wrap", "anywhere")
            .custom("line-height", "1.35")
        }
        .display(.flex)
        .alignItems(.center)
        .custom("gap", "9px")
        .custom("height", "auto")
        .custom("padding", "6px 8px")
    }

    private func filterUsers() {
        let query = userSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        userSearchResults = userCathByUUID.values
            .filter { query.isEmpty || $0.username.localizedCaseInsensitiveContains(query) }
            .sorted { $0.username.localizedStandardCompare($1.username) == .orderedAscending }
            .map { $0.id.uuidString }
        highlightedUserIndex = 0
    }

    private func chooseUser(_ id: String) {
        selectedUserID = id
        userSelectorOpen = false
        userSelectorButton.focus(preventScroll: true)
    }

    let mapId = "map_" + callKey(32)

    // MARK: mapContainer
    lazy var mapContainer = Div {
            Img()
                .src("/skyline/media/orderMapRequest.jpeg")
                .custom("height","calc(100% - 14px)")
                .custom("width","calc(100% - 14px)")
                .borderRadius(all: 12.px)
                .objectFit(.cover)
                .margin(all:7.px)
                .opacity(0.5)
                
            Div{
                Table{
                    Tr{
                        Td{
                            Div("🗺️  Cargar Mapa")
                            .class(.uibtnLargeOrange)
                            .onClick {
                                self.loadMap()
                            }

                            Div().clear(.both).height(12.px)

                            Div("Busqueda Manual").color(.gray)
                            .class(.uibtnLargeOrange)
                            .onClick {
                                self.searchAddressManualy()
                            }

                        }
                        .verticalAlign(.middle)
                        .align(.center)
                    }
                }
                .height(100.percent)
                .width(100.percent)
            }
            .height(100.percent)
            .width(100.percent)
            .position(.absolute)
            .left(0.px)
            .top(0.px)
            .display(.flex)
            .custom("justify-content", "center")
            .custom("align-items", "center")
    
        }
        .id(Id(stringLiteral: mapId))
        .position(.relative)
        .height(250.px)

    @State var ttotal = "$0.00"
    
    // MARK: chargesTable
    lazy var chargesTable = Table {
        Tr{
            Td().width(20.px)
            Td("Unis").width(50.px)
            Td("Description")
            Td("CUni").width(70.px)
            Td("STotal").width(70.px)
        }
        .color(.white)
    }.width(100.percent)
    
    /**  `` General Input Items `` */
    
    @State var selectEquipmentField = ""
    
    @State var _idTag1: String = ""
    @State var _idTag2: String = ""
    private var dynamicSerial: InputText?

    private func focusDynamicSerial() {
        Web.Dispatch.async { [weak self] in
            guard let input = self?.dynamicSerial, input.isInDOM else { return }
            input.focus(preventScroll: false)
            input.select()
        }
    }

    // MARK: subcategoryFields
    private lazy var subcategoryFields: ServiceOrderSubcategoryFields = {
        let fields = ServiceOrderSubcategoryFields(initialEquipment: nil, pickerOnly: true)
        fields.onSelectionChange = { [weak self] in
            self?.resetEquipmentOptions()
            self?.evidenceGrid.configure(.init())
        }
        fields.$selectedKey.listen { [weak self, weak fields] key in
            if let self, let fields {
                self.evidenceGrid.configure(fields.tags(for: key) ?? configServiceTags)
            }
            guard !key.isEmpty else { return }
            if configStoreProcessing.orderPricePickerMode == .selector {
                self?.addCharge(focusSerialOnClose: true)
            } else {
                self?.focusDynamicSerial()
            }
        }
        return fields
    }()

    private lazy var evidenceGrid: OrderEvidenceGrid = {
        let grid = OrderEvidenceGrid()
        grid.configure(configServiceTags)
        return grid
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
    
    // MARK: idTag1
    lazy var idTag1 = InputText(self.$_idTag1)
        .autocomplete(.off)
        .placeholder(configServiceTags.idTagPlaceholder)
        .class(.textFiledBlackDark)
        .custom("width", "calc(100% - 10px)")
        .onFocus {
            self.selectEquipmentField = "idTag1"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    // MARK: idTag2
    lazy var idTag2 = InputText(self.$_idTag2)
        .autocomplete(.off)
        .placeholder(configServiceTags.secondIDTagPlaceholder)
        .class(.textFiledBlackDark)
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
    
    // MARK: tag1Label
    lazy var tag1Label = Label(serviceFieldLabel(configServiceTags.tag1Name, configServiceTags.tag1Required))
        .fontSize(self.$selectEquipmentField.map{ $0 == "tag1" ? 18.px : 14.px })
        .color(self.$selectEquipmentField.map{ configServiceTags.tag1Required ? .goldenRod : $0 == "tag1" ? .lightBlueText : .lightGray })
        .float(.left)
    
    // MARK: tag1
    lazy var tag1 = InputText(self.$_tag1)
        .placeholder(configServiceTags.tag1Placeholder)
        .class(.textFiledBlackDark)
        .class(Class(TCCrystalSurfaceClass.orderTagInput))
        .width(100.percent)
        .autocomplete(.off)
        .onFocus {
            self.selectEquipmentField = "tag1"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    // MARK: tag1Results
    lazy var tag1Results = Div{
        Table {
            Tr{
                Td{
                    Span("Aun no hay registros")
                        .marginBottom(7.px)
                        .color(.lightGray)
                    
                    Div().class(.clear)
                    
                    Span{
                        Img()
                            .src("/skyline/media/add.png")
                            .paddingRight(12.px)
                            .padding(all: 3.px)
                            .height(18.px)
                            
                        Label("Agregar")
                            .cursor(.pointer)
                            .fontSize(32.px)
                            .color(.lightBlueText)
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
    
    // MARK: tag1ResultsView
    lazy var tag1ResultsView = Div{
        self.tag1Results
        Div(" + Agregar ")
            .padding(all: 12.px)
            .fontWeight(.bolder)
            .cursor(.pointer)
            .fontSize(24.px)
            .cursor(.pointer)
            .marginTop(7.px)
            .align(.center)
            .color(.lightBlueText)
            .onClick(self.addOrderManagerBrand)
        
    }
    .class(Class(TCCrystalSurfaceClass.orderTagResults))
    .padding(v: 7.px, h: 3.px)
    .borderRadius(all: 12.px)
    .position(.absolute)
    .width(323.px)
    .hidden(true)
    .zIndex(1)
    
    // MARK: tag2Label
    lazy var tag2Label = Label(serviceFieldLabel(configServiceTags.tag2Name, configServiceTags.tag2Required))
        .fontSize(self.$selectEquipmentField.map{ $0 == "tag2" ? 18.px : 14.px })
        .color(self.$selectEquipmentField.map{ configServiceTags.tag2Required ? .goldenRod : $0 == "tag2" ? .lightBlueText : .lightGray })
        .float(.left)

    // MARK: tag2
    lazy var tag2 = InputText(self.$_tag2)
        .placeholder(configServiceTags.tag2Placeholder)
        .class(.textFiledBlackDark)
        .class(Class(TCCrystalSurfaceClass.orderTagInput))
        .width(100.percent)
        .autocomplete(.off)
        .onFocus {
            self.selectEquipmentField = "tag2"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    // MARK: tag2Results
    lazy var tag2Results = Div{
        Table {
            Tr{
                Td{
                    Span("Aun no hay registros")
                        .color(.lightGray)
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
                            .color(.lightBlueText)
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
    
    // MARK: tag2ResultsView
    lazy var tag2ResultsView = Div{
        self.tag2Results
        
        Div(" + Agregar")
            .padding(all: 12.px)
            .fontWeight(.bolder)
            .cursor(.pointer)
            .cursor(.pointer)
            .marginTop(7.px)
            .fontSize(24.px)
            .align(.center)
            .color(.lightBlueText)
            .onClick{
                self.addOrderManagerModel()
            }
    }
    .class(Class(TCCrystalSurfaceClass.orderTagResults))
    .padding(v: 7.px, h: 3.px)
    .borderRadius(all: 12.px)
    .position(.absolute)
    .width(323.px)
    .hidden(true)
    .zIndex(1)
    
    // MARK: tag3Label
    lazy var tag3Label = Label(serviceFieldLabel(configServiceTags.tag3Name, configServiceTags.tag3Required))
        .fontSize(self.$selectEquipmentField.map{ $0 == "tag3" ? 18.px : 14.px })
        .color(self.$selectEquipmentField.map{ configServiceTags.tag3Required ? .goldenRod : $0 == "tag3" ? .lightBlueText : .lightGray })
        .float(.left)
    
    // MARK: tag3
    lazy var tag3 = InputText(self.$_tag3)
        .placeholder(configServiceTags.tag3Placeholder)
        .class(.textFiledBlackDark)
        .class(Class(TCCrystalSurfaceClass.orderTagInput))
        .autocomplete(.off)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag3"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    // MARK: tag3Results
    lazy var tag3Results = Div {
        Table {
            Tr{
                Td{
                    Span("Aun no hay registros")
                        .marginBottom(7.px)
                        .color(.lightGray)
                    
                    Div().class(.clear)
                    
                    Span{
                        Img()
                            .src("/skyline/media/add.png")
                            .paddingRight(12.px)
                            .padding(all: 3.px)
                            .height(18.px)
                            
                        Label("Agregar")
                            .cursor(.pointer)
                            .fontSize(32.px)
                            .color(.lightBlueText)
                        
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
    
    // MARK: tag3ResultsView
    lazy var tag3ResultsView = Div {
        
        self.tag3Results
        
        Div(" + Agregar ")
            .padding(all: 12.px)
            .fontWeight(.bolder)
            .cursor(.pointer)
            .cursor(.pointer)
            .marginTop(7.px)
            .fontSize(24.px)
            .align(.center)
            .color(.lightBlueText)
            .onClick(self.addOrderManagerType)
    }
    .class(Class(TCCrystalSurfaceClass.orderTagResults))
    .padding(v: 7.px, h: 3.px)
    .borderRadius(all: 12.px)
    .position(.absolute)
    .width(323.px)
    .hidden(true)
    .zIndex(1)
    
    // MARK: tag4
    lazy var tag4 = InputText(self.$_tag4)
        .placeholder(configServiceTags.tag4Placeholder)
        .class(.textFiledBlackDark)
        .autocomplete(.off)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag4"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    // MARK: tag5
    lazy var tag5 = InputText(self.$_tag5)
        .placeholder(configServiceTags.tag5Placeholder)
        .class(.textFiledBlackDark)
        .autocomplete(.off)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag5"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    // MARK: tag6
    lazy var tag6 = InputText(self.$_tag6)
        .placeholder(configServiceTags.tag6Placeholder)
        .class(.textFiledBlackDark)
        .autocomplete(.off)
        .width(100.percent)
        .onFocus {
            self.selectEquipmentField = "tag6"
        }
        .onBlur {
            self.selectEquipmentField = ""
        }
    
    // MARK: descr
    lazy var descr = TextArea(self.$_descr)
        .placeholder(configServiceTags.tagDescrPlaceholder)
        .custom("width", "calc(100% - 10px)")
        .class(.textFiledBlackDark)
        .width(100.percent)
        .height(90.px)
    
    // MARK: checkTag1
    lazy var checkTag1 = InputCheckbox().toggle(self.$_checkTag1)
    
    // MARK: checkTag2
    lazy var checkTag2 = InputCheckbox().toggle(self.$_checkTag2)

    // MARK: checkTag3
    lazy var checkTag3 = InputCheckbox().toggle(self.$_checkTag3)
    
    // MARK: checkTag4
    lazy var checkTag4 = InputCheckbox().toggle(self.$_checkTag4)
    
    // MARK: checkTag5
    lazy var checkTag5 = InputCheckbox().toggle(self.$_checkTag5)
    
    // MARK: checkTag6
    lazy var checkTag6 = InputCheckbox().toggle(self.$_checkTag6)
    // MARK: checkTag7
    lazy var checkTag7 = InputCheckbox().toggle(self.$_checkTag7)
    // MARK: checkTag8
    lazy var checkTag8 = InputCheckbox().toggle(self.$_checkTag8)
    // MARK: checkTag9
    lazy var checkTag9 = InputCheckbox().toggle(self.$_checkTag9)
    // MARK: checkTag10
    lazy var checkTag10 = InputCheckbox().toggle(self.$_checkTag10)
    
    /**  `` /General Input Items `` */
    
    @State var total: Int64 = 0
    
    @State var charges: [ChargeObject] = []
    
    @State var payments: [PaymentObject] = []
    
    @State var equipments: [EquipmentObject] = []
    
    var payChargeRef: [ UUID : OldChargeTrRow ] = [:]
    
    @State var customeScript: CustomerCustomeScript? = nil

    @State var customeScripts: [CustomerCustomeScript] = []

    @State var customeScriptListiner = ""
        
    // MARK: customeScriptSelect
    lazy var customeScriptSelect = Select(self.$customeScriptListiner)
        .custom("width", "calc(100% - 18px)")
        .class(.textFiledBlackDark)
        .height(37.px)
        .body {
            Option("Ingreso por archivo")
                .value("")
        }

    // MARK: fileLoader
    lazy var fileLoader: InputFile = InputFile()
        .accept(["application/vnd.ms-excel", "text/csv", "text/plain"]) // , ".heic"
        .hidden(true)

    // MARK: body Build
    @DOM override var body: DOM.Content {

        VPopUp(.full) {

            VHeader("Crear Nueva Orden", icon: "icon_request.png", closeButtonId: Id(CrossButtonIdName.uiView2.rawValue)) {
                if configStoreProcessing.rewardsPrograme != nil {
                    self.rewardsButton
                }

                Div{

                    Div{
                        Div("Ingerso por Archivo")
                    }
                    .class(.uibtn)
                    .hidden(self.$customeScripts.map{ $0.count > 1 })
                    .onClick {
                        self.loadByScript()
                    }

                    Div{

                        self.customeScriptSelect

                        Div("Subir")
                        .class(.uibtn)
                    }
                    .hidden(self.$customeScripts.map{ $0.count < 2 })

                }
                .marginRight(7.px)
                .float(.right)
                .hidden(self.$customeScripts.map{ $0.isEmpty })
            } onClose: {
                addToDom(ConfirmationView(
                    type: .yesNo,
                    title: "Confirme Salida",
                    message: "¿Quiere salir? Se perderan todos los datos.",
                    callback: { resp, _ in
                        if resp {
                            _ = JSObject.global.deinitiateCanvas!()
                            self.remove()
                        }
                    })
                )
            }

            VBodyGrid {
                VGrid(.oneThird) {
                    self.customerPanel()
                }
                .custom("width", "calc(33.33% - 8px)")
                .height(100.percent)
                .float(.left)

                Div()
                .height(100.percent)
                .float(.left)
                .width(12.px)

                VGrid(.oneThird) {

                    self.evidenceGrid

                    self.chargesPanel()
                    
                }
                .custom("width", "calc(33.33% - 8px)")
                .height(100.percent)
                .float(.left)
                .display(.block)

                Div()
                .height(100.percent)
                .float(.left)
                .width(12.px)

                VGrid(.oneThird) {

                    self.equipmentPanel()
                    .custom("height", "calc(100% - 0px)")

                    Div{
                        ULargeButton("Crear Orden")
                        .disabled(self.evidenceGrid.$submissionBlocked)
                        .class(Class(TCCrystalSurfaceClass.goodButton))
                        .attribute("type", "button")
                        .onClick { self.createOrder() }
                    }
                    .align(.right)
                }
                .custom("width", "calc(33.33% - 8px)")
                .height(100.percent)
                .float(.left)

            }
            .custom("height", "calc(100% - 50px)")
            .padding(all: 7.px)
            .display(.block)
            .onClick {
                Dispatch.asyncAfter(0.1) {
                    self.tag1ResultsView.hidden(true)
                    self.tag2ResultsView.hidden(true)
                    self.tag3ResultsView.hidden(true)
                }
            }
        }
        .custom("background", "transparent !important")
        .custom("backdrop-filter", "none !important")
        .custom("-webkit-backdrop-filter", "none !important")
        
    }

    // MARK: func customerPanel
    private func customerPanel() -> Div {
        Div {
            /// Account number && Account Data
            Div{

                /// Account number
                Div{

                    Label("Cuenta")
                        .color(.gray)
                        .fontSize(16.px)

                    Div().class(.clear)
                    Strong(self.custAcct.folio)
                    .color(.white)

                    Div().class(.clear)

                }
                .width(33.percent)
                .float(.left)

                /// Account Data
                Div{

                    Label("Tipo de Cuenta")
                        .color(.gray)
                        .fontSize(16.px)

                    Div().class(.clear)

                    Div{
                        Strong("\(self.custAcct.costType.description) | \(self.custAcct.type.description)")
                        .color(.white)
                    }
                    .class(.oneLineText)

                    Div().class(.clear)
                }
                .width(66.percent)
                .float(.left)

            }

            Div().clear(.both)

            Div{

                if self.custAcct.type == .personal {

                    // Account Contact
                    Div {

                        Label("Nombre del Clientes")
                            .color(.gray)
                            .fontSize(16.px)

                        Div().class(.clear)

                        Strong("\(self.custAcct.firstName) \(self.custAcct.lastName)")
                        .color(.white)

                        Div().class(.clear)


                    }
                    .width(50.percent)
                    .float(.left)
                }
                else{

                    /// Account Contact
                    Div {

                        Label("Nombre dela empresa")
                            .color(.gray)
                            .fontSize(16.px)

                        Div().class(.clear)

                        Strong(self.custAcct.businessName)
                        .color(.white)

                        Div().class(.clear)


                    }
                    .width(50.percent)
                    .float(.left)

                }

                Div{

                    Label("Telefono / Correo")
                        .color(.gray)
                        .fontSize(16.px)

                    Div().class(.clear)

                    Strong("\(self.custAcct.mobile) \(self.custAcct.email)")
                    .color(.white)

                    Div().class(.clear)
                }
                .width(50.percent)
                .float(.left)

            }

            Div().clear(.both).marginTop(12.px)

            Div {

                Div {
                    H3("Datos de Contacto")
                        .color(.yellowTC)

                    // Contact First Name
                    Div {

                        Span("Nombre")
                            .color(.goldenRod)

                        self.firstName
                            .onBlur({ input, event in
                                self._firstName = input.text.purgeSpaces.capitalizingFirstLetters
                            })
                            .onEnter {
                                self.secondName.select()
                            }
                    }
                    .class(.oneTwo)

                    // Contact Second Name
                    Div{
                        Span("Apellido")
                            .color(.goldenRod)
                        self.lastName
                            .tabIndex(3)
                            .onBlur({ tf in
                                tf.text = tf.text.purgeSpaces.capitalizingFirstLetters
                            })
                            .onEnter {
                                self.secondLastName.select()
                            }
                    }
                    .class(.oneTwo)

                    Div().class(.clear)

                    /// Mobile
                    Div{

                        Span("Celular")
                            .color(.goldenRod)

                        self.mobile
                            .autocomplete(.off)
                            .tabIndex(9)
                            .onKeyUp { tf in
                                tf
                                    .removeClass(.isNok)
                                    .removeClass(.isOk)
                                    //.removeClass(.isLoading)
                            }
                            .onEnter {

                            }
                            .onBlur { tf in

                                var term = tf.text

                                term = term.purgeSpaces

                                if term.isEmpty {
                                    return
                                }

                                let (isValid,conflict) = isValidPhone(term)

                                guard isValid else {
                                    showError(.invalidFormat, conflict)
                                    tf
                                        .removeClass(.isOk)
                                        .class(.isNok)
                                    return
                                }

                                tf
                                    .removeClass(.isNok)
                                    .class(.isOk)

                            }
                    }
                    .class(.oneTwo)

                    /// Contact Email
                    Div {

                        Span("Correo")
                        .color(.white)

                        self.email
                            .autocomplete(.off)
                            .tabIndex(5)
                            .onEnter {

                            }
                            .onKeyUp { tf in
                                tf
                                    .removeClass(.isNok)
                                    .removeClass(.isOk)
                                    //.removeClass(.isLoading)
                            }
                            .onBlur { tf in

                                var term = tf.text

                                term = term.purgeSpaces

                                if term.isEmpty {
                                    return
                                }

                                guard isValidEmail(term) else {
                                    tf
                                        .removeClass(.isOk)
                                        .class(.isOk)

                                    showError(.invalidFormat, "Ingrese un correo valido")
                                    return
                                }

                                tf
                                    .removeClass(.isNok)
                                    .class(.isOk)
                            }
                    }
                    .class(.oneTwo)


                    Div().class(.clear)

                }
                .padding(all: 3.px)

            }
            .backgroundColor(.init(r: 29, g: 32, b: 30))
            .class(.roundDarkBlue)

            Div().clear(.both).marginTop(12.px)

            /// Promises Day an WorkLoad
            
            Div{
                Div {
                    Div {

                        H3(self.$bookedPromises)
                            .float(.right)
                            .color(self.$bookedPromises.map{ $0 == "--" ? .gray : .red})
                            .hidden(self.$bookedPromises.map{ $0 == "searching" })

                        Img()
                            .src("images/loader.gif")
                            .height(24.px)
                            .width(24.px)
                            .float(.right)
                            .hidden(self.$bookedPromises.map{ $0 != "searching" })

                        H3("Ordenes:")
                            .marginRight(3.px)
                            .color(.gray)
                            .float(.right)

                        H3("Fecha de \(configServiceTags.typeOfServiceObject.dateTag.uppercased())")
                            .color(.yellowTC)

                        Div().class(.clear)
                            .height(3.px)

                        Div{
                            self.dateDay
                        }
                        .class(.twoThird)

                        Div{
                            self.dateHour
                        }
                        .class(.oneThird)

                        Div().clear(.both)
                    }

                }
                .padding(all: 7.px)
            }
            .backgroundColor(.init(r: 29, g: 32, b: 30))
            .class(.roundDarkBlue)

            Div().class(.clear).height(12.px)

            /// User
            Div{

                Div{
                    H3("Seleccione Usuario")
                        .color(.gray)
                }
                .width(34.percent)
                .float(.left)

                Div{
                    self.selectUser
                }
                .width(66.percent)
                .float(.left)

                Div().clear(.both)
            }

            Div().class(.clear).height(7.px)

            // Direccion Title
            Div{

                Div{

                    Img()
                        .src(self.$requierServiceAddress.map{ $0 ? "/skyline/media/cross.png" : "/skyline/media/add.png"})
                        .marginLeft(3.px)
                        .cursor(.pointer)
                        .marginTop(3.px)
                        .height(18.px)
                        .onClick {
                            self.requierServiceAddress = !self.requierServiceAddress
                        }

                }
                .float(.right)

                /*
                Div{

                    Div{
                        Img()
                            .src("/skyline/media/zoom.png")
                            .marginRight(3.px)
                            .height(16.px)
                    }
                    .float(.left)

                    Span("Buscar")
                        .fontSize(16.px)
                        .onClick {
                            self.searchPostalCode()
                        }
                    Div().clear(.both)

                }
                .hidden(self.$requierServiceAddress.map { !$0 })
                .marginRight(3.px)
                .marginTop(1.px)
                .class(.uibutton)
                .float(.right)

                self.zipSearchField
                    .hidden(self.$requierServiceAddress.map { !$0 })
                    .marginRight(3.px)
                    .float(.right)
                */

                Div{
                    H3("Direccion de Servicio")
                        .color(.lightBlueText)
                        .marginTop(3.px)
                }
                .float(.left)

                Div().clear(.both)
            }

            // Direccion Body
            Div{

                Div().class(.clear).marginTop(3.px)

                self.mapContainer

                Div().class(.clear).marginTop(3.px)

                Div {

                    Div{

                        Div{

                            Div{

                                Div{
                                    H3("Buscar Codigo Postal")
                                        .color(.orangeRed)
                                        .marginTop(7.px)
                                }
                                .width(45.percent)
                                .float(.left)

                                Div{
                                    self.zipSearchField
                                        .marginTop(6.px)
                                }
                                .width(30.percent)
                                .float(.left)

                                Div{
                                    Div{

                                        Div{
                                            Img()
                                                .src("/skyline/media/zoom.png")
                                                .marginRight(3.px)
                                                .height(16.px)
                                        }
                                        .float(.left)

                                        Span("Buscar")
                                            .fontSize(16.px)
                                            .onClick {
                                                self.searchPostalCode()
                                            }

                                        Div().clear(.both)

                                    }
                                    .class(.uibtn)
                                    .marginTop(7.px)
                                }
                                .width(25.percent)
                                .align(.right)
                                .float(.left)

                                Div().clear(.both)

                            }
                            .padding(all: 3.px)
                        }
                        .class(.roundDarkBlue)

                        Div{
                            Div("Busqueda Manual")
                                .class(.smallButtonBox)
                                .color(.gray)
                        }
                        .padding(all: 7.px)
                        .align(.center)
                        .onClick {
                            self.searchAddressManualy()
                        }

                    }
                    .hidden(self.$foundAddressByZipCode)

                    Div{

                        /// Street
                        Div{

                            Span("Calle y numero")
                                .fontSize(24.px)
                                .color(.red)

                            Div("Buscar de nuevo")
                                .class(.uibtn)
                                .float(.right)
                                .onClick {

                                    self.postalCodeResults.removeAll()

                                    self.colonyResultSelect.innerHTML = ""

                                    self.colonyResultSelect.appendChild(Option("Seleccione Colonia").value(""))

                                    self._colony = ""

                                    self._state = ""

                                    self._city = ""

                                    self._zip = ""

                                    self.foundAddressByZipCode = false

                                    self.zipSearchField.select()

                                }
                        }

                        self.streetResultField
                            .onBlur({ input, event in
                                self._street = input.text.purgeSpaces.capitalizingFirstLetters
                            })
                            .onEnter {
                                self.colony.select()
                            }

                        /// Colony
                        Div{
                            Span("Colonia")
                                .color(.red)

                            self.colonyResultSelect
                        }
                        .class(.oneHalf)

                        /// City
                        Div{
                            Span("Cuidad")
                            self.cityResultField
                                .borderColor(.ghostWhite)
                                .backgroundColor(.white)
                        }
                        .class(.oneHalf)

                        Div().class(.clear)

                        /// State
                        Div{
                            Span("Estado")
                            self.stateResultField
                                .borderColor(.ghostWhite)
                                .backgroundColor(.white)
                        }
                        .width(33.percent)
                        .float(.left)

                        /// Codigo Postal
                        Div{
                            Span("C.P.")
                            self.zipResultField
                                .borderColor(.ghostWhite)
                                .backgroundColor(.white)
                        }
                        .width(33.percent)
                        .float(.left)

                        /// Country
                        Div{
                            Span("Pais")
                            self.countryResultField
                                .borderColor(.ghostWhite)
                                .backgroundColor(.white)
                        }
                        .width(33.percent)
                        .float(.left)

                    }
                    .hidden(self.$foundAddressByZipCode.map{ !$0 })

                    Div().clear(.both)

                    Div{
                        Div("Ingreso Manual")
                            .class(.smallButtonBox)
                            .color(.gray)
                            .onClick {
                                self.manualAddressInput = true
                            }
                    }
                    .padding(all: 7.px)
                    .align(.center)
                }
                .hidden(self.$manualAddressInput)

                Div {

                    Div().height(7.px).clear(.both)

                    Div{

                        /// Street
                        Span("Calle y numero")
                        .color(.white)

                        self.street
                            .onBlur({ input, event in
                                self._street = input.text.purgeSpaces.capitalizingFirstLetters
                            })
                            .onEnter {
                                self.colony.select()
                            }

                        Div().class(.clear)

                        /// Colony
                        Div{
                            Span("Colonia")
                            .color(.white)

                            self.colony
                                .onBlur({ input, event in
                                    self._colony = input.text.purgeSpaces.capitalizingFirstLetters
                                })
                                .onEnter {
                                    self.city.select()
                                }

                        }
                        .class(.oneHalf)

                        /// City
                        Div{
                            Span("Cuidad")
                            .color(.white)

                            self.city
                                .onBlur({ input, event in
                                    self._city = input.text.purgeSpaces.capitalizingFirstLetters
                                })
                                .onEnter {
                                    self.state.select()
                                }
                        }
                        .class(.oneHalf)

                        Div().class(.clear)

                        /// State
                        Div{
                            Span("Estado")
                            .color(.white)

                            self.state
                                .onBlur({ input, event in
                                    self._state = input.text.purgeSpaces.capitalizingFirstLetters
                                })
                                .onEnter {
                                    self.country.select()
                                }
                        }
                        .width(33.percent)
                        .float(.left)

                        /// Codigo Postal
                        Div{
                            Span("C.P.")
                            .color(.white)

                            self.zip
                                .onBlur({ input, event in
                                    self._zip = input.text.purgeSpaces.capitalizingFirstLetters
                                })
                                .onEnter {
                                    self.firstName.select()
                                }
                        }
                        .width(33.percent)
                        .float(.left)

                        /// Country
                        Div{
                            Span("Pais")
                            .color(.white)

                            self.country
                                .onBlur({ input, event in
                                    self._country = input.text.purgeSpaces.capitalizingFirstLetters
                                })
                                .onEnter {
                                    self.zip.select()
                                }
                        }
                        .width(33.percent)
                        .float(.left)
                    }

                    Div().clear(.both)

                    Div{
                        Div("Buscar por Codigo Postal")
                            .class(.smallButtonBox)
                            .color(.gray)
                            .onClick {
                                self.manualAddressInput = false
                            }
                    }
                    .padding(all: 7.px)
                    .align(.center)

                }
                .hidden(self.$manualAddressInput.map{ !$0 })

                Div().class(.clear).height(100)

            }
            .hidden(self.$requierServiceAddress.map{!$0})
        }
        .height(100.percent)
        .overflow(.auto)
    }

    // MARK: func chargesPanel 
    private func chargesPanel() -> Div {
        Div {

            Div {

                USubTitle("Cargos y Pagos")
                .float(.left)

                USmallButton("Pago")
                    .icon(Img().src("/skyline/media/coin.png").height(16.px))
                    .attribute("type", "button")
                    .marginRight(7.px)
                    .float(.right)
                    .onClick { self.addPayment() }

                USmallButton("Cargo")
                    .icon(Img().src("/skyline/media/price.png").height(16.px))
                    .attribute("type", "button")
                    .marginRight(7.px)
                    .float(.right)
                    .onClick { self.addCharge() }

                Div().clear(.both)

            }

            Div {
                self.chargesTable
            }
            .class(.roundGrayBlackDark)
            .overflow(.auto)
            .marginTop(3.px)
            .height(200.px)

            Div {
                Span(self.$ttotal)
                    .fontWeight(.bolder)
                    .fontSize(24.px)
                    .custom("margin-inline-start", "auto")
                    .color(.white)
            }
            .display(.flex)
            .custom("align-items", "center")
            .custom("flex-wrap", "wrap")
            .marginTop(8.px)
            .class(Class(TCCrystalSurfaceClass.startServiceOrderChargeActions))

            // MARK: Action Grid Container
            ForEach(self.$charges.map { $0.filter { !$0.saleAction.isEmpty } }) { charge in
                self.actionSummary(for: charge)
            }
        }
        .height(100.percent)
        .overflow(.auto)
    }

    // MARK: func actionSummary
    private func actionSummary(for charge: ChargeObject) -> Div {
        let card = Div()
            .marginTop(12.px)
            .padding(all: 12.px)
            .custom("background", "rgba(20, 28, 38, 0.72)")
            .custom("border", "1px solid var(--tc-crystal-border)")
            .custom("border-radius", "10px")
            .custom("overflow-wrap", "anywhere")

        card.appendChild(Div().innerText(charge.description)
            .color(.lightBlueText)
            .fontWeight(.bolder))

        for action in charge.saleAction {
            card.appendChild(Div().innerText(action.name)
                .marginTop(8.px)
                .color(.white)
                .fontWeight(.bolder))

            for field in action.objects where !field.value.isEmpty {
                card.appendChild(Div {
                    Div().innerText(field.title)
                        .custom("color", "var(--tc-crystal-muted)")
                    Div().innerText(field.value)
                        .custom("white-space", "pre-wrap")
                        .custom("color", "var(--tc-crystal-ink)")
                }
                .display(.grid)
                .custom("grid-template-columns", "minmax(0, 2fr) minmax(0, 3fr)")
                .custom("gap", "12px")
                .marginTop(4.px)
                .fontSize(14.px))
            }
        }
        return card
    }

    // MARK: func equipmentPanel 
    private func equipmentPanel() -> Div {
        Div {
            /*
            Div{

                H3("Datos del orden")
                    .color(.lightBlueText)

                Div().clear(.both)

            }
            */

            self.subcategoryFields
            ForEach(self.subcategoryFields.$selectedKey.map { [$0] }) { key in
                if let tags = self.subcategoryFields.tags(for: key) {
                    self.dynamicEquipmentPanel(tags)
                } else {
                    self.defaultEquipmentPanel()
                }
            }

            ForEach(self.$equipments) { equipment in
                Div{

                    Img()
                        .src("/skyline/media/cross.png")
                        .marginRight(3.px)
                        .cursor(.pointer)
                        .float(.right)
                        .onClick {
                            var _equipments: [EquipmentObject] = []

                            self.equipments.forEach { _equipment in

                                if equipment.refid == _equipment.refid {
                                    return
                                }

                                _equipments.append(_equipment)

                            }

                            self.equipments = _equipments

                        }

                    Div("\(equipment.tag1) \(equipment.tag2) \(equipment.tag3) \(equipment.tag4)".purgeSpaces)
                        .custom("width", "calc(100% - 35px)")
                        .class(.oneLineText, .uibtnLarge)

                }
                .width(97.percent)
            }

            Div().class(.clear)

            ForEach(self.subcategoryFields.$selectedKey.map { [$0] }) { key in
                self.equipmentImagePanel(self.subcategoryFields.tags(for: key)?.image ?? configServiceTags.image)
            }

            Div{

                Img()
                    .src("skyline/media/add.png")
                    .paddingRight(7.px)
                    .height(24.px)

                Span("Agregar \(configServiceTags.typeOfServiceObject.description) Adicional")
            }
            .fontSize(20.px)
            .align(.center)
            .display(.none)
            .class(.uibtn)
            .onClick{
                addToDom(StartServiceOrderEquipmentView(
                    equipment: nil,
                    callback: { equipment in
                        self.equipments.append(equipment)
                    }))
            }
        }
        .height(100.percent)
        .overflow(.auto)
    }

    // MARK: func equipmentImagePanel
    private func equipmentImagePanel(_ image: CustStorePrintDocumentImage) -> Div {
        Div {
            // MARK: PIN pattern

            if image == .pinpattern {

                Div{
                    H2("PATRON / PIN de  Accesso")
                    .color(.white)
                }

                Div().clear(.both).height(7.px)

                Div{

                    Div()
                    .custom("width", "calc(50% - 7px)")
                    .class(.roundGrayBlackDark)
                    .id(.init("pinpatterCanvas"))
                    .onDidAddToDOM { _ = JSObject.global.initiateCanvas!() }
                    .position(.static)
                    .height(100.percent)
                    .marginRight(14.px)
                    .float(.left)

                    Div {

                        Div {

                            Label("Tipo de patron")
                            .color(.white)

                            Div().height(7.px).clear(.both)

                            self.pinPatternSelect

                            Div().height(7.px).clear(.both)

                            Div("Resetear")
                            .custom("width", "calc(100% - 20px)")
                            .class(.uibtn)
                            .onClick{

                                _ = JSObject.global.resetCanvas!()

                                let select = self.pinPatternSelect

                                _ = JSObject.global.loadImageCanvas!("/skyline/media/\(select.text.isEmpty ? "pinpatern_canvas_3x3.png" : select.text)")

                            }

                            Div().height(12.px).clear(.both)

                            Label("PIN / Contraseña")
                            .color(.white)

                            Div().height(7.px).clear(.both)

                            self.pinOfDeviceField

                        }
                        .margin(all:3.px)

                    }
                    .custom("width", "calc(50% - 7px)")
                    .height(100.percent)
                    .float(.left)

                }
                .width(100.percent)
                .height(200.px)

                Div().height(12.px).clear(.both)

            }
            else if image == .location {

                Div{
                    H2("Solicitar Ubicación")
                    .color(.white)
                }

                Div().clear(.both).height(7.px)

                Div{
                    Img()
                        .src("/skyline/media/locationToBeRequested.png")
                        .custom("width", "calc(100% - 24px)")
                }
                .align(.center)
            }
        }
    }

    private var equipmentImage: CustStorePrintDocumentImage {
        subcategoryFields.tags(for: subcategoryFields.selectedKey)?.image ?? configServiceTags.image
    }

    // MARK: func defaultEquipmentPanel
    private func defaultEquipmentPanel() -> Div {
        Div {
            Div {
                Div {
                    Div(serviceFieldLabel(configServiceTags.idTagName, configServiceTags.idTagRequired))
                        .fontSize(self.$selectEquipmentField.map{ $0 == "idTag1" ? 18.px : 16.px })
                        .color(self.$selectEquipmentField.map{ configServiceTags.idTagRequired ? .goldenRod : $0 == "idTag1" ? .lightBlueText : .lightGray })

                    self.idTag1
                        .marginTop(4.px)
                        .width(100.percent)
                }

                /// `idTag2`
                Div{
                    Div(configServiceTags.secondIDTagName)
                        .fontSize(self.$selectEquipmentField.map{ $0 == "idTag2" ? 18.px : 16.px })
                        .color(self.$selectEquipmentField.map{ $0 == "idTag2" ? .lightBlueText : .lightGray })

                    self.idTag2
                        .marginTop(4.px)
                        .width(100.percent)

                }.hidden(!configServiceTags.secondIDTagRequiered)

                Div {
                    if configServiceTags.selectBrandModelMode == .selector {

                        ///`tag1`
                        Div{

                            Div{

                                self.tag1Label
                                    .fontSize(self.$selectEquipmentField.map { $0 == "tag1" ? 18.px : 16.px })

                                Label("*")
                                    .fontWeight(.bolder)
                                    .marginLeft(7.px)
                                    .fontSize(16.px)
                                    .color(.red)

                            }

                            Div().class(.clear)

                            self.tag1
                                .marginTop(4.px)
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
                                .custom("max-width", "100%")
                                .custom("box-sizing", "border-box")
                                .left(0.px)

                        }
                        .position(.relative)

                        ///`tag3`
                        Div {

                            Div{

                                self.tag3Label
                                    .fontSize(self.$selectEquipmentField.map { $0 == "tag3" ? 18.px : 16.px })

                                Label("*").color(.red)
                                    .fontWeight(.bolder)
                                    .marginLeft(7.px)
                                    .fontSize(16.px)
                                    .float(.left)

                            }

                            Div().class(.clear)

                            self.tag3
                                .marginTop(4.px)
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
                                .custom("max-width", "100%")
                                .custom("box-sizing", "border-box")
                                .left(0.px)

                        }
                        .position(.relative)

                        ///`tag2`
                        Div {
                            Div{
                                self.tag2Label
                                    .fontSize(self.$selectEquipmentField.map { $0 == "tag2" ? 18.px : 16.px })

                                Label("*").color(.red)
                                    .fontWeight(.bolder)
                                    .marginLeft(7.px)
                                    .fontSize(16.px)
                                    .float(.left)

                            }

                            Div().class(.clear)

                            self.tag2
                                .marginTop(4.px)
                                .disabled(true)
                                .opacity(0.3)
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
                                .custom("max-width", "100%")
                                .custom("box-sizing", "border-box")
                                .left(0.px)
                        }
                        .position(.relative)

                    }
                    else {

                        ///`tag1`
                        Div{

                            self.tag1Label
                                .fontSize(self.$selectEquipmentField.map { $0 == "tag1" ? 18.px : 16.px })

                            Div().class(.clear)

                            self.tag1
                                .marginTop(4.px)

                        }.hidden(!configServiceTags.tag1)

                        ///`tag3`
                        Div{
                            self.tag3Label
                                .fontSize(self.$selectEquipmentField.map { $0 == "tag3" ? 18.px : 16.px })

                            Div().class(.clear)

                            self.tag3
                                .marginTop(4.px)

                        }.hidden(!configServiceTags.tag3)

                        ///`tag2`
                        Div{
                            self.tag2Label
                                .fontSize(self.$selectEquipmentField.map { $0 == "tag2" ? 18.px : 16.px })

                            Div().class(.clear)

                            self.tag2
                                .marginTop(4.px)
                        }
                        .hidden(!configServiceTags.tag2)

                    }
                }

                ///`tag4`
                Div{
                    Label(serviceFieldLabel(configServiceTags.tag4Name, configServiceTags.tag4Required))
                        .color(self.$selectEquipmentField.map{ configServiceTags.tag4Required ? .goldenRod : $0 == "tag4" ? .lightBlueText : .lightGray })
                        .fontSize(self.$selectEquipmentField.map{ $0 == "tag4" ? 18.px : 16.px })

                    self.tag4
                        .marginTop(4.px)
                }.hidden(!configServiceTags.tag4)

                ///`tag5`
                Div{
                    Label(serviceFieldLabel(configServiceTags.tag5Name, configServiceTags.tag5Required))
                        .color(self.$selectEquipmentField.map{ configServiceTags.tag5Required ? .goldenRod : $0 == "tag5" ? .lightBlueText : .lightGray })
                        .fontSize(self.$selectEquipmentField.map{ $0 == "tag5" ? 18.px : 16.px })

                    self.tag5
                        .marginTop(4.px)
                }.hidden(!configServiceTags.tag5)

                ///`tag6`
                Div{
                    Label(serviceFieldLabel(configServiceTags.tag6Name, configServiceTags.tag6Required))
                        .color(self.$selectEquipmentField.map{ configServiceTags.tag6Required ? .goldenRod : $0 == "tag6" ? .lightBlueText : .lightGray })
                        .fontSize(self.$selectEquipmentField.map{ $0 == "tag6" ? 18.px : 16.px })

                    self.tag6
                        .marginTop(4.px)
                }.hidden(!configServiceTags.tag6)

                extraServiceText(configServiceTags.tag7Name, configServiceTags.tag7Placeholder, self.$_tag7, required: configServiceTags.tag7Required).hidden(!configServiceTags.tag7)
                
                extraServiceText(configServiceTags.tag8Name, configServiceTags.tag8Placeholder, self.$_tag8, required: configServiceTags.tag8Required).hidden(!configServiceTags.tag8)
                
                extraServiceText(configServiceTags.tag9Name, configServiceTags.tag9Placeholder, self.$_tag9, required: configServiceTags.tag9Required).hidden(!configServiceTags.tag9)
                
                extraServiceText(configServiceTags.tag10Name, configServiceTags.tag10Placeholder, self.$_tag10, required: configServiceTags.tag10Required).hidden(!configServiceTags.tag10)
                
            }
            .custom("display", "grid")
            .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
            .custom("gap", "12px")
            .custom("align-items", "end")
            .custom("overflow-wrap", "anywhere")
            .marginTop(8.px)
            .marginBottom(12.px)

            Div().class(.clear)

            Div {
                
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
                
            }
            .custom("display", "grid")
            .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
            .custom("gap", "12px")
            .custom("align-items", "end")
            .custom("overflow-wrap", "anywhere")
            .marginTop(8.px)
            .marginBottom(12.px)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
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
                    .custom("width", "calc(100% - 70px)")
                    .class( .oneLineText)
                    .color(.white)
                    .float(.left)
                    Div().class(.clear)
                }
                .hidden(!configServiceTags.checkTag10)
                .class(.oneHalf)

            }

            H3("Descripcion de la orden")
                .color(.lightBlueText)

            self.descr

            Div().class(.clear)
        }
    }

    // MARK: func dynamicEquipmentPanel
    private func dynamicEquipmentPanel(_ tags: ConfigServiceTags) -> Div {
        let serial = InputText(self.$_idTag1)
            .placeholder(tags.idTagPlaceholder)
            .class(.textFiledBlackDark)
            .width(95.percent)
        serial.onKeyDown { [weak self] (_: InputText, event: KeyboardEvent) in
            guard event.key == "Enter", !event.isComposing, !event.repeat else { return }
            event.preventDefault()
            self?.subcategoryFields.focusBrandOrModel()
        }
        dynamicSerial = serial
        return Div {
            Div {
                Div {
                    Label(serviceFieldLabel(tags.idTagName, tags.idTagRequired))
                        .color(tags.idTagRequired ? .goldenRod : .white)
                    serial
                }.marginTop(4.px)
                if tags.secondIDTagRequiered {
                    extraServiceText(tags.secondIDTagName, tags.secondIDTagPlaceholder, self.$_idTag2)
                }
                self.subcategoryFields.brandField(tags)
                if tags.tag2 {
                    self.subcategoryFields.modelField(tags)
                }
                if tags.tag4 {
                    extraServiceText(tags.tag4Name, tags.tag4Placeholder, self.$_tag4, required: tags.tag4Required)
                }
                if tags.tag5 {
                    extraServiceText(tags.tag5Name, tags.tag5Placeholder, self.$_tag5, required: tags.tag5Required)
                }
                if tags.tag6 {
                    extraServiceText(tags.tag6Name, tags.tag6Placeholder, self.$_tag6, required: tags.tag6Required)
                }
                if tags.tag7 {
                    extraServiceText(tags.tag7Name, tags.tag7Placeholder, self.$_tag7, required: tags.tag7Required)
                }
                if tags.tag8 {
                    extraServiceText(tags.tag8Name, tags.tag8Placeholder, self.$_tag8, required: tags.tag8Required)
                }
                if tags.tag9 {
                    extraServiceText(tags.tag9Name, tags.tag9Placeholder, self.$_tag9, required: tags.tag9Required)
                }
                if tags.tag10 {
                    extraServiceText(tags.tag10Name, tags.tag10Placeholder, self.$_tag10, required: tags.tag10Required)
                }
            }
            .display(.grid)
            .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
            .custom("gap", "12px")
            .custom("align-items", "end")
            .custom("overflow-wrap", "anywhere")
            .marginTop(8.px)
            .marginBottom(12.px)

            Div {
                serviceChoiceField(tags.selectTag1, self.$_selectTag1)
                serviceChoiceField(tags.selectTag2, self.$_selectTag2)
                serviceChoiceField(tags.selectTag3, self.$_selectTag3)
                serviceChoiceField(tags.selectTag4, self.$_selectTag4)
                serviceChoiceField(tags.selectTag5, self.$_selectTag5)
                serviceChoiceField(tags.selectTag6, self.$_selectTag6)
                serviceChoiceField(tags.selectTag7, self.$_selectTag7)
                serviceChoiceField(tags.selectTag8, self.$_selectTag8)
                serviceChoiceField(tags.selectTag9, self.$_selectTag9)
                serviceChoiceField(tags.selectTag10, self.$_selectTag10)
            }
            .display(.grid)
            .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
            .custom("gap", "12px")
            .custom("align-items", "end")
            .custom("overflow-wrap", "anywhere")
            .marginTop(8.px)
            .marginBottom(12.px)



            Div {
                
                self.equipmentCheck(tags.checkTag1Name, self.$_checkTag1)
                .hidden(!tags.checkTag1)
                .display(!tags.checkTag1 ? .none : .block)
                
                self.equipmentCheck(tags.checkTag2Name, self.$_checkTag2)
                .hidden(!tags.checkTag2)
                .display(!tags.checkTag2 ? .none : .block)
                
                self.equipmentCheck(tags.checkTag3Name, self.$_checkTag3)
                .hidden(!tags.checkTag3)
                .display(!tags.checkTag3 ? .none : .block)
                
                self.equipmentCheck(tags.checkTag4Name, self.$_checkTag4)
                .hidden(!tags.checkTag4)
                .display(!tags.checkTag4 ? .none : .block)
                
                self.equipmentCheck(tags.checkTag5Name, self.$_checkTag5)
                .hidden(!tags.checkTag5)
                .display(!tags.checkTag5 ? .none : .block)

                self.equipmentCheck(tags.checkTag6Name, self.$_checkTag6)
                .hidden(!tags.checkTag6)
                .display(!tags.checkTag6 ? .none : .block)
                
                self.equipmentCheck(tags.checkTag7Name, self.$_checkTag7)
                .hidden(!tags.checkTag7)
                .display(!tags.checkTag7 ? .none : .block)

                self.equipmentCheck(tags.checkTag8Name, self.$_checkTag8)
                .hidden(!tags.checkTag8)
                .display(!tags.checkTag8 ? .none : .block)

                self.equipmentCheck(tags.checkTag9Name, self.$_checkTag9)
                .hidden(!tags.checkTag9)
                .display(!tags.checkTag9 ? .none : .block)
                
                self.equipmentCheck(tags.checkTag10Name, self.$_checkTag10)
                .hidden(!tags.checkTag10)
                .display(!tags.checkTag10 ? .none : .block)
            }
            .display(.grid)
            .custom("grid-template-columns", "repeat(2, minmax(0, 1fr))")
            .custom("gap", "10px")

            H3(tags.tagDescrName).color(.lightBlueText)
            TextArea(self.$_descr)
                .placeholder(tags.tagDescrPlaceholder)
                .class(.textFiledBlackDark)
                .width(100.percent)
                .height(90.px)

        }
    }

    // MARK: func equipmentCheck
    private func equipmentCheck(_ name: String, _ value: State<Bool>) -> Div {
        Div {
            InputCheckbox().toggle(value)
            Span(name).color(.white)
        }
        .display(.flex)
        .alignItems(.center)
        .custom("gap", "8px")
        .custom("overflow-wrap", "anywhere")
    }

    private func resetEquipmentOptions() {
        _ = JSObject.global.deinitiateCanvas!()
        pinOfDevice = ""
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

    // MARK: func buildUI
    override func buildUI() {
        TCCrystalSurfaceTheme.apply(to: self, variant: .startServiceOrder)
        //TCCustTaskAuthorizationTheme.apply(to: self)

        position(.absolute)
        height(100.percent)
        width(100.percent)
        left(0.px)
        top(0.px)
        
        switch custAcct.type {
        case .personal:
        
            cardId = custAcct.CardID
            
            _firstName = custAcct.firstName
            _lastName = custAcct.lastName
            
            _mobile = custAcct.mobile
            _email = custAcct.email
            
            _street = custAcct.street
            _colony = custAcct.colony
            _city = custAcct.city
            _state = custAcct.state
            
            if !custAcct.country.isEmpty {
                _country = custAcct.country
            }
            
            _zip = custAcct.zip
            
            if !_zip.isEmpty {
                searchZipCodeString = _zip
                searchPostalCode( _colony.isEmpty ? nil : _colony )
            }
            
            
        case .empresaFisica, .empresaMoral, .organizacion:
            break
        }
        
        self.requierServiceAddress = configContactTags.requierServiceAddress
        
        $dueAt.listen {
            if let _uts = $0 {
                let newDate = Date(timeIntervalSince1970: TimeInterval(_uts))
                
                self.sugestedPromiseDay = "\(newDate.day)/\(newDate.month)/\(newDate.year)"
                self.sugestedPromiseHour = "\(newDate.time)"
                self.getBookedPromises(day: newDate.day, month: newDate.month, year: newDate.year)
                self.selectedDateStamp = "\(newDate.year)/\(newDate.month)/\(newDate.day)"
            }
            else{
                self.sugestedPromiseDay = "DD/MM/AAAA"
                self.sugestedPromiseHour = "HH:MM"
                self.selectedDateStamp = ""
            }
        }
        

        fileLoader.$files.listen {
            $0.forEach { file in
                self.loadMedia(file)
            }
        }

        self.$userSelectorOpen.listen { [weak self] open in
            self?.userSelectorButton.attribute("aria-expanded", open ? "true" : "false")
        }
        self.$userSearch.listen { [weak self] _ in
            self?.filterUsers()
        }

        if configGeneral.autoCalculateOfDates {
            
            API.custOrderV1.getWorkLoadPromis(storeid: custCatchStore) { resp in
                
                guard let resp = resp else {
                    return
                }
                
                guard resp.status == .ok else{
                    return
                }
               
                guard let payload = resp.data else {
                    showError(.unexpectedResult, .unexpenctedMissingPayload)
                    return
                }

                print(payload)

            }
        }
        
        if configServiceTags.selectBrandModelMode == .selector {
            
            $tag1SelctedItemID.listen {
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
            
            $tag3SelctedItemID.listen {
                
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
            
            $tag2SelctedItemID.listen {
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

        WebApp.shared.skyline.customeScripts.forEach { script in
            if script.type == .orderCreated, script.relType == .customer(custAcct.id) {
                customeScripts.append(script)
            }
        }
    
    }
    
    // MARK: didAddToDOM
    override func didAddToDOM(){
        super.didAddToDOM()

        custAcct.highPriorityNotes?.forEach({ note in
            
            if shownHighPriorityNotes.contains(note.id) {
                return
            }
            
            shownHighPriorityNotes.append(note.id)
            
            addToDom(ViewHighPriorityNote(
                type: .account,
                note: note,
                folio: self.custAcct.folio,
                name: self.custAcct.firstName
            ))
        })

    }

    // MARK: func searchAddressManualy
    func searchAddressManualy() {

        guard let country = Countries(rawValue: self._country), country == .mexico else {
            showError(.invalidField, "Lo sentimos este servicio solo esta disponible para Mexico. Es posible que necesite corregir su ortografia o haga un ingreso manual.")
            return
        }
        
        let view = ManualAddressSearch(.byCountry(.mexico)) { response in
            
            switch response {
            case .address(let address):

                self._colony =  address.settlement
                
                self._city = address.city
                
                self._state = address.state
                
                self._zip = address.zip
                
                self._country = address.country.description

            case .coordinates(let coordinate):


                print("GOT CORDS")
                
                print(coordinate)

                self.addLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)

                if self._street.isEmpty {
                    self._street = coordinate.street
                }

                self._colony =  coordinate.settlement
                
                self._city = coordinate.city
                
                self._state = coordinate.state
                
                self._zip = coordinate.zip
                
                self._country = coordinate.country.description

            }

            
            self.manualAddressInput = true
            
            self.street.select()
            
        }
        
        addToDom(view)
                                
    }

    override func didRemoveFromDOM(){
        print("⚠️  didRemoveFromDOM")
        super.didRemoveFromDOM()
        $acctType.removeAllListeners()
        $currentLocation.removeAllListeners()
        $dueAt.removeAllListeners()
        $bookedPromises.removeAllListeners()
        $sugestedPromiseDay.removeAllListeners()
        $sugestedPromiseHour.removeAllListeners()
        $selectedDateStamp.removeAllListeners()
        $_firstName.removeAllListeners()
        $_secondName.removeAllListeners()
        $_lastName.removeAllListeners()
        $_secondLastName.removeAllListeners()
        $_email.removeAllListeners()
        $_mobile.removeAllListeners()
        $_idType.removeAllListeners()
        $_idNumberCIC.removeAllListeners()
        $_idNumberOCR.removeAllListeners()
        $_street.removeAllListeners()
        $_colony.removeAllListeners()
        $_city.removeAllListeners()
        $_state.removeAllListeners()
        $_country.removeAllListeners()
        $_zip.removeAllListeners()
        $searchZipCodeString.removeAllListeners()
        $_bizName.removeAllListeners()
        $_razon.removeAllListeners()
        $_rfc.removeAllListeners()
        $_contacto1.removeAllListeners()
        $_contacto2.removeAllListeners()
        $cardId.removeAllListeners()
        $selectedUserID.removeAllListeners()
        $userSearch.removeAllListeners()
        $userSelectorOpen.removeAllListeners()
        $userSearchResults.removeAllListeners()
        $highlightedUserIndex.removeAllListeners()
        $requierServiceAddress.removeAllListeners()
        $manualAddressInput.removeAllListeners()
        $foundAddressByZipCode.removeAllListeners()
        $postalCodeResults.removeAllListeners()
        $pinOfDevice.removeAllListeners()
        $ttotal.removeAllListeners()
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
        $total.removeAllListeners()
        $charges.removeAllListeners()
        $payments.removeAllListeners()
        $equipments.removeAllListeners()
        $customeScript.removeAllListeners()
        $customeScripts.removeAllListeners()
        $customeScriptListiner.removeAllListeners()
        _ = JSObject.global.deinitiateCanvas!()
    }

    // MARK: func activateRewards
    func activateRewards(){
        
        guard custAcct.type == .personal else {
          showError(.generalError, "Lo sentimos las cuentas \(self.custAcct.type.description) aun no es soportado.")
          return
        }

        addToDom(AccountView.RequestSiweCard(
            accountId: self.custAcct.id,
            cc: .mexico,
            mobile: self.custAcct.mobile,
            callback: { token, cardId, _ in
                self.smsTokens.append(token)

                addToDom(AccountView.ConfimeSiweCard(
                    custAcct: self.custAcct.id,
                    cc: .mexico,
                    mobile: self.custAcct.mobile,
                    tokens: self.smsTokens,
                    cardId: cardId,
                    callback: { cardId in
                        self.cardId = cardId
                        self.custAcct.CardID = cardId
                    }
                ))
            })
        )
    }
    
    func selectDate() {
        addToDom(
            SelectCalendarDate(
                type: .folio,
                selectedDateStamp: self.selectedDateStamp,
                currentSelectedDates: []
            ) { _, uts, _ in
                self.dueAt = Int64(uts)
            }
        )
    }
    
    func getBookedPromises(day: Int, month: Int, year: Int){
        
        self.bookedPromises = "searching"
        
        API.custOrderV1.getWorkLoadDay(
            type: .folio,
            day: day,
            month: month,
            year: year
        ) { resp in
            self.bookedPromises = "--"
            
            guard let resp = resp else {
                return
            }
            
            guard resp.status == .ok else {
                return
            }
            
            guard let  orders = resp.data?.orders else {
                return
            }

            if orders > 0 {
                self.bookedPromises = orders.toString
            }
        }
    }
    
    func calcBalance(){
        
        total = 0
        
        charges.forEach { obj in
            
            if obj.billingType == .adjustment {
                total -= ((obj.price * obj.units) / 100)
            }
            else {
                total += ((obj.price * obj.units) / 100)
            }

        }
        
        payments.forEach { obj in
            total -= obj.amount
        }
        
        self.ttotal = total.formatMoney
        
    }
    
    private func resolvedOrderDescription() -> String {
        if !_descr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return _descr
        }

        return charges.compactMap { charge -> String? in
            guard charge.type == .service, charge.id != nil else { return nil }
            let code = charge.code.trimmingCharacters(in: .whitespacesAndNewlines)
            // Both charge pickers can supply a catalog name without a code.
            let text = code.isEmpty ? charge.description.trimmingCharacters(in: .whitespacesAndNewlines) : code
            return text.isEmpty ? nil : text
        }.joined(separator: ", ")
    }

    func createOrder(_ force: Bool = false){
        guard !evidenceGrid.hasPendingUploads else {
            showError(.generalError, "Espere a que terminen las cargas o retire las imágenes fallidas.")
            return
        }
        guard !evidenceGrid.missingRequired else {
            showError(.generalError, "Agregue las imágenes de evidencia obligatorias.")
            return
        }
        guard subcategoryFields.validateSelection() else { return }

        
        if _firstName.isEmpty {
            showError(.requiredField, .requierdValid(.firstName))
            firstName.select()
            return
        }
        
        if _lastName.isEmpty {
            showError(.requiredField, .requierdValid(.lastName))
            lastName.select()
            return
        }
        
        if _mobile.isEmpty {
            showError(.requiredField, .requierdValid(.mobile))
            mobile.select()
            return
        }
        
        if !postalCodeResults.isEmpty && !manualAddressInput {
            
            if _street.isEmpty {
                showError(.requiredField, .requierdValid(.streetNumber))
                streetResultField.select()
                return
            }
            
            if _colony.isEmpty {
                showError(.requiredField, .requierdValid(.colony))
                return
            }
        }
        
        if subcategoryFields.isClassic && configServiceTags.selectBrandModelMode == .selector {
            
            if tag1SelctedItemID == nil {
                showError(.requiredField, .requierdValid(configServiceTags.tag1Name))
                tag1.select()
                return
            }
            
            if tag3SelctedItemID == nil {
                showError(.requiredField, .requierdValid(configServiceTags.tag3Name))
                tag3.select()
                return
            }
            
            if tag2SelctedItemID == nil {
                showError(.requiredField, .requierdValid(configServiceTags.tag2Name))
                tag2.select()
                return
            }
        }
        
        let orderDescription = resolvedOrderDescription()
        if orderDescription.isEmpty {
            showError(.requiredField, .requierdValid("Description"))
            return
        }
        
        var _equipments: [EquipmentObject] = []
        
        _equipments.append(.init(
            type: .equipment,
            relId: nil,
            systemSubcategory: subcategoryFields.selected?.rawValue ?? "",
            IDTag1: self._idTag1,
            IDTag2: self._idTag2,
            tag1: subcategoryFields.selected == nil ? self._tag1 : subcategoryFields.submittedBrand,
            tag2: subcategoryFields.selected == nil ? self._tag2 : subcategoryFields.model,
            tag3: subcategoryFields.selected?.description ?? self._tag3,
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
            tagDescr: orderDescription + (equipmentImage != .pinpattern || pinOfDevice.isEmpty ? "" : "\nPIN / CONTRASEñA: \(pinOfDevice)")
        ))
        
        _equipments.append(contentsOf: self.equipments)
        guard _equipments.allSatisfy({ validateServiceEquipment($0) }) else { return }
        
        if let orderOpenInscriptionMode = configStoreProcessing.rewardsPrograme?.orderOpenInscriptionMode {
            if custAcct.type == .personal {
                switch orderOpenInscriptionMode {
                case .required:
                    if self.cardId.isEmpty {
                        self.activateRewards()
                        showError(.generalError, "Se requiere que incriba al cliente en el sistema de recompensas")
                        return
                    }
                case .recomended:
                    if self.cardId.isEmpty {
                        if !force {
                            
                            addToDom(AccountView.RequestSiweCard(
                                accountId: self.custAcct.id,
                                cc: .mexico,
                                mobile: self.custAcct.mobile,
                                callback: { token, cardId, _ in
                                    self.smsTokens.append(token)

                                    addToDom(AccountView.ConfimeSiweCard(
                                        custAcct: self.custAcct.id,
                                        cc: .mexico,
                                        mobile: self.custAcct.mobile,
                                        tokens: self.smsTokens,
                                        cardId: cardId,
                                        callback: { cardId in
                                            self.cardId = cardId
                                            self.custAcct.CardID = cardId
                                        }
                                    ))
                                },
                                bypassProgram: {
                                    self.createOrder(true)
                                }
                            ))
                            
                            return
                        }
                    }
                case .notrequired:
                    break
                case .optional:
                    break
                }
            }
        }
        
        loadingView.show()
        
        self.loadPinPattern { error in
            showError(.generalError, error)
            loadingView.hide()
        } success: { fileName in

            var files: [String] = []

            if let fileName {
                files.append(fileName)
            }

            API.custOrderV1.create(
                type: .folio,
                store: custCatchStore,
                custAcct: self.custAcct.id,
                custSubAcct: nil,
                workedBy: UUID(uuidString: self.selectedUserID),
                dueDate: self.dueAt,
                rentStartAt: nil,
                rentEndAt: nil,
                description: orderDescription,
                ///  insted of server  do small descr here ??
                smallDescription: "",
                lat: self.currentLocation?.latitude.toString,
                lon: self.currentLocation?.longitude.toString,
                contact: .init(
                    firstName: self._firstName,
                    secondName: self._secondName,
                    lastName: self._lastName,
                    secondLastName: self._secondLastName,
                    mobile: self._mobile,
                    telephone: "",
                    email: self._email
                ),
                address: .init(
                    street: self._street,
                    colony: self._colony,
                    city: self._city,
                    zip: self._zip,
                    state: self._state,
                    country: self._country
                ),
                rentals: [],
                charges: self.charges,
                payment: self.payments,
                equipments: _equipments,
                files: files,
                evidenceFiles: self.evidenceGrid.evidenceFiles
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
                
                guard let id = resp.id else {
                    showError(.generalError, .unexpectedMissingValue("id de folio"))
                    return
                }
                
                if let folio = resp.folio {
                    showSuccess(.operacionExitosa, "Folio: \(folio) creado con exito")
                }
                else{
                    showSuccess(.operacionExitosa, "Folio creado con exito")
                }
            
                self.callback(id, self.shownHighPriorityNotes,files)
            
                self.remove()
                
            }
        
        }
    }
    
    func loadPinPattern(failure: @escaping ((
        _ error: String
    ) -> ()), success: @escaping((
        _ fileName: String?
    ) -> ())) {

        let xhr = XMLHttpRequest()
        
        guard equipmentImage == .pinpattern, (JSObject.global.canvasHasPattern.boolean ?? false) else {
            success(nil)
            return
        }

        guard let base64String = JSObject.global.getImageCanvas!().string else {
            failure("🔴 Coult not load base 64")
            return
        }

        let fileName =  "img_\(callKey(7))_\(getNow()).png"

        let formData = FormData()

        //let byteArray: [UInt8] = [UInt8](data)

        let jsValue = JSObject.global.dataURLtoFile!(base64String, fileName).jsValue
        
        let file = File(jsValue)

        formData.append("event", UUID().uuidString)

        formData.append("file", file, filename: fileName)

        xhr.onLoadStart { event in
            print("🟢 UPLOAD START")
        }
        
        xhr.onError { jsValue in
            showError(.comunicationError, .serverConextionError)
        }
        
        xhr.upload.addEventListener("progress", options: EventListenerAddOptions.init(capture: false, once: false, passive: false, mozSystemGroup: false)) { _event in
            
            let event = ProgressEvent(_event.jsEvent)
            
            let progress = ((Double(event.loaded) / Double(event.total)) * 100).toInt.toString
            
        }
        
        xhr.onProgress { event in
            print("⭐️ onProgress 002-A")
            print(event.loaded)
            print(event.total)
        }
        
        xhr.onLoadEnd {
            print("⭐️ onLoadEnd 001")

            guard let responseText = xhr.responseText else {
                failure("Error de Conexción")
                return
            }
            
            guard let data = responseText.data(using: .utf8) else {
                failure("No se pudo decodifocar respuesta [DATA]")
                return
            }
            
            do {

                let resp = try JSONDecoder().decode(ApiResponse.self, from: data)

                guard resp.status == .ok else {
                    failure(resp.msg)
                    return
                }

                success(fileName)

            }
            catch {
                failure("No se pudo decodifocar respuesta [DECODER] \(String(describing: error))")
            }
            
        }

        xhr.open(method: "POST", url: "https://api.tierracero.co/cust/v1/preUploadManager")
        
        xhr.setRequestHeader("Accept", "application/json")
        xhr.setRequestHeader("WSId", custCatchChatConnID)
        
        if let jsonData = try? JSONEncoder().encode(APIHeader(
            AppID: thisAppID,
            AppToken: thisAppToken,
            url: custCatchUrl,
            user: custCatchUser,
            mid: custCatchMid,
            key: custCatchKey,
            token: custCatchToken,
            tcon: .web,
            applicationType: custCatchAccountType.sessionType
        )){
            if let str = String(data: jsonData, encoding: .utf8) {
                let utf8str = str.data(using: .utf8)
                if let base64Encoded = utf8str?.base64EncodedString(options: Data.Base64EncodingOptions(rawValue: 0)) {
                    xhr.setRequestHeader("Authorization", base64Encoded)
                }
            }
        }
        
        xhr.send(formData)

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
                }
                
                self.tag2Results.appendChild(view)
            }
            
            self.tag1ResultsView.hidden(true)
            self.tag3ResultsView.hidden(true)
            self.tag2ResultsView.hidden(false)
            
        }
    }
    
    func searchPostalCode(_ currentSettlement: String? = nil){
        
        let code = searchZipCodeString.purgeSpaces
        
        if code.count < 4 {
            showError(.invalidField, "Ingrese un codigo postal minimo de cuatro digitos")
            return
        }
        
        guard let country = Countries(rawValue: _country), country == .mexico else {
            showError(.invalidField, "Lo sentimos este servicio solo esta disponible para Mexico. Es posible que necesite corregir su ortografia o haga un ingreso manual.")
            return
        }
        
        API.v1.searchZipCode(
            code: code,
            country: country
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
            
             guard let data = resp.data else {
                 showError(.generalError, .unexpenctedMissingPayload)
                 return
             }
             
            if data.isEmpty {
                showError(.generalError, "No se localizo información, intente unn codigo nuevo o un ingreso manual.")
            }
            
            self.searchZipCodeString = ""
            
            let codes = data
            
            guard let state = codes.first?.state else {
                showError(.generalError, "Se le localizo el estado en la peticion")
                return
            }
            
            self.postalCodeResults = codes
            
            self.colonyResultSelect.innerHTML = ""
            
            self.colonyResultSelect.appendChild(Option("Seleccione Colonia").value(""))
            
            var items: [String] = []
            
            var itemsRrefrence: [String:PostalCodesMexicoItem] = [:]
            
            codes.forEach { code in
                
                if items.contains(code.settlement) {
                    return
                }
                
                items.append(code.settlement)
                
                itemsRrefrence[code.settlement] = code
            }
            
            items.sort()
            
            items.forEach { item in
                guard let code = itemsRrefrence[item] else {
                    return
                }
                self.colonyResultSelect.appendChild(
                    Option(code.settlement)
                        .value("\(code.settlementType) \(code.settlement)")
                )
            }
            
            self._colony = ""
            
            if let currentSettlement {
                
                var purgedParts: [String] = []
                
                let ignoreList = ["de","la","los","las", "del", "el"]
                
                // los olivos de mamá
                let parts = currentSettlement.pseudo.purgeSpaces.explode(" ")
                
                // olivos mama
                parts.forEach { part in
                    if ignoreList.contains(part) {
                        return
                    }
                    purgedParts.append(part)
                }
                
                /// Parse Items, each item is a settelment
                items.forEach { item in
                    
                    let purgedItem = item.pseudo.purgeSpaces
                    
                    /// Purged parts of the current settment that i have EG: ["olivos", ["mama"]]
                    purgedParts.forEach { purgedPart in
                        if purgedItem.contains(purgedPart) {
                            guard let code = itemsRrefrence[item] else {
                                return
                            }
                            self._colony = "\(code.settlementType) \(code.settlement)"
                        }
                    }
                }
            }
            
            self._state = state.description
            
            self._city = codes.first?.city ?? ""
            
            self._zip = code
            
            self.foundAddressByZipCode = true
            
            self.streetResultField.select()
            
        }
    }
    
    private func confirmOrderProduct(
        _ pocid: UUID, inventoryId: UUID? = nil, cart: AddChargeSelectView.ProductCart,
        isWarenty: Bool, internalWarenty: Bool?
    ) {
        var selectedInventoryIDs = cart.inventoryIDs

        self.charges.forEach { item in
            selectedInventoryIDs.append(contentsOf: item.ids)
        }

        let view = ConfirmProductView(
            accountId: self.custAcct.id,
            costType: self.custAcct.costType,
            usePublicPrice: cart.enabled,
            authorizationContext: .order,
            pocid: pocid,
            selectedInventoryIDs: selectedInventoryIDs,
            isWarenty: isWarenty,
            internalWarenty: internalWarenty,
            inventoryId: inventoryId
        ) { poc, price, costType, units, items, storeid, isWarenty, internalWarenty, generateRepositionOrder, soldObjectFrom in

            let _poc: ChargeObject = .init(
                refid: .init(),
                id: poc.id,
                fiscCode: poc.fiscCode,
                fiscUnit: poc.fiscUnit,
                code: poc.upc,
                units: units,
                price: price,
                description: "\(poc.brand) \(poc.model) \(poc.name)",
                type: .product,
                billingType: .charge,
                cost: poc.cost,
                productionTime: 0,
                ids: items.map{ $0.id },
                saleAction: [],
                serviceAction: [],
                isWarenty: isWarenty,
                internalWarenty: internalWarenty,
                generateRepositionOrder: generateRepositionOrder
            )

            cart.confirm(name: _poc.description, quantity: Int(units / 100), price: price, ids: _poc.ids) {
                self.charges.append(_poc)

                let id = _poc.refid

                if units > 0 {

                    let tr: OldChargeTrRow = OldChargeTrRow(
                        preCharge: true,
                        isCharge: true,
                        id: id,
                        name: "\(poc.brand) \(poc.model) \(poc.name)",
                        cuant: units,
                        price: price,
                        puerchaseOrder: (units / 100) != items.map{ $0.id }.count
                    ) { viewId in

                        if let tf = self.payChargeRef[viewId] {
                            tf.remove()
                        }

                        var _charges: [ChargeObject] = []

                        self.charges.forEach { charge in

                            if charge.refid == id {
                                return
                            }

                            _charges.append(charge)
                        }

                        self.charges = _charges

                        self.calcBalance()

                    }
                    .color(.gray)

                    self.payChargeRef[tr.viewId] = tr

                    self.chargesTable.appendChild(tr)

                }

                self.calcBalance()
            }

        }

        addToDom(view)
    }

    func addCharge(focusSerialOnClose: Bool = false) {
                
        var socIds: [UUID] = []
        
        charges.forEach { charge in
            
            guard charge.type == .service else {
                return
            }
            
            guard let id = charge.id else {
                return
            }
            
            socIds.append(id)
        }

        let cart = AddChargeSelectView.ProductCart()
        let addChargeFormView = AddChargeFormView(
            accountId: custAcct.id,
            allowManualCharges: true,
            allowWarrantyCharges: true,
            socCanLoadAction: true,
            costType: custAcct.costType,
            authorizationContext: .order,
            currentSOCMasters: socIds
        ) { pocid, isWarenty, internalWarenty in
            
            self.confirmOrderProduct(pocid, cart: cart, isWarenty: isWarenty, internalWarenty: internalWarenty)
        }
        addSoc: { soc, codeType, isWarenty, internalWarenty in
            
            self.charges.append(soc)
            
            let id = soc.refid
            
            let price = soc.billingType.signedAmount(soc.price)
            
            let tr = OldChargeTrRow(
                preCharge: true,
                isCharge: true,
                id: id,
                name: soc.description,
                cuant: soc.units,
                price: price,
                puerchaseOrder: false
            ) {viewId in
                
                if let tf = self.payChargeRef[viewId] {
                    tf.remove()
                }
                
                var _charges: [ChargeObject] = []
                
                self.charges.forEach { charge in
                    
                    if charge.refid == id {
                        return
                    }
                    
                    _charges.append(charge)
                }
                
                self.charges = _charges
                
                print(_charges)
                
                self.calcBalance()
                
            }
            .color(.gray)
            
            self.payChargeRef[tr.viewId] = tr
            
            self.chargesTable.appendChild(tr)
            
            self.calcBalance()
            
        }
        addItem: { item, warenty in
            loadingView.show()
            API.custAPIV1.pocInventoryDetails(id: item.i) { response in
                loadingView.hide()
                guard let response, response.status == .ok, let product = response.data?.prod else {
                    showError(.generalError, response?.msg ?? "No se pudo cargar el artículo.")
                    return
                }
                self.confirmOrderProduct(product.POC, inventoryId: item.i, cart: cart,
                                         isWarenty: warenty != nil, internalWarenty: warenty.map { $0 == .internal })
            }
        }

        Console.clear()


        switch configStoreProcessing.orderPricePickerMode {
        case .manual:
            addToDom(addChargeFormView)
            addChargeFormView.searchTermInput.select()
        case .selector:
            let picker = AddChargeSelectView(form: addChargeFormView, cart: cart)
            if focusSerialOnClose {
                picker.onDidRemoveFromDOM { [weak self] in self?.focusDynamicSerial() }
            }
            addToDom(picker)
        }
        
    }

    func addPayment(){

        let pv = AddPaymentFormView (
            accountId: self.custAcct.id,
            cardId: self.cardId,
            currentBalance: self.total
        ) { code, description, amount, provider, lastFour, auth, uts, downpayment in
            
            let refid: UUID = .init()
            
            self.payments.append(
                .init(
                    refid: refid,
                    fiscCode: code,
                    description: description,
                    amount: amount,
                    reference: "",
                    provider: provider,
                    lastFour: lastFour,
                    auth: auth,
                    downpayment: downpayment
                )
            )
            
            let id = refid
        
            let tr = OldChargeTrRow(
                preCharge: true,
                isCharge: false,
                id: id,
                name: description,
                cuant: 100.toInt64,
                price: amount,
                puerchaseOrder: false
            ) { viewId in
                
                if let tf = self.payChargeRef[viewId] {
                    tf.remove()
                }
                
                var _payments: [PaymentObject] = []
                
                self.payments.forEach { pay in
                    if pay.refid == id {
                        return
                    }
                    _payments.append(pay)
                }
                
                self.payments = _payments
                
                print(_payments)
                
                self.calcBalance()
                
            }
            
            self.payChargeRef[tr.viewId] = tr
            
            self.chargesTable.appendChild(tr)
            
            self.calcBalance()
            
        }
        
        addToDom(pv)
        
        if self.total <= 0 {
            pv.paymentDescription.select()
        }
        else{
            pv.paymentInput.select()
        }
        
    }

    func loadMap(){
        
        print("🟡 init map")
        
        if _street.isEmpty {
            showError(.requiredField, "Ingese Calle y Numero")
            return
        }
        
        if _colony.isEmpty {
            showError(.requiredField, "Ingrese Colonia")
            return
        }

        if _city.isEmpty {
            showError(.requiredField, "Ingrese Cuidad")
            return
        }

        if _state.isEmpty {
            showError(.requiredField, "Ingrese Estado")
            return
        }

        if _zip.isEmpty {
            showError(.requiredField, "Ingrese Codigo Postal")
            return
        }

        if _country.isEmpty {
            showError(.requiredField, "Ingrese Pais")
            return
        }
        
        loadingView.show()
        
        API.v1.jwt { token in
            
            guard let token else {
                loadingView.hide()
                showError(.comunicationError, "No se pudo cargar token")
                return
            }
        
            self.mapToken = token

            self.mapContainer.innerHTML = ""
            
            // "Arroyo Carrizal, Luis Echeverria, 87060 Victoria, Tamps., México
            let _ = JSObject.global.initiateSingleMap!(self.mapId, token, "\(self._street), \(self._colony), \(self._zip) \(self._city), \(self._state), \(self._country)", JSOneshotClosure { args in
                
                loadingView.hide()
                
                if let payload = args.first?.string {
                    self.processMapResponse(payload)
                }
                
                
                return .undefined
            }.jsValue, JSClosure { args in
                
                print("🟢  0001 ")
                
                print(args)
                
                if let payload = args.first?.string {
                    print("🟢  0002 ")
                    self.processMapUpdate(payload)
                }
                
                print("🟢  0003 ")
                
                return .undefined
            }.jsValue)
        }
    }

    func processMapResponse(_ json: String ){
        
        guard let data = json.data(using: .utf8) else {
            showError(.unexpectedResult, "No se pudo crear data de hilo")
            return
        }
        
        do {
            
            let payload = try JSONDecoder().decode([AppleMap].self, from: data)
            
            if payload.isEmpty {
                showError(.generalError, "no hay resultado")
                return
            }
            
            if payload.count > 1 {
            
                    let view = MapMultipleAddressSelector(linkedLocations: payload) { item in
                        self.addLocation(latitude: item.coordinate.latitude, longitude: item.coordinate.longitude)
                    }

                    addToDom(view)

                    return
            }

            guard let location = payload.first else {
                return
            }

            self.addLocation(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
            
            
        } catch {
            showError(.unexpectedResult, "No se pudo decodificar data inicial de mapa")
            return
        }
        
        
    }
    
    func processMapUpdate(_ json: String){
        
            guard let data = json.data(using: .utf8) else {
                showError(.unexpectedResult, "No se pudo crear data de hilo")
                return
            }
            
        do {
            currentLocation = try JSONDecoder().decode(AppleMap.Coordinate.self, from: data)
        }
        catch {
            showError(.unexpectedResult, "No se pudo decodificar data de cordenadas de mapa.")
            return
        }
    }

    func addLocation(latitude: Double? = nil, longitude: Double? = nil){
    
        var latitude = latitude
        
        var longitude = longitude
        
        if latitude == nil || longitude == nil {
            
            if let currentLocation {
                latitude = currentLocation.latitude
                longitude = currentLocation.longitude
            }
            
        }
        
        guard let latitude else {
            print("🔴 FAIL TO GET  LAT")
            return
        }
        
        guard let longitude else {
            print("🔴 FAIL TO GET  LON")
            return
        }
        
        currentLocation = .init(latitude: latitude, longitude: longitude)
        
        loadLocation(latitude.toString, longitude.toString)

        print("🟢  🟢  🟢  🟢  🟢  🟢  🟢  🟢  🟢  🟢  🟢  🟢  🟢  ")
        
    }
        
    func loadLocation(_ lat: String,_ lon: String){

            self.mapContainer.innerHTML = ""
            

            // "Arroyo Carrizal, Luis Echeverria, 87060 Victoria, Tamps., México
            let _ = JSObject.global.initiateSingleMapCord!(self.mapId, self.mapToken, lat, lon,  JSClosure { args in
                
                print("🗺️  processMapUpdate")

                print(args)

                print("🟢  0001 ")
                
                print(args)
                
                if let payload = args.first?.string {
                    print("🟢  0002 ")
                    self.processMapUpdate(payload)
                }
                
                print("🟢  0003 ")
                
                return .undefined
            }.jsValue)

        }

    func loadMedia(_ file: File) {
        
        guard let customeScript else {
            showError(.generalError, "Selecione script para porcessar")
            return
        }

        let view = StartServiceOrderBulk(
            account: custAcct,
            customeScript: customeScript,
            file: file
        )
        
        addToDom(view)

        self.remove()

    }

    func loadByScript() {

        if customeScripts.count == 1 {

             guard let script = customeScripts.first else {
                showError(.generalError, "Error al cargar SCRIPT")
                return
             }

             self.customeScript = script

        }
        else {

            guard let scriptId = UUID(uuidString: customeScriptListiner) else {
                showError(.generalError, "Seleccione script a ejecutar")
                return
            }
            
            customeScripts.forEach { script in

                if script.id == scriptId {
                    self.customeScript = script
                }

            }

        }

        guard let _ = customeScript else {
            showError(.generalError, "Selecione script para porcessar")
            return
        }

        self.fileLoader.click()


    }


}

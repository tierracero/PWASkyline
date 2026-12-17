import Foundation
import TCFundamentals
import TCFireSignal
import Web

final class CustAssetsView: Div {

    nonisolated override class var name: String { "div" }

    let viewType: InitiateAssetItemViewType

    @State private var departments: [CustAssetDeps]

    @State private var sections: [CustCommercialAssetsSection]

    @State private var subSections: [CustCommercialAssetsSubSection]

    @State private var selectedDepartment: CustAssetDeps?

    init(
        viewType: InitiateAssetItemViewType,
        departments: [CustAssetDeps],
        sections: [CustCommercialAssetsSection],
        subSections: [CustCommercialAssetsSubSection]
    ) {

        self.viewType = viewType
        self.departments = departments
        self.sections = sections
        self.subSections = subSections
        super.init()
    }

    required init() {
        fatalError("init() has not been implemented")
    }

    @State var isLoading: Bool = false

    @State var selectedCategory: CustAssetCats?

    @State var categories: [CustAssetCats] = []

    @State var assets: [CustCommercialAssets] = []

    @State private var searchTerm = ""

    @State private var isSearching = false

    private var searchRequestId: UUID?

    private lazy var searchField = UTextField(self.$searchTerm)
        .placeholder("Folio o tarjeta de servicio")
        .attribute("aria-label", "Buscar unidad por folio o tarjeta de servicio")
        .width(250.px)
        .custom("max-width", "100%")
        .disabled(self.$isSearching)
        .onEnter {
            self.searchAssetItem()
        }

    private lazy var searchButton: USmallButton = {
        let button = USmallButton()
            .class(Class(TCCrystalSurfaceClass.goodButton))
            .attribute("type", "button")
            .attribute("aria-label", "Buscar unidad")
            .attribute("title", "Buscar unidad")
            .disabled(self.$isSearching)
            .onClick {
                self.searchAssetItem()
            }

        button.appendChild(
            Img()
                .src("/skyline/media/zoom.png")
                .class(.iconWhite)
                .width(20.px)
                .height(20.px)
                .attribute("aria-hidden", "true")
        )
        return button
    }()

    private var pendingDepartmentLoads = 0

    private var departmentLoadToken = UUID()

    private lazy var departmentList = Div {

        emptyState(
            "No hay departamentos",
            "Agregue un departamento antes de crear activos."
        )
        .display(self.$departments.map{ !$0.isEmpty ? .none : .grid })
        .hidden(self.$departments.map{ !$0.isEmpty })
        .custom("height", "calc(100% - 42px)")

        Div {

            ForEach(self.$departments) { department in

                VBox(.interactive) {
                        Img()
                            .src(self.avatarSource(department.coverLandscape, destination: .assetDepartment))
                            .width(48.px)
                            .height(48.px)
                            .objectFit(.contain)
                            .custom("flex", "0 0 48px")
                            .custom("border", "1px solid rgba(66, 183, 245, 0.28)")
                            .custom("border-radius", "9px")
                            .custom("background", "rgba(3, 18, 32, 0.68)")

                        Div {
                            Div(department.name)
                                .class(.oneLineText)
                                .fontWeight(.bold)

                            UMinorTitle(
                                department.smallDescription.isEmpty
                                    ? "Sin descripción"
                                    : department.smallDescription
                            )
                            .class(.oneLineText)
                            .marginTop(2.px)
                        }
                        .custom("min-width", "0")
                        .custom("flex", "1 1 auto")

                        Span( self.$selectedDepartment.map{ ($0?.id == department.id) ? "●" : "›" })
                            .color(self.$selectedDepartment.map{ ($0?.id == department.id) ? .lightBlue : .gray })

                    }
                    .backgroundColor(
                        self.$selectedDepartment.map {
                            ($0?.id == department.id)
                                ? Color(r: 10, g: 78, b: 119, a: 0.55).important
                                : Color(r: 10, g: 22, b: 34, a: 0.6).important
                        }
                    )
                    .borderColor(
                        self.$selectedDepartment.map {
                            ($0?.id == department.id)
                                ? Color(r: 24, g: 135, b: 199).important
                                : Color(r: 66, g: 183, b: 245, a: 0.2).important
                        }
                    )
                    .custom("justify-content", "space-between")
                    .custom("align-items", "center")
                    .custom("gap", "8px")
                    .display(.flex)
                    .onClick {
                        self.loadDepartment(department)
                    }
            
                Div().height(7.px)
            }

        }
        .display(self.$departments.map{ $0.isEmpty ? .none : .block })
        .hidden(self.$departments.map{ $0.isEmpty })
        .custom("height", "calc(100% - 42px)")

    }
        .custom("height", "calc(100% - 42px)")
        .custom("align-content", "start")
        .custom("gap", "12px")

    private lazy var categoryList = Div{

        Div {
            UMinorTitle("Seleccione un departamento para consultar sus categorías.")
        }
        .height(100.percent)
        .hidden(self.$selectedDepartment.map{ $0 != nil })
        .display(self.$selectedDepartment.map{ ($0 != nil) ? .none : .block })

        Div {

            UMinorTitle("Cargando categorías…").hidden(self.$isLoading.map{ !$0 })

            Div {

                self.categoryButton(title: "Todos", category: nil)

                ForEach(self.$categories) { category in
                    self.categoryButton(title: category.name, category: category)
                }

            }
            .hidden(self.$isLoading)

        }
        .height(100.percent)
        .hidden(self.$selectedDepartment.map{ $0 == nil })
        .display(self.$selectedDepartment.map{ ($0 == nil) ? .none : .block })

    }
        .display(.flex)
        .custom("gap", "7px")
        .custom("flex-wrap", "wrap")

    private lazy var assetList = Div {
        emptyState(
            "Seleccione un departamento",
            "No se puede crear un activo sin departamento."
        )
        .custom("height", "calc(100% - 42px)")
        .display(.grid)
    }
        .custom("height", "calc(100% - 98px)")
        .custom("align-content", "start")
        .custom("gap", "8px")
        
    private lazy var addCategoryButton = USmallButton("+ Agregar categoría")
        .display(.none)
        .onClick {
            self.createCategory()
        }

    private lazy var addAssetButton: USmallButton = USmallButton("+ Crear activo")
        .display(.none)
        .onClick {
            self.createAsset()
        }

    @DOM override var body: DOM.Content {

        VPopUp(.semiFull) {

            VHeader("Control de Activos", icon: "commertial_assets_icon.png") {
                self.searchField
                self.searchButton
            } onClose: {
                self.remove()
            }

            VBodyGrid {
                
                // MARK: Dep view
                VGrid(.oneThird) {
                    VBox(.raised) {
                        Div {
                            UTitle("Departamentos")
                            USmallButton("+ Agregar")
                                .onClick {
                                    self.createDepartment()
                                }
                        }
                        .display(.flex)
                        .custom("align-items", "center")
                        .custom("justify-content", "space-between")
                        .custom("gap", "10px")

                        self.departmentList
                            .marginTop(12.px)
                    }
                    .custom("height", "calc(100% - 45px)")
                    // .height(100.percent)
                    .overflow(.auto)
                }
                .height(100.percent)
                .custom("min-height", "0")
                .custom("grid-template-rows", "minmax(0, 1fr)")
                .custom("align-content", "stretch")

                // MARK: Item view
                VGrid(.twoThirds) {
                    VBox {

                        Div {

                            Div {
                                
                                USubTitle(self.$selectedDepartment.map{
                                    guard let department = $0 else {
                                        return "Seleccione un departamento"
                                    }

                                    return department.name

                                })

                                UMinorTitle(self.$selectedDepartment.map{
                                    guard let department = $0 else {
                                        return "Los activos y categorías se muestran al entrar a un departamento."
                                    }

                                    return department.smallDescription ?? "Departamento de activos"

                                }).marginTop(3.px)
                                
                            }
                            .custom("min-width", "0")

                            USmallButton("Editar departamento")
                            .hidden(self.$selectedDepartment.map{ $0 == nil})
                            .display(self.$selectedDepartment.map{ ($0 == nil) ? .none : .block})
                            .onClick {
                                self.editSelectedDepartment()
                            }
                        }
                        .custom("justify-content", "space-between")
                        .custom("align-items", "center")
                        
                        .custom("gap", "12px")
                        .display(.flex)


                            

                        /*
                        TOOD: ADD 
                        Div {
                            UTitle("Categorías")
                            self.addCategoryButton
                        }
                        .display(.flex)
                        .custom("align-items", "center")
                        .custom("justify-content", "space-between")
                        .custom("gap", "10px")
                        .marginTop(18.px)

                        self.categoryList
                            .marginTop(9.px)
                        */

                        Div {
                            UTitle("Activos")
                            self.addAssetButton
                        }
                        .custom("justify-content", "space-between")
                        .custom("align-items", "center")
                        .custom("gap", "10px")
                        .marginTop(20.px)
                        .display(.flex)

                        self.assetList
                            .marginTop(9.px)
                            
                    }
                    .custom("height", "calc(100% - 45px)")
                    // .height(100.percent)
                    .overflow(.auto)
                }
                .height(100.percent)
                .custom("min-height", "0")
                .custom("grid-template-rows", "minmax(0, 1fr)")
                .custom("align-content", "stretch")
            }
            .height(100.percent)
            .custom("min-height", "0")
            .custom("grid-template-rows", "minmax(0, 1fr)")
            .custom("align-content", "stretch")
            .custom("align-items", "stretch")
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
    }

    override func didAddToDOM() {
        super.didAddToDOM()
        renderCategories()
        renderAssets()
    }

    override func didRemoveFromDOM() {
        searchRequestId = nil
        isSearching = false
        $searchTerm.removeAllListeners()
        $isSearching.removeAllListeners()
        super.didRemoveFromDOM()
    }

    private func searchAssetItem() {
        guard isInDOM, !isSearching else { return }

        let term = searchTerm.purgeSpaces
        guard !term.isEmpty else { return }

        let type = CustFolioSequenceTableType(rawValue: String(term.prefix(2)).lowercased())
        let isServiceCard = term.count > 7 && term.contains("-")
            && (type == .serviceCard || type == .qrCode)

        guard isServiceCard else {
            openAssetItem(.folio(term))
            return
        }

        let requestId = UUID()
        let sessionId = custCatchID
        searchRequestId = requestId
        isSearching = true

        API.custOrderV1.getWarrantyCard(id: .code(term)) { [weak self] response in
            guard let self, self.isInDOM, self.searchRequestId == requestId else { return }

            self.searchRequestId = nil
            self.isSearching = false
            guard custCatchID == sessionId else { return }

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

            guard payload.card.type == .asset else {
                showAlert(.alerta, "Esta tarjeta no es compatible. Solo se admiten tarjetas de activos.")
                return
            }

            guard let itemId = payload.card.orderId else {
                showError(.unexpectedResult, "Esta tarjeta no está activa o no tiene una unidad vinculada.")
                return
            }

            self.openAssetItem(.id(itemId))
        }
    }

    private func openAssetItem(_ itemId: HybridIdentifier) {
        searchTerm = ""
        let view = CustAssetsView.AssetItemView(itemId: itemId) { _ in

        }
        addToDom(view)
    }

    private func loadDepartment(_ department: CustAssetDeps) {
        guard selectedDepartment?.id != department.id else { return }

        selectedDepartment = department
        selectedCategory = nil
        categories = []
        assets = []
        
        addCategoryButton.display(.inlineBlock)
        addAssetButton.display(.inlineBlock)

        renderCategories(isLoading: true)
        renderAssets(isLoading: true)

        pendingDepartmentLoads = 2
        let loadToken = UUID()
        departmentLoadToken = loadToken
        loadingView.show()

        API.custAssetsV1.listCategories(depid: department.id) { response in
            defer {
                if self.departmentLoadToken == loadToken {
                    self.finishDepartmentLoad()
                }
            }

            guard self.selectedDepartment?.id == department.id else { return }

            guard let response else {
                showError(.comunicationError, .serverConextionError)
                self.renderCategories()
                return
            }

            guard response.status == .ok else {
                showError(.generalError, response.msg)
                self.renderCategories()
                return
            }

            guard let payload = response.data else {
                showError(.unexpectedResult, .unexpenctedMissingPayload)
                self.renderCategories()
                return
            }

            self.categories = payload.items
            self.renderCategories()
        }

        loadAssets(
            department: department,
            category: nil,
            tracksDepartmentLoad: true,
            departmentLoadToken: loadToken
        )
    }

    private func loadAssets(
        department: CustAssetDeps,
        category: CustAssetCats?,
        tracksDepartmentLoad: Bool = false,
        departmentLoadToken: UUID? = nil
    ) {
        if !tracksDepartmentLoad {
            loadingView.show()
            renderAssets(isLoading: true)
        }

        API.custAssetsV1.listAssets(
            assetDepartmentId: department.id,
            assetSeccionId: category?.id,
            relationId: viewType.relationId,
            status: nil
        ) { response in

            if tracksDepartmentLoad {
                if let departmentLoadToken,
                   self.departmentLoadToken == departmentLoadToken {
                    self.finishDepartmentLoad()
                }
            }

            guard self.selectedDepartment?.id == department.id,
                  self.selectedCategory?.id == category?.id else {
                return
            }

            if !tracksDepartmentLoad {
                loadingView.hide()
            }

            guard let response else {
                showError(.comunicationError, .serverConextionError)
                self.assets = []
                self.renderAssets()
                return
            }

            guard response.status == .ok else {
                showError(.generalError, response.msg)
                self.assets = []
                self.renderAssets()
                return
            }

            guard let payload = response.data else {
                showError(.unexpectedResult, .unexpenctedMissingPayload)
                self.assets = []
                self.renderAssets()
                return
            }

            self.assets = payload.items
            self.renderAssets()
        }
    }

    private func finishDepartmentLoad() {
        pendingDepartmentLoads = max(0, pendingDepartmentLoads - 1)
        if pendingDepartmentLoads == 0 {
            loadingView.hide()
        }
    }

    private func renderCategories(isLoading: Bool = false) {
        categoryList.innerHTML = ""

        if isLoading {
            categoryList.appendChild(UMinorTitle("Cargando categorías…"))
            return
        }

        categoryList.appendChild(categoryButton(title: "Todos", category: nil))

        categories.forEach { category in
            categoryList.appendChild(
                categoryButton(title: category.name, category: category)
            )
        }
    }

    private func categoryButton(
        title: String,
        category: CustAssetCats?
    ) -> Button {
        let isSelected = selectedCategory?.id == category?.id

        return USmallButton(title)
            .custom(
                "border-color",
                isSelected ? "var(--tc-beta-orange-hot)" : "rgba(66, 183, 245, 0.35)"
            )
            .custom(
                "background",
                isSelected ? "rgba(37, 44, 59, 0.96)" : "rgba(7, 25, 39, 0.72)"
            )
            .onClick {
                guard let department = self.selectedDepartment else { return }
                self.selectedCategory = category
                self.renderCategories()
                self.loadAssets(department: department, category: category)
            }
    }

    private func renderAssets(isLoading: Bool = false) {
        assetList.innerHTML = ""

        if isLoading {
            assetList.appendChild(UMinorTitle("Cargando activos…"))
            return
        }

        guard selectedDepartment != nil else {
            assetList.appendChild(
                emptyState(
                    "Seleccione un departamento",
                    "No se puede crear un activo sin departamento."
                )
                .custom("height", "calc(100% - 35px)")
            )
            return
        }

        guard !assets.isEmpty else {
            assetList.appendChild(
                emptyState(
                    "No hay activos",
                    selectedCategory == nil
                        ? "Este departamento todavía no contiene activos."
                        : "Esta categoría todavía no contiene activos."
                )
                .custom("height", "calc(100% - 35px)")
            )
            return
        }

        assets.forEach { asset in
            let row = VBox(.interactive) {
                Img()
                    .src(self.avatarSource(asset.avatar, destination: .asset))
                    .width(48.px)
                    .height(48.px)
                    .objectFit(.contain)
                    .custom("flex", "0 0 48px")
                    .custom("border", "1px solid rgba(66, 183, 245, 0.28)")
                    .custom("border-radius", "9px")
                    .custom("background", "rgba(3, 18, 32, 0.68)")

                Div {
                    USubTitle(asset.name)
                        .class(.oneLineText)

                    UMinorTitle(
                        [asset.brand, asset.model]
                            .filter { !$0.isEmpty }
                            .joined(separator: " · ")
                    )
                    .class(.oneLineText)
                    .marginTop(2.px)
                }
                .custom("min-width", "0")
                .custom("flex", "1 1 auto")

                Div {
                    Div(asset.assetType.description)
                        .fontSize(14.px)
                        .color(.lightBlue)

                    Div(asset.initialCost.formatMoney)
                        .fontWeight(.bold)
                        .color(.white)
                }
                .textAlign(.right)
                .custom("flex", "0 0 auto")
            }
            .custom("justify-content", "space-between")
            .custom("align-items", "center")
            .custom("gap", "12px")
            .display(.flex)
            .onClick {
                addToDom(
                    CustAssetsView.AssetView(
                        viewType: self.viewType,
                        assetId: asset.id,
                        sections: self.sections,
                        subSections: self.subSections,
                        onLoaded: { updated in
                            guard self.selectedDepartment?.id == updated.assetDepartmentId,
                                  self.selectedCategory?.id == updated.assetSeccionId else {
                                return
                            }

                            if let index = self.assets.firstIndex(where: { $0.id == updated.id }) {
                                self.assets[index] = updated
                            } else {
                                self.assets.append(updated)
                            }

                            self.renderAssets()
                        },
                        onSectionCreated: { section in
                            self.sections = self.upserting(section, into: self.sections)
                        },
                        onSubSectionCreated: { subSection in
                            self.subSections = self.upserting(subSection, into: self.subSections)
                        }
                    )
                )
            }

            assetList.appendChild(row)

            assetList.appendChild(Div().height(7.px))
        }
    }

    private func avatarSource(_ avatar: String?, destination: ImagePickerTo) -> String {
        let normalized = (avatar ?? "").purgeSpaces

        guard !normalized.isEmpty else {
            return "/skyline/media/tierraceroRoundLogoWhite.svg"
        }

        guard !normalized.hasPrefix("/") &&
                !normalized.hasPrefix("http://") &&
                !normalized.hasPrefix("https://") else {
            return normalized
        }

        return destination.url(
            url: custCatchUrl,
            pDir: pDir,
            isPreRegistration: false,
            accountType: custCatchAccountType
        ) + normalized
    }

    private func createDepartment() {
        addToDom(
            DepartmentEditor(
                relationType: viewType.relationType,
                relationId: viewType.relationId
            ) { department in
                self.departments.append(department)
                self.loadDepartment(department)
            }
        )
    }

    private func editSelectedDepartment() {
        guard let department = selectedDepartment else { return }

        addToDom(
            DepartmentEditor(
                relationType: viewType.relationType,
                relationId: viewType.relationId, 
                department: department
            ) { updated in
                self.departments = self.departments.map { $0.id == updated.id ? updated : $0 }
                self.selectedDepartment = updated
            }
        )
    }

    private func createCategory() {
        guard let department = selectedDepartment else {
            showError(.requiredField, "Seleccione un departamento")
            return
        }

        addToDom(
            CategoryEditor(department: department) { category in
                self.categories.append(category)
                self.selectedCategory = category
                self.renderCategories()
                self.loadAssets(department: department, category: category)
            }
        )
    }

    private func createAsset() {

        guard let department = selectedDepartment else {
            showError(.requiredField, "Seleccione un departamento antes de crear un activo")
            return
        }

        addToDom(
            CreateAssetView(
                viewType: viewType,
                department: department,
                category: selectedCategory
            ) { asset in

                guard self.selectedDepartment?.id == asset.assetDepartmentId,
                      self.selectedCategory?.id == asset.assetSeccionId else {
                    return
                }

                if let index = self.assets.firstIndex(where: { $0.id == asset.id }) {
                    self.assets[index] = asset
                } else {
                    self.assets.append(asset)
                }

                self.renderAssets()

                addToDom(CustAssetsView.AssetView(
                    viewType: self.viewType,
                    assetId: asset.id,
                    sections: self.sections,
                    subSections:  self.subSections,
                    onSectionCreated: { section in
                        self.sections = self.upserting(section, into: self.sections)
                    },
                    onSubSectionCreated: { subSection in
                        self.subSections = self.upserting(subSection, into: self.subSections)
                    }
                ))


            }
        )
    }

    private func upserting(
        _ section: CustCommercialAssetsSection,
        into values: [CustCommercialAssetsSection]
    ) -> [CustCommercialAssetsSection] {
        var result = values.filter { $0.id != section.id }
        result.append(section)
        return result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func upserting(
        _ subSection: CustCommercialAssetsSubSection,
        into values: [CustCommercialAssetsSubSection]
    ) -> [CustCommercialAssetsSubSection] {
        var result = values.filter { $0.id != subSection.id }
        result.append(subSection)
        return result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

}

extension CustAssetsView {
    typealias InitiateAssetItemViewType = CustAssetsComponents.InitiateAssetItemViewType
}

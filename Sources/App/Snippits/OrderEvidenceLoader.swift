import Foundation
import TCFundamentals
import TCFireSignal
import Web
import XMLHttpRequest

final class OrderEvidenceLoader: Div {

    nonisolated override class var name: String { "div" }

    let tag: CustGeneralFilesEvidenceTag

    let slot: ServiceFileEvidenceSlot
    
    private let destination: ImagePickerTo = .order
    
    private var order: [UUID] = []
    
    private var pending: [UUID: String] = [:]
    
    private var failures: [UUID: String] = [:]
    
    private var sources: [UUID: File] = [:]
    
    private var processingEvents: Set<UUID> = []
    
    private var processingChecks: [UUID: UUID] = [:]
    
    private var files: [UUID: MediaViewer.MediaFile] = [:]
    
    private var requests: [UUID: XMLHttpRequest] = [:]
    
    private var remoteCameraEvents: Set<UUID> = []
    
    private var finishedEvents: Set<UUID> = []
    
    private var avatarEventId: UUID?
    
    private var viewer: MediaViewer?

    @State private var avatar = "/skyline/media/tierraceroRoundLogoWhite.svg"
    
    @State private var imageCount = 0
    
    @State private var progress = ""
    
    @State private var failedCount = 0

    @State private var canClear = false
    
    var completedFiles: [MediaViewer.MediaFile] { order.compactMap { files[$0] } }
    
    var hasPendingUploads: Bool { !pending.isEmpty || !failures.isEmpty }

    init(
        tag: CustGeneralFilesEvidenceTag,
        slot: ServiceFileEvidenceSlot
    ) {
        self.tag = tag
        self.slot = slot
        super.init()
    }

    required init() {
        fatalError("init() has not been implemented")
    }

    private lazy var fileInput = InputFile()
        .accept(["image/png", "image/gif", "image/jpeg", "image/jpg", "image/webp"])
        .multiple(false)
        .display(.none)

    @DOM override var body: DOM.Content {
        self.fileInput
        Div {
            Div {
                Div(serviceFieldLabel(self.slot.name, self.slot.required))
                    .color(.lightBlueText)
                    .attribute("title", self.slot.name)
                    .custom("flex", "1 1 auto")
                    .custom("min-width", "0")
                    .custom("overflow", "hidden")
                    .custom("text-overflow", "ellipsis")
                    .custom("white-space", "nowrap")

                Img()
                    .src("/skyline/media/mobileCamara.png")
                    .class(.iconWhite)
                    .width(20.px).height(20.px)
                    .custom("flex-shrink", "0")
                    .attribute("title", "Cámara remota")
                    .cursor(.pointer)
                    .onClick { self.requestCamera() }

                Img()
                    .src("/skyline/media/cross.png")
                    .class(.iconWhite)
                    .width(20.px).height(20.px)
                    .custom("flex-shrink", "0")
                    .attribute("title", "Cancelar o retirar imagen")
                    .hidden(self.$canClear.map { !$0 })
                    .cursor(.pointer)
                    .onClick { self.clear() }
            }
            .custom("display", "flex")
            .custom("align-items", "center")
            .custom("gap", "4px")
            .width(100.percent)

            Div {
                Img()
                    .src(self.$avatar)
                    .width(100.percent)
                    .height(100.percent)
                    .custom("display", "block")
                    .custom("object-fit", "contain")
                    .attribute("title", "Seleccionar o reemplazar imagen")
                    .cursor(.pointer)
                    .onClick { self.fileInput.click() }
            }
            .width(100.percent)
            .custom("aspect-ratio", "4 / 3")
            .custom("overflow", "hidden")

            Div(self.$progress)
                .fontSize(12.px)
                .color(.white)
                .hidden(self.$progress.map { $0.isEmpty })
                .custom("overflow-wrap", "anywhere")
            Button("Reintentar")
                .hidden(self.$failedCount.map { $0 == 0 })
                .onClick {
                    if let file = self.sources.values.first {
                        self.upload(file)
                    } else {
                        self.requestCamera()
                    }
                }
        }
        .custom("box-sizing", "border-box")
        .custom("min-width", "0")
        .custom("height", "100%")
        .custom("padding", "6px")
        .custom("border", "1px solid rgba(75, 145, 185, 0.48)")
        .custom("border-radius", "9px")
        .custom("background-color", "rgba(22, 25, 30, 0.55)")
    }

    override func buildUI() {
        super.buildUI()

        custom("width", "33.333333%")
        float(.left)
        custom("box-sizing", "border-box")
        custom("min-width", "0")
        custom("padding", "3px")

        mediaListener = WebApp.current.wsevent.listen { [weak self] message in
            guard let self, self.isInDOM, !message.isEmpty else { return }
            self.receive(message)
        }
        
        fileInput.$files.listen { [weak self] files in
            guard let self, self.isInDOM else { return }
            if let file = files.first { self.upload(file) }
            #if arch(wasm32)
            self.fileInput.domElement.value = .string("")
            #endif
        }
    }

    private func requestCamera() {
        guard isInDOM else { return }
        clear()
        let id = UUID()
        _ = beginRemoteCapture(id)
        API.custAPIV1.requestMobileCamara(
            type: .orderFiles, subType: .orderEvidence(tag),
            connid: custCatchChatConnID, eventid: id, relatedid: nil,
            relatedfolio: "", multipleTakes: false, itemId: nil
        ) { [weak self] response in
            guard let self, self.isInDOM, self.contains(id) else { return }
            guard let response, response.status == .ok else {
                self.fail(eventId: id, message: response?.msg ?? "No se pudo solicitar la cámara.")
                return
            }
            self.setProgress("Esperando cámara…", eventId: id)
            self.checkUpload(id, attempt: 0)
        }
    }

    var onChange: (() -> Void)?
    private var mediaListener: StateListener?
    private let ws = WS()

    private func receive(_ message: String) {
        let (event, _) = ws.recive(message)
        switch event {
        case .asyncFileUpload:
            guard let p = ws.asyncFileUpload(message), contains(p.eventid), p.to == .order, p.toId == nil else { return }
            complete(eventId: p.eventid, type: p.type, file: p.fileName, avatar: p.avatar, url: p.url)
        case .asyncFileUpdate:
            guard let p = ws.asyncFileUpdate(message) else { return }
            setProgress(p.message, eventId: p.eventId)
        case .requestMobileCamaraComplete:
            guard let p = ws.requestMobileCamaraComplete(message), p.to == .order,
                  remoteCameraEvents.contains(p.eventid) else { return }
            complete(eventId: p.eventid, type: p.type, file: p.file, avatar: p.avatar, url: p.url)
        case .requestMobileCamaraInitiate:
            guard let id = ws.requestMobileCamaraInitiate(message)?.eventid, remoteCameraEvents.contains(id) else { return }
            setProgress("Cámara abierta…", eventId: id)
        case .requestMobileCamaraSelected:
            guard let id = ws.requestMobileCamaraSelected(message)?.eventid, remoteCameraEvents.contains(id) else { return }
            setProgress("Imagen seleccionada…", eventId: id)
        case .requestMobileCamaraProgress:
            guard let p = ws.requestMobileCamaraProgress(message), remoteCameraEvents.contains(p.eventid) else { return }
            setProgress("\(p.percent)%", eventId: p.eventid)
        case .requestMobileCamaraFail:
            guard let p = ws.requestMobileCamaraFail(message), remoteCameraEvents.contains(p.eventid) else { return }
            fail(eventId: p.eventid, message: p.error)
        case .requestMobileCamaraCancel:
            guard let p = ws.requestMobileCamaraCancel(message), remoteCameraEvents.contains(p.eventid) else { return }
            fail(eventId: p.eventid)
        default:
            break
        }
    }

    private func clear() {
        stopUploads()
        files.removeAll()
        order.removeAll()
        finishedEvents.removeAll()
        avatarEventId = nil
        avatar = "/skyline/media/tierraceroRoundLogoWhite.svg"
        refresh()
    }

    func contains(_ eventId: UUID) -> Bool { pending[eventId] != nil }

    func owns(_ eventId: UUID) -> Bool {
        contains(eventId) || failures[eventId] != nil || files[eventId] != nil || finishedEvents.contains(eventId)
    }

    func beginRemoteCapture(_ eventId: UUID) -> Bool {
        guard isInDOM, !finishedEvents.contains(eventId) else { return false }
        if contains(eventId) { return remoteCameraEvents.contains(eventId) }
        remoteCameraEvents.insert(eventId)
        begin(eventId, message: "0%")
        return true
    }

    private func begin(_ eventId: UUID, message: String) {
        if !order.contains(eventId) { order.append(eventId) }
        pending[eventId] = message
        refresh()
    }

    func setProgress(_ message: String, eventId: UUID) {
        guard isInDOM, contains(eventId) else { return }
        pending[eventId] = message
        refresh()
    }

    func complete(eventId: UUID, type: FileTypes, file: String, avatar: String, url: String) {
        guard isInDOM, contains(eventId) else { return }
        guard type == .image, !file.isEmpty, !url.isEmpty else {
            fail(eventId: eventId, message: "Adjunte únicamente imágenes válidas.")
            return
        }
        // HTTP and WebSocket completion can describe the same upload.
        if !files.values.contains(where: { $0.file == file && $0.url == url }) {
            files[eventId] = .init(fileId: nil, file: file, avatar: avatar, type: .image, url: url)
            if avatarEventId == nil { avatarEventId = eventId }
        } else {
            order.removeAll { $0 == eventId }
        }
        sources[eventId] = nil
        failures[eventId] = nil
        processingEvents.remove(eventId)
        processingChecks[eventId] = nil
        finishedEvents.insert(eventId)
        pending.removeValue(forKey: eventId)
        requests.removeValue(forKey: eventId)
        refresh()
    }

    func fail(eventId: UUID, message: String? = nil) {
        guard contains(eventId) else { return }
        pending.removeValue(forKey: eventId)
        processingChecks[eventId] = nil
        failures[eventId] = message ?? "Carga cancelada."
        let request = requests.removeValue(forKey: eventId)
        request?.abort()
        refresh()
        if isInDOM, let message {
            showError(.generalError, message)
        }
    }

    private func refresh() {
        onChange?()
        let completed = completedFiles
        imageCount = completed.count
        if let first = avatarEventId.flatMap({ files[$0] }) {
            let original = first.avatar.isEmpty ? first.file : first.avatar
            let path = original as NSString
            let directory = path.deletingLastPathComponent
            let name = path.lastPathComponent.hasPrefix("thump_") ? original :
                (directory.isEmpty ? "" : directory + "/") + "thump_" + path.lastPathComponent
            avatar = name.hasPrefix("http") || name.hasPrefix("/") ? name : (first.url ?? "") + name
        }
        failedCount = failures.count
        canClear = !pending.isEmpty || !failures.isEmpty || !completed.isEmpty
        progress = completed.isEmpty ? order.compactMap { pending[$0] ?? failures[$0] }.joined(separator: " · ") : "Completada"
    }

    private func upload(_ file: File, at position: Int? = nil) {
        guard isInDOM else { return }
        clear()
        guard file.type.hasPrefix("image/") else {
            showError(.generalError, "Adjunte únicamente imágenes.")
            return
        }
        guard file.size <= 30 * 1_000_000 else {
            showError(.generalError, "No se pueden subir imágenes de más de 30 MB.")
            return
        }
        let eventId = UUID()
        sources[eventId] = file
        if let position { order.insert(eventId, at: min(position, order.count)) }
        let xhr = XMLHttpRequest()
        begin(eventId, message: "0%")
        requests[eventId] = xhr

        xhr.onError { [weak self] _ in
            self?.fail(eventId: eventId, message: "No se pudo cargar la imagen.")
        }
        xhr.onTimeout { [weak self] in self?.fail(eventId: eventId, message: "La imagen tardó demasiado en subir.") }
        xhr.onAbort { [weak self] in self?.fail(eventId: eventId) }
        xhr.onLoadEnd { [weak self, weak xhr] in
            guard let self, let xhr, self.isInDOM, self.contains(eventId) else { return }
            guard (200...299).contains(xhr.status), let data = xhr.responseText?.data(using: .utf8),
                  let response = try? decodeAPIResponse(APIResponseGeneric<CustComponents.UploadManagerResponse>.self, from: data) else {
                self.fail(eventId: eventId, message: "No se pudo leer la respuesta de la carga.")
                return
            }
            guard response.status == .ok, let result = response.data else {
                self.fail(eventId: eventId, message: response.msg)
                return
            }
            switch result {
            case .processing:
                self.processingEvents.insert(eventId)
                self.setProgress("Procesando…", eventId: eventId)
                self.checkUpload(eventId, attempt: 0)
            case .processed(let payload):
                guard payload.eventid == eventId, payload.to == self.destination, payload.toId == nil else {
                    self.fail(eventId: eventId, message: "La imagen recibida no corresponde a esta carga.")
                    return
                }
                self.complete(eventId: eventId, type: payload.type, file: payload.fileName, avatar: payload.avatar, url: payload.url)
            }
        }
        xhr.upload.addEventListener("progress", options: EventListenerAddOptions(
            capture: false, once: false, passive: false, mozSystemGroup: false
        )) { [weak self] event in
            let progress = ProgressEvent(event.jsEvent)
            guard progress.total > 0 else { return }
            let percent = Int(Double(progress.loaded) / Double(progress.total) * 100)
            self?.setProgress("\(percent)%", eventId: eventId)
        }

        let data = FormData()
        let name = safeFileName(name: file.name, to: destination, folio: eventId.uuidString)
        data.append("file", file, filename: name)
        data.append("eventid", eventId.uuidString)
        data.append("to", destination.rawValue)
        data.append("fileName", name)
        data.append("connid", custCatchChatConnID)
        data.append("remoteCamera", false.description)
        do {
            let subType = APNSNotificationSubType.orderEvidence(tag)
            data.append("subType", String(decoding: try JSONEncoder().encode(subType), as: UTF8.self))
        } catch {
            fail(eventId: eventId, message: "No se pudo preparar la evidencia.")
            return
        }
        xhr.open(method: "POST", url: "https://api.tierracero.co/cust/v1/uploadManager")
        xhr.jsValue.timeout = 300_000.jsValue
        xhr.setRequestHeader("Accept", "application/json")
        xhr.setRequestHeader("WSId", custCatchChatConnID)
        guard let header = try? JSONEncoder().encode(APIHeader(
            AppID: thisAppID, AppToken: thisAppToken, url: custCatchUrl,
            user: custCatchUser, mid: custCatchMid, key: custCatchKey,
            token: custCatchToken, tcon: .web,
            applicationType: custCatchAccountType.sessionType
        )) else {
            fail(eventId: eventId, message: "No se pudo preparar la carga.")
            return
        }
        xhr.setRequestHeader("Authorization", header.base64EncodedString())
        xhr.send(data)
    }

    private func checkUpload(_ eventId: UUID, attempt: Int, generation: UUID? = nil) {
        let checkID = generation ?? UUID()
        processingChecks[eventId] = checkID
        Dispatch.asyncAfter(7) { [weak self] in
            guard let self, self.isInDOM, self.contains(eventId), self.processingChecks[eventId] == checkID else { return }
            API.custAPIV1.asyncCheckUploadStatus(type: .upload, eventid: eventId) { [weak self] response in
                guard let self, self.isInDOM, self.contains(eventId), self.processingChecks[eventId] == checkID else { return }
                guard let response, response.status == .ok, let payload = response.data else {
                    if self.remoteCameraEvents.contains(eventId), attempt < 45 {
                        self.checkUpload(eventId, attempt: attempt + 1, generation: checkID)
                        return
                    }
                    self.fail(eventId: eventId, message: "No se pudo verificar la carga de la imagen.")
                    return
                }
                switch payload.status {
                case .done:
                    guard let file = payload.image, !file.isEmpty else {
                        self.fail(eventId: eventId, message: "No se recibió la imagen procesada.")
                        return
                    }
                    let url = self.destination.url(url: custCatchUrl, pDir: pDir, isPreRegistration: true, accountType: custCatchAccountType)
                    self.complete(eventId: eventId, type: .image, file: file, avatar: "thump_" + file, url: url)
                case .active, .processed:
                    if attempt < 20 {
                        self.checkUpload(eventId, attempt: attempt + 1, generation: checkID)
                    } else {
                        self.fail(eventId: eventId, message: "La carga de la imagen tardó demasiado. Intente nuevamente.")
                    }
                case .error:
                    self.processingEvents.remove(eventId)
                    self.fail(eventId: eventId, message: "Falló la carga de la imagen.")
                }
            }
        }
    }

    private func openViewer() {
        let files = completedFiles
        guard !files.isEmpty, viewer == nil else { return }
        let view = MediaViewer(relid: nil, type: .content, url: "", files: files, currentView: 0, allowsMediaActions: false)
        viewer = view
        view.onDidRemoveFromDOM { [weak self] in self?.viewer = nil }
        addToDom(view, presentation: .interactive)
    }

    func stopUploads() {
        sources.removeAll()
        failures.removeAll()
        processingEvents.removeAll()
        processingChecks.removeAll()
        pending.removeAll()
        remoteCameraEvents.removeAll()
        let active = Array(requests.values)
        requests.removeAll()
        active.forEach { $0.abort() }
        viewer?.remove()
        viewer = nil
    }

    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        stopUploads()
        mediaListener?.cancel()
        mediaListener = nil
        fileInput.$files.removeAllListeners()
        $avatar.removeAllListeners()
        $imageCount.removeAllListeners()
        $progress.removeAllListeners()
        $failedCount.removeAllListeners()
        $canClear.removeAllListeners()
    }
}
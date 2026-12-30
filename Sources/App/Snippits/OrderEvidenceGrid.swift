import Foundation
import TCFundamentals
import TCFireSignal
import Web

final class OrderEvidenceGrid: Div {
    nonisolated override class var name: String { "div" }

    private struct Slot: Hashable {
        let id = UUID()
        let tag: CustGeneralFilesEvidenceTag
        let config: ServiceFileEvidenceSlot

        static func == (lhs: Slot, rhs: Slot) -> Bool { lhs.id == rhs.id }
        func hash(into hasher: inout Hasher) { hasher.combine(id) }
    }

    @State private var slots: [Slot] = []
    private var loaders: [UUID: OrderEvidenceLoader] = [:]

    @State var submissionBlocked = false

    func configure(_ tags: ConfigServiceTags) {
        loaders.values.forEach { $0.stopUploads() }
        loaders.removeAll()
        let entries: [(CustGeneralFilesEvidenceTag, ServiceFileEvidenceSlot)] = [
            (.fileEvidenceIn1, tags.fileEvidenceIn1), (.fileEvidenceIn2, tags.fileEvidenceIn2),
            (.fileEvidenceIn3, tags.fileEvidenceIn3), (.fileEvidenceIn4, tags.fileEvidenceIn4),
            (.fileEvidenceIn5, tags.fileEvidenceIn5), (.fileEvidenceIn6, tags.fileEvidenceIn6),
            (.fileEvidenceIn7, tags.fileEvidenceIn7), (.fileEvidenceIn8, tags.fileEvidenceIn8),
            (.fileEvidenceIn9, tags.fileEvidenceIn9), (.fileEvidenceIn10, tags.fileEvidenceIn10)
        ]
        slots = entries.filter { $0.1.enabled }.map { Slot(tag: $0.0, config: $0.1) }
        submissionBlocked = missingRequired
    }

    var hasPendingUploads: Bool { loaders.values.contains { $0.hasPendingUploads } }
    var missingRequired: Bool {
        slots.contains { $0.config.required && (loaders[$0.id]?.completedFiles.isEmpty ?? true) }
    }
    var evidenceFiles: [CustOrderComponents.OrderEvidenceFile] {
        slots.compactMap { slot in
            guard let file = loaders[slot.id]?.completedFiles.first else { return nil }
            return .init(tag: slot.tag, filename: file.file)
        }
    }

    @DOM override var body: DOM.Content {
        Div {
            H3("Evidencia de ingreso").color(.lightBlueText)
            Div {
                ForEach(self.$slots) { slot in
                    self.makeLoader(slot)
                }
            } 
            .custom("display", "grid")
            .custom("grid-template-columns", "repeat(3, minmax(0, 1fr))")
            .custom("gap", "6px")
        }
        .hidden(self.$slots.map { $0.isEmpty })
    }

    private func makeLoader(_ slot: Slot) -> OrderEvidenceLoader {
        let loader = OrderEvidenceLoader(tag: slot.tag, slot: slot.config)
        loader.onChange = { [weak self] in
            guard let self else { return }
            self.submissionBlocked = self.hasPendingUploads || self.missingRequired
        }
        loaders[slot.id] = loader
        return loader
    }

    override func didRemoveFromDOM() {
        super.didRemoveFromDOM()
        loaders.values.forEach { $0.stopUploads() }
        loaders.removeAll()
        $slots.removeAllListeners()
    }
}

import Foundation
import TCFundamentals
import Web

final class ServiceSelectorEditor: Div {
    nonisolated override class var name: String { "div" }
    let number: Int
    private let reserved: Bool
    @State var isRequired: Bool
    @State var enabled: Bool
    @State var titleText: String
    @State var firstLabel: String
    @State var secondLabel: String
    @State var thirdLabel: String

    @State var value1Text: String
    @State var value2Text: String
    @State var value3Text: String
    init(_ number: Int, _ settings: ServiceTagSelector) {
        self.number = number
        self.reserved = settings.reserved
        self.isRequired = settings.required
        self.enabled = settings.isEnabled
        self.titleText = settings.name
        self.firstLabel = settings.value1
        self.secondLabel = settings.value2
        self.thirdLabel = settings.value3
        self.value1Text = settings.value1Text
        self.value2Text = settings.value2Text
        self.value3Text = settings.value3Text
        super.init()
    }

    required init() { fatalError("Use init(_:_:)" ) }

    var settings: ServiceTagSelector {
        ServiceTagSelector(
            isEnabled: enabled, reserved: reserved, name: titleText,
            value1: firstLabel, value2: secondLabel, value3: thirdLabel,
            required: isRequired, value1Text: value1Text, value2Text: value2Text, value3Text: value3Text
        )
    }

    func validateSettings() -> Bool {
        if !enabled { return true }
        let labels = [firstLabel, secondLabel, thirdLabel].map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        guard !titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !labels.contains(""), Set(labels).count == 3 else {
            showError(.invalidFormat, "Selector \(number): indique un nombre y tres opciones distintas.")
            return false
        }
        return true
    }

    @DOM override var body: DOM.Content {
        Div {
            
            Div{
                InputCheckbox().toggle(self.$enabled).float(.right)
                
                H3("Selector \(self.number)")
            }

            Div().clear(.both).height(7.px)

            Div {
                Label("Obligatorio")
                InputCheckbox().toggle(self.$isRequired).float(.right)
                Div().clear(.both).height(7.px)
            }.hidden(self.$enabled.map { !$0 })

            Div {

                // MARK: Name
                Div {
                    
                    Div {
                        Label("Nombre")
                        .color(self.$enabled.map{ !$0 ? .darkGray : .white })
                    }
                    .width(30.percent)
                    .float(.left)

                    Div {
                        InputText(self.$titleText)
                        .class(.textFiledBlackDark)
                        .placeholder("Nombre")
                        .width(95.percent)
                        .disabled(self.$enabled.map{ !$0 })
                    }
                    .width(70.percent)
                    .float(.left)

                    Div().clear(.both)
                }
                
                Div().clear(.both).height(7.px)

                // MARK: Tag1
                Div {
                    
                    Div {
                        Label("Opción 1")
                        .color(self.$enabled.map{ !$0 ? .darkGray : .white })
                    }
                    .width(30.percent)
                    .float(.left)

                    Div {
                        InputText(self.$firstLabel)
                        .class(.textFiledBlackDark)
                        .placeholder("Opcion 1")
                        .width(95.percent)
                        .disabled(self.$enabled.map{ !$0 })
                    }
                    .width(70.percent)
                    .float(.left)

                    Div().clear(.both).height(4.px)
                    Label("Respuesta 1").width(30.percent).float(.left)
                    InputText(self.$value1Text)
                        .class(.textFiledBlackDark)
                        .placeholder("Texto de respuesta (opcional)")
                        .width(66.percent)
                        .disabled(self.$enabled.map { !$0 })
                        .float(.left)
                    Div().clear(.both)
                }

                Div().clear(.both).height(7.px)

                // MARK: Tag2
                Div {
                    
                    Div {
                        Label("Opción 2")
                        .color(self.$enabled.map{ !$0 ? .darkGray : .white })
                    }
                    .width(30.percent)
                    .float(.left)

                    Div {
                        InputText(self.$secondLabel)
                        .class(.textFiledBlackDark)
                        .placeholder("Opcion 2")
                        .width(95.percent)
                        .disabled(self.$enabled.map{ !$0 })
                    }
                    .width(70.percent)
                    .float(.left)

                    Div().clear(.both).height(4.px)
                    Label("Respuesta 2").width(30.percent).float(.left)
                    InputText(self.$value2Text)
                        .class(.textFiledBlackDark)
                        .placeholder("Texto de respuesta (opcional)")
                        .width(66.percent)
                        .disabled(self.$enabled.map { !$0 })
                        .float(.left)
                    Div().clear(.both)
                }

                Div().clear(.both).height(7.px)

                // MARK: Tag3
                Div {
                    
                    Div {
                        Label("Opción 3")
                        .color(self.$enabled.map{ !$0 ? .darkGray : .white })
                    }
                    .width(30.percent)
                    .float(.left)

                    Div {
                        InputText(self.$thirdLabel)
                        .class(.textFiledBlackDark)
                        .placeholder("Opcion 3")
                        .width(95.percent)
                        .disabled(self.$enabled.map{ !$0 })
                    }
                    .width(70.percent)
                    .float(.left)

                    Div().clear(.both).height(4.px)
                    Label("Respuesta 3").width(30.percent).float(.left)
                    InputText(self.$value3Text)
                        .class(.textFiledBlackDark)
                        .placeholder("Texto de respuesta (opcional)")
                        .width(66.percent)
                        .disabled(self.$enabled.map { !$0 })
                        .float(.left)
                    Div().clear(.both)
                }

            }
        }.marginTop(12.px)
    }
}

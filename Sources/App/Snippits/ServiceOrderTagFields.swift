import TCFundamentals
import Web

func extraServiceText(_ name: String, _ hint: String, _ value: State<String>, required: Bool = false, editing: State<Bool>? = nil) -> Div {
    let input = InputText(value).placeholder(hint).class(.textFiledBlackDark).width(95.percent)
    if let editing {
        input.disabled(editing.map { !$0 })
    }
    return Div {
        Label(serviceFieldLabel(name, required)).color(required ? .goldenRod : .white)
        input
    }.marginTop(4.px)
}

func serviceChoiceField(_ settings: ServiceTagSelector, _ value: State<String>, editing: State<Bool>? = nil) -> Div {
    Div {
        Label(serviceFieldLabel(settings.name, settings.required)).color(settings.required ? .goldenRod : .white)
        Div {
            serviceChoiceButton(settings.value1, key: "value1", value: value, editing: editing)
            serviceChoiceButton(settings.value2, key: "value2", value: value, editing: editing)
            serviceChoiceButton(settings.value3, key: "value3", value: value, editing: editing)
        }
        .attribute("role", "group")
        .attribute("aria-label", settings.name)
        .display(.grid)
        .custom("grid-template-columns", "repeat(3, minmax(0, 1fr))")
        .custom("gap", "3px")
        .custom("padding", "3px")
        .custom("border", "1px solid #38617a")
        .custom("border-radius", "999px")
        .backgroundColor(.init(r: 6, g: 28, b: 45))
        .marginTop(4.px)
    }
    //.custom("grid-column", "1 / -1")
    .hidden(!settings.isEnabled)
    .marginTop(4.px)
}

private func serviceChoiceButton(_ text: String, key: String, value: State<String>, editing: State<Bool>?) -> Button {
    let button = Button(text)
        .attribute("type", "button")
        .attribute("aria-pressed", value.wrappedValue == key, .trueFalse)
        .custom("border", "none")
        .custom("border-radius", "999px")
        .custom("min-height", "34px")
        .custom("padding", "6px 4px")
        .custom("white-space", "normal")
        .custom("overflow-wrap", "anywhere")
        .custom("font-weight", "300")
        .fontSize(12.px)
        .backgroundColor(value.map { $0 == key ? .white : .transparent })
        .color(value.map { $0 == key ? .init(r: 6, g: 28, b: 45) : .white })
        .cursor(.pointer)
        .onClick {
            value.wrappedValue = value.wrappedValue == key ? "" : key
        }
    value.listen { [weak button] selected in
        button?.attribute("aria-pressed", selected == key, .trueFalse)
    }
    if let editing {
        button.disabled(editing.map { !$0 })
    }
    return button
}

func serviceFieldLabel(_ name: String, _ required: Bool) -> String {
    required ? name + " *" : name
}

func serviceTagsForEquipment(_ key: String) -> ConfigServiceTags {
    guard !key.isEmpty, let settings = CatchControler.shared.serviceOrderSettings,
          settings.systemCategories != .classic,
          let record = settings.subcategoryConfigs[key], record.active else { return configServiceTags }
    return record.tags
}

func validateServiceEquipment(_ item: EquipmentObject) -> Bool {
    if item.type == .equipment, let field = serviceTagsForEquipment(item.systemSubcategory).missingRequiredField(in: item) {
        showError(.requiredField, .requierdValid(field))
        return false
    }
    return true
}

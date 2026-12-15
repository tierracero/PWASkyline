//
//  UButtons.swift
//

import Foundation
import JavaScriptKit
import Web

public final class USmallButton: Button {

    public nonisolated override class var name: String { "button" }

    public required init() {
        super.init()
        self.class(Class(TCTripBetaClass.uiButton))
        self.class(Class(TCTripBetaClass.uiSmallButton))
    }

    /// Sets the leading icon, replacing a previously assigned image.
    @discardableResult
    public func icon(_ image: Img) -> Self {
        setUButtonIcon(image, on: self)
        return self
    }
}

public final class ULargeButton: Button {

    public nonisolated override class var name: String { "button" }

    public required init() {
        super.init()
        self.class(Class(TCTripBetaClass.uiButton))
        self.class(Class(TCTripBetaClass.uiLargeButton))
    }

    /// Sets the leading icon, replacing a previously assigned image.
    @discardableResult
    public func icon(_ image: Img) -> Self {
        setUButtonIcon(image, on: self)
        return self
    }
}

@MainActor
fileprivate func setUButtonIcon(_ image: Img, on button: Button) {
    let iconClass = "tc-u-button-icon"
    for child in button.properties.subElements where child.properties._classes.contains(iconClass) {
        child.remove()
    }

    #if arch(wasm32)
    // Web updates a button's first text node for state-bound titles. Keep that
    // node ahead of the image, including when the initial title is empty.
    let firstChild: JSValue = button.domElement.firstChild
    if firstChild.isNull || firstChild.isUndefined || firstChild.nodeType.number != 3 {
        let document: JSValue = button.domElement.ownerDocument
        if let title = document.createTextNode.function?.callAsFunction(optionalThis: document.object, "") {
            button.domElement.insertBefore.function?.callAsFunction(
                optionalThis: button.domElement.object,
                title,
                firstChild.isUndefined ? JSValue.null : firstChild
            )
        }
    }
    let height = image.domElement.style.height.string ?? ""
    #else
    let height = image.properties.styles["height"] ?? ""
    #endif

    if height.isEmpty {
        image.custom("height", "1em")
    }
    image
        .class(Class(iconClass))
        .custom("order", "-1")
        .custom("flex-shrink", "0")
        .custom("margin-right", "0.45em")

    button
        .custom("display", "inline-flex")
        .custom("align-items", "center")
        .custom("justify-content", "center")
    button.appendChild(image)
}

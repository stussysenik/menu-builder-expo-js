//
//  CoreBridges.swift
//  MenuBuilder
//
//  Thin adapters from MenuCore's UI-free value types into SwiftUI. The model
//  stays platform-agnostic; the mapping lives here, in the view layer.
//

import SwiftUI
import MenuCore

extension Color {
    init(_ color: RGBAColor) {
        self.init(.sRGB, red: color.r, green: color.g, blue: color.b, opacity: color.a)
    }
}

extension FontWeight {
    var swiftUI: Font.Weight {
        switch self {
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        }
    }
}

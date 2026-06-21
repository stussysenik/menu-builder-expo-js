//
//  ContentView.swift
//  MenuBuilder
//
//  App root: owns the document state and hosts the canvas. Light-theme-first.
//  The editor controller (drag/snap/haptics) will be injected here as a Controller.
//

import SwiftUI
import MenuCore

struct ContentView: View {
    @State private var document = MenuDocument.sampleLunch()

    var body: some View {
        CanvasView(document: document)
            .preferredColorScheme(.light)
            .ignoresSafeArea()
    }
}

#Preview("App") {
    ContentView()
}

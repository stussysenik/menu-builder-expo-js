//
//  ContentView.swift
//  MenuBuilder
//
//  App root. Owns the single AppState store and routes between the chooser
//  and the active editor mode. No layout logic lives here — pure routing.
//  The asymmetric transition gives the chooser a "lift off" feel on commit.
//

import SwiftUI

struct ContentView: View {
    @State private var state = AppState()

    var body: some View {
        Group {
            if state.isChooserVisible {
                ModeChooserView(state: state)
                    .transition(.asymmetric(
                        insertion: .opacity,
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
            } else {
                NavigationStack {
                    switch state.editMode {
                    case .realView:
                        CanvasShell(state: state)
                    case .abstraction:
                        AbstractionView(state: state)
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .bottom).combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
        .animation(.spring(duration: 0.5, bounce: 0.08), value: state.isChooserVisible)
        .preferredColorScheme(.light)
        .ignoresSafeArea()
    }
}

#Preview("App") {
    ContentView()
}

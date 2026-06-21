//
//  CanvasView.swift
//  MenuBuilder
//
//  Renders a MenuDocument as a scaled paper sheet on the light app surface.
//  Pure projection: positions come from each node's frame in MenuCore — no
//  layout math lives here. This is the seam the editor (drag/snap/haptics)
//  plugs into next.
//

import SwiftUI
import MenuCore

struct CanvasView: View {
    let document: MenuDocument

    var body: some View {
        GeometryReader { proxy in
            let canvas = document.canvas.size
            let scale = min(proxy.size.width / canvas.width,
                            proxy.size.height / canvas.height) * 0.9
            paper(canvasSize: canvas)
                .frame(width: canvas.width, height: canvas.height, alignment: .topLeading)
                .scaleEffect(scale)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .background(Palette.surface)
    }

    private func paper(canvasSize: Size) -> some View {
        ZStack(alignment: .topLeading) {
            Color(document.canvas.background)
            ForEach(document.nodes) { node in
                NodeView(node: node)
                    .frame(width: node.frame.size.width,
                           height: node.frame.size.height,
                           alignment: .topLeading)
                    .offset(x: node.frame.origin.x, y: node.frame.origin.y)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md)
                .strokeBorder(Palette.hairline, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.12), radius: 24, x: 0, y: 12)
    }
}

#Preview("Lunch menu", traits: .landscapeLeft) {
    CanvasView(document: .sampleLunch())
        .preferredColorScheme(.light)
}

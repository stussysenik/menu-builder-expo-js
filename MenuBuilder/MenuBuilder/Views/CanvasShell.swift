//
//  CanvasShell.swift
//  MenuBuilder
//
//  Full-screen WYSIWYG editing environment.
//  Layout: tool rail (left) | canvas area (center) | properties (right, toggle).
//  The canvas background uses a SwiftUI Canvas + drawingGroup() for Metal-
//  accelerated compositing — no GPU shader files required, just fast quads.
//  Works from iPhone SE (375 pt) to 6K display: no hardcoded geometry.
//

import SwiftUI
import MenuCore

struct CanvasShell: View {
    @Bindable var state: AppState
    @State private var showProperties = false

    var body: some View {
        HStack(spacing: 0) {
            toolRail
            canvasArea
            if showProperties {
                Divider()
                propertiesPanel
            }
        }
        .background(Palette.surface)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { shellToolbar }
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: – tool rail

    private var toolRail: some View {
        VStack(spacing: Space.xs) {
            ForEach(EditorTool.allCases, id: \.self) { tool in
                ToolPill(tool: tool, isActive: state.activeTool == tool) {
                    state.activeTool = tool
                }
            }
            Spacer()
            gridToggleButton
        }
        .padding(.vertical, Space.lg)
        .padding(.horizontal, Space.sm)
        .frame(width: 52)
        .background(Palette.canvas)
        .overlay(alignment: .trailing) { Divider() }
    }

    private var gridToggleButton: some View {
        Button {
            state.showGrid.toggle()
        } label: {
            Image(systemName: state.showGrid ? "grid" : "circle.grid.3x3")
                .font(.system(size: 15))
                .foregroundStyle(state.showGrid ? Palette.accent : Palette.inkSecondary)
                .frame(width: 36, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .fill(state.showGrid ? Palette.accent.opacity(0.1) : .clear)
                )
        }
        .buttonStyle(.plain)
        .padding(.bottom, Space.sm)
        .animation(.spring(duration: 0.2, bounce: 0.1), value: state.showGrid)
    }

    // MARK: – canvas area

    private var canvasArea: some View {
        ZStack {
            // Metal-composited dot grid on the app surface — pure SwiftUI Canvas,
            // drawingGroup() converts it to a single Metal-backed texture.
            if state.showGrid {
                SurfaceGrid()
                    .allowsHitTesting(false)
            }
            CanvasView(document: state.document)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomLeading) { statusBar }
    }

    // MARK: – status bar

    private var statusBar: some View {
        HStack(spacing: Space.md) {
            Text("\(Int(state.zoom * 100))%")
                .font(.system(size: 11, weight: .medium).monospacedDigit())

            Rectangle()
                .fill(Palette.hairline)
                .frame(width: 1, height: 12)

            Text(state.canvasFormat.label)
                .font(.system(size: 11, weight: .semibold))
            Text(state.canvasFormat.sublabel)
                .font(.system(size: 11))
        }
        .foregroundStyle(Palette.inkSecondary)
        .padding(.horizontal, Space.md)
        .padding(.vertical, 6)
        .background(.regularMaterial, in: Capsule())
        .padding(Space.md)
    }

    // MARK: – properties panel

    private var propertiesPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Properties")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Palette.inkSecondary)
                .textCase(.uppercase)
                .tracking(1.0)
                .padding(.horizontal, Space.lg)
                .padding(.top, Space.lg)
                .padding(.bottom, Space.sm)

            Divider()

            Group {
                if state.selectedNodeID == nil {
                    Text("Select a node to inspect")
                        .font(.system(size: 13))
                        .foregroundStyle(Palette.inkSecondary)
                        .padding(Space.lg)
                } else {
                    // Inspector rows live here in the next slice.
                    EmptyView()
                }
            }

            Spacer()
        }
        .frame(width: 248)
        .background(Palette.canvas)
    }

    // MARK: – toolbar

    @ToolbarContentBuilder
    private var shellToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                state.isChooserVisible = true
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(Palette.ink)
            }
        }

        ToolbarItem(placement: .principal) {
            HStack(spacing: Space.xs) {
                Text(state.document.title)
                    .font(.system(.headline, design: .serif))
                    .foregroundStyle(Palette.ink)
                Text("·")
                    .foregroundStyle(Palette.hairline)
                Text(state.canvasFormat.label)
                    .font(.system(.subheadline, weight: .regular))
                    .foregroundStyle(Palette.inkSecondary)
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                withAnimation(.spring(duration: 0.3, bounce: 0.1)) {
                    showProperties.toggle()
                }
            } label: {
                Image(systemName: "sidebar.right")
                    .foregroundStyle(showProperties ? Palette.accent : Palette.inkSecondary)
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            // Export — wired in next slice.
            Button {} label: {
                Image(systemName: "square.and.arrow.up")
                    .foregroundStyle(Palette.ink)
            }
        }
    }
}

// ─── SurfaceGrid ──────────────────────────────────────────────────────────────
//
// Dot grid drawn with SwiftUI Canvas. drawingGroup() composites it into a single
// Metal-backed layer — one GPU blit instead of thousands of SwiftUI views.
// The spacing and dot size are perceptually tuned for the warm surface palette.

private struct SurfaceGrid: View {
    private let spacing: CGFloat = 24
    private let dotR:    CGFloat = 1

    var body: some View {
        Canvas { ctx, size in
            var path = Path()
            var x: CGFloat = spacing
            while x < size.width {
                var y: CGFloat = spacing
                while y < size.height {
                    path.addEllipse(in: CGRect(
                        x: x - dotR, y: y - dotR,
                        width: dotR * 2, height: dotR * 2
                    ))
                    y += spacing
                }
                x += spacing
            }
            ctx.fill(path, with: .color(Palette.hairline.opacity(0.7)))
        }
        .drawingGroup()   // → single Metal texture, no SwiftUI views per dot
    }
}

// ─── ToolPill ─────────────────────────────────────────────────────────────────

private struct ToolPill: View {
    let tool: EditorTool
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: tool.symbol)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(isActive ? Palette.accent : Palette.inkSecondary)
                .frame(width: 36, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .fill(isActive ? Palette.accent.opacity(0.1) : .clear)
                )
        }
        .buttonStyle(.plain)
        .animation(.spring(duration: 0.2, bounce: 0.1), value: isActive)
        .help(tool.label)   // tooltip on macOS / Catalyst
    }
}

// ─────────────────────────────────────────────────────────────────────────────
#Preview("Canvas Shell") {
    let s = AppState()
    s.isChooserVisible = false
    return NavigationStack {
        CanvasShell(state: s)
    }
    .preferredColorScheme(.light)
}

#Preview("Shell — TV 4K") {
    let s = AppState()
    s.isChooserVisible = false
    s.canvasFormat = .tv4k
    s.document.canvas = CanvasFormat.tv4k.canvas
    return NavigationStack {
        CanvasShell(state: s)
    }
    .preferredColorScheme(.light)
}

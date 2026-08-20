//
//  AbstractionView.swift
//  MenuBuilder
//
//  Structured data tree editor — the "Abstraction" mode.
//  Every node is a row: kind icon + primary text + compact frame spec.
//  Tapping a row selects it; selection feeds into shared AppState so the
//  same node lights up if you switch to Real-View mid-session.
//  First iteration is read-only inspect; inline editing is the next slice.
//

import SwiftUI
import MenuCore

struct AbstractionView: View {
    @Bindable var state: AppState

    var body: some View {
        List {
            canvasSection
            nodesSection
        }
        .listStyle(.insetGrouped)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { abstractionToolbar }
        .background(Palette.surface)
    }

    // MARK: – canvas section

    private var canvasSection: some View {
        Section("Canvas") {
            InfoRow(label: "Format",   value: state.canvasFormat.label)
            InfoRow(label: "Size",     value: state.canvasFormat.sublabel)
            InfoRow(label: "Category", value: state.canvasFormat.category)
            InfoRow(
                label: "Background",
                value: "rgba(\(fmt(state.document.canvas.background.r)), " +
                              "\(fmt(state.document.canvas.background.g)), " +
                              "\(fmt(state.document.canvas.background.b)))"
            )
        }
    }

    // MARK: – nodes section

    private var nodesSection: some View {
        Section("Nodes  \(state.document.nodes.count)") {
            ForEach(state.document.nodes) { node in
                NodeRow(node: node, isSelected: state.selectedNodeID == node.id)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        state.selectedNodeID = (state.selectedNodeID == node.id) ? nil : node.id
                    }
            }
        }
    }

    // MARK: – toolbar

    @ToolbarContentBuilder
    private var abstractionToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                state.isChooserVisible = true
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(Palette.ink)
            }
        }

        ToolbarItem(placement: .principal) {
            Text(state.document.title)
                .font(.system(.headline, design: .serif))
                .foregroundStyle(Palette.ink)
        }

        ToolbarItem(placement: .topBarTrailing) {
            // Switch to Real-View with the same document in one tap.
            Button {
                state.editMode = .realView
            } label: {
                Image(systemName: "rectangle.on.rectangle")
                    .foregroundStyle(Palette.ink)
            }
            .help("Switch to Real-View")
        }
    }

    // MARK: – helpers

    private func fmt(_ v: Double) -> String { String(format: "%.2f", v) }
}

// ─── InfoRow ──────────────────────────────────────────────────────────────────

private struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        LabeledContent(label) {
            Text(value)
                .font(.system(size: 13).monospacedDigit())
                .foregroundStyle(Palette.inkSecondary)
        }
        .font(.system(size: 14, design: .serif))
    }
}

// ─── NodeRow ──────────────────────────────────────────────────────────────────

private struct NodeRow: View {
    let node: Node
    let isSelected: Bool

    var body: some View {
        HStack(spacing: Space.md) {
            // Kind indicator
            Image(systemName: node.content.symbol)
                .font(.system(size: 13))
                .foregroundStyle(isSelected ? Palette.accent : Palette.inkSecondary)
                .frame(width: 18, alignment: .center)

            VStack(alignment: .leading, spacing: 2) {
                Text(node.content.primaryLabel)
                    .font(.system(size: 14, weight: .medium, design: .serif))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)

                // Compact frame spec — pixel-precise feedback for designers.
                Text(frameSpec(node.frame))
                    .font(.system(size: 11).monospacedDigit())
                    .foregroundStyle(Palette.inkSecondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.accent)
            }
        }
        .padding(.vertical, Space.xxs)
        .listRowBackground(isSelected ? Palette.accent.opacity(0.06) : Color.clear)
    }

    private func frameSpec(_ f: Rect) -> String {
        "x \(i(f.origin.x))  y \(i(f.origin.y))    \(i(f.size.width)) × \(i(f.size.height))"
    }

    private func i(_ v: Double) -> String { String(Int(v)) }
}

// ─── NodeContent display metadata ─────────────────────────────────────────────

extension NodeContent {
    /// SF Symbol representing the node kind in the tree.
    var symbol: String {
        switch self {
        case .text:     "textformat"
        case .image:    "photo"
        case .divider:  "minus"
        case .menuItem: "list.bullet"
        }
    }

    /// One-liner label for the abstraction tree row.
    var primaryLabel: String {
        switch self {
        case let .text(t):     t.string.isEmpty ? "Text (empty)" : String(t.string.prefix(36))
        case let .menuItem(m): m.name
        case .divider:         "Divider"
        case let .image(i):    i.assetID.isEmpty ? "Image (unset)" : i.assetID
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
#Preview("Abstraction") {
    let s = AppState()
    s.isChooserVisible = false
    s.editMode = .abstraction
    return NavigationStack {
        AbstractionView(state: s)
    }
    .preferredColorScheme(.light)
}

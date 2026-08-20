//
//  AppState.swift
//  MenuBuilder
//
//  The single observable store driving all editor UI. Every view is a
//  pure projection of this; mutations are value-replacement on the document.
//  No Combine — @Observable + SwiftUI is the entire contract.
//

import Foundation
import Observation
import MenuCore

// ─── Edit mode ───────────────────────────────────────────────────────────────

/// Top-level editor stance. The chooser commits one before the shell opens.
enum EditMode: String, CaseIterable, Sendable {
    case realView     // WYSIWYG canvas, drag/snap/resize
    case abstraction  // structured data tree, template editing
}

// ─── Editor tool ─────────────────────────────────────────────────────────────

/// Active tool on the WYSIWYG canvas. Each case maps to a distinct cursor and
/// drag handler. Exhaustive — adding a tool is a compile-time event.
enum EditorTool: String, CaseIterable, Sendable {
    case select    // move + resize
    case text      // insert TextNode
    case menuItem  // insert MenuItemNode
    case divider   // insert DividerNode
    case image     // insert ImageNode

    var symbol: String {
        switch self {
        case .select:   "arrow.up.left.and.arrow.down.right"
        case .text:     "textformat"
        case .menuItem: "list.bullet"
        case .divider:  "minus"
        case .image:    "photo"
        }
    }

    var label: String {
        switch self {
        case .select:   "Select"
        case .text:     "Text"
        case .menuItem: "Item"
        case .divider:  "Rule"
        case .image:    "Image"
        }
    }
}

// ─── AppState ─────────────────────────────────────────────────────────────────

@Observable
final class AppState {

    // MARK: navigation
    var isChooserVisible: Bool = true
    var editMode: EditMode = .realView

    // MARK: document — the whole editable surface
    var document: MenuDocument = .sampleLunch()

    // MARK: canvas format
    var canvasFormat: CanvasFormat = .usLetter

    // MARK: editor state
    var selectedNodeID: UUID?
    var activeTool: EditorTool = .select
    var zoom: Double = 1.0
    var showGrid: Bool = true
    var activeGuides: [Guide] = []

    // MARK: – commit (chooser → editor)

    /// Called by ModeChooserView's Begin button. Syncs the canvas geometry
    /// from the chosen format so document + UI stay in lock-step.
    func begin(mode: EditMode, format: CanvasFormat) {
        editMode = mode
        canvasFormat = format
        document.canvas = format.canvas   // single source of truth for canvas size
        isChooserVisible = false
    }

    // MARK: – mutations

    /// Translate a node by (dx, dy), resolving against the snap grid and peers.
    /// Fires magenta guide lines as side-effects stored in activeGuides.
    func moveNode(id: UUID, dx: Double, dy: Double) {
        guard let idx = document.nodes.firstIndex(where: { $0.id == id }) else { return }
        let peers = document.nodes.filter { $0.id != id }.map(\.frame)
        let moved  = document.nodes[idx].frame.offset(dx: dx, dy: dy)
        let result = Snap.resolve(moved, grid: document.grid, peers: peers)
        document.nodes[idx].frame = result.frame
        activeGuides = result.guides
    }
}

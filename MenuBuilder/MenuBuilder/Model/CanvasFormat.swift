//
//  CanvasFormat.swift
//  MenuBuilder
//
//  Output format registry: print sizes, TV/screen ratios, social squares.
//  One enum case = one format. Adding a new output target is one case + its
//  canvas factory line — everything else (chooser tiles, status bar) picks
//  it up automatically via CaseIterable.
//

import MenuCore

// ─────────────────────────────────────────────────────────────────────────────

enum CanvasFormat: String, CaseIterable, Identifiable, Sendable {
    case usLetter   // US print: 8.5 × 11"
    case a4         // ISO print: 210 × 297 mm
    case tv1080p    // Broadcast / digital menu board: 1920 × 1080
    case tv4k       // High-end display: 3840 × 2160
    case square     // Social / Instagram: 1080 × 1080

    var id: String { rawValue }

    // MARK: – Canvas geometry

    var canvas: Canvas {
        switch self {
        case .usLetter: .usLetter
        case .a4:       .a4
        case .tv1080p:  .tv1080p
        case .tv4k:     Canvas(size: Size(width: 3840, height: 2160))
        case .square:   Canvas(size: Size(width: 1080, height: 1080))
        }
    }

    // MARK: – Display strings

    var label: String {
        switch self {
        case .usLetter: "Letter"
        case .a4:       "A4"
        case .tv1080p:  "1080p"
        case .tv4k:     "4K"
        case .square:   "Square"
        }
    }

    var sublabel: String {
        switch self {
        case .usLetter: "8.5 × 11\""
        case .a4:       "210 × 297 mm"
        case .tv1080p:  "1920 × 1080"
        case .tv4k:     "3840 × 2160"
        case .square:   "1080 × 1080"
        }
    }

    var category: String {
        switch self {
        case .usLetter, .a4: "Print"
        case .tv1080p, .tv4k: "Screen"
        case .square: "Social"
        }
    }

    /// Width ÷ height — used for accurate thumbnail proportions in the chooser.
    var aspectRatio: Double { canvas.size.width / canvas.size.height }
}

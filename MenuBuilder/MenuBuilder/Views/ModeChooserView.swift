//
//  ModeChooserView.swift
//  MenuBuilder
//
//  Launch launchpad: pick editing mode × canvas format before the editor opens.
//  Cards use ViewThatFits → side-by-side on iPad/Mac, stacked on iPhone.
//  Format tiles show mathematically-correct aspect-ratio thumbnails so you
//  immediately see portrait vs landscape vs square.
//  Pending selections stage locally; Begin commits them to AppState atomically.
//

import SwiftUI

struct ModeChooserView: View {
    @Bindable var state: AppState

    // local staging — uncommitted until Begin
    @State private var pendingMode: EditMode = .realView
    @State private var pendingFormat: CanvasFormat = .usLetter
    @State private var appeared = false

    var body: some View {
        ZStack {
            Palette.surface.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Space.xxl) {
                    header
                    modeSection
                    formatSection
                    beginRow
                }
                .padding(.horizontal, Space.xl)
                .padding(.vertical, Space.huge)
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .onAppear {
            // re-stage from current state when returning from the editor
            pendingMode   = state.editMode
            pendingFormat = state.canvasFormat
            withAnimation(.spring(duration: 0.55, bounce: 0.12)) { appeared = true }
        }
    }

    // MARK: – header

    private var header: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text("Menu Builder")
                .font(.system(size: 36, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)
            Text("for Michelin-calibre print & screen")
                .font(.system(size: 15, weight: .regular, design: .serif))
                .italic()
                .foregroundStyle(Palette.inkSecondary)
        }
    }

    // MARK: – mode section

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            sectionLabel("Editing Mode")
            // Side-by-side when there's room; stack otherwise.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Space.lg) { modeCardPair }
                VStack(spacing: Space.lg) { modeCardPair }
            }
        }
    }

    @ViewBuilder
    private var modeCardPair: some View {
        ModeCard(mode: .realView, isSelected: pendingMode == .realView) {
            pendingMode = .realView
        }
        ModeCard(mode: .abstraction, isSelected: pendingMode == .abstraction) {
            pendingMode = .abstraction
        }
    }

    // MARK: – format section

    private var formatSection: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            sectionLabel("Canvas Format")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Space.md) {
                    ForEach(CanvasFormat.allCases) { fmt in
                        FormatTile(format: fmt, isSelected: pendingFormat == fmt) {
                            pendingFormat = fmt
                        }
                    }
                }
                .padding(.horizontal, 2) // don't clip selection ring
            }
        }
    }

    // MARK: – begin row

    private var beginRow: some View {
        HStack(alignment: .center) {
            // summary of pending selections
            VStack(alignment: .leading, spacing: 2) {
                Text(pendingMode.title + "  ·  " + pendingFormat.label)
                    .font(.system(size: 14, weight: .medium, design: .serif))
                    .foregroundStyle(Palette.ink)
                Text(pendingFormat.sublabel)
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.inkSecondary)
            }
            Spacer()
            Button {
                state.begin(mode: pendingMode, format: pendingFormat)
            } label: {
                HStack(spacing: Space.sm) {
                    Text("Begin")
                        .font(.system(size: 16, weight: .semibold, design: .serif))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, Space.xxl)
                .padding(.vertical, Space.md)
                .background(Palette.ink, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: – helpers

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Palette.inkSecondary)
            .textCase(.uppercase)
            .tracking(1.2)
    }
}

// ─── ModeCard ─────────────────────────────────────────────────────────────────

private struct ModeCard: View {
    let mode: EditMode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Space.lg) {
                Image(systemName: mode.symbol)
                    .font(.system(size: 26, weight: .thin))
                    .foregroundStyle(isSelected ? Palette.accent : Palette.inkSecondary)
                    .frame(height: 32, alignment: .center)

                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text(mode.title)
                        .font(.system(size: 17, weight: .semibold, design: .serif))
                        .foregroundStyle(Palette.ink)
                    Text(mode.description)
                        .font(.system(size: 13))
                        .foregroundStyle(Palette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineLimit(4)
                }
                Spacer(minLength: 0)
            }
            .padding(Space.xl)
            .frame(maxWidth: .infinity, minHeight: 176, alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(isSelected ? Palette.canvas : Palette.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.lg)
                            .strokeBorder(
                                isSelected ? Palette.accent : Palette.hairline,
                                lineWidth: isSelected ? 1.5 : 1
                            )
                    }
                    .shadow(
                        color: .black.opacity(isSelected ? 0.09 : 0.03),
                        radius: isSelected ? 18 : 3,
                        x: 0, y: isSelected ? 8 : 1
                    )
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(duration: 0.25, bounce: 0.2), value: isSelected)
    }
}

// ─── FormatTile ───────────────────────────────────────────────────────────────

private struct FormatTile: View {
    let format: CanvasFormat
    let isSelected: Bool
    let action: () -> Void

    // Fixed container in which the thumbnail is letterboxed/pillarboxed.
    private let containerW: CGFloat = 60
    private let containerH: CGFloat = 48

    var body: some View {
        Button(action: action) {
            VStack(spacing: Space.sm) {
                thumbnail
                    .frame(width: containerW, height: containerH)

                Text(format.label)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Palette.accent : Palette.ink)
                Text(format.sublabel)
                    .font(.system(size: 9))
                    .foregroundStyle(Palette.inkSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: 74)
            .padding(.vertical, Space.sm)
            .padding(.horizontal, Space.xs)
            .background {
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(isSelected ? Palette.canvas : .clear)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.md)
                            .strokeBorder(
                                isSelected ? Palette.accent.opacity(0.6) : Color.clear,
                                lineWidth: 1.5
                            )
                    }
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(duration: 0.2, bounce: 0.15), value: isSelected)
    }

    /// Letterboxed/pillarboxed thumbnail — exact aspect, no distortion.
    private var thumbnail: some View {
        let ar  = CGFloat(format.aspectRatio)
        let cAR = containerW / containerH
        // width-constrained if wider than container, else height-constrained
        let (tw, th): (CGFloat, CGFloat) = ar > cAR
            ? (containerW,     containerW / ar)
            : (containerH * ar, containerH)

        return RoundedRectangle(cornerRadius: 2)
            .fill(isSelected ? Palette.accent.opacity(0.14) : Palette.hairline.opacity(0.45))
            .overlay {
                RoundedRectangle(cornerRadius: 2)
                    .strokeBorder(isSelected ? Palette.accent : Palette.hairline, lineWidth: 1)
            }
            .frame(width: tw, height: th)
    }
}

// ─── EditMode display metadata ─────────────────────────────────────────────────

extension EditMode {
    var title: String {
        switch self {
        case .realView:    "Real-View"
        case .abstraction: "Abstraction"
        }
    }

    var description: String {
        switch self {
        case .realView:
            "WYSIWYG canvas with snap-to-grid dragging, resize handles, and full typography control."
        case .abstraction:
            "Structured data tree. Navigate sections, menu items, and bindings — build templates precisely."
        }
    }

    var symbol: String {
        switch self {
        case .realView:    "rectangle.on.rectangle"
        case .abstraction: "list.bullet.indent"
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
#Preview("Chooser — default") {
    ModeChooserView(state: AppState())
}

#Preview("Chooser — returning") {
    let s = AppState()
    s.editMode = .abstraction
    s.canvasFormat = .tv4k
    return ModeChooserView(state: s)
}

//
//  NodeView.swift
//  MenuBuilder
//
//  Renders one placed node. Composed from small, independently-previewable
//  subviews so each piece is easy to iterate on in the Xcode canvas.
//

import SwiftUI
import MenuCore

/// Exhaustive over the closed `NodeContent` enum — a new node kind is a compile
/// error here until it is handled.
struct NodeView: View {
    let node: Node

    var body: some View {
        switch node.content {
        case let .text(text):
            Text(text.string)
                .font(.system(size: text.fontSize, weight: text.weight.swiftUI, design: .serif))
                .foregroundStyle(Color(text.color))

        case let .menuItem(item):
            MenuItemRow(item: item)

        case let .divider(divider):
            Rectangle()
                .fill(Color(divider.color))
                .frame(height: divider.thickness)

        case .image:
            RoundedRectangle(cornerRadius: Radius.sm).fill(.quaternary)
        }
    }
}

/// The domain's signature line: name (+ detail) — leader — price.
struct MenuItemRow: View {
    let item: MenuItemContent

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.sm) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(item.name)
                    .font(.system(.headline, design: .serif))
                    .foregroundStyle(Palette.ink)
                if let detail = item.detail {
                    Text(detail)
                        .font(.system(.subheadline, design: .serif)).italic()
                        .foregroundStyle(Palette.inkSecondary)
                }
            }
            Leader(style: item.leader)
            Text(item.price)
                .font(.system(.headline, design: .serif).monospacedDigit())
                .foregroundStyle(Palette.ink)
        }
    }
}

/// The connective line between name and price. Expands to fill the gap.
struct Leader: View {
    let style: LeaderStyle

    var body: some View {
        switch style {
        case .none:
            Spacer(minLength: Space.md)
        case .dots:
            line(dash: [1.5, 4])
        case .dashes:
            line(dash: [4, 4])
        case .line:
            line(dash: [])
        }
    }

    private func line(dash: [CGFloat]) -> some View {
        GeometryReader { geo in
            Path { path in
                path.move(to: CGPoint(x: 0, y: geo.size.height / 2))
                path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height / 2))
            }
            .stroke(Palette.hairline, style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: dash))
        }
        .frame(maxWidth: .infinity)
        .frame(height: Space.sm)
    }
}

#Preview("Menu item row", traits: .sizeThatFitsLayout) {
    MenuItemRow(item: MenuItemContent(
        name: "Steak Frites", price: "$26", detail: "10oz bavette, café de paris"))
    .padding(Space.lg)
    .frame(width: 360)
    .background(Palette.canvas)
}

#Preview("Leader styles", traits: .sizeThatFitsLayout) {
    VStack(spacing: Space.md) {
        ForEach([LeaderStyle.dots, .dashes, .line, .none], id: \.self) { style in
            HStack(spacing: Space.sm) {
                Text("Soup of the Day").font(.system(.headline, design: .serif))
                Leader(style: style)
                Text("$9").font(.system(.headline, design: .serif))
            }
        }
    }
    .padding(Space.lg)
    .frame(width: 320)
    .background(Palette.canvas)
}

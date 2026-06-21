import Foundation

public extension MenuDocument {
    /// A pre-solved single-page lunch menu — the smallest demonstration of the
    /// template kernel: a title plus semantic menu items placed on the grid.
    /// This is the seed the editor opens with in the wedge build.
    static func sampleLunch() -> MenuDocument {
        let grid = GridSpec(spacing: 12, subdivisions: 2, snapThreshold: 8)

        let title = Node(
            frame: Rect(x: 48, y: 48, width: 516, height: 60),
            content: .text(TextContent(string: "Lunch", fontSize: 48, weight: .bold))
        )

        let entries: [(String, String, String)] = [
            ("Soup of the Day", "$9", "ask your server"),
            ("Caesar Salad", "$12", "anchovy, parmesan, sourdough"),
            ("Steak Frites", "$26", "10oz bavette, café de paris"),
        ]
        let items = entries.enumerated().map { index, entry in
            Node(
                frame: Rect(x: 48, y: 132 + Double(index) * 48, width: 516, height: 36),
                content: .menuItem(MenuItemContent(name: entry.0, price: entry.1, detail: entry.2))
            )
        }

        return MenuDocument(title: "Lunch", canvas: .usLetter, grid: grid, nodes: [title] + items)
    }
}

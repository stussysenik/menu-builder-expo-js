import Foundation
import Testing
@testable import MenuCore

@Suite("Document")
struct DocumentTests {
    @Test("sample lunch template round-trips through JSON unchanged")
    func codableRoundTrip() throws {
        let doc = MenuDocument.sampleLunch()
        let data = try JSONEncoder().encode(doc)
        let decoded = try JSONDecoder().decode(MenuDocument.self, from: data)
        #expect(decoded == doc)
    }

    @Test("template carries semantic menu items, not anonymous boxes")
    func semanticNodes() {
        let doc = MenuDocument.sampleLunch()
        let items = doc.nodes.compactMap { node -> MenuItemContent? in
            if case let .menuItem(item) = node.content { return item }
            return nil
        }
        #expect(items.count == 3)
        #expect(items.first?.price == "$9")
    }
}

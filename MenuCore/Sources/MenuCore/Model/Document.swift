import Foundation

/// The whole menu, serializable to JSON — the "template" unit. Immutable-by-
/// convention: edits produce new values, the UI is a pure projection of this.
public struct MenuDocument: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var canvas: Canvas
    public var grid: GridSpec
    public var nodes: [Node]
    public init(
        id: UUID = UUID(),
        title: String,
        canvas: Canvas,
        grid: GridSpec = GridSpec(),
        nodes: [Node] = []
    ) {
        self.id = id; self.title = title; self.canvas = canvas; self.grid = grid; self.nodes = nodes
    }
}

public struct Canvas: Codable, Equatable, Sendable {
    public var size: Size
    public var background: RGBAColor
    public init(size: Size, background: RGBAColor = .white) {
        self.size = size; self.background = background
    }

    /// Common menu surfaces, in points.
    public static let usLetter = Canvas(size: Size(width: 612, height: 792))
    public static let a4 = Canvas(size: Size(width: 595, height: 842))
    public static let tv1080p = Canvas(size: Size(width: 1920, height: 1080))
}

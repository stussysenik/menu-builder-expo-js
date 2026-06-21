import Foundation

/// A placed element on the canvas: a frame plus its content. `content` is a
/// closed enum, so adding a node kind is a compile-time exhaustiveness event,
/// not a runtime guess.
public struct Node: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var frame: Rect
    public var content: NodeContent
    public init(id: UUID = UUID(), frame: Rect, content: NodeContent) {
        self.id = id; self.frame = frame; self.content = content
    }
}

public enum NodeContent: Codable, Equatable, Sendable {
    case text(TextContent)
    case image(ImageContent)
    case divider(DividerContent)
    /// The domain kernel: a semantic menu line, not a dumb box. It knows it is
    /// {name … price (detail)} and can be laid out / re-themed as a unit.
    case menuItem(MenuItemContent)
}

public struct TextContent: Codable, Equatable, Sendable {
    public var string: String
    public var fontSize: Double
    public var weight: FontWeight
    public var color: RGBAColor
    public init(string: String, fontSize: Double = 17, weight: FontWeight = .regular, color: RGBAColor = .black) {
        self.string = string; self.fontSize = fontSize; self.weight = weight; self.color = color
    }
}

public enum FontWeight: String, Codable, Sendable { case regular, medium, semibold, bold }

public struct ImageContent: Codable, Equatable, Sendable {
    public var assetID: String
    public var contentMode: ContentMode
    public init(assetID: String, contentMode: ContentMode = .fill) {
        self.assetID = assetID; self.contentMode = contentMode
    }
}

public enum ContentMode: String, Codable, Sendable { case fit, fill }

public struct DividerContent: Codable, Equatable, Sendable {
    public var thickness: Double
    public var color: RGBAColor
    public init(thickness: Double = 1, color: RGBAColor = .black) {
        self.thickness = thickness; self.color = color
    }
}

public struct MenuItemContent: Codable, Equatable, Sendable {
    public var name: String
    public var price: String
    public var detail: String?
    public var leader: LeaderStyle
    public init(name: String, price: String, detail: String? = nil, leader: LeaderStyle = .dots) {
        self.name = name; self.price = price; self.detail = detail; self.leader = leader
    }
}

/// The connective tissue between a menu item's name and price.
public enum LeaderStyle: String, Codable, Sendable { case none, dots, dashes, line }

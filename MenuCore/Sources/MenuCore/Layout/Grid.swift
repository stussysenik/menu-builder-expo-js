import Foundation

/// Configuration for the snapping grid. `snapThreshold` is the capture radius
/// (in points) within which an anchor is pulled to a grid line or peer edge.
public struct GridSpec: Codable, Equatable, Sendable {
    public var spacing: Double
    public var subdivisions: Int
    public var snapThreshold: Double
    public init(spacing: Double = 8, subdivisions: Int = 2, snapThreshold: Double = 6) {
        self.spacing = spacing
        self.subdivisions = subdivisions
        self.snapThreshold = snapThreshold
    }
}

public enum Axis: String, Codable, Sendable { case vertical, horizontal }

/// A guide line that fired during snapping — the editor renders these as the
/// magenta ruler lines you see in Affinity/Figma when an edge locks.
public struct Guide: Equatable, Sendable {
    public var axis: Axis
    public var position: Double
    public init(axis: Axis, position: Double) { self.axis = axis; self.position = position }
}

public struct SnapResult: Equatable, Sendable {
    public var frame: Rect
    public var guides: [Guide]
    public init(frame: Rect, guides: [Guide]) { self.frame = frame; self.guides = guides }
}

import Foundation

/// The snap/layout solver. Pure functions: geometry in, geometry out. This is
/// the heart of "load anything and it snaps to grid + rulers" — and being pure,
/// it is fully unit-testable with no canvas, no device, no UI.
public enum Snap {

    /// Round a scalar to the nearest grid multiple. `spacing <= 0` → identity.
    public static func snap(_ value: Double, to spacing: Double) -> Double {
        guard spacing > 0 else { return value }
        return (value / spacing).rounded() * spacing
    }

    /// Resolve a frame against the grid and peer frames. Returns the snapped
    /// frame plus the guide lines that fired (for ruler/guide rendering).
    /// Peer edges take precedence when closer than the grid, which is what makes
    /// object-to-object alignment feel right.
    public static func resolve(_ frame: Rect, grid: GridSpec, peers: [Rect] = []) -> SnapResult {
        let xSnap = bestSnap(
            anchors: frame.xAnchors,
            candidates: gridCandidates(frame.xAnchors, grid.spacing) + peers.flatMap(\.xAnchors),
            threshold: grid.snapThreshold
        )
        let ySnap = bestSnap(
            anchors: frame.yAnchors,
            candidates: gridCandidates(frame.yAnchors, grid.spacing) + peers.flatMap(\.yAnchors),
            threshold: grid.snapThreshold
        )

        let snapped = frame.offset(dx: xSnap?.delta ?? 0, dy: ySnap?.delta ?? 0)
        var guides: [Guide] = []
        if let x = xSnap { guides.append(Guide(axis: .vertical, position: x.line)) }
        if let y = ySnap { guides.append(Guide(axis: .horizontal, position: y.line)) }
        return SnapResult(frame: snapped, guides: guides)
    }

    private static func gridCandidates(_ anchors: [Double], _ spacing: Double) -> [Double] {
        guard spacing > 0 else { return [] }
        return anchors.map { snap($0, to: spacing) }
    }

    /// Among all (anchor, candidate) pairs within threshold, pick the smallest
    /// displacement. Returns the delta to apply and the line that captured it.
    private static func bestSnap(anchors: [Double], candidates: [Double], threshold: Double)
        -> (delta: Double, line: Double)?
    {
        var best: (delta: Double, line: Double)?
        for anchor in anchors {
            for candidate in candidates {
                let delta = candidate - anchor
                guard abs(delta) <= threshold else { continue }
                if best == nil || abs(delta) < abs(best!.delta) {
                    best = (delta, candidate)
                }
            }
        }
        return best
    }
}

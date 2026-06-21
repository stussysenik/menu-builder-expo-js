import Testing
@testable import MenuCore

@Suite("Snapping")
struct SnapTests {
    @Test("scalar snaps to nearest grid multiple; no grid is identity")
    func scalarSnap() {
        #expect(Snap.snap(13, to: 8) == 16)
        #expect(Snap.snap(11, to: 8) == 8)
        #expect(Snap.snap(100, to: 0) == 100)
    }

    @Test("frame near grid snaps to origin and emits both guides")
    func gridSnap() {
        let grid = GridSpec(spacing: 10, subdivisions: 1, snapThreshold: 4)
        let result = Snap.resolve(Rect(x: 2, y: 3, width: 20, height: 20), grid: grid)
        #expect(result.frame.minX == 0)
        #expect(result.frame.minY == 0)
        #expect(result.guides.contains(Guide(axis: .vertical, position: 0)))
        #expect(result.guides.contains(Guide(axis: .horizontal, position: 0)))
    }

    @Test("frame outside the capture radius does not move")
    func noSnap() {
        let grid = GridSpec(spacing: 100, subdivisions: 1, snapThreshold: 3)
        let original = Rect(x: 40, y: 40, width: 10, height: 10)
        let result = Snap.resolve(original, grid: grid)
        #expect(result.frame == original)
        #expect(result.guides.isEmpty)
    }

    @Test("frame snaps to a peer edge when nearer than the grid")
    func peerSnap() {
        // Grid is effectively off (huge spacing); only the peer is in range.
        let grid = GridSpec(spacing: 10_000, subdivisions: 1, snapThreshold: 2)
        let peer = Rect(x: 300, y: 0, width: 100, height: 100) // left edge at 300
        let moving = Rect(x: 299, y: 500, width: 20, height: 20) // minX 299 → 300
        let result = Snap.resolve(moving, grid: grid, peers: [peer])
        #expect(result.frame.minX == 300)
        #expect(result.guides.contains(Guide(axis: .vertical, position: 300)))
    }
}

import AppKit

final class TrailView: NSView {
    override var isOpaque: Bool { false }
    var strokes = [Stroke]()
    var color = colors[0].1
    var origin = CGPoint.zero
    var previous = CGRect.null
    func refresh(_ data: [Stroke], boundsOnScreen: CGRect, ink: NSColor) {
        let area = boundsOnScreen.offsetBy(dx: -origin.x, dy: -origin.y).intersection(bounds)
        if area.isNull && previous.isNull { return }
        strokes = area.isNull ? [] : data
        color = ink
        setNeedsDisplay(previous.union(area))
        previous = area
    }
    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.clear(dirtyRect)
        ctx.saveGState()
        ctx.translateBy(x: -origin.x, y: -origin.y)
        drawStrokes(strokes, in: ctx, color: color)
        ctx.restoreGState()
    }
}
final class Overlay: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    let canvas: TrailView
    init(screen: NSScreen) {
        let rect = screen.frame
        canvas = TrailView(frame: CGRect(origin: .zero, size: rect.size))
        canvas.origin = rect.origin
        super.init(
            contentRect: rect, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false
        )
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        hidesOnDeactivate = false
        animationBehavior = .none
        level = .init(rawValue: Int(CGWindowLevelForKey(.popUpMenuWindow)) + 1)
        collectionBehavior = [
            .canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle, .canJoinAllApplications,
        ]
        contentView = canvas
        setFrame(rect, display: false)
    }
}

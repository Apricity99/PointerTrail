import AppKit

let colors: [(String, NSColor)] = [
    ("亮青色", NSColor(srgbRed: 0.0, green: 0.84, blue: 1, alpha: 1)),
    ("金黄色", NSColor(srgbRed: 1, green: 0.76, blue: 0.03, alpha: 1)),
    ("玫红色", NSColor(srgbRed: 1, green: 0.18, blue: 0.51, alpha: 1)),
]
let lengths: [(String, Double, CGFloat)] = [("短", 0.18, 145), ("中", 0.32, 275), ("长", 0.50, 460)]
let defaults = UserDefaults.standard
func preference(_ key: String, fallback: Int) -> Int {
    guard let i = defaults.object(forKey: key) as? Int, (0..<3).contains(i) else { return fallback }
    return i
}
struct Sample {
    let p: CGPoint
    let t: Double
}
struct Stroke {
    let a: CGPoint
    let b: CGPoint
    let strength: CGFloat
}

/// Stores points in global screen coordinates. Time and distance both limit the tail.
struct Trail {
    var samples = [Sample]()
    var size = preference("length", fallback: 1)

    mutating func update(_ p: CGPoint, now: Double) -> [Stroke] {
        let (_, lifetime, limit) = lengths[size]
        if let prev = samples.last {
            if now - prev.t > lifetime || hypot(p.x - prev.p.x, p.y - prev.p.y) > 800 {
                samples.removeAll(keepingCapacity: true)
            } else if prev.p == p && (samples.count == 1 || samples[samples.count - 2].p == p) {
                samples.removeLast()
            }
        }
        samples.append(Sample(p: p, t: now))
        while samples.count > 1 && now - samples[0].t >= lifetime { samples.removeFirst() }
        // Walk backwards from the pointer and subdivide long jumps for a smooth taper.
        var strokes = [Stroke]()
        var distance: CGFloat = 0
        for i in samples.indices.reversed() where i > 0 {
            let a = samples[i]
            let b = samples[i - 1]
            let dx = b.p.x - a.p.x
            let dy = b.p.y - a.p.y
            let d = hypot(dx, dy)
            if d == 0 { continue }
            let visible = min(d, limit - distance)
            let count = max(1, Int(ceil(visible / 9)))
            var start = a.p
            for k in 1...count {
                let u = visible * CGFloat(k) / CGFloat(count) / d
                let end = CGPoint(x: a.p.x + u * dx, y: a.p.y + u * dy)
                let age = now - (a.t + (b.t - a.t) * u)
                let f = max(0, 1 - max(age / lifetime, (distance + d * u) / limit))
                if f > 0.025 {
                    strokes.append(Stroke(a: start, b: end, strength: sqrt(f)))
                }
                start = end
            }
            distance += d
            if distance >= limit { break }
        }
        return strokes
    }
}
func drawStrokes(_ strokes: [Stroke], in ctx: CGContext, color: NSColor) {
    ctx.setLineCap(.round)
    for (ink, width, opacity) in [
        (NSColor(srgbRed: 0.02, green: 0.08, blue: 0.2, alpha: 1), 10.0, 0.72),
        (color, 7.0, 1.0), (NSColor.white, 2.2, 0.8),
    ] {
        ctx.setStrokeColor(ink.cgColor)
        for s in strokes.reversed() {
            ctx.setLineWidth(width * s.strength)
            ctx.setAlpha(opacity * s.strength * s.strength)
            ctx.move(to: s.a)
            ctx.addLine(to: s.b)
            ctx.strokePath()
        }
    }
}

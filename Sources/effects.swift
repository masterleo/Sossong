// Éléments supplémentaires (scènes écrites pour chaque titre liké) et gros effets flashy calés sur le tempo.
import Cocoa

private func c(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
  NSColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255, blue: CGFloat(hex & 0xff) / 255, alpha: a)
}

// MARK: - Sprites

let ufo = Sprite(frames: [
  ["....gggg....",
   "...gwwwwg...",
   ".ssssssssss.",
   "sysssysssyss",
   ".ssssssssss."],
  ["....gggg....",
   "...gwwwwg...",
   ".ssssssssss.",
   "ssyssssysssy",
   ".ssssssssss."],
], palette: ["g": c(0x80deea), "w": c(0xe0f7fa), "s": c(0x9e9e9e), "y": c(0xffeb3b)])

let alien = Sprite(frames: [
  ["g...g", ".ggg.", "gkgkg", "ggggg", ".ggg.", "g.g.g", ".g.g."],
  ["g...g", ".ggg.", "gkgkg", "ggggg", "g.g.g", ".ggg.", "g...g"],
], palette: ["g": c(0x76ff03), "k": c(0x000000)])

let skull = Sprite(frames: [
  [".www.", "wkwkw", "wwwww", ".wkw.", ".w.w."],
], palette: ["w": c(0xf5f5f5), "k": c(0x111111)])

let robot = Sprite(frames: [
  ["...r...", "..ggg..", ".gkgkg.", ".ggggg.", "g.ggg.g", "ggggggg", "..ggg..", "..ggg..", ".g...g.", "gg...gg"],
  ["...r...", "..ggg..", ".gkgkg.", ".ggggg.", "g.ggg.g", "ggggggg", "..ggg..", "..ggg..", "..g.g..", ".gg.gg."],
], palette: ["g": c(0xb0bec5), "r": c(0xff1744), "k": c(0x00e5ff)])

let train = Sprite(frames: [
  ["......kk..............",
   "......kk...rrrrrrrrrr.",
   "rrrrrrrr...rwwrwwrwwr.",
   "rwwrrrrr...rrrrrrrrrr.",
   "rrrrrrrrrrrrrrrrrrrrrr",
   ".kk..kk...kk..kk..kk.."],
], palette: ["r": c(0xc62828), "w": c(0xfff59d), "k": c(0x212121)])

let plane = Sprite(frames: [
  ["k...............",
   "kk......ww......",
   "kkkkkkkkkkkkkkk.",
   ".kkkkkkkkkkkkkkk",
   "......kkk.......",
   ".....kk........."],
], palette: ["k": c(0xeceff1), "w": c(0x4fc3f7)])

let ship = Sprite(frames: [
  [".......k........",
   "......wwww......",
   ".....wwwwww.....",
   "....wwwwwwww....",
   ".......k........",
   ".......k........",
   "bbbbbbbbbbbbbbbb",
   ".bbbbbbbbbbbbbb.",
   "..bbbbbbbbbbbb.."],
], palette: ["w": c(0xfafafa), "k": c(0x5d4037), "b": c(0x6d4c41)])

let church = Sprite(frames: [
  [".....y......",
   "....yyy.....",
   ".....y......",
   "....www.....",
   "...wwwww....",
   "...wwkww....",
   "..wwwwwww...",
   ".rrrrrrrrr..",
   "rrrrrrrrrrr.",
   ".wwwwwwwww..",
   ".wkwwwwwkw..",
   ".wwwwbwwww..",
   ".wwwwbwwww..",
   ".wwwwbwwww.."],
], palette: ["y": c(0xffd54f), "w": c(0xeeeeee), "k": c(0x4fc3f7), "r": c(0x8d6e63), "b": c(0x5d4037)])

let zombie = Sprite(frames: [
  ["...r....", "..rrr...", ".rrrrr..", "..gkg...", "..gggggg", ".ttttt..", ".ttttt..", "..ttt...", "..t.t...", ".gg.gg.."],
  ["...r....", "..rrr...", ".rrrrr..", "..gkg...", "..ggg...", ".tttttgg", ".ttttt..", "..ttt...", ".t...t..", "gg...gg."],
], palette: ["r": c(0x6d1b1b), "g": c(0x8bc34a), "k": c(0x000000), "t": c(0x5d4037)])

let horse = Sprite(frames: [
  ["..........hh", ".........hhh", "thhhhhhhhhh.", "thhhhhhhhh..", ".hhhhhhhhh..", ".h..h..h..h.", "h...h..h...h"],
  ["..........hh", ".........hhh", "thhhhhhhhhh.", "thhhhhhhhh..", ".hhhhhhhhh..", "..h.h..h.h..", "..h.h..h.h.."],
], palette: ["h": c(0x8d6e63), "t": c(0x3e2723)])

let rat = Sprite(frames: [
  ["....kk.", ".kkkkkp", "kkkkkk.", "t.k.k.."],
  ["....kk.", ".kkkkkp", "kkkkkk.", "t..k.k."],
], palette: ["k": c(0x9e9e9e), "p": c(0xff80ab), "t": c(0xff80ab)])

// MARK: - Mise en place des éléments

extension SceneView {
  func addSpecActors(_ w: CGFloat) {
    func r(_ a: CGFloat, _ b: CGFloat) -> CGFloat { .random(in: a...b, using: &sceneRNG) }
    let e = elements
    if e.contains(.ufo) { actors.append(Actor(sprite: ufo, x: -30, baseY: 10, vx: 1.6, phase: 0, kind: .flyer)) }
    if e.contains(.aliens) {
      for i in 0..<3 { actors.append(Actor(sprite: alien, x: r(w * 0.15, w * 0.85), baseY: 1, vx: 0, phase: CGFloat(i), kind: .bob)) }
    }
    if e.contains(.skulls) {
      for i in 0..<3 { actors.append(Actor(sprite: skull, x: -CGFloat(i) * 140 - 20, baseY: r(5, 10), vx: r(1, 1.8), phase: CGFloat(i), kind: .flyer)) }
    }
    if e.contains(.robots) {
      for i in 0..<3 { actors.append(Actor(sprite: robot, x: w * 0.2 + CGFloat(i) * 26, baseY: 1, vx: 0, phase: CGFloat(i) * 0.3, kind: .road(speed: -0.6))) }
    }
    if e.contains(.train) { actors.append(Actor(sprite: train, x: w + 20, baseY: 1, vx: 0, phase: 0, kind: .road(speed: 1.6))) }
    if e.contains(.plane) { actors.append(Actor(sprite: plane, x: -60, baseY: 10, vx: 2.4, phase: 0, kind: .flyer)) }
    if e.contains(.ship) { actors.append(Actor(sprite: ship, x: r(w * 0.25, w * 0.6), baseY: 1, vx: 0, phase: 0, kind: .still)) }
    if e.contains(.church) { actors.append(Actor(sprite: church, x: w - r(40, 90), baseY: 0, vx: 0, phase: 0, kind: .still)) }
    if e.contains(.zombies) {
      for i in 0..<3 { actors.append(Actor(sprite: zombie, x: w * 0.55 + CGFloat(i) * 30, baseY: 1, vx: 0, phase: CGFloat(i), kind: .road(speed: 0.35), flipped: true)) }
    }
    if e.contains(.horse) { actors.append(Actor(sprite: horse, x: -30, baseY: 1, vx: 0, phase: 0, kind: .road(speed: -1.4))) }
    if e.contains(.rats) {
      for i in 0..<3 { actors.append(Actor(sprite: rat, x: CGFloat(i) * 90, baseY: 0, vx: 0, phase: CGFloat(i), kind: .road(speed: -2.2))) }
    }
    if e.contains(.shadows) {
      let dark: [Character: NSColor] = ["o": c(0x1a0f2e, 0.85), "s": c(0x1a0f2e, 0.85), "k": c(0xff1744), "y": c(0x1a0f2e, 0.85)]
      for i in 0..<3 { actors.append(Actor(sprite: monk, x: CGFloat(i) * 150 + 40, baseY: 1, vx: 0, phase: CGFloat(i), kind: .road(speed: 0.7), flipped: true, tint: dark)) }
    }
    // Décors fixes, tirés une fois par scène
    skyline = e.contains(.city) ? stride(from: CGFloat(0), to: w + 20, by: 14).map { ($0, r(8, 26)) } : []
    peaks = e.contains(.mountains) ? (0..<5).map { _ in (r(0, w), r(16, 28)) } : []
    treeSpots = e.contains(.trees) ? (0..<9).map { _ in r(0, w) } : []
    crops = e.contains(.vegetables) ? stride(from: CGFloat(10), to: w, by: 22).map { $0 + r(-4, 4) } : []
    shroomSpots = e.contains(.mushrooms) ? (0..<10).map { _ in (r(0, w), r(0, 1)) } : []
  }

  // MARK: Particules

  func specParticles(_ w: CGFloat) {
    func spawn(_ every: Int, _ make: () -> Particle) { if Int.random(in: 0..<every) == 0 { particles.append(make()) } }
    let e = elements
    if e.contains(.leaves) { spawn(4) { Particle(x: .random(in: 0...w + 40), y: 31, vx: -.random(in: 0.3...0.9), vy: -.random(in: 0.3...0.6), age: 0, life: 3, color: [c(0xff9800), c(0xd84315), c(0xfbc02d)].randomElement()!, shape: .leaf) } }
    if e.contains(.pills) { spawn(5) { Particle(x: .random(in: 0...w), y: 31, vx: 0, vy: -.random(in: 0.5...1), age: 0, life: 2.5, color: NSColor(calibratedHue: .random(in: 0...1), saturation: 0.7, brightness: 1, alpha: 1), shape: .pill) } }
    if e.contains(.bricks) { spawn(5) { Particle(x: .random(in: 0...w), y: 31, vx: 0, vy: -.random(in: 0.6...1.1), age: 0, life: 2.5, color: [c(0xe53935), c(0x1e88e5), c(0xfdd835), c(0x43a047)].randomElement()!, shape: .brick) } }
    if e.contains(.butterflies) { spawn(10) { Particle(x: -5, y: .random(in: 6...26), vx: .random(in: 0.6...1.2), vy: .random(in: -0.15...0.15), age: 0, life: 8, color: NSColor(calibratedHue: .random(in: 0...1), saturation: 0.7, brightness: 1, alpha: 1), shape: .butterfly) } }
    // Effets calés sur le tempo
    let beatIndex = Int(beatTime * bpm / 60)
    if beatIndex != lastBeat {
      lastBeat = beatIndex
      // Titres likés : feu d'artifice un temps sur deux, gros bouquet au premier temps de chaque mesure
      if effects.contains(.fireworks) || like != nil, beatIndex % 2 == 0 {
        let big = beatIndex % 4 == 0
        let fx = CGFloat.random(in: 20...max(21, w - 20)), fy = CGFloat.random(in: 12...24)
        let hue = hues.randomElement()! + .random(in: -0.08...0.08)
        for k in 0..<(big ? 40 : 26) {
          let a = CGFloat(k) / 26 * 2 * .pi, sp = CGFloat.random(in: 0.8...1.8)
          particles.append(Particle(x: fx, y: fy, vx: cos(a) * sp * 1.8, vy: sin(a) * sp * 0.7, age: 0, life: 0.7,
                                    color: NSColor(calibratedHue: hue.truncatingRemainder(dividingBy: 1), saturation: 0.8, brightness: 1, alpha: 1), shape: .spark))
        }
      }
    }
  }

  func drawExtraParticle(_ p: Particle, alpha: CGFloat) {
    switch p.shape {
    case .leaf:
      p.color.withAlphaComponent(alpha).setFill()
      let fx = p.x + sin(p.age * 4) * 4
      NSBezierPath(ovalIn: NSRect(x: fx, y: p.y, width: 4, height: 2.5)).fill()
    case .pill:
      let r = NSRect(x: p.x, y: p.y, width: 6, height: 3)
      NSColor.white.setFill(); NSBezierPath(roundedRect: r, xRadius: 1.5, yRadius: 1.5).fill()
      p.color.setFill(); NSBezierPath(roundedRect: NSRect(x: p.x, y: p.y, width: 3, height: 3), xRadius: 1.5, yRadius: 1.5).fill()
    case .brick:
      p.color.setFill(); NSRect(x: p.x, y: p.y, width: 7, height: 4).fill()
      p.color.highlight(withLevel: 0.3)?.setFill()
      NSRect(x: p.x + 1, y: p.y + 4, width: 2, height: 1).fill(); NSRect(x: p.x + 4, y: p.y + 4, width: 2, height: 1).fill()
    case .butterfly:
      let flap = abs(sin(p.age * 14)) * 3 + 0.5
      p.color.setFill()
      NSRect(x: p.x - flap, y: p.y + sin(p.age * 3) * 3, width: flap, height: 3).fill()
      NSRect(x: p.x + 1, y: p.y + sin(p.age * 3) * 3, width: flap, height: 3).fill()
    case .spark:
      p.color.withAlphaComponent(alpha).setFill()
      NSRect(x: p.x, y: p.y, width: 2, height: 2).fill()
    default: break
    }
  }

  // MARK: Décors

  func drawSpecBackdrop(_ w: CGFloat) {
    let e = elements
    if e.contains(.comet) {
      let t = (time * 0.25).truncatingRemainder(dividingBy: 1)
      let hx = w * (1.1 - t * 1.3), hy = 28 - t * 14
      for k in 0..<30 {
        NSColor(calibratedHue: (CGFloat(k) / 30 + time * 0.3).truncatingRemainder(dividingBy: 1), saturation: 0.8, brightness: 1, alpha: 1 - CGFloat(k) / 30).setFill()
        NSRect(x: hx + CGFloat(k) * 3, y: hy + CGFloat(k) * 0.5, width: 2.5, height: 2.5).fill()
      }
      NSColor.white.setFill(); NSBezierPath(ovalIn: NSRect(x: hx - 3, y: hy - 2, width: 6, height: 6)).fill()
    }
    for (x, h) in peaks {
      let p = NSBezierPath()
      p.move(to: NSPoint(x: x - h * 1.6, y: 0)); p.line(to: NSPoint(x: x, y: h)); p.line(to: NSPoint(x: x + h * 1.6, y: 0)); p.close()
      c(0x4a3b6b).setFill(); p.fill()
      let cap = NSBezierPath()
      cap.move(to: NSPoint(x: x - h * 0.4, y: h * 0.75)); cap.line(to: NSPoint(x: x, y: h)); cap.line(to: NSPoint(x: x + h * 0.4, y: h * 0.75)); cap.close()
      NSColor.white.setFill(); cap.fill()
    }
    for (x, h) in skyline {
      c(0x1c2340).setFill(); NSRect(x: x, y: 0, width: 13, height: h).fill()
      var wy: CGFloat = 3
      while wy < h - 2 {
        for wx in [x + 2, x + 7] where stableHash("\(Int(wx))-\(Int(wy))-\(Int(time * 1.5) % 7)") % 3 != 0 {
          c(0xffe082).setFill(); NSRect(x: wx, y: wy, width: 2, height: 2).fill()
        }
        wy += 4
      }
    }
    for x in treeSpots {
      c(0x5d4037).setFill(); NSRect(x: x + 4, y: 0, width: 2, height: 4).fill()
      for (k, wd) in [CGFloat(12), 9, 6].enumerated() {
        let p = NSBezierPath(), y0 = 3 + CGFloat(k) * 5
        p.move(to: NSPoint(x: x + 5 - wd / 2, y: y0)); p.line(to: NSPoint(x: x + 5, y: y0 + 8)); p.line(to: NSPoint(x: x + 5 + wd / 2, y: y0)); p.close()
        c(0x2e7d32).setFill(); p.fill()
      }
    }
    if e.contains(.eyes) {
      for (i, ex) in [w * 0.22, w * 0.5, w * 0.78].enumerated() {
        let blink = (time * 0.7 + CGFloat(i) * 0.33).truncatingRemainder(dividingBy: 1) > 0.94
        let h: CGFloat = blink ? 1 : 9
        NSColor.white.setFill(); NSBezierPath(ovalIn: NSRect(x: ex - 9, y: 17 - h / 2, width: 18, height: h)).fill()
        if !blink {
          NSColor(calibratedHue: hues[0], saturation: 0.8, brightness: 0.8, alpha: 1).setFill()
          let px = ex + sin(time * 1.5 + CGFloat(i)) * 4
          NSBezierPath(ovalIn: NSRect(x: px - 3.5, y: 13.5, width: 7, height: 7)).fill()
          NSColor.black.setFill(); NSBezierPath(ovalIn: NSRect(x: px - 1.5, y: 15.5, width: 3, height: 3)).fill()
        }
      }
    }
    if e.contains(.clock) {
      let cx: CGFloat = 26, cy: CGFloat = 18
      NSColor.white.setFill(); NSBezierPath(ovalIn: NSRect(x: cx - 9, y: cy - 9, width: 18, height: 18)).fill()
      NSColor.black.setStroke()
      for (len, speed, lw) in [(CGFloat(6), time * 0.5, CGFloat(1.5)), (8, time * 6, 1)] {
        let p = NSBezierPath(); p.move(to: NSPoint(x: cx, y: cy))
        p.line(to: NSPoint(x: cx + sin(speed) * len, y: cy + cos(speed) * len)); p.lineWidth = lw; p.stroke()
      }
    }
  }

  /// Rayon tracteur de la soucoupe, trapèze.
  func drawSpecOverActors(_ w: CGFloat) {
    for a in actors where a.alive && a.sprite.frames == ufo.frames {
      let y0 = a.baseY * pixel + sin(time * 4 + a.phase) * 4
      let beam = NSBezierPath()
      beam.move(to: NSPoint(x: a.x + 8, y: y0)); beam.line(to: NSPoint(x: a.x + 16, y: y0))
      beam.line(to: NSPoint(x: a.x + 24, y: 0)); beam.line(to: NSPoint(x: a.x, y: 0)); beam.close()
      NSColor(calibratedRed: 0.6, green: 1, blue: 0.6, alpha: 0.25 + 0.15 * abs(sin(time * 8))).setFill()
      beam.fill()
    }
    if elements.contains(.trapeze) {
      let px = w * 0.5, angle = sin(time * 2.2) * 0.9, len: CGFloat = 16
      let bx = px + sin(angle) * len, by = 30 - cos(angle) * len
      NSColor(white: 0.8, alpha: 1).setStroke()
      for dx in [CGFloat(-5), 5] {
        let p = NSBezierPath(); p.move(to: NSPoint(x: px + dx, y: 30)); p.line(to: NSPoint(x: bx + dx, y: by)); p.lineWidth = 0.8; p.stroke()
      }
      NSRect(x: bx - 6, y: by - 1, width: 12, height: 1.5).fill()
      var acro = Actor(sprite: lutin, x: bx - 7, baseY: 0, vx: 0, phase: 0, kind: .still)
      acro.baseY = (by - 20) / pixel
      acro.flipped = angle < 0
      drawSprite(acro)
    }
  }

  func drawSpecForeground(_ w: CGFloat) {
    for (x, hue) in shroomSpots {
      c(0xfff3e0).setFill(); NSRect(x: x + 2, y: 0, width: 3, height: 5).fill()
      let pulse = 1 + 0.25 * abs(sin(time * 4 + hue * 6))
      NSColor(calibratedHue: (hue + time * 0.2).truncatingRemainder(dividingBy: 1), saturation: 0.8, brightness: 1, alpha: 1).setFill()
      NSBezierPath(ovalIn: NSRect(x: x + 3.5 - 5 * pulse, y: 4, width: 10 * pulse, height: 5 * pulse)).fill()
      NSColor.white.setFill(); NSRect(x: x + 2, y: 6, width: 1.5, height: 1.5).fill()
    }
    for x in crops {
      let bob = abs(sin(time * 3 + x)) * 1.5
      c(0x43a047).setFill(); NSRect(x: x + 2, y: 5 + bob, width: 1, height: 4).fill(); NSRect(x: x + 4, y: 5 + bob, width: 1, height: 3).fill()
      c(0xe91e63).setFill(); NSBezierPath(ovalIn: NSRect(x: x, y: bob, width: 7, height: 6)).fill()
    }
    if elements.contains(.train) {
      NSColor(white: 0.5, alpha: 1).setFill(); NSRect(x: 0, y: 1, width: w + 400, height: 0.8).fill()
    }
    if elements.contains(.ship), !elements.contains(.waves) {
      for x in stride(from: CGFloat(0), to: w + 20, by: 2) {
        NSColor(calibratedRed: 0.1, green: 0.5, blue: 0.95, alpha: 0.85).setFill()
        NSRect(x: x, y: 0, width: 2, height: 3 + sin(x * 0.08 + time * 4) * 1.5).fill()
      }
    }
  }

  // MARK: Effets flashy

  var beatFraction: CGFloat { let b = beatTime * bpm / 60; return b - floor(b) }
  var beatNumber: Int { Int(beatTime * bpm / 60) }

  func hueColor(_ i: Int, _ alpha: CGFloat, shift: CGFloat = 0) -> NSColor {
    NSColor(calibratedHue: (hues[i % hues.count] + shift).truncatingRemainder(dividingBy: 1), saturation: 0.85, brightness: 1, alpha: alpha)
  }

  func applyShake() {
    guard effects.contains(.shake), beatFraction < 0.12 else { return }
    let t = NSAffineTransform()
    t.translateX(by: .random(in: -4...4), yBy: .random(in: -2...2))
    t.concat()
  }

  /// Effets derrière la scène : ciel arc-en-ciel, tunnel, spirale, égaliseur.
  func drawEffectsBehind(_ w: CGFloat) {
    let h = bounds.height
    if effects.contains(.rainbow) {
      let n = 40
      for k in 0..<n {
        let hue = (CGFloat(k) / CGFloat(n) + time * 0.15).truncatingRemainder(dividingBy: 1)
        NSColor(calibratedHue: hue, saturation: 0.7, brightness: 0.35, alpha: 1).setFill()
        NSRect(x: w * CGFloat(k) / CGFloat(n), y: 0, width: w / CGFloat(n) + 1, height: h).fill()
      }
    }
    if effects.contains(.tunnel) {
      for k in 0..<8 {
        let z = (CGFloat(k) / 8 + time * 0.6).truncatingRemainder(dividingBy: 1)
        let rw = w * z * 1.1, rh = h * z * 1.4
        let p = NSBezierPath(roundedRect: NSRect(x: w / 2 - rw / 2, y: h / 2 - rh / 2, width: rw, height: rh), xRadius: 4, yRadius: 4)
        p.lineWidth = 1 + z * 2
        NSColor(calibratedHue: (z + time * 0.2).truncatingRemainder(dividingBy: 1), saturation: 0.9, brightness: 1, alpha: 0.55 * z).setStroke()
        p.stroke()
      }
    }
    if effects.contains(.spiral) {
      for k in 0..<16 {
        let a = CGFloat(k) / 16 * 2 * .pi + time * 1.4
        let p = NSBezierPath()
        p.move(to: NSPoint(x: w / 2, y: h / 2))
        p.curve(to: NSPoint(x: w / 2 + cos(a) * w * 0.6, y: h / 2 + sin(a) * h * 1.5),
                controlPoint1: NSPoint(x: w / 2 + cos(a + 0.8) * 60, y: h / 2 + sin(a + 0.8) * 20),
                controlPoint2: NSPoint(x: w / 2 + cos(a + 0.4) * 200, y: h / 2 + sin(a + 0.4) * 30))
        p.lineWidth = 3
        NSColor(calibratedHue: (CGFloat(k) / 16 + time * 0.25).truncatingRemainder(dividingBy: 1), saturation: 0.9, brightness: 1, alpha: 0.3).setStroke()
        p.stroke()
      }
    }
    if effects.contains(.equalizer) {
      let bars = 48, bw = w / CGFloat(bars)
      let kick = 1 - beatFraction
      for k in 0..<bars {
        let x = CGFloat(k)
        let lvl = abs(sin(x * 0.7 + time * 5)) * 0.5 + abs(sin(x * 0.23 - time * 3)) * 0.3 + kick * 0.4 * abs(cos(x * 0.4))
        NSColor(calibratedHue: (x / CGFloat(bars) + time * 0.1).truncatingRemainder(dividingBy: 1), saturation: 0.85, brightness: 1, alpha: 0.45).setFill()
        NSRect(x: x * bw + 1, y: 0, width: bw - 2, height: min(h, lvl * h * 0.9)).fill()
      }
    }
  }

  /// Effets par-dessus tout : lasers, ondes, glitch, flash stroboscopique, inversion, mot géant.
  func drawEffectsOver(_ w: CGFloat) {
    let h = bounds.height, bf = beatFraction, bn = beatNumber
    if effects.contains(.lasers) {
      for k in 0..<5 {
        let ox = w * (CGFloat(k) + 0.5) / 5
        let a = CGFloat.pi / 2 + sin(time * 1.8 + CGFloat(k) * 1.3) * 1.2
        let p = NSBezierPath()
        p.move(to: NSPoint(x: ox, y: 0)); p.line(to: NSPoint(x: ox + cos(a) * 400, y: sin(a) * 400))
        p.lineWidth = 3
        hueColor(k, 0.25, shift: CGFloat(k) * 0.07).setStroke(); p.stroke()
        p.lineWidth = 1
        hueColor(k, 0.9, shift: CGFloat(k) * 0.07).setStroke(); p.stroke()
      }
    }
    if like != nil { drawLightShow(w) } // titres likés : jeu de lumière propre à chaque titre
    if effects.contains(.pulse), like == nil {
      for k in 0..<2 {
        let f = (bf + CGFloat(k) * 0.5).truncatingRemainder(dividingBy: 1)
        let rw = w * f * 1.2
        let p = NSBezierPath(ovalIn: NSRect(x: w / 2 - rw / 2, y: h / 2 - rw * 0.08, width: rw, height: rw * 0.16))
        p.lineWidth = 2.5 * (1 - f) + 0.5
        hueColor(bn + k, 1 - f).setStroke(); p.stroke()
      }
    }
    if effects.contains(.glitch), Int.random(in: 0..<7) == 0 {
      for _ in 0..<Int.random(in: 2...5) {
        let y = CGFloat.random(in: 0...h), bh = CGFloat.random(in: 1...5)
        [NSColor.cyan, .magenta, .white, .green].randomElement()!.withAlphaComponent(0.7).setFill()
        NSRect(x: .random(in: -50...w * 0.6), y: y, width: .random(in: 40...w * 0.6), height: bh).fill()
      }
      NSColor(white: 0, alpha: 0.4).setFill()
      var y: CGFloat = 0
      while y < h { NSRect(x: 0, y: y, width: w + 400, height: 0.5).fill(); y += 2 }
    }
    if effects.contains(.strobe), like == nil, bf < 0.1 {
      (bn % 4 == 0 ? NSColor.white : hueColor(bn, 1)).withAlphaComponent(0.85 * (1 - bf * 10)).setFill()
      NSRect(x: 0, y: 0, width: w + 400, height: h).fill()
    }
    if effects.contains(.invert), bn % 4 == 2, bf < 0.15, let ctx = NSGraphicsContext.current {
      let op = ctx.compositingOperation
      ctx.compositingOperation = .difference
      NSColor.white.setFill()
      NSRect(x: 0, y: 0, width: w + 400, height: h).fill()
      ctx.compositingOperation = op
    }
    if effects.contains(.word), let word, !scrolling, bn % 2 == 0 || bf < 0.5 {
      let size = 22 + 6 * (1 - bf)
      let font = NSFont.systemFont(ofSize: size, weight: .black)
      let shadow = NSShadow()
      shadow.shadowColor = hueColor(1, 1); shadow.shadowBlurRadius = 6; shadow.shadowOffset = .zero
      let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: hueColor(bn, 1, shift: time * 0.3), .shadow: shadow,
                                                  .strokeColor: NSColor.white, .strokeWidth: -2]
      let str = word as NSString
      let sz = str.size(withAttributes: attrs)
      str.draw(at: NSPoint(x: (w - sz.width) / 2, y: (h - sz.height) / 2), withAttributes: attrs)
    }
  }
}

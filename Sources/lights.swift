// Jeux de lumière des titres likés : chaque like a son propre spectacle (type, position, couleurs, rythme),
// inspiré des feux d'artifice, boules disco, phares, stroboscopes… Remplace le flash plein écran identique pour tous.
import Cocoa

enum LightKind: Int, CaseIterable {
  case strobeZone, fireworks, disco, lighthouse, searchlights, police, glitter, rings, chaser, flashbulbs, lightning, sunburst
  var label: String {
    ["strobo par zones", "feux d'artifice", "spots disco", "phare", "projecteurs croisés", "gyrophare", "paillettes",
     "ondes", "chenillard", "flashs photo", "éclairs", "soleil tournant"][rawValue]
  }
}

struct LightShow {
  var kinds: [LightKind]
  var anchor: CGFloat     // position principale (0 = gauche, 1 = droite)
  var colorMode: Int      // 0 blanc, 1 teintes du titre, 2 arc-en-ciel, 3 chaud, 4 froid
  var every: CGFloat      // 1 = à chaque temps, 2 = un temps sur deux, 0.5 = double
  var offbeat: Bool
  var speed: CGFloat
}

extension LightShow {
  /// Empreinte : deux titres likés n'ont jamais la même.
  var signature: String { "\(kinds.map(\.rawValue))|\(anchor)|\(colorMode)|\(every)|\(offbeat)" }
}

/// Spectacles des titres likés écrits à la main, tous différents (tirés une fois, dans l'ordre des identifiants).
let uniqueLightShows: [String: LightShow] = {
  var out: [String: LightShow] = [:], used = Set<String>()
  for id in handmadeStories.keys.sorted() {
    guard let info = handmadeLikeInfo(trackId: id, title: "", artist: "") else { continue }
    var salt: UInt64 = 0
    var show = rollLightShow(info, salt: 0)
    while used.contains(show.signature) { salt += 1; show = rollLightShow(info, salt: salt) }
    used.insert(show.signature); out[id] = show
  }
  return out
}()

func lightShow(for like: LikeInfo, trackId: String? = nil) -> LightShow {
  if let id = trackId, let s = uniqueLightShows[id] { return s }
  return rollLightShow(like, salt: 0)
}

func rollLightShow(_ like: LikeInfo, salt: UInt64) -> LightShow {
  var rng = SeededRNG(seed: like.seed &+ 0x51_6E_75 &+ salt &* 0x9E37_79B9)
  let all = LightKind.allCases
  var kinds = [all[Int(rng.next() % UInt64(all.count))]]
  // Le 2e effet reprend l'esprit des effets choisis pour le titre (strobe → flashs, pulse → ondes…)
  var second: [LightKind] = []
  if like.effects.contains(.strobe) { second += [.strobeZone, .flashbulbs, .lightning, .police] }
  if like.effects.contains(.pulse) { second += [.rings, .disco, .sunburst] }
  if like.effects.contains(.fireworks) { second += [.fireworks] }
  if like.effects.contains(.lasers) { second += [.searchlights, .lighthouse] }
  if second.isEmpty, rng.next() % 2 == 0 { second = all }
  second.removeAll { $0 == kinds[0] }
  if !second.isEmpty { kinds.append(second[Int(rng.next() % UInt64(second.count))]) }
  let anchors: [CGFloat] = [0.1, 0.25, 0.5, 0.75, 0.9]
  return LightShow(kinds: kinds, anchor: anchors[Int(rng.next() % 5)], colorMode: Int(rng.next() % 5),
                   every: [1, 1, 2, 0.5][Int(rng.next() % 4)], offbeat: rng.next() % 3 == 0,
                   speed: 0.6 + CGFloat(rng.next() % 100) / 100)
}

private func r01(_ i: Int, _ k: Int) -> CGFloat {
  var x = UInt64(bitPattern: Int64(i &* 7919 &+ k &* 104_729))
  x = (x ^ (x >> 30)) &* 0xBF58_476D_1CE4_E5B9
  x = (x ^ (x >> 27)) &* 0x94D0_49BB_1331_11EB
  return CGFloat((x ^ (x >> 31)) % 10_000) / 10_000
}

extension SceneView {
  func lightColor(_ show: LightShow, _ i: Int, _ a: CGFloat) -> NSColor {
    switch show.colorMode {
    case 0: return NSColor(white: 1, alpha: a)
    case 1: return hueColor(i, a, shift: CGFloat(i % 3) * 0.04)
    case 2: return NSColor(calibratedHue: (CGFloat(i) * 0.13 + time * 0.2).truncatingRemainder(dividingBy: 1), saturation: 0.8, brightness: 1, alpha: a)
    case 3: return NSColor(calibratedHue: 0.03 + r01(i, 9) * 0.12, saturation: 0.75, brightness: 1, alpha: a)
    default: return NSColor(calibratedHue: 0.5 + r01(i, 9) * 0.2, saturation: 0.7, brightness: 1, alpha: a)
    }
  }

  func drawLightShow(_ w: CGFloat) {
    guard let like else { return }
    let show = lightShow(for: like, trackId: like.trackId)
    let h = bounds.height
    var b = beatTime * bpm / 60 / show.every
    if show.offbeat { b += 0.5 }
    let n = Int(floor(b)), f = b - floor(b)
    guard let ctx = NSGraphicsContext.current else { return }
    let op = ctx.compositingOperation
    ctx.compositingOperation = .plusLighter // la lumière s'ajoute, comme un vrai projecteur
    for kind in show.kinds { drawLight(kind, show, w, h, n, f) }
    ctx.compositingOperation = op
  }

  private func glow(_ c: NSColor, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
    for k in 0..<3 {
      let rr = r * (1 - CGFloat(k) * 0.3)
      c.withAlphaComponent(c.alphaComponent * (0.25 + CGFloat(k) * 0.25)).setFill()
      NSBezierPath(ovalIn: NSRect(x: x - rr, y: y - rr, width: rr * 2, height: rr * 2)).fill()
    }
  }

  private func beam(_ c: NSColor, _ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ len: CGFloat, _ spread: CGFloat) {
    let p = NSBezierPath()
    p.move(to: NSPoint(x: x, y: y))
    p.line(to: NSPoint(x: x + cos(a - spread) * len, y: y + sin(a - spread) * len))
    p.line(to: NSPoint(x: x + cos(a + spread) * len, y: y + sin(a + spread) * len))
    p.close()
    c.setFill(); p.fill()
  }

  private func drawLight(_ kind: LightKind, _ s: LightShow, _ w: CGFloat, _ h: CGFloat, _ n: Int, _ f: CGFloat) {
    let ax = w * s.anchor
    switch kind {
    case .strobeZone: // flash sur une portion d'écran qui saute d'une zone à l'autre
      guard f < 0.14 else { return }
      let zones = 4
      let z = (n * 3 + Int(s.anchor * 10)) % zones
      let zw = w / CGFloat(zones)
      lightColor(s, n, 0.75 * (1 - f / 0.14)).setFill()
      NSRect(x: CGFloat(z) * zw, y: 0, width: zw, height: h).fill()
      if n % 4 == 0 { NSColor(white: 1, alpha: 0.4 * (1 - f / 0.14)).setFill(); NSRect(x: 0, y: 0, width: w, height: h).fill() }
    case .fireworks: // bouquets qui éclatent à des endroits différents à chaque temps
      for k in 0..<2 {
        let bn = n - k
        let ff = f + CGFloat(k)
        guard ff < 1.6 else { continue }
        let cx = w * (0.08 + r01(bn, 1) * 0.84), cy = h * (0.45 + r01(bn, 2) * 0.35)
        let rad = 8 + ff * 34
        let fade = max(0, 1 - ff / 1.6)
        NSGraphicsContext.current?.compositingOperation = .sourceOver // étincelles pleines, visibles même sur ciel clair
        defer { NSGraphicsContext.current?.compositingOperation = .plusLighter }
        for i in 0..<20 {
          let a = CGFloat(i) / 20 * 2 * .pi + r01(bn, 3)
          let px = cx + cos(a) * rad, py = cy + sin(a) * rad * 0.55 - ff * ff * 5
          lightColor(s, bn + i % 3, fade).setFill()
          NSRect(x: px - 1, y: py - 1, width: 3, height: 3).fill()
          lightColor(s, bn + i % 3, fade * 0.6).setFill()
          NSRect(x: cx + cos(a) * rad * 0.7, y: cy + sin(a) * rad * 0.38 - ff * ff * 4, width: 2, height: 2).fill()
          NSRect(x: cx + cos(a) * rad * 0.45, y: cy + sin(a) * rad * 0.25 - ff * ff * 3, width: 1, height: 1).fill()
        }
        if ff < 0.15 { glow(NSColor(white: 1, alpha: 0.9), cx, cy, 12) }
      }
    case .disco: // boule à facettes : taches colorées qui tournent sur tout l'écran
      let bx = ax, by = h - 3
      for i in 0..<9 {
        let a = time * s.speed * 0.8 + CGFloat(i) * 0.7
        let sx = bx + sin(a) * w * 0.45, sy = h * 0.35 + cos(a * 1.3) * h * 0.3
        let c = lightColor(s, i + (n % 4), i % 2 == n % 2 ? 0.55 : 0.3)
        let p = NSBezierPath(); p.move(to: NSPoint(x: bx, y: by)); p.line(to: NSPoint(x: sx, y: sy)); p.lineWidth = 1
        c.withAlphaComponent(0.15).setStroke(); p.stroke()
        glow(c, sx, sy, 8)
      }
      glow(NSColor(white: 1, alpha: 0.6), bx, by, 3 + (f < 0.2 ? 2 : 0))
    case .lighthouse: // phare : tour rayée, faisceau qui tourne, éblouissement quand il nous fait face
      let a = time * s.speed * 1.6
      let proj = cos(a)
      let ly = h * 0.7
      beam(lightColor(s, 0, 0.5 * abs(proj) + 0.08), ax, ly, proj > 0 ? 0 : .pi, w * 0.55 * abs(proj) + 10, 0.12 + 0.25 * (1 - abs(proj)))
      if abs(proj) < 0.2 { glow(NSColor(white: 1, alpha: 0.8 * (1 - abs(proj) / 0.2)), ax, ly, 16) }
      for i in 0..<4 { // la tour
        let c = i % 2 == 0 ? NSColor(calibratedRed: 0.8, green: 0.1, blue: 0.1, alpha: 0.6) : NSColor(white: 0.9, alpha: 0.5)
        c.setFill(); NSRect(x: ax - 2.5 + CGFloat(i) * 0.3, y: CGFloat(i) * 4.5, width: 5 - CGFloat(i) * 0.6, height: 4.5).fill()
      }
      glow(NSColor(calibratedHue: 0.14, saturation: 0.5, brightness: 1, alpha: 0.9), ax, ly, 2.5)
    case .searchlights: // projecteurs de cinéma qui se croisent depuis le sol
      for i in 0..<3 {
        let ox = w * (0.15 + 0.35 * CGFloat(i)) + (s.anchor - 0.5) * 60
        let a = CGFloat.pi / 2 + sin(time * s.speed * 1.2 + CGFloat(i) * 2.1) * 0.9
        beam(lightColor(s, i, 0.3), ox, 0, a, 140, 0.11)
        beam(lightColor(s, i, 0.5), ox, 0, a, 140, 0.035)
      }
    case .police: // gyrophare : deux feux qui alternent, double flash
      let left = n % 2 == 0
      let on = f < 0.12 || (f > 0.22 && f < 0.32)
      guard on else { return }
      let x1 = w * min(s.anchor, 1 - s.anchor) + 12, x2 = w - x1
      let red = NSColor(calibratedRed: 1, green: 0.1, blue: 0.15, alpha: 0.85), blue = NSColor(calibratedRed: 0.15, green: 0.35, blue: 1, alpha: 0.85)
      glow(left ? red : blue, left ? x1 : x2, h / 2, 18)
      (left ? red : blue).withAlphaComponent(0.12).setFill()
      NSRect(x: left ? 0 : w / 2, y: 0, width: w / 2, height: h).fill()
    case .glitter: // paillettes qui scintillent un peu partout
      for i in 0..<60 {
        let ph = (f + r01(i, 5)).truncatingRemainder(dividingBy: 1)
        guard ph < 0.25 else { continue }
        let x = r01(i, 6 + n % 7) * w, y = 2 + r01(i, 7 + n % 5) * (h - 4)
        let a = 1 - ph / 0.25
        let c = lightColor(s, i, a)
        c.setFill()
        NSRect(x: x - 3, y: y, width: 7, height: 1).fill()
        NSRect(x: x, y: y - 3, width: 1, height: 7).fill()
        NSRect(x: x - 1, y: y - 1, width: 3, height: 3).fill()
      }
    case .rings: // ondes rondes depuis le point d'ancrage
      for k in 0..<3 {
        let ff = (f + CGFloat(k) / 3).truncatingRemainder(dividingBy: 1)
        let r = 4 + ff * 70
        let p = NSBezierPath(ovalIn: NSRect(x: ax - r, y: h / 2 - r * 0.45, width: r * 2, height: r * 0.9))
        p.lineWidth = 2.5 * (1 - ff) + 0.5
        lightColor(s, n + k, 0.8 * (1 - ff)).setStroke(); p.stroke()
      }
      if f < 0.1 { glow(lightColor(s, n, 0.7), ax, h / 2, 7) }
    case .chaser: // chenillard : une rangée d'ampoules en haut, la lumière court
      let bulbs = 20
      let dir = (n / 4) % 2 == 0
      let head = Int(f * CGFloat(bulbs))
      for i in 0..<bulbs {
        let idx = dir ? i : bulbs - 1 - i
        let d = (head - idx + bulbs) % bulbs
        let a: CGFloat = d < 4 ? 0.9 - CGFloat(d) * 0.2 : 0.12
        let x = (CGFloat(i) + 0.5) * w / CGFloat(bulbs)
        let c = lightColor(s, i, (n % 4 == 0 && f < 0.1) ? 1 : a)
        glow(c, x, h - 3, 4.5)
        glow(c, w - x, 3, 4.5) // rangée du bas, en sens inverse
      }
    case .flashbulbs: // flashs d'appareils photo au hasard, comme sur un tapis rouge
      for i in 0..<4 {
        let t0 = r01(n * 4 + i, 11)
        let ph = f - t0
        guard ph >= 0, ph < 0.18 else { continue }
        let x = r01(n * 4 + i, 12) * w, y = h * (0.3 + r01(n * 4 + i, 13) * 0.5)
        let a = 1 - ph / 0.18
        glow(NSColor(white: 1, alpha: a), x, y, 9)
        NSColor(white: 1, alpha: a).setFill()
        NSRect(x: x - 12, y: y, width: 24, height: 1).fill()
        NSRect(x: x, y: y - 6, width: 1, height: 12).fill()
      }
    case .lightning: // éclair zigzag tous les 4 temps, avec flash
      guard n % 4 == 0, f < 0.3 else { return }
      let x0 = w * (0.1 + r01(n, 21) * 0.8)
      let p = NSBezierPath()
      var x = x0, y = h
      p.move(to: NSPoint(x: x, y: y))
      var i = 0
      while y > 0 { y -= 5; x += (r01(n * 10 + i, 22) - 0.5) * 14; p.line(to: NSPoint(x: x, y: y)); i += 1 }
      let a = 1 - f / 0.3
      p.lineWidth = 3; lightColor(s, n, 0.4 * a).setStroke(); p.stroke()
      p.lineWidth = 1; NSColor(white: 1, alpha: a).setStroke(); p.stroke()
      if f < 0.08 { NSColor(white: 1, alpha: 0.35).setFill(); NSRect(x: 0, y: 0, width: w, height: h).fill() }
    case .sunburst: // rayons qui tournent autour du point d'ancrage et brillent sur le temps
      let rays = 12
      for i in 0..<rays {
        let a = CGFloat(i) / CGFloat(rays) * 2 * .pi + time * s.speed * 0.5
        beam(lightColor(s, i, (0.12 + 0.25 * (1 - f)) * (i % 2 == 0 ? 1 : 0.5)), ax, h / 2, a, 220, 0.06)
      }
    }
  }
}

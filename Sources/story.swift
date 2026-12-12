// Petites histoires des titres likés : le héros vient du titre, la légende raconte l'histoire
// avec le nom de l'artiste, et un seul personnage de la bande (lutin, moine, pingouin…) l'accompagne.
import Cocoa

struct StoryAct {
  let verb: String
  let emoji: String
  let caption: String
}

struct Story {
  let sidekick: String
  let hero: String
  let hues: [CGFloat]
  let bpm: CGFloat
  let effects: Set<Effect>
  let acts: [StoryAct]
  var world = "space"
  var props: [String] = []
  /// Personnages en plus dans l'histoire principale, et histoires parallèles.
  var mainExtras: [String] = []
  var plots: [Plot] = []

  /// « compagnon|héros|teinte1,teinte2|tempo|effets|verbe:emoji:légende~… »
  init?(spec: String) {
    let p = spec.components(separatedBy: "|")
    guard p.count >= 6 else { return nil }
    sidekick = p[0]
    hero = p[1]
    let h = p[2].split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }.map { CGFloat($0) }
    hues = h.count >= 2 ? Array(h.prefix(2)) : [0.8, 0.1]
    bpm = CGFloat(Double(p[3]) ?? 120)
    effects = Set(p[4].split(separator: ",").compactMap { Effect(rawValue: $0.trimmingCharacters(in: .whitespaces)) })
    acts = p[5...].joined(separator: "|").components(separatedBy: "~").compactMap { a in
      let f = a.split(separator: ":", maxSplits: 2, omittingEmptySubsequences: false).map(String.init)
      guard f.count == 3 else { return nil }
      return StoryAct(verb: f[0].trimmingCharacters(in: .whitespaces), emoji: f[1].trimmingCharacters(in: .whitespaces), caption: f[2].trimmingCharacters(in: .whitespaces))
    }
    if acts.isEmpty { return nil }
  }
}

/// Une histoire (principale ou parallèle) : un meneur, ce avec quoi il interagit, des figurants et 4 actes.
struct Plot {
  let lead: String
  let hero: String
  let extras: [String]
  let acts: [StoryAct]
}

/// Histoires parallèles et figurants (fichier plots.json) : identifiant Spotify → {main_extra, plots}.
let handmadePlots: [String: ([String], [Plot])] = {
  guard let url = Bundle.main.url(forResource: "plots", withExtension: "json"), let d = try? Data(contentsOf: url),
        let m = (try? JSONSerialization.jsonObject(with: d)) as? [String: [String: Any]] else { return [:] }
  var out: [String: ([String], [Plot])] = [:]
  for (id, v) in m {
    let extras = v["main_extra"] as? [String] ?? []
    var plots: [Plot] = []
    for p in v["plots"] as? [[String: Any]] ?? [] {
      let acts: [StoryAct] = (p["acts"] as? [[String]] ?? []).compactMap { a in a.count == 3 ? StoryAct(verb: a[0], emoji: a[1], caption: a[2]) : nil }
      guard !acts.isEmpty, let lead = p["lead"] as? String else { continue }
      plots.append(Plot(lead: lead, hero: p["hero"] as? String ?? "", extras: p["extras"] as? [String] ?? [], acts: acts))
    }
    out[id] = (extras, plots)
  }
  return out
}()

/// Histoires écrites pour chaque titre liké (fichier stories.json de l'app) : identifiant Spotify → spec.
let handmadeStories: [String: Story] = {
  guard let url = Bundle.main.url(forResource: "stories", withExtension: "json"),
        let d = try? Data(contentsOf: url), let m = try? JSONDecoder().decode([String: String].self, from: d) else { return [:] }
  var out: [String: Story] = [:]
  for (id, spec) in m {
    guard var s = Story(spec: spec) else { continue }
    if let (world, props) = handmadeWorlds[id] { s.world = world; s.props = props }
    if let (extras, plots) = handmadePlots[id] { s.mainExtras = extras; s.plots = Array(plots.prefix(2)) }
    out[id] = s
  }
  return out
}()

/// Emoji transformés en vrai pixel art : dessinés en 13 × 13, couleurs réduites et saturées,
/// pixels pleins (pas de transparence partielle) et contour sombre d'un pixel, comme les autres personnages.
private var emojiCache: [String: NSImage] = [:]
private func pixelEmoji(_ e: String) -> NSImage? {
  if let img = emojiCache[e] { return img }
  let n = 13
  guard let src = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: n, pixelsHigh: n, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                   isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let ctx = NSGraphicsContext(bitmapImageRep: src) else { return nil }
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = ctx
  let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11)]
  let str = e as NSString
  let sz = str.size(withAttributes: attrs)
  str.draw(at: NSPoint(x: (CGFloat(n) - sz.width) / 2, y: (CGFloat(n) - sz.height) / 2 + 0.5), withAttributes: attrs)
  ctx.flushGraphics()
  NSGraphicsContext.restoreGraphicsState()
  let m = n + 2
  guard let out = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: m, pixelsHigh: m, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                   isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
  var solid = [[Bool]](repeating: [Bool](repeating: false, count: m), count: m)
  func q(_ v: CGFloat) -> CGFloat { (v * 4).rounded() / 4 }
  for y in 0..<n {
    for x in 0..<n {
      guard let c = src.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB), c.alphaComponent > 0.45 else { continue }
      var hh: CGFloat = 0, ss: CGFloat = 0, bb: CGFloat = 0, aa: CGFloat = 0
      c.getHue(&hh, saturation: &ss, brightness: &bb, alpha: &aa)
      let pc = NSColor(deviceHue: (hh * 16).rounded() / 16, saturation: q(min(1, ss * 1.25)), brightness: q(max(0.15, min(1, bb * 1.1))), alpha: 1)
      out.setColor(pc, atX: x + 1, y: y + 1)
      solid[y + 1][x + 1] = true
    }
  }
  let outline = NSColor(deviceRed: 0.07, green: 0.05, blue: 0.12, alpha: 1)
  let clear = NSColor(deviceRed: 0, green: 0, blue: 0, alpha: 0)
  for y in 0..<m {
    for x in 0..<m where !solid[y][x] {
      let near = [(0, 1), (0, -1), (1, 0), (-1, 0)].contains { d in
        let yy = y + d.0, xx = x + d.1
        return yy >= 0 && yy < m && xx >= 0 && xx < m && solid[yy][xx]
      }
      out.setColor(near ? outline : clear, atX: x, y: y)
    }
  }
  let img = NSImage(size: NSSize(width: m, height: m))
  img.addRepresentation(out)
  emojiCache[e] = img
  return img
}

/// Nombre pseudo-aléatoire stable dans [0, 1).
func rnd(_ i: Int, _ k: Int) -> CGFloat {
  let v = sin(CGFloat(i) * 12.9898 + CGFloat(k) * 78.233) * 43758.5453
  return v - floor(v)
}

func ease(_ x: CGFloat) -> CGFloat { let c = min(1, max(0, x)); return 1 - (1 - c) * (1 - c) }

extension SceneView {
  var outroLength: CGFloat { CGFloat(outroDuration) }

  /// Acte en cours, temps écoulé dans l'acte et durée de l'acte.
  func currentAct(_ acts: [StoryAct]) -> (StoryAct, CGFloat, CGFloat) {
    let n = acts.count
    if storyAct == 0 || n == 1 { return (acts[0], time, CGFloat(max(introDuration, 8))) } // 1er acte : pendant que le titre défile
    let d = outroLength / CGFloat(n - 1)
    let i = min(n - 2, Int(time / d))
    return (acts[i + 1], time - CGFloat(i) * d, d)
  }

  func emoji(_ e: String, x: CGFloat, y: CGFloat, size: CGFloat = 24, alpha: CGFloat = 1, flip: Bool = false, angle: CGFloat = 0) {
    guard !e.isEmpty, let img = pixelEmoji(e), let ctx = NSGraphicsContext.current else { return }
    ctx.saveGraphicsState()
    ctx.imageInterpolation = .none
    let t = NSAffineTransform()
    t.translateX(by: x + size / 2, yBy: y + size / 2)
    if angle != 0 { t.rotate(byRadians: angle) }
    if flip { t.scaleX(by: -1, yBy: 1) }
    t.concat()
    img.draw(in: NSRect(x: -size / 2, y: -size / 2, width: size, height: size), from: .zero, operation: .sourceOver, fraction: alpha)
    ctx.restoreGraphicsState()
  }

  func characterSprite(_ name: String) -> Sprite? {
    switch name {
    case "lutin": return lutin
    case "monk": return monk
    case "penguin": return penguin
    case "banana": return dancingBanana
    case "mechanic": return mechanic
    case "cat": return cat
    case "ghost": return ghost
    case "bird": return bird
    case "zombie": return zombie
    case "robot": return robot
    case "alien": return alien
    case "rat": return rat
    case "horse": return horse
    case "skull": return skull
    case "bride": return bride
    case "groom": return groom
    default: return nil
    }
  }

  /// Un personnage (sprite de la bande ou emoji en pixel art) : x à gauche, hop = hauteur du saut en points.
  func sidekick(_ name: String, x: CGFloat, hop: CGFloat = 0, flip: Bool = false, y: CGFloat = 2, phase: CGFloat = 0, tintHue: CGFloat? = nil) {
    guard let sp = characterSprite(name) else {
      emoji(name, x: x, y: y + hop, size: 20, flip: flip)
      return
    }
    var a = Actor(sprite: sp, x: x, baseY: (y + hop) / pixel, vx: 0, phase: phase, kind: .still, flipped: flip)
    if name == "lutin" { a.tint = ["r": NSColor(calibratedHue: tintHue ?? hues[1], saturation: 0.85, brightness: 1, alpha: 1)] }
    drawSprite(a)
  }

  /// Figurants : chacun fait sa propre chose (danse, saute, se promène, dort, applaudit, court, tourne, vole, se dandine).
  func drawExtras(_ extras: [String], seed: Int, _ w: CGFloat) {
    let t: CGFloat = time
    for (j, name) in extras.enumerated() {
      let jj = CGFloat(j)
      let base: CGFloat = w * (0.06 + 0.84 * rnd(seed + j, 301))
      let behavior: Int = (seed + j * 5) % 9
      let ph: CGFloat = rnd(seed + j, 302) * 6
      let hue: CGFloat = rnd(seed + j, 303)
      var x: CGFloat = base, y: CGFloat = 2, hop: CGFloat = 0, flip = j % 2 == 1
      switch behavior {
      case 0:
        hop = abs(sin(beatFraction * .pi)) * 4
        flip = (beatNumber + j) % 2 == 0
      case 1:
        let c: CGFloat = (t * 0.8 + ph).truncatingRemainder(dividingBy: 1)
        hop = c < 0.4 ? sin(c / 0.4 * .pi) * 10 : 0
      case 2:
        x = base + sin(t * 0.7 + ph) * 25
        flip = cos(t * 0.7 + ph) < 0
        hop = abs(sin(t * 9 + ph)) * 1.5
      case 3:
        let zc: CGFloat = (t * 0.5 + ph).truncatingRemainder(dividingBy: 1)
        ("z" as NSString).draw(at: NSPoint(x: base + 12 + zc * 8, y: 14 + zc * 8), withAttributes: [.font: NSFont.systemFont(ofSize: 6, weight: .bold), .foregroundColor: NSColor(white: 1, alpha: 1 - zc)])
      case 4:
        hop = abs(sin(t * 11 + ph)) * 2.5
      case 5:
        let span: CGFloat = w + 40
        x = (t * (40 + hue * 30) + base).truncatingRemainder(dividingBy: span) - 20
        hop = abs(sin(t * 14 + ph)) * 2
        flip = false
      case 6:
        flip = Int(t * 4 + ph) % 2 == 0
        hop = abs(sin(t * 8)) * 1
      case 7:
        y = 9 + sin(t * 2 + ph) * 4
        x = base + sin(t * 0.5 + ph) * 15
      default:
        hop = abs(sin(t * 3 + ph)) * 1
      }
      sidekick(name, x: x, hop: hop, flip: flip, y: y, phase: jj, tintHue: hue)
    }
  }

  func burst(cx: CGFloat, cy: CGFloat, age: CGFloat, hue: CGFloat, seed: Int) {
    guard age >= 0, age < 0.9 else { return }
    for k in 0..<22 {
      let a: CGFloat = CGFloat(k) / 22 * 2 * .pi + rnd(seed, k)
      let sp: CGFloat = 25 + rnd(seed, k + 50) * 30
      let dx: CGFloat = cos(a) * sp * age * 1.6
      let dy: CGFloat = sin(a) * sp * age * 0.6
      let fall: CGFloat = age * age * 8
      let x: CGFloat = cx + dx, y: CGFloat = cy + dy - fall
      let bh: CGFloat = (hue + rnd(seed, k) * 0.15).truncatingRemainder(dividingBy: 1)
      NSColor(calibratedHue: bh, saturation: 0.8, brightness: 1, alpha: 1 - age / 0.9).setFill()
      NSRect(x: x, y: y, width: 2, height: 2).fill()
    }
  }

  func fireworks(_ w: CGFloat, _ t: CGFloat, every: CGFloat = 0.55, hues: [CGFloat]) {
    let n = Int(t / every)
    for i in max(0, n - 2)...n {
      let bx: CGFloat = 20 + rnd(i, 1) * (w - 40)
      let by: CGFloat = 12 + rnd(i, 2) * 12
      let age: CGFloat = t - CGFloat(i) * every
      burst(cx: bx, cy: by, age: age, hue: hues[i % hues.count], seed: i)
    }
  }

  // MARK: Dessin

  func drawStory(_ story: Story, _ w: CGFloat) {
    let h = bounds.height
    // Univers du morceau + accessoires géants, petite pulsation lumineuse sur le tempo
    let seed = Int(truncatingIfNeeded: stableHash(story.hero + story.world) % 100_000)
    drawWorld(story.world, hues: story.hues, seed: seed, w)
    drawProps(story.props, seed: seed, w)
    box(NSColor(white: 1, alpha: 0.05 * (1 - beatFraction)), 0, 0, w, h)

    // 2 ou 3 histoires côte à côte ; la principale a la zone la plus large
    let main = Plot(lead: story.sidekick, hero: story.hero, extras: story.mainExtras, acts: story.acts)
    var plots: [Plot] = [main] + story.plots
    let widths: [CGFloat]
    switch plots.count {
    case 1: widths = [1]
    case 2: widths = [0.56, 0.44]
    default: widths = [0.46, 0.27, 0.27]
    }
    var order = Array(0..<plots.count)
    if plots.count > 1 { let r = seed % plots.count; order = Array(order[r...] + order[..<r]) }
    var x0: CGFloat = 0
    var zones: [(Plot, CGFloat, CGFloat)] = []
    for i in order {
      let zw: CGFloat = w * widths[i]
      zones.append((plots[i], x0, zw))
      x0 += zw
    }
    plots = []
    for (k, z) in zones.enumerated() {
      let (plot, zx, zw) = z
      NSGraphicsContext.saveGraphicsState()
      let tr = NSAffineTransform()
      tr.translateX(by: zx, yBy: 0)
      tr.concat()
      NSRect(x: 0, y: 0, width: zw, height: h).clip()
      drawExtras(plot.extras, seed: seed + k * 31, zw)
      drawPlot(plot, story: story, zw)
      NSGraphicsContext.restoreGraphicsState()
      if k > 0 { // fine séparation entre deux histoires
        for yy in stride(from: CGFloat(1), to: h, by: 4) { box(NSColor(white: 1, alpha: 0.18), zx, yy, 1, 2) }
      }
    }
  }

  func drawPlot(_ plot: Plot, story: Story, _ w: CGFloat) {
    let h = bounds.height
    let (act, t, d) = currentAct(plot.acts)
    let u = min(1, t / d)
    let hero = plot.hero.isEmpty ? story.hero : plot.hero
    let e = act.emoji.isEmpty ? hero : act.emoji
    let beat = beatFraction
    let hop = abs(sin(beat * .pi)) * 5
    let hue0 = story.hues[0], hue1 = story.hues[1]

    switch act.verb {
    case "enter":
      let travel: CGFloat = (w * 0.42 + 20) * ease(t / 2)
      let hx: CGFloat = w + 20 - travel
      let jig: CGFloat = t < 2 ? abs(sin(t * 8)) * 3 : 0
      emoji(e, x: hx, y: 2 + jig)
      sidekick(plot.lead, x: w * 0.32, hop: t > 2 ? hop : 0)
      if t > 2 {
        let ey: CGFloat = 16 + abs(sin(t * 6)) * 2
        ("!" as NSString).draw(at: NSPoint(x: w * 0.32 + 5, y: ey), withAttributes: [.font: NSFont.systemFont(ofSize: 12, weight: .black), .foregroundColor: NSColor.yellow])
      }
    case "meet":
      let k = ease(u * 2)
      let skx: CGFloat = w * 0.15 + (w * 0.3 - 16) * k
      let hx: CGFloat = w * 0.85 - (w * 0.4 - 4) * k
      let walk: CGFloat = abs(sin(t * 10)) * 2
      sidekick(plot.lead, x: skx, hop: k >= 1 ? hop : walk)
      emoji(e, x: hx, y: 2)
      if k >= 1 {
        for i in 0..<6 {
          let a = (t * 0.6 + CGFloat(i) / 6).truncatingRemainder(dividingBy: 1)
          let wob: CGFloat = sin(a * 9 + CGFloat(i)) * 10
          emoji("❤️", x: w * 0.45 - 4 + wob, y: 6 + a * 24, size: 9, alpha: 1 - a)
        }
      }
    case "chase", "flee":
      let span = w + 140
      var base = (t * 150).truncatingRemainder(dividingBy: span) - 70
      if act.verb == "flee" { base = w - base }
      let right = act.verb == "chase"
      sidekick(plot.lead, x: base, hop: abs(sin(t * 14)) * 4, flip: !right)
      emoji(e, x: right ? base - 50 : base + 40, y: 2 + abs(sin(t * 12)) * 3, flip: right)
      NSColor(white: 1, alpha: 0.5).setFill()
      for k in 0..<3 {
        let off: CGFloat = CGFloat(k) * 6
        let lx: CGFloat = right ? base - 8 - off : base + 22 + off
        NSRect(x: lx, y: 6 + CGFloat(k) * 4, width: 4, height: 1).fill()
      }
    case "fly":
      let x = -24 + (w + 48) * u
      for k in 1...8 {
        let kk = CGFloat(k)
        let hueK: CGFloat = (kk / 8 + time).truncatingRemainder(dividingBy: 1)
        NSColor(calibratedHue: hueK, saturation: 0.8, brightness: 1, alpha: 1 - kk / 8).setFill()
        let ty: CGFloat = 18 + sin((t - kk * 0.05) * 3) * 5
        NSRect(x: x - kk * 5, y: ty, width: 2, height: 2).fill()
      }
      emoji(e, x: x, y: 11 + sin(t * 3) * 5, size: 16, flip: true)
      sidekick(plot.lead, x: w * 0.5 - 8, hop: hop * 0.6, flip: x < w * 0.5)
    case "rain":
      for i in 0..<20 {
        let sp = 14 + rnd(i, 3) * 16
        let prog: CGFloat = (t * sp + rnd(i, 4) * 40).truncatingRemainder(dividingBy: h + 18)
        let y: CGFloat = h + 6 - prog
        let rx: CGFloat = rnd(i, 5) * (w - 12)
        let ang: CGFloat = sin(t * 2 + CGFloat(i)) * 0.4
        emoji(e, x: rx, y: y, size: 11, angle: ang)
      }
      let swing: CGFloat = sin(t * 1.4) * w * 0.35
      let sx: CGFloat = w * 0.5 + swing
      let jump: CGFloat = abs(sin(t * 12)) * 3
      sidekick(plot.lead, x: sx, hop: jump, flip: cos(t * 1.4) < 0)
    case "grow":
      let size = 18 + 52 * ease(u * 1.4)
      let gy: CGFloat = 2 - max(0, size - 26) * 0.35
      emoji(e, x: w * 0.55 - size / 2, y: gy, size: size)
      let shiver: CGFloat = u > 0.3 ? sin(t * 40) * 1.5 : 0
      sidekick(plot.lead, x: w * 0.2 + shiver)
    case "boom":
      let tb: CGFloat = 1.3
      if t < tb {
        let rumble: CGFloat = sin(t * 30) * t
        emoji(hero, x: w * 0.5 - 9, y: 2 + rumble, size: 18)
        sidekick(plot.lead, x: w * 0.25)
      } else {
        let a = t - tb
        let sz = 20 + 70 * ease(a * 1.5)
        emoji(act.emoji.isEmpty ? "💥" : act.emoji, x: w * 0.5 - sz / 2, y: h / 2 - sz / 2, size: sz, alpha: max(0, 1 - a / 3.5))
        for k in 0..<12 {
          let ang = CGFloat(k) / 12 * 2 * .pi
          let fx: CGFloat = w * 0.5 + cos(ang) * a * 90
          let fy: CGFloat = 12 + sin(ang) * a * 25 - a * a * 6
          emoji(hero, x: fx, y: fy, size: 9, angle: a * 6 + CGFloat(k))
        }
        sidekick(plot.lead, x: max(4, w * 0.25 - a * 40), hop: max(0, 10 - a * 6))
        if a < 0.35 { NSColor(white: 1, alpha: 0.9 * (1 - a / 0.35)).setFill(); NSRect(x: 0, y: 0, width: w + 400, height: h).fill() }
      }
    case "dance":
      for k in 0..<7 {
        let kk = CGFloat(k)
        let dh: CGFloat = (kk / 7 + CGFloat(beatNumber) * 0.13).truncatingRemainder(dividingBy: 1)
        NSColor(calibratedHue: dh, saturation: 0.9, brightness: 1, alpha: 0.35).setFill()
        NSBezierPath(ovalIn: NSRect(x: w * kk / 7 + 10, y: 0, width: 30, height: 5)).fill()
      }
      let flip = beatNumber % 2 == 0
      sidekick(plot.lead, x: w * 0.4, hop: hop, flip: flip)
      emoji(e, x: w * 0.55, y: 2 + hop, flip: !flip)
      emoji("🎵", x: w * 0.48, y: 16 + sin(t * 4) * 3, size: 9)
    case "ride", "swim", "drive", "space":
      let isRide = act.verb == "ride"
      var x: CGFloat = (w + 80) * u - 40
      var y: CGFloat = abs(sin(t * 7)) * 2 + 2
      if act.verb == "swim" {
        y = 3 + sin(t * 3) * 1.5
      } else if act.verb == "drive" {
        x = w * 0.4 + sin(t * 0.9) * 40
        NSColor(white: 0.3, alpha: 1).setFill(); NSRect(x: 0, y: 0, width: w, height: 4).fill()
        NSColor.white.setFill()
        let scroll: CGFloat = (t * 220).truncatingRemainder(dividingBy: 70)
        for k in 0..<12 { NSRect(x: CGFloat(k) * 70 - scroll, y: 1.5, width: 18, height: 1).fill() }
        y = 3 + abs(sin(t * 15)) * 0.8
      } else if act.verb == "space" {
        x = w * 0.42 + sin(t * 1.2) * 40; y = 7 + sin(t * 2) * 4
        for i in 0..<30 {
          let speed: CGFloat = 200 + rnd(i, 7) * 300
          let dist: CGFloat = (t * speed + rnd(i, 8) * w).truncatingRemainder(dividingBy: w + 30)
          let sx: CGFloat = w - dist
          NSColor(white: 1, alpha: 0.4 + rnd(i, 9) * 0.6).setFill()
          let len: CGFloat = 4 + rnd(i, 11) * 10
          NSRect(x: sx, y: rnd(i, 10) * h, width: len, height: 1).fill()
        }
        for k in 0..<4 {
          (k % 2 == 0 ? NSColor.orange : NSColor.yellow).setFill()
          let jitter = CGFloat.random(in: 0...3)
          let fx: CGFloat = x - 4 - CGFloat(k) * 4 - jitter
          NSRect(x: fx, y: y + 6, width: 3, height: 3).fill()
        }
      } else if isRide {
        NSColor(white: 1, alpha: 0.4).setFill()
        for k in 0..<4 {
          let kk = CGFloat(k)
          NSRect(x: x - 10 - kk * 9, y: 4 + kk * 3, width: 6, height: 1).fill()
        }
      }
      emoji(e, x: x, y: y, size: 22, flip: true)
      sidekick(plot.lead, x: x + 3, y: y + 13)
      if act.verb == "swim" {
        for wx in stride(from: CGFloat(0), to: w, by: 2) {
          NSColor(calibratedRed: 0.15, green: 0.55, blue: 1, alpha: 0.9).setFill()
          let wh: CGFloat = 5 + sin(wx * 0.08 + t * 4) * 2
          NSRect(x: wx, y: 0, width: 2, height: wh).fill()
        }
      }
    case "sleep":
      emoji("🌙", x: 12, y: 14, size: 13)
      sidekick(plot.lead, x: w * 0.3)
      for k in 0..<3 {
        let a = (t * 0.5 + CGFloat(k) / 3).truncatingRemainder(dividingBy: 1)
        let zx: CGFloat = w * 0.3 + 16 + a * 20
        let zy: CGFloat = 12 + a * 14
        let zf = NSFont.systemFont(ofSize: 6 + a * 6, weight: .bold)
        ("z" as NSString).draw(at: NSPoint(x: zx, y: zy), withAttributes: [.font: zf, .foregroundColor: NSColor(white: 1, alpha: 1 - a)])
      }
      fallthrough
    case "think":
      let sx: CGFloat = w * 0.3
      if act.verb == "think" { sidekick(plot.lead, x: sx, hop: 0) }
      NSColor(white: 1, alpha: 0.9).setFill()
      for k in 0..<3 {
        let kk = CGFloat(k)
        let r: CGFloat = 2 + kk
        let ox: CGFloat = sx + 20 + kk * 9
        NSBezierPath(ovalIn: NSRect(x: ox, y: 16 + kk * 2, width: r * 2, height: r * 2)).fill()
      }
      let bw = 34 + 10 * ease(u * 2)
      NSBezierPath(ovalIn: NSRect(x: sx + 50, y: 3, width: bw * 1.6, height: 26)).fill()
      let ex: CGFloat = sx + 40 + bw * 0.8
      let ey: CGFloat = 6 + sin(t * 2) * 1.5
      emoji(e, x: ex, y: ey, size: 20)
    case "fight":
      let dd = abs(sin(t * 4)) * 34
      let cx = w * 0.5
      sidekick(plot.lead, x: cx - 22 - dd, hop: dd < 6 ? 4 : 0)
      emoji(e, x: cx + 4 + dd, y: 2 + (dd < 6 ? 4 : 0))
      if dd < 8 {
        emoji("💥", x: cx - 12, y: 6, size: 18)
        ("POW!" as NSString).draw(at: NSPoint(x: cx - 18, y: 18), withAttributes: [.font: NSFont.systemFont(ofSize: 10, weight: .black), .foregroundColor: NSColor.yellow,
                                                                                   .strokeColor: NSColor.red, .strokeWidth: -3])
      }
    case "party", "win":
      fireworks(w, t, hues: [hue0, hue1, 0.13])
      for i in 0..<24 {
        let sp: CGFloat = 10 + rnd(i, 1) * 10
        let dist: CGFloat = (t * sp + rnd(i, 2) * h).truncatingRemainder(dividingBy: h + 4)
        let y: CGFloat = h - dist
        let ch: CGFloat = act.verb == "win" ? 0.13 : rnd(i, 3)
        NSColor(calibratedHue: ch, saturation: 0.8, brightness: 1, alpha: 1).setFill()
        let cx: CGFloat = rnd(i, 4) * w + sin(t * 3 + CGFloat(i)) * 3
        NSRect(x: cx, y: y, width: 2, height: 2).fill()
      }
      if act.verb == "win" {
        sidekick(plot.lead, x: w * 0.42, hop: hop)
        emoji("👑", x: w * 0.42 + 1, y: 20 + hop, size: 10)
        emoji(act.emoji.isEmpty ? "🏆" : act.emoji, x: w * 0.42 + 24, y: 2, size: 18)
      } else {
        sidekick(plot.lead, x: w * 0.4, hop: hop * 1.6)
        let jy: CGFloat = abs(sin((beat + 0.5) * .pi)) * 8
        emoji(e, x: w * 0.55, y: 2 + jy)
      }
    case "leave":
      NSColor(calibratedHue: 0.06, saturation: 0.9, brightness: 1, alpha: 0.9).setFill()
      NSBezierPath(ovalIn: NSRect(x: w * 0.78, y: -14, width: 34, height: 34)).fill()
      let x: CGFloat = w * 0.25 + w * 0.85 * u
      let s1: CGFloat = abs(sin(t * 8)) * 2
      let s2: CGFloat = abs(sin(t * 8 + 1)) * 2
      sidekick(plot.lead, x: x, hop: s1)
      emoji(e, x: x + 22, y: 2 + s2, flip: true)
    case "transform":
      let tt: CGFloat = 1.6
      if t < tt {
        let shake: CGFloat = sin(t * t * 30) * t * 1.5
        sidekick(plot.lead, x: w * 0.5 - 8 + shake)
      } else {
        let a = t - tt
        emoji(e, x: w * 0.5 - 11, y: 2 + abs(sin(a * 4)) * 3, size: 22)
        for k in 0..<10 {
          let ang = CGFloat(k) / 10 * 2 * .pi + a * 2
          let sh: CGFloat = (CGFloat(k) / 10 + a).truncatingRemainder(dividingBy: 1)
          NSColor(calibratedHue: sh, saturation: 0.7, brightness: 1, alpha: 1).setFill()
          let px: CGFloat = w * 0.5 + cos(ang) * 22
          let py: CGFloat = 13 + sin(ang) * 10
          NSRect(x: px, y: py, width: 2, height: 2).fill()
        }
        if a < 0.3 { NSColor(white: 1, alpha: 0.9 * (1 - a / 0.3)).setFill(); NSRect(x: 0, y: 0, width: w + 400, height: h).fill() }
      }
    case "crowd":
      let span = w + 60
      for i in 0..<12 {
        let gap: CGFloat = CGFloat(i) * span / 12
        let m: CGFloat = (t * 55 + gap).truncatingRemainder(dividingBy: span)
        let x: CGFloat = span - m - 30
        let jy: CGFloat = i % 2 == beatNumber % 2 ? hop : 0
        emoji(e, x: x, y: 2 + jy, size: 16)
      }
      let lead: CGFloat = (t * 55).truncatingRemainder(dividingBy: span)
      sidekick(plot.lead, x: w - lead - 50, hop: hop, flip: true)
    case "sad":
      NSColor(white: 0, alpha: 0.35).setFill(); NSRect(x: 0, y: 0, width: w, height: h).fill()
      let sx = w * 0.45
      sidekick(plot.lead, x: sx)
      emoji("☁️", x: sx - 4, y: 17, size: 16)
      NSColor(calibratedRed: 0.4, green: 0.6, blue: 1, alpha: 0.9).setFill()
      for i in 0..<8 {
        let d: CGFloat = (t * 30 + rnd(i, 1) * 18).truncatingRemainder(dividingBy: 18)
        let dx: CGFloat = sx - 2 + rnd(i, 2) * 18
        NSRect(x: dx, y: 18 - d, width: 1, height: 3).fill()
      }
      let ax: CGFloat = w * 0.75 + u * w * 0.2
      let asz: CGFloat = max(6, 14 - u * 8)
      emoji(e, x: ax, y: 2, size: asz, alpha: 1 - u * 0.6)
    default: // "show" et verbes inconnus
      for k in 0..<12 {
        let ang = CGFloat(k) / 12 * 2 * .pi + t * 0.8
        let p = NSBezierPath()
        p.move(to: NSPoint(x: w * 0.5, y: h / 2))
        let a1: CGFloat = ang - 0.08, a2: CGFloat = ang + 0.08
        let cx: CGFloat = w * 0.5, cy: CGFloat = h / 2
        p.line(to: NSPoint(x: cx + cos(a1) * 400, y: cy + sin(a1) * 400))
        p.line(to: NSPoint(x: cx + cos(a2) * 400, y: cy + sin(a2) * 400))
        p.close()
        NSColor(calibratedHue: k % 2 == 0 ? hue0 : hue1, saturation: 0.7, brightness: 1, alpha: 0.18).setFill()
        p.fill()
      }
      let by: CGFloat = 2 + abs(sin(t * 5)) * 3
      let wob: CGFloat = sin(t * 3) * 0.2
      emoji(e, x: w * 0.5 - 13, y: by, size: 26, angle: wob)
      sidekick(plot.lead, x: w * 0.25, hop: hop * 0.5)
    }
  }

  /// Légende en haut, qui s'écrit lettre par lettre.
  func drawCaption(_ caption: String, t: CGFloat, w: CGFloat) {
    let maxW: CGFloat = w - 12
    guard !caption.isEmpty else { return }
    let shown = String(caption.prefix(max(1, Int(t * 45))))
    var size: CGFloat = 8.5
    var attrs: [NSAttributedString.Key: Any] = [:]
    var sz = NSSize.zero
    repeat {
      attrs = [.font: NSFont.systemFont(ofSize: size, weight: .heavy), .foregroundColor: NSColor.white]
      sz = (caption as NSString).size(withAttributes: attrs)
      size -= 0.5
    } while sz.width > maxW && size > 6
    let box = NSRect(x: 5, y: bounds.height - sz.height - 1, width: (shown as NSString).size(withAttributes: attrs).width + 8, height: sz.height)
    NSColor(white: 0, alpha: 0.6).setFill()
    NSBezierPath(roundedRect: box, xRadius: 3, yRadius: 3).fill()
    (shown as NSString).draw(at: NSPoint(x: 9, y: box.minY), withAttributes: attrs)
  }
}

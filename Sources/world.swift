// Petits univers de fond (un par titre liké, lié à l'univers ou au clip du morceau) et accessoires géants.
import Cocoa

func hsb(_ h: CGFloat, _ s: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
  var hh: CGFloat = h.truncatingRemainder(dividingBy: 1)
  if hh < 0 { hh += 1 }
  return NSColor(calibratedHue: hh, saturation: min(1, max(0, s)), brightness: min(1, max(0, b)), alpha: a)
}

func box(_ c: NSColor, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
  c.setFill()
  NSRect(x: x, y: y, width: w, height: h).fill()
}

func oval(_ c: NSColor, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
  c.setFill()
  NSBezierPath(ovalIn: NSRect(x: x, y: y, width: w, height: h)).fill()
}

func tri(_ c: NSColor, _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ x3: CGFloat, _ y3: CGFloat) {
  let p = NSBezierPath()
  p.move(to: NSPoint(x: x1, y: y1)); p.line(to: NSPoint(x: x2, y: y2)); p.line(to: NSPoint(x: x3, y: y3)); p.close()
  c.setFill(); p.fill()
}

func line(_ c: NSColor, _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ lw: CGFloat = 1) {
  let p = NSBezierPath()
  p.move(to: NSPoint(x: x1, y: y1)); p.line(to: NSPoint(x: x2, y: y2)); p.lineWidth = lw
  c.setStroke(); p.stroke()
}

/// Ciel en bandes (dégradé « pixel art »).
func bands(_ top: NSColor, _ bottom: NSColor, _ w: CGFloat, _ h: CGFloat, steps: Int = 6) {
  let t = top.usingColorSpace(.deviceRGB) ?? top, b = bottom.usingColorSpace(.deviceRGB) ?? bottom
  let bh: CGFloat = h / CGFloat(steps)
  for i in 0..<steps {
    let f: CGFloat = CGFloat(i) / CGFloat(max(1, steps - 1))
    let c = b.blended(withFraction: f, of: t) ?? b
    box(c, 0, CGFloat(i) * bh, w, bh + 0.5)
  }
}

let worldNames: Set<String> = ["space", "cosmos", "club", "stage", "city_night", "city_rain", "synthwave", "beach", "sea", "underwater", "ice",
  "snow_mountain", "forest", "jungle", "desert", "farm", "church", "castle", "graveyard", "hell", "sky", "arena", "factory", "cyber", "room",
  "road", "circus", "bananaland", "rainbowland", "war", "wedding", "tanzstudio"]

/// Univers de fond de chaque titre liké (fichier worlds.json) : identifiant Spotify → « univers|accessoires ».
let handmadeWorlds: [String: (String, [String])] = {
  guard let url = Bundle.main.url(forResource: "worlds", withExtension: "json"),
        let d = try? Data(contentsOf: url), let m = try? JSONDecoder().decode([String: String].self, from: d) else { return [:] }
  return m.mapValues { v in
    let p = v.components(separatedBy: "|")
    let props = p.count > 1 ? p[1].split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } : []
    return (p[0].trimmingCharacters(in: .whitespaces), props)
  }
}()

extension SceneView {
  // MARK: Univers

  func drawWorld(_ name: String, hues: [CGFloat], seed: Int, _ w: CGFloat) {
    let h: CGFloat = bounds.height
    let t: CGFloat = time
    let h0: CGFloat = hues[0], h1: CGFloat = hues[1]
    switch name {
    case "space":
      drawWorld("cosmos", hues: [h0, h1], seed: seed, w)
      oval(hsb(h1, 0.5, 0.7), w * 0.72, 6, 18, 18)
      line(hsb(h1, 0.3, 0.95), w * 0.72 - 7, 12, w * 0.72 + 25, 18, 2)
      oval(hsb(h0, 0.6, 0.6), w * 0.2, 20, 6, 6)
      let sx: CGFloat = w - (t * 160).truncatingRemainder(dividingBy: w * 2)
      line(NSColor(white: 1, alpha: 0.8), sx, 26, sx + 14, 22, 1)
    case "cosmos":
      bands(hsb(h0, 0.8, 0.25), hsb(h0 + 0.1, 0.9, 0.08), w, h)
      for i in 0..<7 {
        let cx: CGFloat = rnd(seed + i, 1) * w + sin(t * 0.3 + CGFloat(i)) * 12
        let cw: CGFloat = 60 + rnd(seed + i, 2) * 90
        oval(hsb(h0 + rnd(seed + i, 3) * 0.4, 0.8, 0.9, 0.16), cx - cw / 2, rnd(seed + i, 4) * 20 - 6, cw, 22)
      }
      drawStars(w, h)
      drawSpiralGalaxy(cx: w * 0.62, cy: 15, r: 14, hue: h1)
      for k in 0..<6 {
        let rx: CGFloat = (t * (80 + CGFloat(k) * 20) + CGFloat(k) * 130).truncatingRemainder(dividingBy: w + 60) - 30
        line(hsb(h1 + CGFloat(k) * 0.1, 0.7, 1, 0.6), rx, 30, rx + 12, 0, 1)
      }
    case "club":
      drawBase(hues: hues, seed: seed, w)
      let beatN: Int = beatNumber
      for i in 0..<Int(w / 14) + 1 {
        let on: Bool = (i + beatN) % 3 == 0
        box(on ? hsb(h0 + CGFloat(i % 4) * 0.2, 0.8, 0.9) : hsb(h0, 0.4, 0.2), CGFloat(i) * 14, 0, 13, 3)
      }
      for k in 0..<4 {
        let a: CGFloat = sin(t * 1.5 + CGFloat(k)) * 0.8
        let ox: CGFloat = k < 2 ? 0 : w
        let dir: CGFloat = k < 2 ? 1 : -1
        line(hsb(h1 + CGFloat(k) * 0.15, 0.9, 1, 0.7), ox, 0, ox + dir * cos(a) * 500, 30 + sin(a) * 30, 1.2)
      }
      drawDiscoBall(cx: w * 0.5, cy: 25, r: 5)
    case "tanzstudio": // clip « Lass sie tanzen » : studio noir et blanc, projecteurs, ciel étoilé, canon, danseurs en damier
      bands(NSColor(white: 0.02, alpha: 1), NSColor(white: 0.16, alpha: 1), w, h, steps: 6)
      for i in 0..<70 { // fond étoilé qui scintille
        let sx: CGFloat = rnd(i, 61) * w, sy: CGFloat = 8 + rnd(i, 62) * (h - 8)
        let tw: CGFloat = 0.25 + 0.75 * abs(sin(t * (1 + rnd(i, 63) * 3) + CGFloat(i)))
        box(NSColor(white: 1, alpha: 0.55 * tw), sx, sy, 1, 1)
      }
      box(NSColor(white: 0.24, alpha: 1), 0, 0, w, 6) // sol gris du studio
      box(NSColor(white: 0.32, alpha: 1), 0, 5, w, 1)
      for k in 0..<3 { // cônes de lumière qui balaient le sol
        let cx: CGFloat = w * (0.2 + 0.3 * CGFloat(k)) + sin(t * 0.7 + CGFloat(k) * 2.1) * 60
        tri(NSColor(white: 1, alpha: beatFraction < 0.25 ? 0.16 : 0.09), cx, h, cx - 34, 0, cx + 34, 0)
        oval(NSColor(white: 1, alpha: 0.22), cx - 30, 0, 60, 5)
      }
      for lx in [CGFloat(4), w - 18] { // projecteurs à 4 lampes
        box(NSColor(white: 0.1, alpha: 1), lx + 6, 0, 2, 8)
        box(NSColor(white: 0.15, alpha: 1), lx, 8, 14, 12)
        let on: CGFloat = beatNumber % 2 == 0 ? 1 : 0.75
        for (dx, dy) in [(2, 10), (8, 10), (2, 15), (8, 15)] as [(CGFloat, CGFloat)] { box(NSColor(white: on, alpha: 1), lx + dx, dy, 4, 3) }
      }
      // canon dans la fumée
      let cx0: CGFloat = w * 0.13
      for i in 0..<6 {
        let a: CGFloat = (t * 0.25 + CGFloat(i) / 6).truncatingRemainder(dividingBy: 1)
        oval(NSColor(white: 0.8, alpha: 0.18 * (1 - a)), cx0 + 20 + a * 30, 6 + a * 14, 8 + a * 14, 6 + a * 8)
      }
      line(NSColor(white: 0.42, alpha: 1), cx0 + 2, 6, cx0 + 22, 13, 4)
      oval(NSColor(white: 0.3, alpha: 1), cx0, 1, 9, 9); oval(NSColor(white: 0.6, alpha: 1), cx0 + 3, 4, 3, 3)
      oval(NSColor(white: 0.3, alpha: 1), cx0 + 9, 1, 9, 9); oval(NSColor(white: 0.6, alpha: 1), cx0 + 12, 4, 3, 3)
      // roue de chariot
      let wx: CGFloat = w * 0.62, wr: CGFloat = 9
      let rim = NSBezierPath(ovalIn: NSRect(x: wx - wr, y: 6, width: wr * 2, height: wr * 2)); rim.lineWidth = 2
      NSColor(white: 0.45, alpha: 1).setStroke(); rim.stroke()
      for k in 0..<6 {
        let a: CGFloat = CGFloat(k) * .pi / 3 + t * 0.3
        line(NSColor(white: 0.45, alpha: 1), wx, 6 + wr, wx + cos(a) * wr, 6 + wr + sin(a) * wr, 1)
      }
      // colonne torsadée et son cocktail
      let px: CGFloat = w * 0.8
      for i in 0..<5 { oval(NSColor(white: 0.35, alpha: 1), px - 3 + (i % 2 == 0 ? -1 : 1), 2 + CGFloat(i) * 3.4, 7, 4) }
      box(NSColor(white: 0.35, alpha: 1), px - 4, 19, 9, 2)
      tri(NSColor(white: 0.85, alpha: 0.8), px - 3, 26, px + 4, 26, px + 0.5, 22); box(NSColor(white: 0.85, alpha: 0.8), px, 21, 1, 2)
      // danseurs en combinaison à damier, en miroir
      for (k, dx) in [CGFloat(0.36), 0.5].enumerated() {
        let bx: CGFloat = w * dx
        let sw: CGFloat = sin(t * 5 + CGFloat(k) * .pi) * 3
        let bop: CGFloat = abs(sin(beatFraction * .pi)) * 1.5
        for r in 0..<7 {
          for c in 0..<3 {
            let dark = (r + c) % 2 == 0
            box(NSColor(white: dark ? 0.05 : 0.75, alpha: 1), bx + CGFloat(c) * 2, 5 + bop + CGFloat(r) * 2, 2, 2)
          }
        }
        oval(NSColor(white: 0.1, alpha: 1), bx, 19 + bop, 6, 5) // tête
        line(NSColor(white: 0.5, alpha: 1), bx, 15 + bop, bx - 4, 12 + bop + sw, 1.5) // bras
        line(NSColor(white: 0.5, alpha: 1), bx + 6, 15 + bop, bx + 10, 12 + bop - sw, 1.5)
        line(NSColor(white: 0.5, alpha: 1), bx + 1, 5 + bop, bx - 1 + sw * 0.5, 0, 1.5) // jambes
        line(NSColor(white: 0.5, alpha: 1), bx + 5, 5 + bop, bx + 7 - sw * 0.5, 0, 1.5)
      }
    case "stage":
      drawBase(hues: hues, seed: seed, w)
      for k in 0..<5 {
        let sx: CGFloat = w * (0.1 + 0.2 * CGFloat(k)) + sin(t * 0.9 + CGFloat(k) * 1.7) * 40
        tri(hsb(h1 + CGFloat(k) * 0.12, 0.5, 1, 0.16), sx, 30, sx - 30, 0, sx + 30, 0)
      }
      for sx in [CGFloat(6), w - 24] {
        box(NSColor(white: 0.12, alpha: 1), sx, 0, 18, 22)
        oval(NSColor(white: 0.3, alpha: 1), sx + 4, 12, 10, 8)
        oval(NSColor(white: 0.3, alpha: 1), sx + 4, 2, 10, 8)
      }
      box(NSColor(white: 0.18, alpha: 1), 0, 0, w, 2)
      for i in 0..<Int(w / 7) {
        let bob: CGFloat = abs(sin(t * 6 + CGFloat(i) * 0.7)) * (beatFraction < 0.3 ? 2 : 0.5)
        oval(NSColor(white: 0.05, alpha: 1), CGFloat(i) * 7, -3 + bob, 6, 6)
      }
    case "city_night", "city_rain":
      let rain: Bool = name == "city_rain"
      bands(rain ? hsb(0.62, 0.3, 0.25) : hsb(0.66, 0.7, 0.28), hsb(0.7, 0.6, 0.06), w, h)
      if !rain { drawStars(w, h); oval(hsb(0.14, 0.2, 1), w * 0.82, 20, 8, 8) }
      drawSkyline(w, seed: seed, far: true, rain: rain)
      drawSkyline(w, seed: seed + 7, far: false, rain: rain)
      if rain {
        for i in 0..<60 {
          let rx: CGFloat = rnd(i, 21) * (w + 30)
          let ry: CGFloat = h - (t * 70 + rnd(i, 22) * h).truncatingRemainder(dividingBy: h + 6)
          line(NSColor(calibratedRed: 0.6, green: 0.7, blue: 1, alpha: 0.5), rx, ry, rx - 2, ry - 4, 0.7)
        }
        for i in 0..<8 { box(hsb(h0 + CGFloat(i) * 0.13, 0.9, 1, 0.35), rnd(seed + i, 23) * w, 0, 10, 0.8) }
      }
    case "synthwave":
      bands(hsb(0.78, 0.8, 0.25), hsb(0.92, 0.7, 0.6), w, h)
      let sunX: CGFloat = w * 0.5 - 14
      oval(hsb(0.1, 0.8, 1), sunX, 8, 28, 28)
      for k in 0..<4 { box(hsb(0.85, 0.7, 0.45), sunX - 1, 10 + CGFloat(k) * 3.2, 30, 1 + CGFloat(k) * 0.3) }
      for k in 0..<6 {
        let mx: CGFloat = CGFloat(k) * w / 5 - 20
        tri(hsb(0.75, 0.7, 0.3), mx, 10, mx + 40, 22, mx + 80, 10)
      }
      box(hsb(0.8, 0.8, 0.12), 0, 0, w, 10)
      for k in 0..<6 {
        let z: CGFloat = (CGFloat(k) / 6 + t * 0.5).truncatingRemainder(dividingBy: 1)
        box(hsb(0.88, 0.8, 1, 0.8), 0, 10 - z * z * 10, w, 0.7)
      }
      for k in -12...12 { line(hsb(0.88, 0.8, 1, 0.6), w * 0.5 + CGFloat(k) * 12, 10, w * 0.5 + CGFloat(k) * 60, 0, 0.6) }
    case "beach":
      bands(hsb(0.55, 0.5, 1), hsb(0.58, 0.6, 0.8), w, h)
      oval(hsb(0.13, 0.7, 1), w * 0.8, 18, 10, 10)
      drawClouds(w, seed: seed)
      for x in stride(from: CGFloat(0), to: w, by: 3) {
        let wh: CGFloat = 8 + sin(x * 0.05 + t * 2) * 1.2
        box(hsb(0.55, 0.8, 0.85), x, 3, 3, wh - 3)
      }
      box(hsb(0.12, 0.45, 0.95), 0, 0, w, 4)
      drawPalm(x: w * 0.06, scale: 1, seed: seed)
      drawPalm(x: w * 0.9, scale: 0.8, seed: seed + 1)
    case "sea":
      bands(hsb(0.57, 0.4, 0.95), hsb(0.6, 0.5, 0.7), w, h)
      drawClouds(w, seed: seed)
      let shipX: CGFloat = w - (t * 8).truncatingRemainder(dividingBy: w + 60)
      box(NSColor(white: 0.2, alpha: 1), shipX, 13, 22, 3)
      tri(NSColor(white: 0.9, alpha: 1), shipX + 8, 16, shipX + 8, 26, shipX + 18, 16)
      for k in 0..<4 {
        let yy: CGFloat = 13 - CGFloat(k) * 3.5
        for x in stride(from: CGFloat(0), to: w, by: 2) {
          let wy: CGFloat = yy + sin(x * 0.06 + t * (1.5 + CGFloat(k) * 0.5) + CGFloat(k)) * 1.5
          box(hsb(0.58, 0.8, 0.7 - CGFloat(k) * 0.1), x, 0, 2, wy)
        }
      }
      for i in 0..<3 {
        let gx: CGFloat = (t * 25 + CGFloat(i) * 200).truncatingRemainder(dividingBy: w + 40)
        let gy: CGFloat = 22 + sin(t * 2 + CGFloat(i)) * 2
        line(NSColor.white, gx, gy, gx + 3, gy - 2); line(NSColor.white, gx + 3, gy - 2, gx + 6, gy)
      }
    case "underwater":
      bands(hsb(0.55, 0.8, 0.6), hsb(0.62, 0.9, 0.2), w, h)
      for k in 0..<5 {
        let rx: CGFloat = w * CGFloat(k) / 5 + sin(t * 0.5 + CGFloat(k)) * 20
        tri(NSColor(white: 1, alpha: 0.07), rx, 30, rx + 20, 30, rx - 10, 0)
      }
      for i in 0..<14 {
        let sx: CGFloat = rnd(seed + i, 31) * w
        for j in 0..<6 {
          let off: CGFloat = sin(t * 2 + CGFloat(j) * 0.6 + CGFloat(i)) * CGFloat(j) * 0.6
          box(hsb(0.35, 0.7, 0.55), sx + off, CGFloat(j) * 2.5, 2, 3)
        }
      }
      for i in 0..<16 {
        let by: CGFloat = (t * (8 + rnd(i, 32) * 8) + rnd(i, 33) * h).truncatingRemainder(dividingBy: h)
        oval(NSColor(white: 1, alpha: 0.5), rnd(i, 34) * w + sin(t * 3 + CGFloat(i)) * 2, by, 2, 2)
      }
      for i in 0..<4 {
        let fx: CGFloat = (t * (20 + CGFloat(i) * 6) + CGFloat(i) * 170).truncatingRemainder(dividingBy: w + 20) - 10
        box(hsb(h1 + CGFloat(i) * 0.2, 0.8, 1), fx, 8 + CGFloat(i) * 4, 5, 3)
        tri(hsb(h1 + CGFloat(i) * 0.2, 0.8, 1), fx, 9.5, fx - 3, 11.5, fx - 3, 7.5)
      }
    case "ice":
      bands(hsb(0.62, 0.7, 0.3), hsb(0.68, 0.8, 0.08), w, h)
      drawStars(w, h)
      for k in 0..<3 {
        for x in stride(from: CGFloat(0), to: w, by: 3) {
          let ay: CGFloat = 18 + sin(x * 0.02 + t * 0.8 + CGFloat(k) * 2) * 4 + CGFloat(k) * 2
          box(hsb(0.38 + CGFloat(k) * 0.15, 0.7, 1, 0.22), x, ay, 3, 5)
        }
      }
      box(hsb(0.6, 0.6, 0.3), 0, 0, w, 5)
      for i in 0..<7 {
        let fx: CGFloat = rnd(seed + i, 41) * w
        let fy: CGFloat = 2 + sin(t * 1.2 + CGFloat(i)) * 0.6
        let fw: CGFloat = 30 + rnd(seed + i, 42) * 40
        tri(NSColor(white: 0.95, alpha: 1), fx, fy, fx + fw, fy, fx + fw * 0.8, fy + 3)
        box(NSColor(white: 0.95, alpha: 1), fx + 3, fy, fw * 0.7, 3)
      }
      drawSnow(w, h, n: 25)
    case "snow_mountain":
      bands(hsb(0.57, 0.4, 0.95), hsb(0.6, 0.3, 0.75), w, h)
      for i in 0..<6 {
        let mx: CGFloat = rnd(seed + i, 51) * w
        let mh: CGFloat = 16 + rnd(seed + i, 52) * 12
        tri(hsb(0.62, 0.3, 0.55), mx - mh * 1.6, 0, mx, mh, mx + mh * 1.6, 0)
        tri(NSColor.white, mx - mh * 0.45, mh * 0.72, mx, mh, mx + mh * 0.45, mh * 0.72)
      }
      box(NSColor(white: 0.96, alpha: 1), 0, 0, w, 3)
      for i in 0..<8 { drawPine(x: rnd(seed + i, 53) * w, scale: 0.8 + rnd(seed + i, 54) * 0.4, snowy: true) }
      drawSnow(w, h, n: 40)
    case "forest":
      bands(hsb(0.3, 0.5, 0.35), hsb(0.35, 0.6, 0.12), w, h)
      for i in 0..<14 { drawPine(x: rnd(seed + i, 61) * w, scale: 1.2, snowy: false, dark: true) }
      for i in 0..<10 { drawPine(x: rnd(seed + i, 62) * w, scale: 0.9, snowy: false) }
      for i in 0..<14 {
        let on: Bool = sin(t * 3 + CGFloat(i) * 2.1) > 0.3
        if on { box(hsb(0.16, 0.6, 1), rnd(i, 63) * w + sin(t + CGFloat(i)) * 6, 4 + rnd(i, 64) * 20, 1.5, 1.5) }
      }
    case "jungle":
      bands(hsb(0.3, 0.6, 0.5), hsb(0.33, 0.8, 0.15), w, h)
      for i in 0..<10 { box(hsb(0.08, 0.5, 0.3), rnd(seed + i, 71) * w, 0, 4, 30) }
      for i in 0..<12 {
        let vx: CGFloat = rnd(seed + i, 72) * w
        let len: CGFloat = 8 + rnd(seed + i, 73) * 14
        let sway: CGFloat = sin(t * 1.2 + CGFloat(i)) * 2
        line(hsb(0.3, 0.7, 0.4), vx, 30, vx + sway, 30 - len, 1)
        oval(hsb(0.32, 0.8, 0.5), vx + sway - 2, 30 - len - 2, 5, 3)
      }
      for i in 0..<16 {
        let lx: CGFloat = rnd(seed + i, 74) * w
        oval(hsb(0.28 + rnd(i, 75) * 0.1, 0.8, 0.45), lx, 24 + rnd(i, 76) * 6, 22, 9)
      }
      for i in 0..<10 { oval(hsb(0.3, 0.8, 0.35), rnd(seed + i, 77) * w, -3, 18, 9) }
    case "desert":
      bands(hsb(0.08, 0.7, 1), hsb(0.04, 0.8, 0.75), w, h)
      oval(hsb(0.12, 0.6, 1), w * 0.3, 14, 16, 16)
      for x in stride(from: CGFloat(0), to: w, by: 3) {
        let dh: CGFloat = 6 + sin(x * 0.015 + 1) * 3 + sin(x * 0.04) * 1.5
        box(hsb(0.09, 0.6, 0.85), x, 0, 3, dh)
      }
      for i in 0..<4 {
        let cx: CGFloat = rnd(seed + i, 81) * w
        box(hsb(0.33, 0.6, 0.5), cx, 2, 3, 14)
        box(hsb(0.33, 0.6, 0.5), cx - 4, 8, 4, 2); box(hsb(0.33, 0.6, 0.5), cx - 4, 8, 2, 6)
        box(hsb(0.33, 0.6, 0.5), cx + 3, 6, 4, 2); box(hsb(0.33, 0.6, 0.5), cx + 5, 6, 2, 5)
      }
      let tx: CGFloat = (t * 40).truncatingRemainder(dividingBy: w + 20) - 10
      oval(hsb(0.1, 0.5, 0.5, 0.8), tx, 2 + abs(sin(t * 5)) * 3, 6, 6)
    case "farm":
      bands(hsb(0.56, 0.4, 1), hsb(0.55, 0.3, 0.85), w, h)
      drawClouds(w, seed: seed)
      oval(hsb(0.13, 0.6, 1), w * 0.15, 20, 9, 9)
      for k in 0..<4 { box(k % 2 == 0 ? hsb(0.25, 0.6, 0.65) : hsb(0.15, 0.6, 0.85), 0, CGFloat(k) * 2, w, 2) }
      let bx: CGFloat = w * 0.78
      box(hsb(0.0, 0.7, 0.7), bx, 8, 26, 14)
      tri(hsb(0.0, 0.6, 0.5), bx - 2, 22, bx + 13, 29, bx + 28, 22)
      box(NSColor.white, bx + 9, 8, 8, 9)
      line(NSColor.white, bx + 9, 8, bx + 17, 17); line(NSColor.white, bx + 17, 8, bx + 9, 17)
      for x in stride(from: CGFloat(0), to: w * 0.7, by: 10) { box(hsb(0.08, 0.4, 0.6), x, 8, 1.5, 5) }
      box(hsb(0.08, 0.4, 0.6), 0, 11, w * 0.7, 1)
    case "church":
      box(NSColor(white: 0.22, alpha: 1), 0, 0, w, h)
      for x in stride(from: CGFloat(0), to: w, by: 16) {
        for y in stride(from: CGFloat(0), to: h, by: 6) { box(NSColor(white: 0.18, alpha: 1), x + (Int(y / 6) % 2 == 0 ? 0 : 8), y, 15, 5) }
      }
      for k in 0..<5 {
        let wx: CGFloat = w * (0.1 + 0.2 * CGFloat(k))
        oval(NSColor(white: 0.1, alpha: 1), wx - 1, 20, 18, 10)
        box(NSColor(white: 0.1, alpha: 1), wx - 1, 6, 18, 20)
        for i in 0..<4 {
          for j in 0..<6 {
            let glow: CGFloat = 0.7 + 0.3 * sin(t * 2 + CGFloat(i + j + k))
            box(hsb(h0 + rnd(i * 7 + j, k) * 0.6, 0.8, glow), wx + 1 + CGFloat(i) * 4, 7 + CGFloat(j) * 3.5, 3.5, 3)
          }
        }
      }
      for i in 0..<10 {
        let cx: CGFloat = w * CGFloat(i) / 10 + 30
        box(NSColor(white: 0.9, alpha: 1), cx, 0, 2, 5)
        oval(hsb(0.11, 0.8, 1, 0.9), cx - 0.5 + sin(t * 9 + CGFloat(i)) * 0.4, 5, 3, 4)
      }
    case "castle":
      bands(hsb(0.68, 0.6, 0.3), hsb(0.7, 0.7, 0.1), w, h)
      drawStars(w, h)
      oval(hsb(0.14, 0.15, 1), w * 0.15, 20, 8, 8)
      let cx: CGFloat = w * 0.55
      let stone = hsb(0.7, 0.2, 0.25)
      box(stone, cx - 60, 0, 120, 16)
      for tx in [cx - 70, cx - 10, cx + 50] {
        box(stone, tx, 0, 20, 25)
        for k in 0..<3 { box(stone, tx + CGFloat(k) * 7, 25, 5, 3) }
        let fl: CGFloat = sin(t * 5 + tx) * 2
        line(NSColor(white: 0.6, alpha: 1), tx + 10, 28, tx + 10, 30)
        tri(hsb(h1, 0.8, 0.9), tx + 10, 30, tx + 10, 27, tx + 17 + fl, 28.5)
      }
      for k in 0..<8 { box(hsb(0.12, 0.7, sin(t * 2 + CGFloat(k)) > -0.5 ? 1 : 0.3), cx - 55 + CGFloat(k) * 14, 6, 3, 4) }
    case "graveyard":
      bands(hsb(0.75, 0.5, 0.25), hsb(0.72, 0.6, 0.06), w, h)
      oval(hsb(0.15, 0.1, 0.95), w * 0.7, 14, 16, 16)
      box(hsb(0.3, 0.3, 0.12), 0, 0, w, 3)
      for i in 0..<9 {
        let gx: CGFloat = rnd(seed + i, 91) * w
        let gh: CGFloat = 7 + rnd(seed + i, 92) * 5
        box(NSColor(white: 0.45, alpha: 1), gx, 2, 7, gh)
        oval(NSColor(white: 0.45, alpha: 1), gx, gh - 1, 7, 5)
        box(NSColor(white: 0.25, alpha: 1), gx + 3, gh - 4, 1, 4); box(NSColor(white: 0.25, alpha: 1), gx + 2, gh - 2.5, 3, 1)
      }
      let tx: CGFloat = w * 0.25
      line(hsb(0.08, 0.3, 0.2), tx, 0, tx, 20, 3)
      line(hsb(0.08, 0.3, 0.2), tx, 14, tx - 10, 24, 1.5); line(hsb(0.08, 0.3, 0.2), tx, 17, tx + 9, 26, 1.5)
      for k in 0..<3 {
        let fx: CGFloat = (t * (10 + CGFloat(k) * 5) + CGFloat(k) * 200).truncatingRemainder(dividingBy: w + 200) - 200
        oval(NSColor(white: 0.9, alpha: 0.12), fx, 0, 200, 8)
      }
    case "hell":
      bands(hsb(0.0, 0.9, 0.5), hsb(0.0, 0.9, 0.08), w, h)
      tri(hsb(0.02, 0.6, 0.15), w * 0.6, 0, w * 0.75, 22, w * 0.9, 0)
      for i in 0..<12 {
        let a: CGFloat = (t * 1.5 + rnd(i, 101)).truncatingRemainder(dividingBy: 1)
        box(hsb(0.07 + rnd(i, 102) * 0.06, 1, 1, 1 - a), w * 0.75 - 4 + (rnd(i, 103) - 0.5) * a * 40, 22 + a * 10, 2, 2)
      }
      for x in stride(from: CGFloat(0), to: w, by: 4) {
        let fh: CGFloat = 4 + abs(sin(x * 0.3 + t * 8)) * 6 * rnd(Int(x), 104)
        box(hsb(0.05 + rnd(Int(x), 105) * 0.07, 1, 1, 0.85), x, 2, 3, fh)
      }
      box(hsb(0.04, 1, 1), 0, 0, w, 2.5)
    case "sky":
      bands(hsb(0.56, 0.45, 1), hsb(0.58, 0.35, 0.9), w, h)
      oval(hsb(0.13, 0.6, 1), w * 0.1, 18, 10, 10)
      drawRainbowArc(cx: w * 0.7, r: 22, alpha: 0.5)
      drawClouds(w, seed: seed, n: 9)
      for i in 0..<4 {
        let gx: CGFloat = (t * 30 + CGFloat(i) * 150).truncatingRemainder(dividingBy: w + 40)
        let gy: CGFloat = 16 + CGFloat(i % 2) * 6 + sin(t * 3 + CGFloat(i)) * 2
        line(NSColor(white: 0.2, alpha: 1), gx, gy, gx + 3, gy - 2); line(NSColor(white: 0.2, alpha: 1), gx + 3, gy - 2, gx + 6, gy)
      }
    case "arena":
      bands(hsb(h0, 0.6, 0.3), hsb(h0, 0.6, 0.1), w, h)
      for row in 0..<4 {
        for i in 0..<Int(w / 6) {
          let bob: CGFloat = beatFraction < 0.25 && (i + row) % 2 == 0 ? 1 : 0
          box(hsb(rnd(i, row + 110), 0.5, 0.6), CGFloat(i) * 6 + CGFloat(row % 2) * 3, 12 + CGFloat(row) * 4 + bob, 3, 3)
        }
      }
      box(hsb(0.08, 0.4, 0.45), 0, 0, w, 5)
      for k in 0..<3 { box(hsb(0.0, 0.8, 0.8), 0, 6 + CGFloat(k) * 3, w, 0.8) }
      for px in [CGFloat(20), w - 24] { box(NSColor(white: 0.85, alpha: 1), px, 3, 4, 14) }
    case "factory":
      bands(hsb(0.08, 0.2, 0.35), hsb(0.08, 0.2, 0.12), w, h)
      for i in 0..<4 {
        let sx: CGFloat = w * (0.1 + 0.25 * CGFloat(i))
        box(hsb(0.02, 0.4, 0.3), sx, 0, 8, 26)
        for k in 0..<3 {
          let a: CGFloat = (t * 0.6 + CGFloat(k) / 3 + CGFloat(i) * 0.2).truncatingRemainder(dividingBy: 1)
          oval(NSColor(white: 0.7, alpha: 0.4 * (1 - a)), sx - 2 + a * 10, 26 + a * 8, 8 + a * 8, 6 + a * 6)
        }
      }
      box(NSColor(white: 0.4, alpha: 1), 0, 16, w, 2)
      for i in 0..<5 { drawGear(cx: w * (0.2 + 0.18 * CGFloat(i)), cy: 9, r: 5 + CGFloat(i % 2) * 2, angle: t * (i % 2 == 0 ? 1.5 : -1.5)) }
      box(NSColor(white: 0.2, alpha: 1), 0, 0, w, 3)
      for x in stride(from: CGFloat(0), to: w, by: 8) { box(NSColor(white: 0.35, alpha: 1), x - (t * 20).truncatingRemainder(dividingBy: 8), 1, 3, 1) }
    case "cyber":
      drawBase(hues: hues, seed: seed, w)
      box(NSColor(white: 0, alpha: 0.35), 0, 0, w, h)
      for k in 0..<10 {
        let y: CGFloat = CGFloat(k) * 3 + 1
        line(hsb(0.35, 0.8, 0.25), 0, y, w, y, 0.5)
      }
      let glyphs = Array("01アイウエオカキ#$%")
      let font = NSFont.monospacedSystemFont(ofSize: 5, weight: .bold)
      for col in 0..<Int(w / 6) {
        let speed: CGFloat = 10 + rnd(col, 121) * 25
        let head: CGFloat = h + 10 - (t * speed + rnd(col, 122) * 60).truncatingRemainder(dividingBy: h + 30)
        for j in 0..<5 {
          let gy: CGFloat = head + CGFloat(j) * 5
          if gy < -5 || gy > h { continue }
          let ch = String(glyphs[(col * 7 + j + Int(t * 4)) % glyphs.count])
          let c: NSColor = j == 0 ? NSColor(calibratedRed: 0.8, green: 1, blue: 0.8, alpha: 1) : hsb(0.35, 1, 1 - CGFloat(j) * 0.18)
          (ch as NSString).draw(at: NSPoint(x: CGFloat(col) * 6, y: gy), withAttributes: [.font: font, .foregroundColor: c])
        }
      }
    case "room":
      box(hsb(h0, 0.25, 0.55), 0, 0, w, h)
      for x in stride(from: CGFloat(0), to: w, by: 10) { box(hsb(h0, 0.3, 0.5), x, 5, 4, 25) }
      box(hsb(0.08, 0.5, 0.4), 0, 0, w, 5)
      for x in stride(from: CGFloat(0), to: w, by: 20) { box(hsb(0.08, 0.5, 0.3), x, 0, 1, 5) }
      let wx: CGFloat = w * 0.62
      box(hsb(0.08, 0.4, 0.3), wx - 2, 9, 40, 20)
      box(hsb(0.66, 0.7, 0.2), wx, 11, 36, 16)
      oval(hsb(0.14, 0.2, 1), wx + 24, 19, 6, 6)
      box(hsb(0.08, 0.4, 0.3), wx + 17, 11, 2, 16)
      box(hsb(h1, 0.6, 0.8), w * 0.3, 12, 14, 12)
      box(hsb(h1 + 0.3, 0.6, 0.9), w * 0.3 + 3, 15, 8, 6)
      box(NSColor(white: 0.3, alpha: 1), w * 0.85, 5, 2, 12)
      tri(hsb(0.12, 0.6, 1), w * 0.85 - 5, 17, w * 0.85 + 1, 23, w * 0.85 + 7, 17)
      tri(hsb(0.12, 0.6, 1, 0.12), w * 0.85 - 12, 5, w * 0.85 + 1, 17, w * 0.85 + 14, 5)
    case "road":
      bands(hsb(0.95, 0.5, 0.6), hsb(0.08, 0.8, 1), w, h)
      oval(hsb(0.1, 0.8, 1), w * 0.5 - 15, 2, 30, 30)
      for k in 0..<5 {
        let mx: CGFloat = CGFloat(k) * w / 4 - 30
        tri(hsb(0.85, 0.5, 0.35), mx, 4, mx + 50, 16, mx + 100, 4)
      }
      box(NSColor(white: 0.18, alpha: 1), 0, 0, w, 5)
      let off: CGFloat = (t * 160).truncatingRemainder(dividingBy: 40)
      for k in 0..<Int(w / 40) + 2 { box(NSColor(white: 0.95, alpha: 1), CGFloat(k) * 40 - off, 2, 18, 1) }
      let poff: CGFloat = (t * 160).truncatingRemainder(dividingBy: 120)
      for k in 0..<Int(w / 120) + 2 {
        let px: CGFloat = CGFloat(k) * 120 - poff
        box(NSColor(white: 0.1, alpha: 1), px, 5, 1.5, 16)
        box(NSColor(white: 0.1, alpha: 1), px - 3, 20, 7, 1)
      }
    case "circus":
      for x in stride(from: CGFloat(0), to: w, by: 12) {
        box(Int(x / 12) % 2 == 0 ? hsb(0.0, 0.8, 0.8) : NSColor(white: 0.95, alpha: 1), x, 0, 12, 30)
      }
      for x in stride(from: CGFloat(0), to: w, by: 24) { oval(hsb(0.0, 0.8, 0.6), x, 25, 24, 10) }
      for i in 0..<Int(w / 12) {
        let x: CGFloat = CGFloat(i) * 12 + 6
        let y: CGFloat = 26 - abs(sin(CGFloat(i) * 0.5)) * 3
        let on: Bool = (i + beatNumber) % 2 == 0
        oval(hsb(CGFloat(i % 5) * 0.2, 0.8, on ? 1 : 0.35), x, y, 2.5, 2.5)
      }
      oval(hsb(0.08, 0.6, 0.6), w * 0.2, -6, w * 0.6, 10)
    case "bananaland":
      bands(hsb(0.2, 0.5, 0.95), hsb(0.25, 0.6, 0.7), w, h)
      box(hsb(0.28, 0.6, 0.5), 0, 0, w, 3)
      for i in 0..<6 {
        let bx: CGFloat = w * (0.05 + 0.17 * CGFloat(i)) + sin(t * 1.3 + CGFloat(i)) * 3
        drawGiant(banana, x: bx, y: 2, scale: 3, alpha: 0.95, phase: CGFloat(i))
      }
      for i in 0..<10 {
        let by: CGFloat = h - (t * 15 + rnd(i, 131) * h).truncatingRemainder(dividingBy: h + 10)
        drawGiant(banana, x: rnd(i, 132) * w, y: by, scale: 0.8, alpha: 1, phase: CGFloat(i))
      }
    case "rainbowland":
      bands(hsb(0.85, 0.3, 1), hsb(0.55, 0.3, 1), w, h)
      drawRainbowArc(cx: w * 0.25, r: 26, alpha: 0.8)
      drawRainbowArc(cx: w * 0.75, r: 20, alpha: 0.8)
      for i in 0..<8 {
        let cx: CGFloat = (rnd(seed + i, 141) * w + t * 6).truncatingRemainder(dividingBy: w + 40) - 20
        oval(hsb(0.92, 0.3, 1), cx, 4 + rnd(i, 142) * 16, 22, 8)
        oval(NSColor.white, cx + 6, 7 + rnd(i, 142) * 16, 14, 7)
      }
      for i in 0..<14 {
        let tw: CGFloat = abs(sin(t * 3 + CGFloat(i)))
        box(NSColor(white: 1, alpha: tw), rnd(i, 143) * w, rnd(i, 144) * h, 2, 2)
      }
    case "war":
      bands(hsb(0.03, 0.8, 0.55), hsb(0.0, 0.6, 0.15), w, h)
      for i in 0..<10 {
        let rx: CGFloat = rnd(seed + i, 151) * w
        let rh: CGFloat = 8 + rnd(seed + i, 152) * 14
        box(NSColor(white: 0.12, alpha: 1), rx, 0, 18, rh)
        tri(NSColor(white: 0.12, alpha: 1), rx, rh, rx + 8, rh + 4, rx + 18, rh - 3)
        box(hsb(0.08, 0.9, 1, 0.6), rx + 4, rh * 0.4, 3, 3)
      }
      for i in 0..<4 {
        let sx: CGFloat = rnd(seed + i, 153) * w
        for k in 0..<4 {
          let a: CGFloat = (t * 0.3 + CGFloat(k) / 4).truncatingRemainder(dividingBy: 1)
          oval(NSColor(white: 0.25, alpha: 0.5 * (1 - a)), sx + a * 20, 10 + a * 22, 10 + a * 14, 8 + a * 8)
        }
      }
      if sin(t * 1.7) > 0.97 { box(NSColor(white: 1, alpha: 0.4), 0, 0, w, h) }
    case "wedding":
      bands(hsb(0.9, 0.25, 1), hsb(0.8, 0.25, 0.9), w, h)
      for k in 0..<3 {
        let gy: CGFloat = 26 - CGFloat(k) * 1
        for i in 0..<Int(w / 8) {
          let x: CGFloat = CGFloat(i) * 8 + CGFloat(k) * 3
          let y: CGFloat = gy - abs(sin(CGFloat(i) * 0.4)) * 4
          oval(hsb(0.9 + CGFloat((i + k) % 3) * 0.05, 0.5, 1), x, y, 3, 3)
        }
      }
      let ax: CGFloat = w * 0.5
      for i in 0..<24 {
        let a: CGFloat = CGFloat.pi * CGFloat(i) / 23
        oval(hsb(CGFloat(i % 4) * 0.25 + 0.9, 0.6, 1), ax + cos(a) * 22 - 2, sin(a) * 24 - 2, 4, 4)
      }
      for i in 0..<14 {
        let py: CGFloat = h - (t * 8 + rnd(i, 161) * h).truncatingRemainder(dividingBy: h)
        box(hsb(0.95, 0.4, 1), rnd(i, 162) * w + sin(t * 2 + CGFloat(i)) * 4, py, 2, 1.5)
      }
    default:
      drawBase(hues: hues, seed: seed, w)
    }
  }

  /// Fond à la place du noir : paysage en pixel art (souvent), cosmos, ou très rarement forêt vierge.
  func drawBase(hues: [CGFloat], seed: Int, _ w: CGFloat) {
    let r: Int = seed % 100
    if r < 7 { drawWorld("jungle", hues: hues, seed: seed, w) }
    else if r < 40 { drawWorld("cosmos", hues: hues, seed: seed, w) }
    else { drawLandscape(seed: seed, w) }
  }

  /// Paysage en pixel art : ciel du jour, du couchant ou de la nuit, montagnes lointaines, collines, arbres, rivière.
  func drawLandscape(seed: Int, _ w: CGFloat) {
    let h: CGFloat = bounds.height
    let t: CGFloat = time
    let mood: Int = (seed / 7) % 3 // 0 jour, 1 couchant, 2 nuit
    switch mood {
    case 0: bands(hsb(0.57, 0.5, 1), hsb(0.55, 0.25, 1), w, h)
    case 1: bands(hsb(0.75, 0.5, 0.55), hsb(0.06, 0.7, 1), w, h)
    default: bands(hsb(0.66, 0.7, 0.35), hsb(0.62, 0.6, 0.18), w, h)
    }
    if mood == 2 { drawStars(w, h); oval(hsb(0.14, 0.15, 1), w * 0.8, 20, 8, 8) }
    else { oval(hsb(mood == 0 ? 0.14 : 0.08, 0.7, 1), w * (mood == 0 ? 0.15 : 0.6), mood == 0 ? 19 : 6, 12, 12) }
    if mood != 2 { drawClouds(w, seed: seed) }
    // montagnes lointaines
    for i in 0..<7 {
      let mx: CGFloat = rnd(seed + i, 401) * w
      let mh: CGFloat = 12 + rnd(seed + i, 402) * 12
      let c: NSColor = mood == 2 ? hsb(0.68, 0.4, 0.3) : (mood == 1 ? hsb(0.8, 0.35, 0.5) : hsb(0.62, 0.25, 0.75))
      tri(c, mx - mh * 2, 4, mx, mh, mx + mh * 2, 4)
      if mood == 0 { tri(NSColor.white, mx - mh * 0.4, mh * 0.8, mx, mh, mx + mh * 0.4, mh * 0.8) }
    }
    // collines
    let dim: CGFloat = mood == 2 ? 0.45 : (mood == 1 ? 0.75 : 1)
    for x in stride(from: CGFloat(0), to: w, by: 2) {
      let hh: CGFloat = 7 + sin(x * 0.012 + CGFloat(seed % 10)) * 3 + sin(x * 0.037) * 1.5
      box(hsb(0.3, 0.55, 0.62 * dim), x, 0, 2, hh)
    }
    for x in stride(from: CGFloat(0), to: w, by: 2) {
      let hh: CGFloat = 3.5 + sin(x * 0.02 + 2 + CGFloat(seed % 7)) * 1.5
      box(hsb(0.28, 0.6, 0.78 * dim), x, 0, 2, hh)
    }
    // rivière qui scintille
    if seed % 2 == 0 {
      let rx: CGFloat = w * (0.2 + 0.6 * rnd(seed, 403))
      for k in 0..<4 {
        let kk = CGFloat(k)
        box(hsb(0.57, 0.6, 0.9 * dim), rx - kk * 6, kk, 10 + kk * 4, 1)
        if sin(t * 4 + kk) > 0.6 { box(NSColor(white: 1, alpha: 0.8), rx - kk * 6 + 4, kk, 2, 1) }
      }
    }
    for i in 0..<10 { drawPine(x: rnd(seed + i, 404) * w, scale: 0.55 + rnd(seed + i, 405) * 0.4, snowy: false, dark: mood == 2) }
    for i in 0..<12 {
      let fx: CGFloat = rnd(seed + i, 406) * w
      box(hsb(rnd(seed + i, 407), 0.6, dim), fx, 1.5, 1.5, 1.5)
    }
  }

  // MARK: Accessoires géants

  func drawProps(_ props: [String], seed: Int, _ w: CGFloat) {
    let t: CGFloat = time
    for (i, p) in props.enumerated() {
      let px: CGFloat = w * (0.12 + 0.76 * rnd(seed + i, 171))
      switch p {
      case "banana": drawGiant(banana, x: px, y: 1, scale: 3.5, alpha: 0.85, phase: CGFloat(i))
      case "car":
        let cx: CGFloat = (t * 30 + px).truncatingRemainder(dividingBy: w + 80) - 60
        drawGiant(car, x: cx, y: 1, scale: 2.2, alpha: 0.8, phase: 0)
      case "lutin": drawGiant(lutin, x: px, y: 1 + abs(sin(t * 5)) * 4, scale: 2.6, alpha: 0.55, phase: CGFloat(i), tint: ["r": hsb(rnd(seed, 172), 0.8, 1)])
      case "penguin":
        var a = Actor(sprite: penguin, x: px + sin(t * 0.8) * 40, baseY: (8 + sin(t * 3) * 2) / pixel, vx: 0, phase: CGFloat(i), kind: .still)
        a.scale = 2.2
        withAlpha(0.7) { drawSprite(a) }
      case "rocket":
        let rx: CGFloat = (t * 60 + px).truncatingRemainder(dividingBy: w + 80) - 40
        drawGiant(rocket, x: rx, y: 8 + sin(t * 2) * 3, scale: 1.8, alpha: 0.75, phase: 0)
      case "ufo":
        let ux: CGFloat = px + sin(t * 0.7) * 60
        withAlpha(0.6) {
          tri(NSColor(calibratedRed: 0.6, green: 1, blue: 0.6, alpha: 0.25), ux + 8, 16, ux + 22, 16, ux + 32, 0)
          tri(NSColor(calibratedRed: 0.6, green: 1, blue: 0.6, alpha: 0.25), ux + 8, 16, ux - 2, 0, ux + 32, 0)
        }
        drawGiant(ufo, x: ux, y: 16 + sin(t * 3) * 2, scale: 2.5, alpha: 0.85, phase: 0)
      case "discoball": drawDiscoBall(cx: px, cy: 24, r: 8)
      case "lasers":
        for k in 0..<6 {
          let a: CGFloat = 0.3 + 2.5 * abs(sin(t * 1.3 + CGFloat(k) * 0.7))
          let ox: CGFloat = k % 2 == 0 ? 0 : w
          line(hsb(CGFloat(k) * 0.17 + t * 0.1, 0.9, 1, 0.75), ox, 0, ox + cos(a) * 600 * (k % 2 == 0 ? 1 : -1), sin(a) * 60, 1.4)
        }
      case "spotlights":
        for k in 0..<4 {
          let sx: CGFloat = w * (0.15 + 0.23 * CGFloat(k)) + sin(t * 1.1 + CGFloat(k) * 2) * 60
          tri(hsb(0.12 + CGFloat(k) * 0.1, 0.3, 1, 0.18), w * (0.15 + 0.23 * CGFloat(k)), 0, sx - 25, 30, sx + 25, 30)
        }
      case "galaxy": drawSpiralGalaxy(cx: px, cy: 15, r: 20, hue: rnd(seed, 173))
      case "rainbow": drawRainbowArc(cx: px, r: 34, alpha: 0.7)
      case "moon":
        oval(hsb(0.14, 0.1, 0.95), px - 14, 4, 28, 28)
        oval(NSColor(white: 0.75, alpha: 1), px - 6, 18, 6, 6); oval(NSColor(white: 0.75, alpha: 1), px + 3, 10, 4, 4)
      case "planet":
        oval(hsb(rnd(seed, 174), 0.6, 0.8), px - 16, 0, 32, 32)
        line(hsb(rnd(seed, 175), 0.3, 1), px - 30, 8, px + 30, 24, 3)
      case "lightning":
        let cycle: CGFloat = (t * 0.6 + rnd(seed, 176)).truncatingRemainder(dividingBy: 1)
        if cycle < 0.08 {
          box(NSColor(white: 1, alpha: 0.35), 0, 0, w, bounds.height)
          let p = NSBezierPath()
          p.move(to: NSPoint(x: px, y: 30))
          for k in 1...5 { p.line(to: NSPoint(x: px + (k % 2 == 0 ? 6 : -6), y: 30 - CGFloat(k) * 6)) }
          p.lineWidth = 2.5; NSColor(calibratedRed: 1, green: 1, blue: 0.6, alpha: 1).setStroke(); p.stroke()
        }
      case "heart":
        let pulse: CGFloat = 4 + (1 - beatFraction) * 0.8
        drawGiant(heart, x: px, y: 1, scale: pulse, alpha: 0.5, phase: 0, tint: ["r": hsb(0.95, 0.8, 1)])
      case "skull": drawGiant(skull, x: px, y: 2, scale: 4, alpha: 0.45, phase: 0)
      case "house": drawGiant(house, x: px, y: 0, scale: 1.8, alpha: 0.85, phase: 0)
      case "tree": drawPine(x: px, scale: 2.4, snowy: false)
      case "palm": drawPalm(x: px, scale: 1.6, seed: seed + i)
      default: break
      }
    }
  }

  // MARK: Briques de décor

  func withAlpha(_ a: CGFloat, _ body: () -> Void) {
    guard let ctx = NSGraphicsContext.current?.cgContext else { return body() }
    ctx.saveGState()
    ctx.setAlpha(a)
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)
    body()
    ctx.endTransparencyLayer()
    ctx.restoreGState()
  }

  func drawGiant(_ sprite: Sprite, x: CGFloat, y: CGFloat, scale: CGFloat, alpha: CGFloat, phase: CGFloat, tint: [Character: NSColor] = [:]) {
    var a = Actor(sprite: sprite, x: x, baseY: y / pixel, vx: 0, phase: phase, kind: .still)
    a.scale = scale
    a.tint = tint
    withAlpha(alpha) { drawSprite(a) }
  }

  func drawStars(_ w: CGFloat, _ h: CGFloat) {
    for s in stars {
      let tw: CGFloat = 0.35 + 0.35 * sin(time * 2 + s.tw)
      box(NSColor(white: 1, alpha: tw), s.x, s.y, 1, 1)
    }
  }

  func drawSpiralGalaxy(cx: CGFloat, cy: CGFloat, r: CGFloat, hue: CGFloat) {
    oval(hsb(hue, 0.3, 1, 0.5), cx - 3, cy - 2, 6, 4)
    for arm in 0..<2 {
      for k in 0..<40 {
        let f: CGFloat = CGFloat(k) / 40
        let ang: CGFloat = f * 7 + CGFloat(arm) * .pi + time * 0.6
        let rr: CGFloat = f * r
        let x: CGFloat = cx + cos(ang) * rr * 2.2
        let y: CGFloat = cy + sin(ang) * rr * 0.7
        box(hsb(hue + f * 0.3, 0.6, 1, 1 - f * 0.7), x, y, 1.5, 1.5)
      }
    }
  }

  func drawDiscoBall(cx: CGFloat, cy: CGFloat, r: CGFloat) {
    line(NSColor(white: 0.6, alpha: 1), cx, cy + r, cx, 30)
    oval(NSColor(white: 0.75, alpha: 1), cx - r, cy - r, r * 2, r * 2)
    for i in 0..<Int(r) {
      for j in 0..<Int(r) {
        let on: Bool = sin(time * 6 + CGFloat(i * 3 + j * 5)) > 0.6
        if on { box(NSColor.white, cx - r * 0.7 + CGFloat(i) * 1.4 * r / r, cy - r * 0.7 + CGFloat(j) * 1.4, 1, 1) }
      }
    }
    for k in 0..<10 {
      let a: CGFloat = CGFloat(k) / 10 * 2 * .pi + time
      let d: CGFloat = 60 + CGFloat(k % 3) * 80
      box(hsb(CGFloat(k) / 10, 0.6, 1, 0.8), cx + cos(a) * d, cy - 10 + sin(a) * 10, 2, 2)
    }
  }

  func drawSkyline(_ w: CGFloat, seed: Int, far: Bool, rain: Bool) {
    let step: CGFloat = far ? 11 : 16
    var x: CGFloat = far ? -4 : 0
    var i = 0
    while x < w + 10 {
      let bh: CGFloat = far ? 10 + rnd(seed + i, 181) * 14 : 6 + rnd(seed + i, 182) * 12
      let bw: CGFloat = step - 1
      box(far ? hsb(0.68, 0.4, 0.16) : hsb(0.68, 0.3, 0.09), x, 0, bw, bh)
      if !far || !rain {
        var wy: CGFloat = 2
        while wy < bh - 2 {
          for wx in stride(from: x + 2, to: x + bw - 2, by: 4) where rnd(Int(wx * 3 + wy), seed + Int(time * 0.5)) > 0.45 {
            box(rain ? hsb(rnd(Int(wx), 183), 0.7, 1, 0.8) : hsb(0.13, 0.6, 1, far ? 0.5 : 0.9), wx, wy, 1.5, 1.5)
          }
          wy += 4
        }
      }
      x += step + (far ? 0 : rnd(seed + i, 184) * 6)
      i += 1
    }
  }

  func drawClouds(_ w: CGFloat, seed: Int, n: Int = 5) {
    for i in 0..<n {
      let cx: CGFloat = (rnd(seed + i, 191) * w + time * (3 + CGFloat(i))).truncatingRemainder(dividingBy: w + 40) - 20
      let cy: CGFloat = 16 + rnd(seed + i, 192) * 10
      box(NSColor(white: 1, alpha: 0.9), cx, cy, 18, 4)
      box(NSColor(white: 1, alpha: 0.9), cx + 4, cy + 3, 9, 3)
    }
  }

  func drawSnow(_ w: CGFloat, _ h: CGFloat, n: Int) {
    for i in 0..<n {
      let y: CGFloat = h - (time * (6 + rnd(i, 201) * 8) + rnd(i, 202) * h).truncatingRemainder(dividingBy: h)
      let x: CGFloat = rnd(i, 203) * w + sin(time + CGFloat(i)) * 3
      box(NSColor(white: 1, alpha: 0.9), x, y, 1.5, 1.5)
    }
  }

  func drawPine(x: CGFloat, scale: CGFloat, snowy: Bool, dark: Bool = false) {
    box(hsb(0.08, 0.5, dark ? 0.15 : 0.3), x + 4 * scale, 0, 2 * scale, 4 * scale)
    for k in 0..<3 {
      let wd: CGFloat = (12 - CGFloat(k) * 3) * scale
      let y0: CGFloat = (3 + CGFloat(k) * 4.5) * scale
      tri(dark ? hsb(0.36, 0.6, 0.18) : hsb(0.36, 0.7, 0.4), x + 5 * scale - wd / 2, y0, x + 5 * scale, y0 + 7 * scale, x + 5 * scale + wd / 2, y0)
      if snowy { tri(NSColor.white, x + 5 * scale - wd / 6, y0 + 4.5 * scale, x + 5 * scale, y0 + 7 * scale, x + 5 * scale + wd / 6, y0 + 4.5 * scale) }
    }
  }

  func drawPalm(x: CGFloat, scale: CGFloat, seed: Int) {
    for k in 0..<6 {
      let kk = CGFloat(k)
      box(hsb(0.08, 0.5, 0.45), x + kk * 0.6 * scale, kk * 3.5 * scale, 3 * scale, 3.8 * scale)
    }
    let tx: CGFloat = x + 4 * scale, ty: CGFloat = 21 * scale
    for k in 0..<5 {
      let a: CGFloat = CGFloat(k) / 4 * .pi + sin(time * 1.5) * 0.1
      line(hsb(0.33, 0.7, 0.45), tx, ty, tx + cos(a) * 12 * scale, ty - 3 * scale + sin(a) * 5 * scale, 2.5 * scale)
    }
  }

  func drawRainbowArc(cx: CGFloat, r: CGFloat, alpha: CGFloat) {
    for k in 0..<6 {
      let p = NSBezierPath()
      p.appendArc(withCenter: NSPoint(x: cx, y: -2), radius: r - CGFloat(k) * 2, startAngle: 0, endAngle: 180)
      p.lineWidth = 2
      hsb(CGFloat(k) / 7, 0.8, 1, alpha).setStroke()
      p.stroke()
    }
  }

  func drawGear(cx: CGFloat, cy: CGFloat, r: CGFloat, angle: CGFloat) {
    let c = NSColor(white: 0.5, alpha: 1)
    for k in 0..<8 {
      let a: CGFloat = angle + CGFloat(k) / 8 * 2 * .pi
      box(c, cx + cos(a) * r - 1.5, cy + sin(a) * r - 1.5, 3, 3)
    }
    oval(c, cx - r * 0.85, cy - r * 0.85, r * 1.7, r * 1.7)
    oval(NSColor(white: 0.25, alpha: 1), cx - 1.5, cy - 1.5, 3, 3)
  }
}

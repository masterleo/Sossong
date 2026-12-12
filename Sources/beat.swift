import Cocoa

// Rythme des titres likés : vrai tempo (bpm.json, tiré de Deezer) et deux lutins qui dansent sur chaque temps.

/// Tempo réel des titres likés : identifiant Spotify → BPM.
let realBPM: [String: CGFloat] = {
  guard let url = Bundle.main.url(forResource: "bpm", withExtension: "json"),
        let d = try? Data(contentsOf: url), let m = try? JSONDecoder().decode([String: Double].self, from: d) else { return [:] }
  return m.mapValues { CGFloat($0) }
}()

extension SceneView {
  /// Deux lutins aux bords, en miroir, enchaînent des pas sur 8 temps : saut, pas chassé, double saut, tour.
  func drawBeatDancers(_ w: CGFloat) {
    let bf = beatFraction, bn = beatNumber
    let move = (bn / 2) % 4
    for side in 0..<2 {
      let mirror: CGFloat = side == 0 ? 1 : -1
      let home: CGFloat = side == 0 ? 6 : w - 26
      var x = home, hop: CGFloat = 0, flip = side == 1
      switch move {
      case 0: // saut sur le temps
        hop = abs(sin(bf * .pi)) * 7
        flip = (bn % 2 == 0) != (side == 1)
      case 1: // pas chassé gauche-droite
        x = home + mirror * (bn % 2 == 0 ? bf : 1 - bf) * 8
        hop = abs(sin(bf * .pi)) * 2
        flip = (bn % 2 == 0) == (side == 0)
      case 2: // double saut (deux sauts par temps)
        hop = abs(sin(bf * 2 * .pi)) * 4
      default: // tour sur lui-même
        flip = Int(bf * 4) % 2 == 0
        hop = bf < 0.2 ? bf / 0.2 * 3 : 3 * (1 - (bf - 0.2) / 0.8)
      }
      // petit éclat de couleur sous les pieds sur chaque temps
      if bf < 0.25 {
        NSColor(calibratedHue: hues[(bn + side) % hues.count], saturation: 0.8, brightness: 1, alpha: 0.7 * (1 - bf / 0.25)).setFill()
        NSBezierPath(ovalIn: NSRect(x: x - 3, y: 0, width: 20, height: 3)).fill()
      }
      sidekick("lutin", x: x, hop: hop, flip: flip, phase: CGFloat(bn), tintHue: hues[(side + bn / 4) % hues.count])
    }
  }
}

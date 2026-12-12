// Petite scène pixel art de la Touch Bar : moines et lutins qui dansent, pingouins et fusées qui volent,
// puis le titre arc-en-ciel qui arrive par la droite et les efface (pouf d'étoiles).
import Cocoa

struct Sprite {
  let frames: [[String]]
  let palette: [Character: NSColor]
  var width: Int { frames[0].map(\.count).max() ?? 0 }
  var height: Int { frames[0].count }
}

private func c(_ hex: UInt32) -> NSColor {
  NSColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255, blue: CGFloat(hex & 0xff) / 255, alpha: 1)
}

let monk = Sprite(frames: [
  ["...ooo...",
   "..ossso..",
   "..sksks..",
   "..sssss..",
   "s.ooooo.s",
   "sooooooos",
   "..ooyoo..",
   "..ooooo..",
   ".ooooooo.",
   ".ooooooo.",
   "..k...k.."],
  ["...ooo...",
   "..ossso..",
   "..sksks..",
   "..sssss..",
   ".ooooooo.",
   "ooooooooo",
   "s.ooyoo.s",
   "..ooooo..",
   ".ooooooo.",
   ".ooooooo.",
   "...k.k..."],
], palette: ["o": c(0x8b5a2b), "s": c(0xf2c49b), "k": c(0x1b1b1b), "y": c(0xe6b83e)])

let lutin = Sprite(frames: [
  ["...r...",
   "..rrr..",
   ".rrrrr.",
   "..sks..",
   ".swwws.",
   "g.www.g",
   ".ggggg.",
   "..ggg..",
   "..g.g..",
   ".bb.bb."],
  ["....r..",
   "..rrr..",
   ".rrrrr.",
   "..sks..",
   "gswwwsg",
   "..www..",
   ".ggggg.",
   "..ggg..",
   ".g...g.",
   "bb...bb"],
], palette: ["r": c(0xe53935), "s": c(0xf2c49b), "k": c(0x1b1b1b), "w": c(0xf5f5f5), "g": c(0x43a047), "b": c(0x6d4c41)])

let penguin = Sprite(frames: [
  ["..k........",
   "..kk.......",
   "...kkkkk...",
   "...kkkwkk..",
   "..kkkkkkyy.",
   "..kkwwwkk..",
   "..kwwwwwk..",
   "...kwwwk...",
   "....y.y...."],
  ["...........",
   "...........",
   "...kkkkk...",
   "...kkkwkk..",
   "kkkkkkkkyy.",
   "..kkwwwkk..",
   "..kwwwwwk..",
   "...kwwwk...",
   "....y.y...."],
  ["...........",
   "...........",
   "...kkkkk...",
   "...kkkwkk..",
   "..kkkkkkyy.",
   "..kkwwwkk..",
   ".kkwwwwwk..",
   "kk.kwwwk...",
   "....y.y...."],
], palette: ["k": c(0x222233), "w": c(0xffffff), "y": c(0xff9800)])

/// Lutin de la forêt vu de profil, qui court (tourné vers la droite, bras en avant pour pousser).
let lutinRun = Sprite(frames: [
  ["...r........",
   "..rr........",
   "..rrrr......",
   ".rrrrrr.....",
   "..sssss.....",
   "..ssksss....",
   "..wwwwws....",
   "...ggggggss.",
   "...gggggg...",
   "...bbbbbb...",
   "...gggggg...",
   "..bb...bb...",
   ".bb.....bb.."],
  ["...r........",
   "..rr........",
   "..rrrr......",
   ".rrrrrr.....",
   "..sssss.....",
   "..ssksss....",
   "..wwwwws....",
   "...ggggggss.",
   "...gggggg...",
   "...bbbbbb...",
   "...gggggg...",
   "...bb.bb....",
   "...bb..bb..."],
  ["...r........",
   "..rr........",
   "..rrrr......",
   ".rrrrrr.....",
   "..sssss.....",
   "..ssksss....",
   "..wwwwws....",
   "...ggggggss.",
   "...gggggg...",
   "...bbbbbb...",
   "...gggggg...",
   "....bbb.....",
   "....bb.b...."],
  ["...r........",
   "..rr........",
   "..rrrr......",
   ".rrrrrr.....",
   "..sssss.....",
   "..ssksss....",
   "..wwwwws....",
   "...ggggggss.",
   "...gggggg...",
   "...bbbbbb...",
   "...gggggg...",
   "...bb.bb....",
   "...bb..bb..."],
], palette: ["r": c(0xd32f2f), "s": c(0xffcc99), "k": c(0x000000), "w": c(0xf5f5f5), "g": c(0x2e7d32), "b": c(0x5d4037)])

/// Blob gluant qui rebondit.
let blob = Sprite(frames: [
  ["............",
   "...gggggg...",
   "..glgggggg..",
   ".gggwkggwkg.",
   ".gggwkggwkg.",
   "gggggggggggg",
   "gggggggggggg",
   ".gggggggggg."],
  ["............",
   "............",
   "...gggggg...",
   ".gglggggggg.",
   "ggggwkggwkgg",
   "ggggwkggwkgg",
   "gggggggggggg",
   "gggggggggggg"],
], palette: ["g": c(0x5bd45b), "l": c(0xc8ffc8), "w": c(0xffffff), "k": c(0x000000)])

/// Perceuse dont la mèche tourne.
let drill = Sprite(frames: [
  ["..yyyyyy......",
   ".yyyyyyyyssbsb",
   ".yyyyyyyysbsbs",
   "..yyyyyy......",
   "....kkk.......",
   "....kkk.......",
   "...kkkkk......",
   "...kkkkk......"],
  ["..yyyyyy......",
   ".yyyyyyyysbsbs",
   ".yyyyyyyyssbsb",
   "..yyyyyy......",
   "....kkk.......",
   "....kkk.......",
   "...kkkkk......",
   "...kkkkk......"],
], palette: ["y": c(0xffc107), "s": c(0xcfd8dc), "b": c(0x546e7a), "k": c(0x263238)])

/// Bébé poisson qui frétille.
let babyFish = Sprite(frames: [
  ["...oooo....",
   "o.oooooo...",
   "oooooowwoo.",
   "ooooookwooo",
   "o.oooooooo.",
   "...oooo...."],
  ["...oooo....",
   "..oooooo...",
   "oooooowwoo.",
   "ooooookwooo",
   "..oooooooo.",
   "...oooo...."],
], palette: ["o": c(0xff8a3d), "w": c(0xffffff), "k": c(0x000000)])

/// Virus à pointes qui tourne.
let virus = Sprite(frames: [
  [".....r.....",
   "..r.ggg.r..",
   "...ggggg...",
   ".gggpggpgg.",
   ".ggggggggg.",
   "rgggpgggggr",
   ".ggggggpgg.",
   ".gpgggggggg",
   "...ggggg...",
   "..r.ggg.r..",
   ".....r....."],
  ["...........",
   "...rggg.r..",
   "r..ggggg...",
   ".gggpggpgg.",
   ".ggggggggg.",
   ".gggpgggggr",
   ".ggggggpgg.",
   "rgpgggggggg",
   "...ggggg...",
   "...rggg..r.",
   "..........."],
], palette: ["g": c(0x9ccc65), "p": c(0x6a1b9a), "r": c(0xff4081)])

/// Pile de pancakes au sirop d'érable, sur pattes.
let pancake = Sprite(frames: [
  ["....yyy.....",
   ".mmmmmmmmmm.",
   "pmppppppmppp",
   "pppmpppppppp",
   ".dddddddddd.",
   "pppppkppkppp",
   ".dddddddddd.",
   "pppppppppppp",
   "..k.....k...",
   ".kk....kk..."],
  ["....yyy.....",
   ".mmmmmmmmmm.",
   "pmppppppmppp",
   "pppmpppppppp",
   ".dddddddddd.",
   "pppppkppkppp",
   ".dddddddddd.",
   "pppppppppppp",
   "...k...k....",
   "...kk..kk..."],
], palette: ["y": c(0xfff176), "m": c(0x9c4a1a), "p": c(0xf4b860), "d": c(0xc8862a), "k": c(0x3e2723)])

let rocket = Sprite(frames: [
  ["....wwwww...",
   "rr.wwwwwwwr.",
   ".rwwbwwwwwrr",
   ".rwwwwwwwwrr",
   "rr.wwwwwwwr.",
   "....wwwww..."],
], palette: ["w": c(0xe0e0e0), "r": c(0xe53935), "b": c(0x4fc3f7)])

let house = Sprite(frames: [
  ["..........cc....",
   "......rr..cc....",
   ".....rrrr.cc....",
   "....rrrrrrrr....",
   "...rrrrrrrrrr...",
   "..rrrrrrrrrrrr..",
   ".rrrrrrrrrrrrrr.",
   "..wwwwwwwwwwww..",
   "..wyywwwwwyyww..",
   "..wyywwddwyyww..",
   "..wwwwwddwwwww..",
   "..wwwwwdkwwwww..",
   "..wwwwwddwwwww.."],
], palette: ["r": c(0xc62828), "c": c(0x795548), "w": c(0xffe0b2), "y": c(0xffeb3b), "d": c(0x6d4c41), "k": c(0xffd54f)])

let banana = Sprite(frames: [
  ["k.....",
   "yy...y",
   ".yyyyy",
   "..yyy."],
], palette: ["k": c(0x5d4037), "y": c(0xffe135)])

let dancingBanana = Sprite(frames: [
  ["..k..",
   ".yy..",
   ".yky.",
   "yyyyy",
   ".yyy.",
   ".yyy.",
   "..y..",
   ".b.b.",
   "b...b"],
  ["...k.",
   "..yy.",
   ".yky.",
   ".yyy.",
   "yyyyy",
   ".yyy.",
   "..y..",
   ".b.b.",
   ".b.b."],
], palette: ["k": c(0x3e2723), "y": c(0xffe135), "b": c(0x8d6e63)])

let car = Sprite(frames: [
  ["......r...........",
   ".....rrr..........",
   "....wsksw.........",
   "...wwssswwww......",
   ".ccccccccccccccc..",
   "cccccccccccccccccy",
   "cccc..cccccc..ccc.",
   "...kk......kk....."],
], palette: ["r": c(0xe53935), "w": c(0x9fd8ff), "s": c(0xf2c49b), "k": c(0x111111), "c": c(0x1e88e5), "y": c(0xfff176)])

let bed = Sprite(frames: [
  ["b.................",
   "b.rr.gg...........",
   "bssssssqqqqqqqqqqq",
   "bqqqqqqqqqqqqqqqqq",
   "bqqqqqqqqqqqqqqqqb",
   "bddddddddddddddddb",
   "bd..............db"],
  ["b.........qqq.....",
   "b.rr.gg..qqqqq....",
   "bssssssqqqqqqqqqqq",
   "bqqqqqqqqqqqqqqqqq",
   "bqqqqqqqqqqqqqqqqb",
   "bddddddddddddddddb",
   "bd..............db"],
], palette: ["b": c(0x6d4c41), "d": c(0x4e342e), "q": c(0xf48fb1), "s": c(0xf2c49b), "r": c(0xe53935), "g": c(0x43a047)])

/// Scène coquine : un nain barbu derrière une blonde penchée en avant (2 images, va-et-vient).
let dwarfBlonde = Sprite(frames: [
  ["................yyy.",
   "..r............yyyyy",
   ".rrr...........ysksy",
   "rrrrr...ppppppyssssy",
   ".sks...pppppppp.yyy.",
   ".www..pppppppps..y..",
   "wwwww.ppp.....s.....",
   ".ggg...ll.....s.....",
   ".ggg...ll...........",
   ".b.b...ll...........",
   "bb.bb.kk.k.........."],
  ["................yyy.",
   "...r...........yyyyy",
   "..rrr..........ysksy",
   ".rrrrr..ppppppyssssy",
   "..sks..pppppppp.yyy.",
   "..www.pppppppps...y.",
   ".wwwwwppp.....s.....",
   "..ggg..ll.....s.....",
   "..ggg..ll...........",
   "..b.b..ll...........",
   ".bb.bbkk.k.........."],
], palette: ["r": c(0xe53935), "s": c(0xf2c49b), "k": c(0x1b1b1b), "w": c(0xeeeeee), "g": c(0x43a047), "b": c(0x6d4c41),
             "y": c(0xffd54f), "p": c(0xec407a), "l": c(0xf2c49b)])

/// Le nain et la blonde qui se baladent main dans la main (2 images de marche).
let dwarfBlondeWalk = Sprite(frames: [
  ["........yyy..",
   "..r....yyyyy.",
   ".rrr...ysksy.",
   "rrrrr..ysssy.",
   ".sks...ypppy.",
   ".www..spppppy",
   "wwwwwsspppp..",
   ".ggg..ppppp..",
   ".ggg..ppppp..",
   ".b.b...l.l...",
   ".b.b...l.l...",
   "bb.bb.kk.kk.."],
  ["........yyy..",
   "..r....yyyyy.",
   ".rrr...ysksy.",
   "rrrrr..ysssy.",
   ".sks...ypppy.",
   ".www..spppppy",
   "wwwwwsspppp..",
   ".ggg..ppppp..",
   ".ggg..ppppp..",
   "..bb...ll....",
   ".b..b.l..l...",
   "bb..bbk...k.."],
], palette: ["r": c(0xe53935), "s": c(0xf2c49b), "k": c(0x1b1b1b), "w": c(0xeeeeee), "g": c(0x43a047), "b": c(0x6d4c41),
             "y": c(0xffd54f), "p": c(0xec407a), "l": c(0xf2c49b)])

/// Fusée debout en réparation : trappe ouverte avec des fils qui grésillent.
let uprightRocket = Sprite(frames: [
  ["....r....",
   "...rrr...",
   "...www...",
   "..wwbww..",
   "..wbcbw..",
   "..wwbww..",
   "..wwwww..",
   "..wkkkw..",
   "..wkykw..",
   "..wwwww..",
   ".rwwwwwr.",
   "rrwwwwwrr",
   "r..ooo..r"],
  ["....r....",
   "...rrr...",
   "...www...",
   "..wwbww..",
   "..wbcbw..",
   "..wwbww..",
   "..wwwww..",
   "..wkkkw..",
   "..wkrkw..",
   "..wwwww..",
   ".rwwwwwr.",
   "rrwwwwwrr",
   "r..ooo..r"],
], palette: ["r": c(0xe53935), "w": c(0xf5f5f5), "b": c(0x1565c0), "c": c(0x4fe3f0), "k": c(0x263238), "y": c(0xffeb3b), "o": c(0x607d8b)])

let bride = Sprite(frames: [
  ["...w...",
   "..www..",
   ".wsksw.",
   ".wsssw.",
   "..www..",
   ".wwwww.",
   "wwwwwww",
   ".wwwww.",
   "wwwwwww",
   "wwwwwww",
   "..s.s.."],
], palette: ["w": c(0xffffff), "s": c(0xf2c49b), "k": c(0x1b1b1b)])

let groom = Sprite(frames: [
  ["...r...",
   "..rrr..",
   ".rrrrr.",
   "..sks..",
   "..sss..",
   ".kkwkk.",
   "kkkwkkk",
   ".kkrkk.",
   ".kkkkk.",
   "..k.k..",
   "..k.k.."],
], palette: ["r": c(0xe53935), "s": c(0xf2c49b), "k": c(0x212121), "w": c(0xffffff)])

let spaceship = Sprite(frames: [
  ["........ggg...........",
   ".......gbbbg..........",
   "......gbbbbbg.........",
   "..sssssssssssssss.....",
   ".sssrssssrssssrsss....",
   "sssssssssssssssssss...",
   ".sssssssssssssssss....",
   "...kk..........kk.....",
   "..kkkk........kkkk...."],
  ["........ggg...........",
   ".......gbbbg..........",
   "......gbbbbbg.........",
   "..sssssssssssssss.....",
   ".sssyssssyssssysss....",
   "sssssssssssssssssss...",
   ".sssssssssssssssss....",
   "...kk..........kk.....",
   "..kkkk........kkkk...."],
], palette: ["s": c(0xb0bec5), "g": c(0x80deea), "b": c(0x263238), "r": c(0xff1744), "y": c(0xffea00), "k": c(0x546e7a)])

let mechanic = Sprite(frames: [
  ["..yyy...",
   ".yyyyy..",
   "..sks...",
   "..sss...",
   ".bbbb.g.",
   "bbbbbbg.",
   ".bbbb...",
   ".bbbb...",
   ".b..b...",
   ".b..b...",
   "kk..kk.."],
  ["..yyy...",
   ".yyyyy..",
   "..sks.g.",
   "..sssg..",
   ".bbbbs..",
   "bbbbbb..",
   ".bbbb...",
   ".bbbb...",
   ".b..b...",
   ".b..b...",
   "kk..kk.."],
], palette: ["y": c(0xfdd835), "s": c(0xf2c49b), "k": c(0x3e2723), "b": c(0x1565c0), "g": c(0x9e9e9e)])

let heart = Sprite(frames: [
  [".r.r.",
   "rrrrr",
   ".rrr.",
   "..r.."],
], palette: ["r": c(0xff4081)])

let tank = Sprite(frames: [
  [".....gggg.....",
   "....ggggggkkkk",
   "..gggggggggg..",
   ".gggggggggggg.",
   "kkkkkkkkkkkkkk",
   ".k.k.k.k.k.k.."],
], palette: ["g": c(0x6b8e23), "k": c(0x37474f)])

let jet = Sprite(frames: [
  ["k...........",
   "kk...ww.....",
   "kkkkkkkkkkkk",
   ".kkkkkkkkkk.",
   "k....kk....."],
], palette: ["k": c(0x78909c), "w": c(0x80deea)])

let cat = Sprite(frames: [
  ["o...o",
   "oo.oo",
   "ogogo",
   "oopoo",
   ".ooo.",
   "ooooo",
   "oo.oo"],
  ["o...o",
   "oo.oo",
   "okoko",
   "oopoo",
   ".ooo.",
   "ooooo",
   "oo.oo"],
], palette: ["o": c(0xff9800), "g": c(0x76ff03), "k": c(0x111111), "p": c(0xff80ab)])

let ghost = Sprite(frames: [
  ["..www..",
   ".wwwww.",
   "wwkwkww",
   "wwwwwww",
   "wwwkwww",
   "wwwwwww",
   "wwwwwww",
   "w.w.w.w"],
  ["..www..",
   ".wwwww.",
   "wwkwkww",
   "wwwwwww",
   "wwwkwww",
   "wwwwwww",
   "wwwwwww",
   ".w.w.w."],
], palette: ["w": NSColor(white: 0.93, alpha: 0.85), "k": c(0x111111)])

let bird = Sprite(frames: [
  ["k...k",
   ".k.k.",
   "..k.."],
  [".....",
   "kk.kk",
   "..k.."],
], palette: ["k": c(0xeceff1)])

let hatColors: [UInt32] = [0xe53935, 0x1e88e5, 0x8e24aa, 0xfdd835, 0x43a047, 0xff7043, 0x00acc1]
let carColors: [UInt32] = [0x1e88e5, 0xe53935, 0x43a047, 0xfdd835, 0x8e24aa, 0xff7043, 0xeceff1]
func randomColor(_ list: [UInt32]) -> NSColor { c(list.randomElement(using: &sceneRNG)!) }

/// Hasard des scènes : graine fixe pour un titre liké (toujours la même scène), sinon au hasard.
var sceneRNG = SeededRNG(seed: UInt64.random(in: 0...UInt64.max))

enum SceneKind: CaseIterable {
  case dance, wedding, naughty, roadTrip, bananaParty, spaceRepair, rocketRepair, war, minimal, clock, retroPlatform
  init?(rawName: String) {
    switch rawName {
    case "dance": self = .dance; case "wedding": self = .wedding; case "naughty": self = .naughty
    case "roadTrip": self = .roadTrip; case "bananaParty": self = .bananaParty; case "spaceRepair": self = .spaceRepair
    case "rocketRepair": self = .rocketRepair; case "clock": self = .clock; case "retroPlatform": self = .retroPlatform
    case "war": self = .war; case "none", "minimal": self = .minimal
    default: return nil
    }
  }
}

enum Kind {
  case dancer(center: CGFloat, side: CGFloat) // danse en couple
  case flyer                                  // traverse le ciel
  case still                                  // immobile (maison, lit, vaisseau…)
  case bob                                    // saute sur place
  case driver                                 // voiture : saute régulièrement
  case road(speed: CGFloat)                   // défile avec la route
  case faller(speed: CGFloat)                 // tombe du ciel
}

struct Actor {
  let sprite: Sprite
  var x: CGFloat
  var baseY: CGFloat
  var vx: CGFloat
  var phase: CGFloat
  let kind: Kind
  var alive = true
  var flipped = false
  var tint: [Character: NSColor] = [:]
  var scale: CGFloat = 1
  var bindle = false // pingouin avec un baluchon
}

enum Shape { case square, heart, drop, flake, coin, note, leaf, pill, brick, butterfly, spark }
struct Particle { var x, y, vx, vy, age, life: CGFloat; let color: NSColor; let shape: Shape }
struct Puff { var x: CGFloat; var y: CGFloat; var age: CGFloat; let hue: CGFloat }
struct Ray { var x: CGFloat; var y: CGFloat; let hue: CGFloat; let speed: CGFloat }
struct Star { let x: CGFloat; let y: CGFloat; let tw: CGFloat }

let pixel: CGFloat = 2 // un pixel du dessin = 2 points (Touch Bar : 30 points de haut)

final class SceneView: NSView {
  var text = "" { didSet { textWidth = (text as NSString).size(withAttributes: [.font: font]).width; titleCache = nil } }
  /// Titre pré-rendu (une fois par chanson) : ombre, forme des lettres (masque) et contour.
  /// Avant, le texte arc-en-ciel était recomposé et flouté à chaque image : ~100 % de CPU pendant le défilement.
  private struct TitleCache { let shadow: CGImage; let mask: CGImage; let stroke: CGImage; let edges: [CGFloat]; let size: NSSize; let pad: CGFloat }
  private var titleCache: TitleCache?
  /// Couches de décor fixes, dessinées une fois par scène puis recopiées à chaque image.
  var layerCache: [String: CGImage] = [:]
  var offset: CGFloat = 0
  var phase: CGFloat = 0
  var scrolling = false
  var time: CGFloat = 0
  private(set) var textWidth: CGFloat = 0
  let font = NSFont.systemFont(ofSize: 21, weight: .heavy)
  /// Largeur réellement visible dans la Touch Bar.
  var visibleWidth: CGFloat { let w = visibleRect.width; return w > 100 ? min(w, bounds.width) : 685 }

  private(set) var scene: SceneKind = .dance
  var actors: [Actor] = []
  var particles: [Particle] = []
  var puffs: [Puff] = []
  var rays: [Ray] = []
  var stars: [Star] = []
  var withRays = false
  var withGalaxy = false
  var withRainbows = false
  var galaxyX: CGFloat = 0
  var landmarkX: CGFloat = 0 // arche, lit, vaisseau…
  /// Guerre : instant de l'explosion atomique (secondes depuis le début de la scène).
  let boomAt: CGFloat = 3.6
  var boomed = false
  /// Titre liké : scène fixe propre au morceau + éléments tirés du titre + cadre doré.
  var like: LikeInfo?
  var elements: Set<Element> = []
  var tempo: CGFloat = 1
  // Effets flashy et décors des scènes écrites
  var effects: Set<Effect> = []
  var bpm: CGFloat = 120
  /// Décalage du temps musical : position de lecture Spotify au début de la scène (beat calé sur le vrai morceau).
  var beatShift: CGFloat = 0
  var beatTime: CGFloat { time + beatShift }
  var hues: [CGFloat] = [0.85, 0.12]
  var word: String?
  var lastBeat = -1
  var skyline: [(CGFloat, CGFloat)] = []
  var peaks: [(CGFloat, CGFloat)] = []
  var treeSpots: [CGFloat] = []
  var crops: [CGFloat] = []
  var shroomSpots: [(CGFloat, CGFloat)] = []
  /// Personnages qui courent derrière le lutin, après le titre (tirés au hasard à chaque morceau).
  var chasers: [String] = []
  /// La course derrière le titre n'a lieu qu'une fois sur 30 (SOSSONG_CHASE=1 la force, pour tester).
  var withChase = false
  /// Scène imposée (annonce de l'heure et des RDV), sinon nil.
  var forcedScene: SceneKind?
  var storyAct = 0 // 0 : avant le titre ; 1 et plus : après le titre
  var nukeEnabled: Bool { scene == .war && (like == nil || effects.contains(.nuke)) }

  // MARK: Mise en place (tirage au sort)

  /// Tire une scène au hasard (jamais deux fois la même d'affilée) ; keep: rejoue la scène en cours.
  func resetScene(keep: Bool = false) {
    layerCache.removeAll()
    // Au premier affichage la vue n'est pas encore rognée (1000 points) : la zone visible de la Touch Bar fait ~720 points
    let w = min(visibleWidth, 720)
    let previous = scene
    sceneRNG = SeededRNG(seed: like?.seed ?? UInt64.random(in: 0...UInt64.max))
    elements = like?.elements ?? []
    tempo = elements.contains(.crazy) ? 1.7 : 1
    effects = like?.effects ?? []
    bpm = like?.bpm ?? 120
    hues = like?.hues ?? [0.85, 0.12]
    word = like?.word
    lastBeat = -1
    if let base = like?.base {
      scene = base
    } else if let like {
      // Titre liké : toujours la même scène de base (pas la guerre), choisie par la graine
      let base: [SceneKind] = [.dance, .wedding, .naughty, .roadTrip, .bananaParty, .spaceRepair]
      scene = base[Int(like.seed % UInt64(base.count))]
    } else if !keep {
      scene = SceneKind.allCases.filter { $0 != previous && $0 != .minimal && $0 != .clock }.randomElement()!
      // Le lit coquin est plus rare : 3 fois sur 4 on tire une autre scène (≈ 1 morceau sur 24)
      if scene == .naughty, Int.random(in: 0..<4) != 0 {
        scene = SceneKind.allCases.filter { $0 != previous && $0 != .minimal && $0 != .naughty && $0 != .clock }.randomElement()!
      }
    }
    if let forcedScene { scene = forcedScene } // annonce de l'heure : toujours la scène « plateforme »
    // Test : SOSSONG_SCENE=war (ou dance, wedding, naughty, roadTrip, bananaParty, spaceRepair) force une scène
    if let forced = ProcessInfo.processInfo.environment["SOSSONG_SCENE"], let k = SceneKind.allCases.first(where: { "\($0)" == forced }) { scene = k }
    storyAct = keep ? 1 : 0
    if !keep {
      let drawn = ["blob", "drill", "babyFish", "virus", "pancake"].shuffled()
      let others = ["🦆", "🌮", "🍩", "🐸", "🧽", "🦀", "🍕", "🐙", "🧦", "🥐", "🐌", "🦄", "👾", "🧀", "🐢", "🌭", "🦩", "🥑"].shuffled()
      var pool: [String] = []
      var d = 0, o = 0
      for _ in 0..<Int.random(in: 3...5) {
        if Int.random(in: 0..<10) < 6 && d < drawn.count { pool.append(drawn[d]); d += 1 } else { pool.append(others[o]); o += 1 }
      }
      chasers = pool
      withChase = ProcessInfo.processInfo.environment["SOSSONG_CHASE"] != nil || Int.random(in: 0..<30) == 0
    }
    boomed = false
    actors = []
    particles = []
    puffs = []
    rays = []
    if keep { beatShift += time } // la scène rejoue : le beat continue sans à-coup
    time = 0
    stars = (0..<Int.random(in: 30...90, using: &sceneRNG)).map { _ in Star(x: .random(in: 0...w, using: &sceneRNG), y: .random(in: 0...30, using: &sceneRNG), tw: .random(in: 0...6, using: &sceneRNG)) }
    withRays = Bool.random(using: &sceneRNG)
    withGalaxy = Int.random(in: 0..<3, using: &sceneRNG) == 0
    withRainbows = Int.random(in: 0..<3, using: &sceneRNG) == 0
    galaxyX = .random(in: w * 0.3...w * 0.8, using: &sceneRNG)
    landmarkX = .random(in: w * 0.3...w * 0.55, using: &sceneRNG)

    switch scene {
    case .dance:
      withGalaxy = true; withRays = true; withRainbows = true
      actors.append(Actor(sprite: house, x: .random(in: 8...30, using: &sceneRNG), baseY: 0, vx: 0, phase: 0, kind: .still))
      addDancingPairs(count: Int.random(in: 3...5, using: &sceneRNG), from: 80, span: w * 0.55)
    case .wedding:
      // Mariés au centre sous l'arche, moine qui célèbre, invités autour
      let cx = landmarkX
      actors.append(Actor(sprite: monk, x: cx - 9, baseY: 1, vx: 0, phase: 0, kind: .still))
      actors.append(Actor(sprite: bride, x: cx - 26, baseY: 0, vx: 0, phase: 0, kind: .bob))
      actors.append(Actor(sprite: groom, x: cx + 12, baseY: 0, vx: 0, phase: 0.3, kind: .bob, tint: ["r": randomColor(hatColors)]))
      for i in 0..<Int.random(in: 4...7, using: &sceneRNG) {
        let side: CGFloat = i % 2 == 0 ? -1 : 1
        let x = cx + side * (60 + CGFloat(i / 2) * 22)
        actors.append(Actor(sprite: lutin, x: x, baseY: 1, vx: 0, phase: .random(in: 0...6, using: &sceneRNG), kind: .bob, flipped: side > 0, tint: ["r": randomColor(hatColors)]))
      }
    case .naughty:
      // Le lit tout à gauche, et juste à côté le nain et la blonde
      landmarkX = 4
      actors.append(Actor(sprite: bed, x: landmarkX, baseY: 0, vx: 0, phase: 0, kind: .still,
                          tint: ["r": randomColor(hatColors), "g": randomColor(hatColors), "q": randomColor([0xf48fb1, 0xce93d8, 0x90caf9, 0xef9a9a])]))
      actors.append(Actor(sprite: dwarfBlonde, x: landmarkX + 18 * pixel + 12, baseY: 1, vx: 0, phase: 0, kind: .still))
      // Le moine regarde ailleurs, gêné
      actors.append(Actor(sprite: monk, x: landmarkX + 120 + .random(in: 0...60, using: &sceneRNG), baseY: 1, vx: 0, phase: 0, kind: .still, flipped: true))
      // À droite, dans les montagnes, le nain et la blonde se baladent main dans la main
      actors.append(Actor(sprite: dwarfBlondeWalk, x: w * 0.6, baseY: 1, vx: 0, phase: 0, kind: .road(speed: -0.25)))
    case .roadTrip:
      actors.append(Actor(sprite: car, x: w * 0.3, baseY: 1, vx: 0, phase: 0, kind: .driver,
                          tint: ["c": randomColor(carColors), "r": randomColor(hatColors)]))
      let speed: CGFloat = 3
      for i in 0..<5 {
        actors.append(Actor(sprite: banana, x: w * 0.55 + CGFloat(i) * 150 + .random(in: 0...40, using: &sceneRNG), baseY: 1, vx: 0, phase: 0, kind: .road(speed: speed)))
      }
      for i in 0..<3 {
        actors.append(Actor(sprite: house, x: CGFloat(i) * 260 + .random(in: 0...80, using: &sceneRNG), baseY: 2, vx: 0, phase: 0, kind: .road(speed: speed * 0.4), scale: 0.6))
      }
    case .bananaParty:
      withRainbows = true
      let n = Int.random(in: 7...11, using: &sceneRNG)
      for i in 0..<n {
        actors.append(Actor(sprite: dancingBanana, x: 30 + CGFloat(i) * (w - 80) / CGFloat(n), baseY: 1, vx: 0, phase: .random(in: 0...6, using: &sceneRNG), kind: .bob, flipped: Bool.random(using: &sceneRNG)))
      }
      for _ in 0..<Int.random(in: 6...12, using: &sceneRNG) {
        actors.append(Actor(sprite: banana, x: .random(in: 0...w, using: &sceneRNG), baseY: .random(in: 15...30, using: &sceneRNG), vx: 0, phase: .random(in: 0...6, using: &sceneRNG), kind: .faller(speed: .random(in: 0.4...1.1, using: &sceneRNG))))
      }
      if Bool.random(using: &sceneRNG) { addDancingPairs(count: 1, from: w * 0.75, span: 60) }
    case .minimal where like?.story != nil:
      withRays = false; withGalaxy = false; withRainbows = false
    case .minimal:
      actors.append(Actor(sprite: monk, x: w * 0.3, baseY: 1, vx: 0, phase: 0, kind: .bob))
      actors.append(Actor(sprite: lutin, x: w * 0.62, baseY: 1, vx: 0, phase: 1, kind: .bob, flipped: true, tint: ["r": randomColor(hatColors)]))
    case .rocketRepair:
      // Zone industrielle en plein jour : fusée sous le portique, mécanicien et lutin au travail
      withRays = false; withGalaxy = false; withRainbows = false
      stars = []
      landmarkX = w * 0.4
      actors.append(Actor(sprite: uprightRocket, x: landmarkX, baseY: 2, vx: 0, phase: 0, kind: .still))
      actors.append(Actor(sprite: mechanic, x: landmarkX + 24, baseY: 2, vx: 0, phase: 0, kind: .still, flipped: true))
      actors.append(Actor(sprite: lutin, x: landmarkX - 46, baseY: 2, vx: 0, phase: 0.5, kind: .bob, tint: ["r": randomColor(hatColors)]))
    case .retroPlatform:
      // Jeu de plateforme rétro : un virus patrouille au sol, un blob garde la plateforme flottante
      withRays = false; withGalaxy = false; withRainbows = false
      stars = []
      actors.append(Actor(sprite: virus, x: w * 0.55, baseY: 2.5, vx: 0, phase: 0, kind: .road(speed: 0.45), scale: 0.6))
      actors.append(Actor(sprite: blob, x: w * 0.84, baseY: 8.6, vx: 0, phase: 0.7, kind: .bob, scale: 0.6))
    case .clock:
      // Monde de plateforme : un lutin court sur la corniche pendant que l'heure défile
      withRays = false; withGalaxy = false; withRainbows = false
      stars = []
      landmarkX = w * 0.84
      actors.append(Actor(sprite: lutinRun, x: w * 0.3, baseY: 2.5, vx: 0, phase: 0, kind: .still, flipped: true,
                          tint: ["r": NSColor(calibratedHue: 0.0, saturation: 0.8, brightness: 0.85, alpha: 1)]))
    case .war:
      withRays = false; withGalaxy = false; withRainbows = false
      landmarkX = w * 0.5
      for i in 0..<Int.random(in: 2...4, using: &sceneRNG) {
        let left = i % 2 == 0
        actors.append(Actor(sprite: tank, x: left ? CGFloat(i) * 40 + 10 : w - 40 - CGFloat(i) * 40, baseY: 1,
                            vx: left ? 0.35 : -0.35, phase: .random(in: 0...6, using: &sceneRNG), kind: .road(speed: left ? -0.35 : 0.35), flipped: !left))
      }
      for i in 0..<Int.random(in: 2...3, using: &sceneRNG) {
        actors.append(Actor(sprite: jet, x: -CGFloat(i) * 160 - 20, baseY: .random(in: 9...11, using: &sceneRNG), vx: .random(in: 3.5...5, using: &sceneRNG), phase: .random(in: 0...6, using: &sceneRNG), kind: .flyer))
      }
    case .spaceRepair:
      withRays = Bool.random(using: &sceneRNG); withGalaxy = Bool.random(using: &sceneRNG)
      actors.append(Actor(sprite: spaceship, x: landmarkX, baseY: 1, vx: 0, phase: 0, kind: .still))
      actors.append(Actor(sprite: mechanic, x: landmarkX + 40, baseY: 0, vx: 0, phase: 0, kind: .still, flipped: true))
      if Bool.random(using: &sceneRNG) { actors.append(Actor(sprite: lutin, x: landmarkX - 30, baseY: 1, vx: 0, phase: 0, kind: .bob, tint: ["r": randomColor(hatColors)])) }
    }

    addElementActors(w)
    addSpecActors(w)
    if scene == .naughty { peaks += [(w * 0.66, 15), (w * 0.79, 21), (w * 0.93, 16)] } // montagnes de la balade

    // Volants au hasard : pingouins, fusées, bananes
    let flyers: [Sprite] = [penguin, rocket, banana]
    let forcePenguins = ProcessInfo.processInfo.environment["SOSSONG_PENGUINS"] != nil
    for i in 0..<(forcePenguins ? 3 : Int.random(in: scene == .war || scene == .clock || scene == .retroPlatform ? 0...0 : scene == .roadTrip ? 0...1 : 1...4, using: &sceneRNG)) {
      let sp = flyers.randomElement(using: &sceneRNG)!
      var a = Actor(sprite: sp, x: -CGFloat(i) * w / 3.5 - 30, baseY: .random(in: 6...8, using: &sceneRNG), vx: sp.frames == rocket.frames ? 3.2 : .random(in: 1.6...2.6, using: &sceneRNG),
                    phase: .random(in: 0...6, using: &sceneRNG), kind: .flyer)
      if ProcessInfo.processInfo.environment["SOSSONG_PENGUINS"] != nil { // test : que des pingouins
        a = Actor(sprite: penguin, x: a.x, baseY: a.baseY, vx: 2, phase: a.phase, kind: .flyer)
        a.bindle = i % 2 == 0
      }
      if sp.frames == penguin.frames { a.bindle = Int.random(in: 0..<5, using: &sceneRNG) < 2 }
      actors.append(a)
    }
  }

  func addDancingPairs(count: Int, from left: CGFloat, span: CGFloat) {
    for p in 0..<count {
      let cx = left + span * (CGFloat(p) + 0.5) / CGFloat(count)
      let ph = CGFloat.random(in: 0...6, using: &sceneRNG)
      actors.append(Actor(sprite: monk, x: cx, baseY: 1, vx: 0, phase: ph, kind: .dancer(center: cx, side: -1)))
      actors.append(Actor(sprite: lutin, x: cx, baseY: 1, vx: 0, phase: ph, kind: .dancer(center: cx, side: 1), flipped: true, tint: ["r": randomColor(hatColors)]))
    }
  }

  /// Personnages et objets ajoutés par les mots du titre.
  func addElementActors(_ w: CGFloat) {
    if elements.contains(.galaxy) { withGalaxy = true; withRays = true }
    if elements.contains(.disco) { withRainbows = true }
    if elements.contains(.car), scene != .roadTrip {
      actors.append(Actor(sprite: car, x: -40, baseY: 1, vx: 0, phase: 0, kind: .road(speed: -2.2), tint: ["c": randomColor(carColors), "r": randomColor(hatColors)]))
    }
    if elements.contains(.cat) {
      actors.append(Actor(sprite: cat, x: .random(in: w * 0.1...w * 0.9, using: &sceneRNG), baseY: 1, vx: 0, phase: 1, kind: .bob, tint: ["o": randomColor([0xff9800, 0x9e9e9e, 0x212121, 0xfafafa])]))
    }
    if elements.contains(.ghosts) {
      for i in 0..<3 { actors.append(Actor(sprite: ghost, x: -CGFloat(i) * 120 - 20, baseY: .random(in: 4...8, using: &sceneRNG), vx: .random(in: 0.8...1.4, using: &sceneRNG), phase: CGFloat(i), kind: .flyer)) }
    }
    if elements.contains(.birds) {
      for i in 0..<4 { actors.append(Actor(sprite: bird, x: -CGFloat(i) * 70 - 10, baseY: .random(in: 9...12, using: &sceneRNG), vx: .random(in: 1.2...2, using: &sceneRNG), phase: CGFloat(i), kind: .flyer)) }
    }
    if elements.contains(.rockets) {
      for i in 0..<2 { actors.append(Actor(sprite: rocket, x: -CGFloat(i) * 250 - 40, baseY: .random(in: 8...10, using: &sceneRNG), vx: 3.4, phase: CGFloat(i), kind: .flyer)) }
    }
    if elements.contains(.bananas) {
      for _ in 0..<6 { actors.append(Actor(sprite: banana, x: .random(in: 0...w, using: &sceneRNG), baseY: .random(in: 15...30, using: &sceneRNG), vx: 0, phase: 0, kind: .faller(speed: .random(in: 0.5...1, using: &sceneRNG)))) }
    }
    if elements.contains(.house), !actors.contains(where: { $0.sprite.frames == house.frames }) {
      actors.append(Actor(sprite: house, x: w - 50, baseY: 0, vx: 0, phase: 0, kind: .still))
    }
    if elements.contains(.flowers) {
      flowerSpots = (0..<14).map { _ in (CGFloat.random(in: 0...w, using: &sceneRNG), CGFloat.random(in: 0...1, using: &sceneRNG)) }
    } else { flowerSpots = [] }
  }

  var flowerSpots: [(CGFloat, CGFloat)] = []

  // MARK: Animation

  func step() {
    time += 1.0 / 60
    let w = visibleWidth
    for i in actors.indices where actors[i].alive {
      let a = actors[i]
      switch a.kind {
      case .flyer:
        actors[i].x += a.vx
        if actors[i].x > w + 10 { actors[i].x = -40 }
      case let .dancer(center, side):
        let swing = sin(time * 2.2 * tempo + a.phase)
        actors[i].x = center + side * swing * 13 - CGFloat(a.sprite.width) * pixel / 2
        actors[i].flipped = (side * cos(time * 2.2 + a.phase)) > 0
      case let .road(speed):
        actors[i].x -= speed
        if actors[i].x < -40 { actors[i].x = w + .random(in: 20...120) }
        if actors[i].x > w + 130 { actors[i].x = -30 }
      case let .faller(speed):
        actors[i].baseY -= speed * 0.25
        if actors[i].baseY < -4 { actors[i].baseY = 16; actors[i].x = .random(in: 0...w) }
      case .still, .bob, .driver:
        break
      }
      if scrolling, actors[i].x + CGFloat(a.sprite.width) * pixel * a.scale > offset {
        actors[i].alive = false
        let cx = actors[i].x + CGFloat(a.sprite.width) * pixel * a.scale / 2
        for k in 0..<8 { puffs.append(Puff(x: cx, y: actors[i].baseY * pixel + 10, age: CGFloat(k) * -0.02, hue: .random(in: 0...1))) }
      }
    }
    sceneParticles(w)
    elementParticles(w)
    specParticles(w)
    for i in particles.indices {
      particles[i].x += particles[i].vx; particles[i].y += particles[i].vy; particles[i].age += 1.0 / 60
    }
    particles.removeAll { $0.age > $0.life }
    for i in puffs.indices { puffs[i].age += 1.0 / 60 }
    puffs.removeAll { $0.age > 0.5 }
    if withRays, Int.random(in: 0..<14) == 0 {
      rays.append(Ray(x: .random(in: w * 0.2...w + 60), y: 34, hue: .random(in: 0...1), speed: .random(in: 5...9)))
    }
    for i in rays.indices { rays[i].x -= rays[i].speed; rays[i].y -= rays[i].speed * 0.45 }
    rays.removeAll { $0.y < -20 }
  }

  /// Particules propres à chaque scène : cœurs, confettis, étincelles.
  func sceneParticles(_ w: CGFloat) {
    func alive(_ s: Sprite) -> Actor? { actors.first { $0.alive && $0.sprite.frames == s.frames } }
    switch scene {
    case .wedding:
      if Int.random(in: 0..<3) == 0 { // confettis
        particles.append(Particle(x: landmarkX + .random(in: -90...90), y: 32, vx: .random(in: -0.3...0.3), vy: -.random(in: 0.3...0.7), age: 0, life: 2,
                                  color: NSColor(calibratedHue: .random(in: 0...1), saturation: 0.8, brightness: 1, alpha: 1), shape: .square))
      }
      if Int.random(in: 0..<25) == 0, alive(bride) != nil {
        particles.append(Particle(x: landmarkX - 6, y: 22, vx: .random(in: -0.2...0.2), vy: 0.25, age: 0, life: 1.5, color: .systemPink, shape: .heart))
      }
    case .naughty:
      if Int.random(in: 0..<10) == 0, let b = alive(bed) {
        particles.append(Particle(x: b.x + .random(in: 10...30), y: 14, vx: .random(in: -0.3...0.3), vy: .random(in: 0.2...0.4), age: 0, life: 1.6, color: .systemPink, shape: .heart))
      }
      if Int.random(in: 0..<7) == 0, let cp = alive(dwarfBlondeWalk) { // cœurs au-dessus des amoureux qui se baladent
        particles.append(Particle(x: cp.x + .random(in: 4...20), y: 22, vx: .random(in: -0.2...0.2), vy: .random(in: 0.15...0.3), age: 0, life: 1.8,
                                  color: [.systemPink, .systemRed].randomElement()!, shape: .heart))
      }
    case .spaceRepair:
      if Int.random(in: 0..<2) == 0, let m = alive(mechanic) { // étincelles
        let sx = m.x - 2, sy: CGFloat = 12
        particles.append(Particle(x: sx, y: sy, vx: .random(in: -1.2...0.4), vy: .random(in: -0.6...1.2), age: 0, life: 0.35,
                                  color: [NSColor.yellow, .orange, .white].randomElement()!, shape: .square))
      }
    case .rocketRepair:
      if Int.random(in: 0..<2) == 0, alive(uprightRocket) != nil { // étincelles de la trappe ouverte
        particles.append(Particle(x: landmarkX + 13, y: 14, vx: .random(in: -0.2...1.4), vy: .random(in: -0.6...1.2), age: 0, life: 0.35,
                                  color: [NSColor.yellow, .orange, .white, NSColor(calibratedRed: 0.3, green: 0.9, blue: 0.95, alpha: 1)].randomElement()!, shape: .square))
      }
    case .war:
      if time < boomAt || !nukeEnabled {
        // Tirs des chars, missiles des avions, petites explosions
        if Int.random(in: 0..<20) == 0, let t = actors.filter({ $0.alive && $0.sprite.frames == tank.frames }).randomElement() {
          let dir: CGFloat = t.flipped ? -1 : 1
          let mx = t.flipped ? t.x : t.x + 28
          for _ in 0..<5 { particles.append(Particle(x: mx, y: 9, vx: dir * .random(in: 0.5...2), vy: .random(in: -0.3...0.6), age: 0, life: 0.25, color: .orange, shape: .square)) }
          particles.append(Particle(x: mx, y: 9, vx: dir * 6, vy: 0, age: 0, life: 0.6, color: .yellow, shape: .square))
        }
        if Int.random(in: 0..<9) == 0 {
          let ex = CGFloat.random(in: 0...w)
          for _ in 0..<10 {
            particles.append(Particle(x: ex, y: 3, vx: .random(in: -1...1), vy: .random(in: 0...1.5), age: 0, life: .random(in: 0.3...0.6),
                                      color: [NSColor.orange, .red, .yellow, .darkGray].randomElement()!, shape: .square))
          }
        }
      } else if !boomed {
        boomed = true
      }
      if boomed {
        // Onde de choc : tout est soufflé sur son passage
        let radius = (time - boomAt) * 420
        for i in actors.indices where actors[i].alive && abs(actors[i].x - landmarkX) < radius {
          actors[i].alive = false
          for k in 0..<8 { puffs.append(Puff(x: actors[i].x + 10, y: 8, age: CGFloat(k) * -0.02, hue: .random(in: 0...0.12))) }
        }
        if time - boomAt < 2.5 {
          for _ in 0..<4 { // braises et poussière soulevées sur toute la largeur
            particles.append(Particle(x: .random(in: 0...w), y: .random(in: 0...6), vx: .random(in: -0.4...0.4), vy: .random(in: 0.1...0.6), age: 0, life: 1.2,
                                      color: [NSColor.orange, .red, .brown, .gray].randomElement()!, shape: .square))
          }
        }
      }
    default: break
    }
  }

  /// Particules des éléments du titre (cœurs, pluie, neige, pièces, notes, confettis).
  func elementParticles(_ w: CGFloat) {
    func spawn(_ every: Int, _ make: () -> Particle) { if Int.random(in: 0..<every) == 0 { particles.append(make()) } }
    if elements.contains(.hearts) { spawn(6) { Particle(x: .random(in: 0...w), y: 0, vx: .random(in: -0.2...0.2), vy: .random(in: 0.25...0.5), age: 0, life: 2.2, color: [.systemPink, .systemRed].randomElement()!, shape: .heart) } }
    if elements.contains(.rain) { for _ in 0..<2 { spawn(2) { Particle(x: .random(in: 0...w + 30), y: 31, vx: -0.6, vy: -4, age: 0, life: 0.9, color: NSColor(calibratedRed: 0.5, green: 0.75, blue: 1, alpha: 1), shape: .drop) } } }
    if elements.contains(.snow) { spawn(2) { Particle(x: .random(in: 0...w), y: 31, vx: .random(in: -0.3...0.3), vy: -.random(in: 0.3...0.6), age: 0, life: 4, color: .white, shape: .flake) } }
    if elements.contains(.coins) { spawn(5) { Particle(x: .random(in: 0...w), y: 31, vx: 0, vy: -.random(in: 0.5...0.9), age: 0, life: 3, color: NSColor(calibratedRed: 1, green: 0.8, blue: 0.1, alpha: 1), shape: .coin) } }
    if elements.contains(.notes) { spawn(8) { Particle(x: .random(in: 0...w), y: 2, vx: .random(in: -0.2...0.2), vy: .random(in: 0.2...0.4), age: 0, life: 2.5, color: NSColor(calibratedHue: .random(in: 0...1), saturation: 0.6, brightness: 1, alpha: 1), shape: .note) } }
    if elements.contains(.disco) { spawn(3) { Particle(x: .random(in: 0...w), y: 31, vx: .random(in: -0.3...0.3), vy: -.random(in: 0.3...0.7), age: 0, life: 2, color: NSColor(calibratedHue: .random(in: 0...1), saturation: 0.8, brightness: 1, alpha: 1), shape: .square) } }
    if like != nil { spawn(4) { Particle(x: .random(in: 0...w), y: .random(in: 0...30), vx: 0, vy: 0, age: 0, life: 0.5, color: NSColor(calibratedRed: 1, green: 0.85, blue: 0.3, alpha: 1), shape: .square) } } // paillettes dorées
  }

  /// Décors des éléments du titre (lune, soleil, vagues, flammes, fleurs, éclairs, boule disco).
  func drawElementBackdrop(_ w: CGFloat) {
    if elements.contains(.moon), scene != .naughty {
      NSColor(calibratedRed: 1, green: 0.97, blue: 0.8, alpha: 1).setFill()
      NSBezierPath(ovalIn: NSRect(x: w - 40, y: 14, width: 13, height: 13)).fill()
      NSColor.black.setFill()
      NSBezierPath(ovalIn: NSRect(x: w - 36, y: 16, width: 12, height: 12)).fill()
    }
    if elements.contains(.sun) {
      let cx = w * 0.88, cy: CGFloat = 22
      NSColor.systemYellow.setStroke()
      for k in 0..<8 {
        let a = CGFloat(k) / 8 * 2 * .pi + time
        let p = NSBezierPath()
        p.move(to: NSPoint(x: cx + cos(a) * 8, y: cy + sin(a) * 8))
        p.line(to: NSPoint(x: cx + cos(a) * 12, y: cy + sin(a) * 12))
        p.lineWidth = 1.2
        p.stroke()
      }
      NSColor.systemYellow.setFill()
      NSBezierPath(ovalIn: NSRect(x: cx - 6, y: cy - 6, width: 12, height: 12)).fill()
    }
    if elements.contains(.disco) {
      let cx = w * 0.5
      NSColor(white: 0.6, alpha: 1).setFill()
      NSRect(x: cx - 0.5, y: 26, width: 1, height: 4).fill()
      for k in 0..<12 {
        let a = CGFloat(k) / 12 * 2 * .pi + time * 2
        NSColor(white: 0.55 + 0.45 * abs(sin(a * 3 + time * 5)), alpha: 1).setFill()
        NSRect(x: cx + cos(a) * 3 - 1, y: 22 + sin(a) * 3 - 1, width: 2, height: 2).fill()
      }
    }
    if elements.contains(.lightning), Int(time * 10) % 23 == 0 {
      NSColor(white: 1, alpha: 0.25).setFill()
      NSRect(x: 0, y: 0, width: w + 400, height: 30).fill()
      let bx = CGFloat(stableHash("\(Int(time * 10))") % UInt64(max(1, w)))
      let p = NSBezierPath()
      p.move(to: NSPoint(x: bx, y: 30))
      var y: CGFloat = 30, x = bx
      while y > 2 { y -= 5; x += CGFloat(Int(y) % 2 == 0 ? 4 : -4); p.line(to: NSPoint(x: x, y: y)) }
      p.lineWidth = 1.6
      NSColor(calibratedRed: 1, green: 1, blue: 0.6, alpha: 1).setStroke()
      p.stroke()
    }
  }

  /// Ce qui passe devant les personnages : vagues, flammes, fleurs.
  func drawElementForeground(_ w: CGFloat) {
    if elements.contains(.waves) {
      for x in stride(from: CGFloat(0), to: w + 20, by: 2) {
        let h = 3 + sin(x * 0.08 + time * 4) * 1.5
        NSColor(calibratedRed: 0.1, green: 0.5, blue: 0.95, alpha: 0.85).setFill()
        NSRect(x: x, y: 0, width: 2, height: h).fill()
        if Int(x) % 12 == 0 { NSColor.white.setFill(); NSRect(x: x, y: h, width: 2, height: 1).fill() }
      }
    }
    if elements.contains(.flames) {
      for x in stride(from: CGFloat(0), to: w + 20, by: 5) {
        let h = 3 + abs(sin(x * 0.3 + time * 9)) * 5 + CGFloat.random(in: 0...1.5)
        NSColor.systemRed.setFill(); NSRect(x: x, y: 0, width: 4, height: h).fill()
        NSColor.systemOrange.setFill(); NSRect(x: x + 1, y: 0, width: 2, height: h * 0.7).fill()
        NSColor.systemYellow.setFill(); NSRect(x: x + 1.5, y: 0, width: 1, height: h * 0.35).fill()
      }
    }
    for (x, hue) in flowerSpots {
      NSColor.systemGreen.setFill(); NSRect(x: x + 1, y: 0, width: 1, height: 4).fill()
      NSColor(calibratedHue: hue, saturation: 0.7, brightness: 1, alpha: 1).setFill()
      NSRect(x: x, y: 4, width: 3, height: 3).fill()
      NSColor.yellow.setFill(); NSRect(x: x + 1, y: 5, width: 1, height: 1).fill()
    }
  }

  /// Couronnes, auréoles ou cornes sur la tête des personnages.
  func drawHeadwear(_ a: Actor) {
    guard elements.contains(.crowns) || elements.contains(.halos) || elements.contains(.horns) else { return }
    let wearers = [monk.frames, lutin.frames, bride.frames, groom.frames, mechanic.frames]
    guard wearers.contains(where: { $0 == a.sprite.frames }) else { return }
    var y0 = a.baseY * pixel
    switch a.kind {
    case .dancer, .bob: y0 += abs(sin(time * 7 * tempo + a.phase)) * 4
    default: break
    }
    let top = y0 + CGFloat(a.sprite.height) * pixel, cx = a.x + CGFloat(a.sprite.width) * pixel / 2
    if elements.contains(.halos) {
      let p = NSBezierPath(ovalIn: NSRect(x: cx - 5, y: top + 1.5, width: 10, height: 3))
      p.lineWidth = 1.2
      NSColor(calibratedRed: 1, green: 0.95, blue: 0.4, alpha: 1).setStroke()
      p.stroke()
    } else if elements.contains(.crowns) {
      NSColor(calibratedRed: 1, green: 0.8, blue: 0.1, alpha: 1).setFill()
      NSRect(x: cx - 4, y: top, width: 8, height: 2).fill()
      for k in 0..<3 { NSRect(x: cx - 4 + CGFloat(k) * 3, y: top + 2, width: 2, height: 2).fill() }
    } else {
      NSColor.systemRed.setFill()
      NSRect(x: cx - 5, y: top - 1, width: 2, height: 3).fill()
      NSRect(x: cx + 3, y: top - 1, width: 2, height: 3).fill()
    }
  }

  /// Champignon atomique, flash et onde de choc (scène « guerre »).
  func drawNuke(_ w: CGFloat) {
    let t = time - boomAt
    let cx = landmarkX
    if t < 0 {
      // La bombe tombe
      if t > -1.2 {
        let y = 32 + t / 1.2 * 30
        NSColor.lightGray.setFill()
        NSBezierPath(ovalIn: NSRect(x: cx - 2.5, y: y, width: 5, height: 8)).fill()
      }
      return
    }
    // Nuage de poussière qui s'étale sur toute la largeur
    let dustW = min(w * 2, t * 500)
    NSColor(calibratedRed: 0.45, green: 0.3, blue: 0.2, alpha: min(0.85, t)).setFill()
    NSBezierPath(ovalIn: NSRect(x: cx - dustW / 2, y: -4, width: dustW, height: 12 + min(6, t * 4))).fill()
    // Pied du champignon
    let stemH = min(22, t * 30)
    let hot = max(0, 1 - t / 3)
    NSColor(calibratedRed: 0.6 + 0.4 * hot, green: 0.35 + 0.2 * hot, blue: 0.2, alpha: 1).setFill()
    NSRect(x: cx - 6 - t, y: 2, width: 12 + 2 * t, height: stemH).fill()
    // Chapeau : boule de feu qui gonfle puis fume, jusqu'à couvrir tout l'écran
    let capW = min(w * 1.2, 40 + t * 160), capH = min(18, 8 + t * 6)
    let capY = min(16, 4 + t * 10)
    for k in 0..<3 {
      let k2 = CGFloat(k)
      NSColor(calibratedHue: 0.02 + 0.06 * k2, saturation: 0.9 * hot + 0.1, brightness: 1 - 0.25 * k2 * (1 - hot), alpha: 1).setFill()
      NSBezierPath(ovalIn: NSRect(x: cx - capW / 2 + k2 * capW * 0.12, y: capY + k2 * 2, width: capW * (1 - 0.24 * k2), height: capH - k2 * 3)).fill()
    }
    // Anneau de l'onde de choc
    let ring = NSBezierPath(ovalIn: NSRect(x: cx - t * 420, y: -6, width: t * 840, height: 20))
    ring.lineWidth = 2
    NSColor(white: 1, alpha: max(0, 0.8 - t * 0.5)).setStroke()
    ring.stroke()
    // Flash aveuglant sur tout l'écran
    let flash = max(0, 1 - t / 0.6)
    if flash > 0 {
      NSColor(calibratedRed: 1, green: 1, blue: 0.85, alpha: flash).setFill()
      NSRect(x: 0, y: 0, width: w + 400, height: 30).fill()
    }
  }

  // MARK: Dessin

  func drawSprite(_ a: Actor) {
    let frameIndex: Int
    if a.sprite.frames == bed.frames { frameIndex = Int(time * 8) % 2 } // la couette remue
    else if a.sprite.frames == penguin.frames { frameIndex = [0, 1, 2, 1][Int(time * 14 + a.phase * 5) % 4] } // battements d'ailes
    else if a.sprite.frames == lutinRun.frames { frameIndex = Int(time * 14 + a.phase * 2) % 4 } // course rapide
    else { frameIndex = Int(time * 6 + a.phase * 3) % a.sprite.frames.count }
    let frame = a.sprite.frames[frameIndex]
    let px = pixel * a.scale
    var y0 = a.baseY * pixel
    switch a.kind {
    case .flyer: y0 += sin(time * 4 + a.phase) * 4
    case .dancer, .bob: y0 += abs(sin(time * 7 * tempo + a.phase)) * 4
    case .driver:
      let t = (time / 1.1).truncatingRemainder(dividingBy: 1) // saut au-dessus des bananes
      y0 += t < 0.35 ? sin(t / 0.35 * .pi) * 9 : abs(sin(time * 20)) * 0.8
    case .faller: y0 = a.baseY * pixel
    default: break
    }
    let h = a.sprite.height, wd = a.sprite.width
    for (row, line) in frame.enumerated() {
      for (col, ch) in line.enumerated() {
        guard let color = a.tint[ch] ?? a.sprite.palette[ch] else { continue }
        color.setFill()
        let cx = a.flipped ? wd - 1 - col : col
        NSRect(x: a.x + CGFloat(cx) * px, y: y0 + CGFloat(h - 1 - row) * px, width: px, height: px).fill()
      }
    }
    if case .flyer = a.kind, a.sprite.frames == rocket.frames { // flamme des fusées
      for k in 0..<3 {
        let flick = CGFloat.random(in: 0...1)
        (k == 0 ? NSColor.yellow : NSColor.orange).withAlphaComponent(1 - CGFloat(k) * 0.3).setFill()
        NSRect(x: a.x - CGFloat(k + 1) * pixel * (1.5 + flick), y: y0 + 2 * pixel, width: pixel * 1.5, height: pixel * 2).fill()
      }
    }
    if a.sprite.frames == penguin.frames { drawPenguinExtras(a, y0: y0) }
    if a.sprite.frames == house.frames, a.scale == 1 { // fumée de la cheminée
      for k in 0..<3 {
        let t = (time * 0.8 + CGFloat(k) / 3).truncatingRemainder(dividingBy: 1)
        NSColor(white: 0.8, alpha: 0.7 * (1 - t)).setFill()
        NSRect(x: a.x + 10.5 * pixel + sin(t * 6) * 2, y: y0 + CGFloat(h) * pixel + t * 8, width: 3 + t * 3, height: 3 + t * 3).fill()
      }
    }
    if a.sprite.frames == car.frames { // pot d'échappement
      let t = (time * 3).truncatingRemainder(dividingBy: 1)
      NSColor(white: 0.7, alpha: 0.6 * (1 - t)).setFill()
      NSRect(x: a.x - 3 - t * 12, y: y0 + 3 + t * 3, width: 3 + t * 4, height: 3 + t * 3).fill()
    }
  }

  /// Un gros lutin de la forêt court après le titre, suivi de 3 à 5 personnages au hasard.
  func drawForestLutins() {
    var x: CGFloat = offset + textWidth + 10
    let bob: CGFloat = abs(sin(time * 14)) * 1.5
    var a = Actor(sprite: lutinRun, x: x, baseY: (1 + bob) / pixel, vx: 0, phase: 0, kind: .still, flipped: true)
    a.tint = ["r": NSColor(calibratedHue: 0.0, saturation: 0.8, brightness: 0.85, alpha: 1)]
    drawSprite(a)
    dust(x + 22, 0)
    x += 30
    for (i, name) in chasers.enumerated() {
      let ii = CGFloat(i + 1)
      let sprite: Sprite?
      var hop: CGFloat = abs(sin(time * 10 + ii * 1.7)) * 3
      switch name {
      case "blob": sprite = blob
      case "drill": sprite = drill; hop = abs(sin(time * 20 + ii)) * 0.8
      case "babyFish": sprite = babyFish; hop = abs(sin(time * 7 + ii)) * 9
      case "virus": sprite = virus; hop = 4 + sin(time * 4 + ii) * 3
      case "pancake": sprite = pancake; hop = abs(sin(time * 12 + ii)) * 2
      default: sprite = nil
      }
      if let sp = sprite {
        let ac = Actor(sprite: sp, x: x, baseY: (1 + hop) / pixel, vx: 0, phase: ii, kind: .still, flipped: true)
        drawSprite(ac)
        if name == "drill", Int(time * 30) % 2 == 0 { // étincelles devant la mèche
          NSColor.yellow.setFill()
          NSRect(x: x - 3 - CGFloat.random(in: 0...4), y: 1 + hop + 9 + CGFloat.random(in: -2...2), width: 1.5, height: 1.5).fill()
        }
        if name == "pancake" { // goutte de sirop qui tombe
          let dr: CGFloat = (time * 1.5 + ii).truncatingRemainder(dividingBy: 1)
          NSColor(calibratedRed: 0.6, green: 0.3, blue: 0.1, alpha: 1 - dr).setFill()
          NSRect(x: x + 18, y: 1 + hop + 14 - dr * 14, width: 1.5, height: 2).fill()
        }
        x += CGFloat(sp.width) * pixel + 8
      } else {
        emoji(name, x: x, y: 1 + hop, size: 20)
        x += 26
      }
      dust(x - 6, ii)
    }
  }

  /// Serpent jaune doré (même couleur que l'ancien cadre) qui court le long du bord de la Touch Bar.
  func drawSnake(_ w: CGFloat) {
    let h = bounds.height
    let x0: CGFloat = 1, y0: CGFloat = 1, x1 = w - 3, y1 = h - 3 // carrés de 2 points collés au bord
    let bw = x1 - x0, bh = y1 - y0
    let perimeter = 2 * (bw + bh)
    /// Point du bord à la distance d (sens horaire depuis le coin en haut à gauche).
    func point(_ d: CGFloat) -> NSPoint {
      var s = d.truncatingRemainder(dividingBy: perimeter)
      if s < 0 { s += perimeter }
      if s < bw { return NSPoint(x: x0 + s, y: y1) }; s -= bw
      if s < bh { return NSPoint(x: x1, y: y1 - s) }; s -= bh
      if s < bw { return NSPoint(x: x1 - s, y: y0) }; s -= bw
      return NSPoint(x: x0, y: y0 + s)
    }
    let head = time * 260
    let length: CGFloat = 140
    let gold = NSColor(calibratedRed: 1, green: 0.82, blue: 0.2, alpha: 1)
    // Corps : carrés pixel art, ondule un peu et s'efface vers la queue
    var k: CGFloat = 0
    while k < length {
      let p = point(head - k)
      let f = k / length
      let pulse: CGFloat = Int((k + time * 60) / 6) % 2 == 0 ? 1 : 0.8
      gold.withAlphaComponent((1 - f * 0.85) * pulse).setFill()
      NSRect(x: p.x, y: p.y, width: 2, height: 2).fill()
      k += 2
    }
    // Tête : un peu plus grosse, avec un œil et une langue qui sort par moments
    let p = point(head)
    gold.setFill()
    NSRect(x: p.x - 1, y: p.y - 1, width: 4, height: 4).fill()
    NSColor.black.setFill()
    NSRect(x: p.x + 1, y: p.y + 1, width: 1, height: 1).fill()
    if Int(time * 3) % 2 == 0 {
      let ahead = point(head + 4)
      NSColor.systemRed.setFill()
      NSRect(x: ahead.x + 0.5, y: ahead.y + 0.5, width: 1.5, height: 1.5).fill()
    }
  }

  /// Atelier à gauche de la scène de réparation : outils au mur, établi et pièce à réparer.
  func drawWorkshop() {
    let x0: CGFloat = 4
    let grey = c(0xb0bec5)
    box(c(0x5d4037), x0, 0, 120, 21)
    tri(c(0x8d2b1f), x0 - 4, 20, x0 + 60, 29, x0 + 124, 20)
    box(c(0x3e2723), x0 + 5, 0, 110, 18)
    // Panneau à outils : marteau, clé, scie, tournevis, pince
    box(c(0x8d6e63), x0 + 9, 8, 60, 9)
    box(c(0x795548), x0 + 14, 9, 1.5, 6); box(grey, x0 + 11.5, 14, 6.5, 2.5)
    box(grey, x0 + 24, 9, 1.5, 5); oval(grey, x0 + 22.5, 13, 4.5, 4.5); oval(c(0x8d6e63), x0 + 23.7, 14.2, 2, 2)
    tri(grey, x0 + 31, 15.5, x0 + 43, 15.5, x0 + 43, 10.5); box(c(0xc62828), x0 + 43, 11.5, 3, 4)
    box(c(0xfbc02d), x0 + 51, 12, 2, 4); box(grey, x0 + 51.6, 9, 0.8, 3)
    line(c(0xe53935), x0 + 58, 9, x0 + 63, 16, 1.2); line(c(0xe53935), x0 + 63, 9, x0 + 58, 16, 1.2)
    // Établi, pièce à réparer (engrenage qui tourne + bloc moteur boulonné) et lampe
    box(c(0xa1887f), x0 + 74, 7, 38, 2.5)
    box(c(0x6d4c41), x0 + 76, 0, 2, 7); box(c(0x6d4c41), x0 + 108, 0, 2, 7)
    drawGear(cx: x0 + 84, cy: 12.5, r: 3.5, angle: time * 1.5)
    box(c(0x90a4ae), x0 + 93, 9.5, 12, 5)
    for k in 0..<3 { box(c(0x37474f), x0 + 94.5 + CGFloat(k) * 4, 12.5, 1.2, 1.2) }
    box(c(0xff7043), x0 + 105, 10.5, 3, 1.5) // tuyau
    line(NSColor(white: 0.8, alpha: 1), x0 + 98, 18, x0 + 98, 16, 0.8)
    oval(NSColor(calibratedRed: 1, green: 0.9, blue: 0.5, alpha: 0.18 + 0.06 * sin(time * 9)), x0 + 88, 6, 20, 11)
    box(c(0xffee58), x0 + 96.5, 15, 3, 1.5)
  }

  /// Usine radioactive : deux tours de refroidissement à vapeur verte, réacteur aux fenêtres qui luisent.
  func drawNuclearPlant(_ w: CGFloat) {
    let x = w * 0.64
    for (i, tx) in [x, x + 25].enumerated() {
      for k in 0..<4 { // vapeur verte
        let t = (time * 0.35 + CGFloat(k) / 4 + CGFloat(i) * 0.3).truncatingRemainder(dividingBy: 1)
        oval(NSColor(calibratedRed: 0.55, green: 1, blue: 0.4, alpha: 0.45 * (1 - t)), tx + 5 + t * 8, 17 + t * 10, 8 + t * 8, 5 + t * 4)
      }
      let p = NSBezierPath()
      p.move(to: NSPoint(x: tx, y: 0)); p.line(to: NSPoint(x: tx + 21, y: 0))
      p.curve(to: NSPoint(x: tx + 17, y: 19), controlPoint1: NSPoint(x: tx + 16, y: 6), controlPoint2: NSPoint(x: tx + 15, y: 13))
      p.line(to: NSPoint(x: tx + 4, y: 19))
      p.curve(to: NSPoint(x: tx, y: 0), controlPoint1: NSPoint(x: tx + 6, y: 13), controlPoint2: NSPoint(x: tx + 5, y: 6))
      c(0x9e9e9e).setFill(); p.fill()
      box(c(0xc62828), tx + 4.5, 16, 12, 1.5)
    }
    // Panneau radioactif sur la première tour
    let sx = x + 10.5, sy: CGFloat = 7
    oval(c(0xffd600), sx - 4.5, sy - 4.5, 9, 9)
    c(0x111111).setFill()
    for k in 0..<3 {
      let a = 90 + CGFloat(k) * 120
      let wedge = NSBezierPath()
      wedge.move(to: NSPoint(x: sx, y: sy))
      wedge.appendArc(withCenter: NSPoint(x: sx, y: sy), radius: 3.8, startAngle: a - 30, endAngle: a + 30)
      wedge.close(); wedge.fill()
    }
    oval(c(0xffd600), sx - 1.3, sy - 1.3, 2.6, 2.6)
    oval(c(0x111111), sx - 0.7, sy - 0.7, 1.4, 1.4)
    // Réacteur à dôme, fenêtres vertes qui pulsent, cheminée à feu clignotant
    let rx = x + 50
    oval(c(0x78909c), rx + 4, 6, 28, 14)
    box(c(0x607d8b), rx, 0, 36, 13)
    let pulse = 0.5 + 0.5 * sin(time * 3)
    for k in 0..<4 { box(NSColor(calibratedRed: 0.4, green: 1, blue: 0.3, alpha: 0.55 + 0.45 * pulse), rx + 3 + CGFloat(k) * 8.5, 4, 4, 4) }
    box(c(0x546e7a), rx + 30, 13, 3, 13)
    if Int(time * 2) % 2 == 0 { box(c(0xff1744), rx + 30, 26, 3, 2) }
  }

  /// Zone industrielle (réparation de fusée) : ciel brumeux, silhouettes d'usines, cheminées rayées,
  /// portique avec grue, tapis roulant, bidons, borne à écran et sol en métal riveté.
  func drawIndustrialZone(_ w: CGFloat) {
    let navy = c(0x2b3557), steel = c(0x4a5a8a), haze = c(0x86a0ab), red = c(0xe53935), white = c(0xf5f5f5)
    bands(c(0xc6d6da), c(0x93acb5), w + 400, 30, steps: 6)
    // Arrière-plan : silhouettes d'usines, réservoir, tuyaux, fumée grise
    for (fx, bw, bh) in [(0.02, 22.0, 17.0), (0.16, 12.0, 24.0), (0.5, 18.0, 15.0), (0.7, 14.0, 22.0), (0.88, 24.0, 13.0)] as [(CGFloat, CGFloat, CGFloat)] {
      box(haze, w * fx, 0, bw, bh)
      box(haze, w * fx + bw * 0.3, bh, 3, 4)
    }
    oval(haze, w * 0.27, 4, 16, 16)
    box(haze, w * 0.18, 17, w * 0.1, 2)
    box(haze, w * 0.56, 12, w * 0.15, 2)
    for k in 0..<4 {
      let t = (time * 0.25 + CGFloat(k) / 4).truncatingRemainder(dividingBy: 1)
      oval(NSColor(white: 0.92, alpha: 0.55 * (1 - t)), w * 0.16 + 4 + t * 14, 26 + t * 6, 6 + t * 8, 4 + t * 4)
    }
    // Cheminées rayées rouge et blanc
    for cx in [w * 0.6, w * 0.645] {
      var y: CGFloat = 4
      var k = 0
      while y < 27 { box(k % 2 == 0 ? red : white, cx, y, 7, 4); y += 4; k += 1 }
      box(c(0x9e9e9e), cx - 1, 27, 9, 1.5)
    }
    // Gros tuyau bleu marine à colliers rouges
    box(navy, w * 0.72, 19, w * 0.3, 4)
    var px = w * 0.74
    while px < w { box(red, px, 18.5, 3, 5); px += 28 }
    // Portique de lancement à gauche de la fusée, avec échelle et grue
    let gx = landmarkX - 14
    box(navy, gx, 4, 2, 25); box(navy, gx + 9, 4, 2, 25)
    var gy: CGFloat = 4
    while gy < 26 { line(steel, gx + 1, gy, gx + 10, gy + 6, 1); line(steel, gx + 10, gy, gx + 1, gy + 6, 1); gy += 6 }
    for ly in stride(from: CGFloat(6), to: 28, by: 3) { box(c(0x9fb0c8), gx - 4, ly, 3, 0.8) }
    box(c(0x9fb0c8), gx - 4, 4, 0.8, 24); box(c(0x9fb0c8), gx - 1.8, 4, 0.8, 24)
    box(navy, gx, 27, 50, 2.5)
    for k in 0..<6 { box(c(0xf9a825), gx + 12 + CGFloat(k) * 6, 27.6, 3, 1.3) } // bandes de danger
    let trolley = landmarkX + 2 + (sin(time * 0.7) * 0.5 + 0.5) * 30
    let hook = 17 + sin(time * 1.4) * 2
    box(steel, trolley - 2, 25.5, 6, 2)
    line(c(0x37474f), trolley + 1, 25.5, trolley + 1, hook + 4, 0.8)
    tri(red, trolley - 3, hook, trolley + 5, hook, trolley + 1, hook + 4) // aileron de rechange accroché à la grue
    // Borne à écran cyan et panneau d'alerte qui clignote
    let kx = w * 0.1
    box(c(0x37474f), kx + 3, 4, 2, 7)
    box(red, kx, 10, 8, 7)
    box(NSColor(calibratedRed: 0.31, green: 0.89, blue: 0.94, alpha: 0.7 + 0.3 * sin(time * 4)), kx + 1.5, 11.5, 5, 4)
    tri(Int(time * 2) % 2 == 0 ? c(0xffd600) : red, w * 0.2, 4, w * 0.2 + 8, 4, w * 0.2 + 4, 11)
    box(c(0x111111), w * 0.2 + 3.5, 5.5, 1, 3)
    // Bloc à bandes de danger
    for k in 0..<4 { box(k % 2 == 0 ? red : white, w * 0.03 + CGFloat(k) * 3, 4, 3, 8) }
    // Tapis roulant avec caisses et bidons rouges
    let cx0 = w * 0.72, cl = w * 0.24
    box(navy, cx0, 4, cl, 3.5)
    let shift = (time * 24).truncatingRemainder(dividingBy: 8)
    var dx: CGFloat = -shift
    while dx < cl { if dx >= 0 { box(red, cx0 + dx, 5, 2, 1.5) }; dx += 8 }
    for k in 0..<3 {
      let pos = (time * 24 + CGFloat(k) * cl / 3).truncatingRemainder(dividingBy: cl - 8)
      box(c(0xc8a165), cx0 + pos, 7.5, 7, 6); box(c(0x8d6e3f), cx0 + pos, 10, 7, 1)
    }
    for k in 0..<2 {
      let bx = cx0 + cl + 3 + CGFloat(k) * 7
      box(red, bx, 4, 6, 9); box(c(0xff8a65), bx, 7.5, 6, 1.5); box(white, bx + 2, 9.5, 2, 2)
    }
    // Sol en métal riveté
    box(navy, 0, 0, w + 400, 4)
    box(steel, 0, 3.4, w + 400, 0.8)
    var rx: CGFloat = 4
    while rx < w + 20 { box(c(0x6f80b0), rx, 1.5, 1, 1); rx += 12 }
  }

  /// Monde de plateforme (annonce de l'heure) : ciel vert vif, frange de feuillage, pics turquoise sur deux plans,
  /// paroi et sol en roche magenta bordés de pierre, escargot volant, petite horloge à l'heure exacte.
  func drawPlatformerWorld(_ w: CGFloat) {
    let W = w + 400
    bands(c(0x74e070), c(0x4fc96d), W, 30, steps: 5)
    // Frange de feuillage clair en haut
    var fx: CGFloat = -4
    var k = 0
    while fx < W {
      let hh: CGFloat = [5, 7, 4, 8, 6][k % 5]
      box(c(0xa6f59a), fx, 30 - hh, 10, hh)
      box(c(0x8ce884), fx + 2, 30 - hh - 1.5, 6, 2)
      fx += 9; k += 1
    }
    // Pics turquoise : plan lointain puis plan proche (cerné de sombre)
    func spire(_ x: CGFloat, _ h: CGFloat, _ wd: CGFloat, _ fill: NSColor, _ edge: NSColor?) {
      let p = NSBezierPath()
      p.move(to: NSPoint(x: x - wd / 2, y: 0))
      p.line(to: NSPoint(x: x - wd * 0.28, y: h * 0.75))
      p.curve(to: NSPoint(x: x + wd * 0.28, y: h * 0.75), controlPoint1: NSPoint(x: x - wd * 0.2, y: h * 1.08), controlPoint2: NSPoint(x: x + wd * 0.2, y: h * 1.08))
      p.line(to: NSPoint(x: x + wd / 2, y: 0)); p.close()
      fill.setFill(); p.fill()
      if let edge { p.lineWidth = 1; edge.setStroke(); p.stroke() }
    }
    for (i, fxr) in stride(from: CGFloat(0.04), to: 1.05, by: 0.075).enumerated() {
      spire(w * fxr, [22, 27, 18, 25, 20][i % 5], 16, c(0x3fae92), nil)
    }
    for (i, fxr) in stride(from: CGFloat(0.0), to: 1.05, by: 0.11).enumerated() {
      spire(w * fxr + 18, [14, 19, 11, 17, 13][i % 5], 13, c(0x247a70), c(0x12484d))
    }
    // Escargot volant qui traverse le ciel
    let sx = (time * 40).truncatingRemainder(dividingBy: w + 60) - 30
    let sy = 20 + sin(time * 3) * 2.5
    oval(c(0xf4a64a), sx, sy, 9, 8); oval(c(0xd2583a), sx + 2.5, sy + 2.5, 4, 3.5)
    oval(c(0xf6d7a7), sx + 7, sy - 0.5, 5, 4.5); box(c(0x1b1b1b), sx + 10, sy + 1.8, 1, 1)
    let flap = abs(sin(time * 14)) * 3
    tri(NSColor(white: 1, alpha: 0.85), sx + 2, sy + 7, sx + 6, sy + 7, sx + 3, sy + 9 + flap)
    // Petite horloge à l'heure exacte, perchée sur un pic proche
    let now = Calendar.current.dateComponents([.hour, .minute, .second], from: Date())
    let cx = landmarkX, cy: CGFloat = 19
    oval(c(0x12484d), cx - 6, cy - 6, 12, 12); oval(c(0xfffbe6), cx - 5, cy - 5, 10, 10)
    let ha = CGFloat.pi / 2 - (CGFloat((now.hour ?? 0) % 12) + CGFloat(now.minute ?? 0) / 60) / 12 * 2 * .pi
    let ma = CGFloat.pi / 2 - CGFloat(now.minute ?? 0) / 60 * 2 * .pi
    let sa = CGFloat.pi / 2 - CGFloat(now.second ?? 0) / 60 * 2 * .pi
    line(c(0x1b1b1b), cx, cy, cx + cos(ha) * 2.6, cy + sin(ha) * 2.6, 1.2)
    line(c(0x1b1b1b), cx, cy, cx + cos(ma) * 3.8, cy + sin(ma) * 3.8, 0.9)
    line(c(0xe53935), cx, cy, cx + cos(sa) * 4, cy + sin(sa) * 4, 0.5)
    box(c(0x12484d), cx - 1, 4, 2, 9)
    // Paroi de roche magenta à gauche
    box(c(0xc2307a), 0, 0, 9, 30)
    for yy in stride(from: CGFloat(1), to: 30, by: 5) { box(c(0x8a1f5c), 2 + (yy.truncatingRemainder(dividingBy: 2)) * 2, yy, 3, 2); box(c(0xe0559a), 6, yy + 2, 2, 1.5) }
    box(c(0x8a1f5c), 9, 0, 1.5, 30)
    // Sol : roche magenta et corniche de pierre claire avec cailloux blancs
    box(c(0xc2307a), 0, 0, W, 3)
    var rx: CGFloat = 3
    while rx < W { box(c(0x8a1f5c), rx, 0.5, 3, 1.2); rx += 11 }
    box(c(0xd9d6e6), 0, 3, W, 1.6)
    box(c(0x9a96b0), 0, 2.6, W, 0.5)
    var px: CGFloat = 14
    while px < W { oval(.white, px, 4.2, 3, 2); px += 47 }
    // Poussière sous les pieds du coureur
    dust(w * 0.3 + 22, 0); dust(w * 0.3 + 26, 0.5)
  }

  /// Jeu de plateforme rétro : ciel pâle, collines bleues, nuages cernés, blocs dorés à yeux, pièces,
  /// tuyau orange d'où sort une banane, plateforme d'herbe flottante, lutin qui saute sous les blocs.
  func drawRetroPlatform(_ w: CGFloat) {
    let W = w + 400, ink = c(0x1b1b1b)
    func dome(_ x: CGFloat, _ wd: CGFloat, _ h: CGFloat, _ col: NSColor, _ light: NSColor) {
      let p = NSBezierPath(roundedRect: NSRect(x: x, y: -wd / 2, width: wd, height: h + wd / 2), xRadius: wd / 2, yRadius: wd / 2)
      col.setFill(); p.fill()
      box(light, x + wd * 0.18, h * 0.35, 2, h * 0.4)
    }
    // Nuages blancs cernés de noir (dont un plat qui dérive)
    func cloud(_ x: CGFloat, _ y: CGFloat) {
      for (dx, dy, r) in [(0.0, 0.0, 4.0), (5.0, 2.0, 5.0), (11.0, 0.5, 4.0), (16.0, 0.0, 3.0)] as [(CGFloat, CGFloat, CGFloat)] {
        oval(ink, x + dx - 0.8, y + dy - 0.8, r * 2 + 1.6, r * 2 + 1.6)
      }
      for (dx, dy, r) in [(0.0, 0.0, 4.0), (5.0, 2.0, 5.0), (11.0, 0.5, 4.0), (16.0, 0.0, 3.0)] as [(CGFloat, CGFloat, CGFloat)] {
        oval(.white, x + dx, y + dy, r * 2, r * 2)
      }
      box(c(0xb9dcf5), x + 3, y + 1, 14, 1)
    }
    cachedLayer("retro-ciel", w) {
    box(c(0xe4f1fb), 0, 0, W, 30)
    // Collines bleues arrondies
    dome(w * 0.24, 46, 26, c(0x9cccf6), c(0xc8e3fb))
    dome(w * 0.02, 38, 18, c(0x6db4f0), c(0xa9d4f8))
    dome(w * 0.66, 34, 20, c(0x9cccf6), c(0xc8e3fb))
    cloud(w * 0.16, 19)
    }
    cloud(w * 0.52 + sin(time * 0.3) * 6, 20)
    let fcx = (w * 0.86 - time * 6).truncatingRemainder(dividingBy: w + 60)
    box(.white, fcx < -40 ? fcx + w + 60 : fcx, 25, 40, 3); box(c(0xb9dcf5), (fcx < -40 ? fcx + w + 60 : fcx) + 2, 25, 36, 0.8)
    let mushrooms: [(CGFloat, CGFloat, CGFloat)] = [(0.17, 29.0, 38.0), (0.3, 24.0, 30.0)]
    cachedLayer("retro-champignons", w) {
    // Buissons verts derrière le sol
    for (bx, r) in [(0.0, 6.0), (0.07, 5.0), (0.34, 6.0), (0.47, 4.5), (0.6, 6.5), (0.69, 5.0), (0.93, 6.0)] as [(CGFloat, CGFloat)] {
      oval(c(0x2e9e3a), w * bx - 0.6, 2.4, r * 3 + 1.2, r * 2 + 1.2)
      oval(c(0x4cc24c), w * bx, 3, r * 3, r * 2)
      box(c(0x7fe07a), w * bx + r, 3 + r * 1.3, 2, 1.5)
    }
    // Champignons géants contaminés : chapeau violet à taches vertes qui luisent, bave et spores
    for (mx, mh, mw) in mushrooms {
      let cx = w * mx
      box(ink, cx - 3.8, 4, 7.6, mh - 6); box(c(0xd8cfc0), cx - 3, 4, 6, mh - 6); box(c(0x9ccc65), cx - 1, 6, 1.2, mh - 10)
      let cap = NSBezierPath(roundedRect: NSRect(x: cx - mw / 2, y: mh - 18, width: mw, height: 18), xRadius: mw / 2, yRadius: 9)
      NSGraphicsContext.saveGraphicsState(); NSRect(x: cx - mw, y: mh - 9.8, width: mw * 2, height: 12).clip()
      ink.setFill(); NSBezierPath(roundedRect: cap.bounds.insetBy(dx: -0.8, dy: -0.8), xRadius: mw / 2, yRadius: 9).fill()
      c(0x7b3fa0).setFill(); cap.fill()
      NSGraphicsContext.restoreGraphicsState()
      box(ink, cx - mw / 2 - 0.8, mh - 9.8, mw + 1.6, 1.6); box(c(0x5a2a78), cx - mw / 2, mh - 9.8, mw, 1)
    }
    }
    for (k, (mx, mh, mw)) in mushrooms.enumerated() { // parties animées : taches qui luisent, bave, spores
      let cx = w * mx
      let glow = 0.6 + 0.4 * sin(time * 3 + CGFloat(k) * 2)
      for (dx, dy, r) in [(-0.3, 4.0, 2.5), (0.05, 6.5, 2.0), (0.25, 3.5, 2.2), (-0.12, 1.5, 1.5), (0.32, 1.0, 1.4)] as [(CGFloat, CGFloat, CGFloat)] {
        oval(NSColor(calibratedRed: 0.6, green: 1, blue: 0.34, alpha: glow), cx + dx * mw - r, mh - 9 + dy - r / 2, r * 2, r * 1.6)
      }
      for d in 0..<3 { // bave verte qui coule du chapeau
        let t = (time * 0.6 + CGFloat(d) * 0.33 + CGFloat(k) * 0.2).truncatingRemainder(dividingBy: 1)
        let dx = cx - mw * 0.35 + CGFloat(d) * mw * 0.33
        box(c(0x8bdc3e), dx, mh - 10 - t * 3, 1.2, t * 3)
        if t > 0.7 { box(c(0x8bdc3e), dx, mh - 10 - 3 - (t - 0.7) * 30, 1.2, 1.2) }
      }
      for sp in 0..<6 { // spores qui s'envolent
        let t = (time * 0.35 + CGFloat(sp) / 6 + CGFloat(k) * 0.5).truncatingRemainder(dividingBy: 1)
        let sx = cx - mw / 2 + CGFloat(sp) * mw / 6 + sin(time * 2 + CGFloat(sp)) * 2
        box(NSColor(calibratedRed: 0.7, green: 1, blue: 0.4, alpha: 0.8 * (1 - t)), sx, mh + t * 10, 1.2, 1.2)
      }
    }
    // Tuyau orange : une banane en sort de temps en temps
    let px = w * 0.42
    let pop = max(0, sin(time * 1.1)) * 9
    var b = Actor(sprite: banana, x: px + 2, baseY: (10 + pop) / pixel, vx: 0, phase: 0, kind: .still, scale: 0.8)
    b.flipped = Int(time) % 2 == 0
    drawSprite(b)
    box(ink, px - 0.8, 4, 15.6, 10.8); box(c(0xf39a2b), px, 4, 14, 10); box(c(0xffd08a), px + 2.5, 4, 2, 10); box(c(0xc66a10), px + 11, 4, 2, 10)
    box(ink, px - 2.8, 13.2, 19.6, 5.6); box(c(0xf39a2b), px - 2, 14, 18, 4); box(c(0xffd08a), px + 0.5, 14, 2, 4)
    // Blocs dorés à yeux et lutin qui saute dessous : chaque coup de tête fait jaillir une pièce
    let bx0 = w * 0.08
    let period: CGFloat = 1.6
    let ph = time.truncatingRemainder(dividingBy: period) / period
    let jump = ph < 0.5 ? sin(ph / 0.5 * .pi) * 7 : 0
    for k in 0..<2 {
      let x = bx0 + CGFloat(k) * 11
      let bump: CGFloat = k == 0 && ph > 0.2 && ph < 0.32 ? 1.5 : 0
      box(ink, x - 0.8, 20.2 + bump, 11.6, 9.6); box(c(0xf2b52a), x, 21 + bump, 10, 8)
      box(c(0xffe08a), x + 1, 27 + bump, 8, 1); box(c(0xb07a10), x + 1, 21 + bump, 8, 1)
      if k == 0 && Int(time * 1.3) % 5 != 0 { box(ink, x + 3, 24 + bump, 1, 2.5); box(ink, x + 6, 24 + bump, 1, 2.5) }
      if k == 1 { box(c(0xc98a14), x + 2.5, 23.5, 5, 3) }
    }
    if ph > 0.22 && ph < 0.7 { // pièce qui jaillit du bloc
      let cy = 29 + (ph - 0.22) * 12
      let wd = 4 * abs(cos(time * 12))
      c(0xffc107).setFill(); NSBezierPath(ovalIn: NSRect(x: bx0 + 5 - wd / 2, y: min(cy, 30), width: max(1, wd), height: 5)).fill()
    }
    var l = Actor(sprite: lutin, x: bx0 + 2, baseY: (4 + jump) / pixel, vx: 0, phase: 0, kind: .still, scale: 0.55)
    l.tint = ["r": c(0xe53935)]
    drawSprite(l)
    // Plateforme d'herbe flottante et pièces qui tournent au-dessus
    let fx0 = w * 0.74, fw = w * 0.25
    cachedLayer("retro-sol", w) {
    box(ink, fx0 - 0.8, 10.2, fw + 1.6, 7.6)
    box(c(0xf2c230), fx0, 11, fw, 4.5)
    var sxp = fx0 + 2
    while sxp < fx0 + fw - 3 { box(c(0xd59a1c), sxp, 12 + (sxp.truncatingRemainder(dividingBy: 3)), 2, 1); sxp += 6 }
    box(c(0x4cbb3a), fx0, 15, fw, 2.2)
    var gx = fx0
    while gx < fx0 + fw { tri(c(0x2f9a2c), gx, 15, gx + 3, 15, gx + 1.5, 13.8); gx += 3 }
    // Sol : herbe à franges sur terre jaune mouchetée
    box(c(0xf2c230), 0, 0, W, 3)
    var sx2: CGFloat = 1
    while sx2 < W { box(c(0xd59a1c), sx2, 0.6 + (sx2.truncatingRemainder(dividingBy: 2)), 2, 0.8); sx2 += 5 }
    box(c(0x4cbb3a), 0, 3, W, 1.6)
    var gg: CGFloat = 0
    while gg < W { tri(c(0x2f9a2c), gg, 3, gg + 3, 3, gg + 1.5, 2); gg += 3 }
    box(ink, 0, 4.4, W, 0.5)
    }
    for k in 0..<3 {
      let cxk = fx0 + 10 + CGFloat(k) * 14
      let wd = 4 * abs(cos(time * 4 + CGFloat(k)))
      c(0x1b1b1b).setFill(); NSBezierPath(ovalIn: NSRect(x: cxk - wd / 2 - 0.6, y: 21.4, width: max(1, wd) + 1.2, height: 6.2)).fill()
      c(0xffc107).setFill(); NSBezierPath(ovalIn: NSRect(x: cxk - wd / 2, y: 22, width: max(1, wd), height: 5)).fill()
    }
    // Bassin et sous-marin nucléaire qui fait surface (kiosque, périscope, symbole radioactif, bulles)
    let wx0 = w * 0.5, ww = w * 0.15
    box(ink, wx0 - 0.8, 0, ww + 1.6, 5.2)
    box(c(0x2f7fd6), wx0, 0, ww, 4.4)
    var wv: CGFloat = 0
    while wv < ww { box(c(0x8fd0ff), wx0 + wv, 3.6 + sin(wv * 0.5 + time * 4) * 0.6, 2, 0.8); wv += 3 }
    let subY = 1.5 + sin(time * 1.2) * 1.2
    let sbx = wx0 + ww * 0.15 + sin(time * 0.4) * ww * 0.12
    let hull = NSBezierPath(roundedRect: NSRect(x: sbx, y: subY, width: 46, height: 7), xRadius: 3.5, yRadius: 3.5)
    ink.setFill(); NSBezierPath(roundedRect: hull.bounds.insetBy(dx: -0.8, dy: -0.8), xRadius: 4, yRadius: 4).fill()
    c(0x4f5d52).setFill(); hull.fill()
    box(c(0x6f7f72), sbx + 4, subY + 5, 36, 1)
    box(ink, sbx + 17.2, subY + 6, 11.6, 6.8); box(c(0x4f5d52), sbx + 18, subY + 6.5, 10, 5.5)
    box(c(0x37474f), sbx + 25, subY + 12, 1, 4.5); box(c(0x37474f), sbx + 25, subY + 16, 3, 1)
    for k in 0..<3 { oval(c(0xffeb3b), sbx + 6 + CGFloat(k) * 4, subY + 2.5, 2, 2) } // hublots
    let rcx = sbx + 37, rcy = subY + 3.5
    oval(c(0xffd600), rcx - 2.8, rcy - 2.8, 5.6, 5.6)
    ink.setFill()
    for k in 0..<3 {
      let a = 90 + CGFloat(k) * 120
      let wedge = NSBezierPath(); wedge.move(to: NSPoint(x: rcx, y: rcy))
      wedge.appendArc(withCenter: NSPoint(x: rcx, y: rcy), radius: 2.4, startAngle: a - 30, endAngle: a + 30); wedge.close(); wedge.fill()
    }
    tri(c(0x4f5d52), sbx + 46, subY + 3.5, sbx + 51, subY + 7, sbx + 51, subY) // hélice / gouvernail
    for k in 0..<4 {
      let t = (time * 0.8 + CGFloat(k) / 4).truncatingRemainder(dividingBy: 1)
      oval(NSColor(white: 1, alpha: 0.7 * (1 - t)), sbx + 49 + sin(t * 9) * 1.5, subY + 2 + t * 6, 1.6, 1.6)
    }
    // Un mec en voiture de sport rouge qui traverse tout l'écran et saute par-dessus le bassin
    let carX = (time * 75).truncatingRemainder(dividingBy: w + 90) - 45
    let mid = carX + 16
    var carY: CGFloat = 4.6
    if mid > wx0 - 12 && mid < wx0 + ww + 12 { carY += sin((mid - (wx0 - 12)) / (ww + 24) * .pi) * 12 }
    let body = NSBezierPath()
    body.move(to: NSPoint(x: carX, y: carY + 1.5)); body.line(to: NSPoint(x: carX + 34, y: carY + 1.5))
    body.line(to: NSPoint(x: carX + 35, y: carY + 4)); body.line(to: NSPoint(x: carX + 24, y: carY + 6))
    body.line(to: NSPoint(x: carX + 17, y: carY + 9)); body.line(to: NSPoint(x: carX + 10, y: carY + 9))
    body.line(to: NSPoint(x: carX + 6, y: carY + 6)); body.line(to: NSPoint(x: carX, y: carY + 5.5)); body.close()
    body.lineWidth = 1.4; ink.setStroke(); body.stroke()
    c(0xd50000).setFill(); body.fill()
    box(c(0xff5252), carX + 3, carY + 4.8, 20, 0.8) // reflet
    box(c(0x90caf9), carX + 15.5, carY + 6.3, 5, 2.2) // pare-brise
    oval(c(0xf2c49b), carX + 10.5, carY + 7.8, 4, 4) // le pilote
    box(ink, carX + 12.5, carY + 9.4, 2.5, 1) // lunettes de soleil
    box(c(0x5d4037), carX + 10.5, carY + 10.8, 4, 1.2)
    box(c(0xffee58), carX + 33, carY + 3, 2, 1.2) // phare
    box(ink, carX - 1.5, carY + 5, 3, 1.2) // aileron
    for wx in [carX + 7, carX + 27] {
      let spin = time * 30
      oval(ink, wx - 3, carY - 1.5, 6, 6); oval(c(0x9e9e9e), wx - 1.4, carY + 0.1, 2.8, 2.8)
      box(ink, wx - 0.3 + cos(spin) * 0.8, carY + 1.3 + sin(spin) * 0.8, 0.6, 0.6)
    }
    if carY < 5 { for k in 0..<2 { dust(carX - 4 - CGFloat(k) * 4, CGFloat(k)) } }
  }

  func dust(_ x: CGFloat, _ k: CGFloat) {
    let puff: CGFloat = (time * 3 + k * 0.37).truncatingRemainder(dividingBy: 1)
    NSColor(white: 0.85, alpha: 0.5 * (1 - puff)).setFill()
    NSBezierPath(ovalIn: NSRect(x: x + puff * 8, y: 1 + puff * 3, width: 3 + puff * 4, height: 2 + puff * 3)).fill()
  }

  /// Baluchon sur l'épaule et petite bulle « noot noot ! » de temps en temps.
  func drawPenguinExtras(_ a: Actor, y0: CGFloat) {
    if a.bindle {
      let sx = a.x + 4 * pixel, sy = y0 + 5 * pixel
      let ex = a.x - 3 * pixel, ey = y0 + 11 * pixel
      let stick = NSBezierPath(); stick.move(to: NSPoint(x: sx, y: sy)); stick.line(to: NSPoint(x: ex, y: ey))
      stick.lineWidth = 1.2; NSColor(calibratedRed: 0.55, green: 0.35, blue: 0.2, alpha: 1).setStroke(); stick.stroke()
      NSColor(calibratedRed: 0.85, green: 0.15, blue: 0.15, alpha: 1).setFill()
      NSBezierPath(ovalIn: NSRect(x: ex - 4.5, y: ey - 3.5, width: 8, height: 7)).fill()
      NSColor.white.setFill()
      for (dx, dy) in [(CGFloat(-2.5), CGFloat(-1)), (0.5, 1.5), (1, -2)] { NSRect(x: ex + dx, y: ey + dy, width: 1.2, height: 1.2).fill() }
    }
    // « noot noot » : toutes les 5 s, le bec s'allonge en trompette et s'ouvre en grand, deux fois
    let cycle = (time + a.phase * 1.7).truncatingRemainder(dividingBy: 5)
    var open: CGFloat = 0
    for start in [CGFloat(0), 0.75] where cycle >= start && cycle < start + 0.6 { open = sin((cycle - start) / 0.6 * .pi) }
    guard open > 0.02 else { return }
    drawNoot(a, y0: y0, open: open)
  }

  /// Bec de pingouin en trompette, grand ouvert, avec des ondes sonores.
  func drawNoot(_ a: Actor, y0: CGFloat, open: CGFloat) {
    let px = pixel * a.scale
    let dir: CGFloat = a.flipped ? -1 : 1
    let baseX = a.flipped ? a.x + 3 * px : a.x + 8 * px
    let cy = y0 + 4.5 * px
    let len = (2 + 7 * open) * a.scale, half = (1 + 4 * open) * a.scale
    let tip = baseX + dir * len
    let beak = NSBezierPath()
    beak.move(to: NSPoint(x: baseX, y: cy - 1.2 * a.scale)); beak.line(to: NSPoint(x: baseX, y: cy + 1.2 * a.scale))
    beak.line(to: NSPoint(x: tip, y: cy + half)); beak.line(to: NSPoint(x: tip, y: cy - half)); beak.close()
    NSColor(calibratedRed: 1, green: 0.6, blue: 0, alpha: 1).setFill(); beak.fill()
    // intérieur de la bouche
    NSColor(calibratedRed: 0.55, green: 0.05, blue: 0.1, alpha: 1).setFill()
    NSBezierPath(ovalIn: NSRect(x: tip - 1.6 * open * a.scale, y: cy - half * 0.8, width: 3.2 * open * a.scale, height: half * 1.6)).fill()
    // ondes sonores
    NSColor(white: 1, alpha: 0.8 * open).setStroke()
    for k in 1...2 {
      let r = half + CGFloat(k) * 3 * open
      let arc = NSBezierPath()
      arc.appendArc(withCenter: NSPoint(x: tip, y: cy), radius: r, startAngle: a.flipped ? 140 : -40, endAngle: a.flipped ? 220 : 40)
      arc.lineWidth = 0.9; arc.stroke()
    }
  }

  func drawBackdrop(_ w: CGFloat) {
    for s in stars {
      NSColor(white: 1, alpha: 0.35 + 0.65 * abs(sin(time * 2 + s.tw))).setFill()
      NSRect(x: s.x, y: s.y, width: 1, height: 1).fill()
    }
    if withGalaxy {
      let gy: CGFloat = 16
      for arm in 0..<3 {
        for k in 0..<70 {
          let r = CGFloat(k) / 70
          let a = CGFloat(arm) * 2 * .pi / 3 + r * 5 + time * 0.5
          let hue = (r + time * 0.1).truncatingRemainder(dividingBy: 1)
          NSColor(calibratedHue: hue, saturation: 0.9, brightness: 1, alpha: 0.9 - r * 0.5).setFill()
          let sz: CGFloat = 2.2 - r
          NSRect(x: galaxyX + cos(a) * r * 150, y: gy + sin(a) * r * 13, width: sz, height: sz).fill()
        }
      }
      NSColor(white: 1, alpha: 0.9).setFill()
      NSBezierPath(ovalIn: NSRect(x: galaxyX - 5, y: gy - 2.5, width: 10, height: 5)).fill()
    }
    if withRainbows {
      let colors: [NSColor] = [.systemRed, .systemOrange, .systemYellow, .systemGreen, .systemBlue, .systemIndigo, .systemPurple]
      for (i, rx) in [w * 0.35, w * 0.8, w * 0.52].enumerated() {
        let alpha = max(0, sin(time * 1.2 + CGFloat(i) * 2.1))
        for (j, col) in colors.enumerated() {
          let path = NSBezierPath()
          path.appendArc(withCenter: NSPoint(x: rx, y: 4), radius: 20 - CGFloat(j) * 1.6, startAngle: 0, endAngle: 180)
          path.lineWidth = 1.6
          col.withAlphaComponent(alpha * 0.85).setStroke()
          path.stroke()
        }
      }
    }
    switch scene {
    case .naughty: // lune
      NSColor(calibratedRed: 1, green: 0.97, blue: 0.8, alpha: 1).setFill()
      NSBezierPath(ovalIn: NSRect(x: w - 60, y: 14, width: 13, height: 13)).fill()
      NSColor.black.setFill()
      NSBezierPath(ovalIn: NSRect(x: w - 56, y: 16, width: 12, height: 12)).fill()
    case .spaceRepair: // planète à anneaux
      NSColor.systemPurple.withAlphaComponent(0.9).setFill()
      NSBezierPath(ovalIn: NSRect(x: w - 80, y: 8, width: 16, height: 16)).fill()
      let ring = NSBezierPath(ovalIn: NSRect(x: w - 88, y: 13, width: 32, height: 6))
      ring.lineWidth = 1.2
      NSColor.systemOrange.setStroke()
      ring.stroke()
      drawNuclearPlant(w)
      drawWorkshop()
    case .rocketRepair:
      drawIndustrialZone(w)
    case .clock:
      drawPlatformerWorld(w)
    case .retroPlatform:
      drawRetroPlatform(w)
    case .roadTrip: // soleil + route
      NSColor.systemYellow.setFill()
      NSBezierPath(ovalIn: NSRect(x: w - 70, y: 16, width: 12, height: 12)).fill()
      NSColor(white: 0.25, alpha: 1).setFill()
      NSRect(x: 0, y: 0, width: w + 400, height: 3).fill()
      NSColor.white.setFill()
      let dash = (time * 180).truncatingRemainder(dividingBy: 24)
      var x = -dash
      while x < w + 400 { NSRect(x: x, y: 1, width: 12, height: 1).fill(); x += 24 }
    case .war: // sol désertique, ciel rougeâtre
      NSColor(calibratedRed: 0.35, green: 0.08, blue: 0.05, alpha: 1).setFill()
      NSRect(x: 0, y: 12, width: w + 400, height: 18).fill()
      NSColor(calibratedRed: 0.76, green: 0.6, blue: 0.35, alpha: 1).setFill()
      NSRect(x: 0, y: 0, width: w + 400, height: 3).fill()
    case .wedding: // arche fleurie
      let cx = landmarkX
      for k in 0..<24 {
        let a = CGFloat(k) / 23 * .pi
        NSColor(calibratedHue: CGFloat(k % 4) * 0.22 + 0.9, saturation: 0.5, brightness: 1, alpha: 1).setFill()
        NSRect(x: cx + cos(a) * 34 - 1, y: 4 + sin(a) * 24, width: 3, height: 3).fill()
      }
      NSColor.systemGreen.setFill()
      NSRect(x: cx - 35, y: 0, width: 2, height: 6).fill()
      NSRect(x: cx + 33, y: 0, width: 2, height: 6).fill()
    default: break
    }
    for r in rays {
      let path = NSBezierPath()
      path.move(to: NSPoint(x: r.x, y: r.y))
      path.line(to: NSPoint(x: r.x + 26, y: r.y + 11.7))
      path.lineWidth = 1.4
      NSColor(calibratedHue: r.hue, saturation: 0.6, brightness: 1, alpha: 0.9).setStroke()
      path.stroke()
      NSColor.white.setFill()
      NSRect(x: r.x - 1, y: r.y - 1, width: 2.5, height: 2.5).fill()
    }
  }

  override var isOpaque: Bool { true } // fond noir plein : pas de composition avec ce qu'il y a derrière
  override func draw(_ dirtyRect: NSRect) {
    let w = visibleWidth
    NSColor.black.setFill()
    bounds.fill()
    NSGraphicsContext.saveGraphicsState()
    applyShake()
    // Pendant le défilement, la scène reste visible derrière le titre (plus de noir)
    drawEffectsBehind(w)
    if let story = like?.story {
      drawStory(story, w)
    } else {
      drawBackdrop(w)
      drawElementBackdrop(w)
      drawSpecBackdrop(w)
      for a in actors where a.alive { drawSprite(a); drawHeadwear(a) }
      drawSpecOverActors(w)
      drawElementForeground(w)
      drawSpecForeground(w)
      if nukeEnabled { drawNuke(w) }
    }
    for p in particles {
      let alpha = 1 - p.age / p.life
      switch p.shape {
      case .heart:
        var hp = Actor(sprite: heart, x: p.x, baseY: 0, vx: 0, phase: 0, kind: .still)
        hp.scale = 0.75
        hp.tint = ["r": p.color.withAlphaComponent(alpha)]
        hp.baseY = p.y / pixel
        drawSprite(hp)
      case .square:
        p.color.withAlphaComponent(alpha).setFill()
        NSRect(x: p.x, y: p.y, width: 2, height: 2).fill()
      case .drop:
        p.color.withAlphaComponent(0.8).setFill()
        NSRect(x: p.x, y: p.y, width: 1, height: 4).fill()
      case .flake:
        p.color.withAlphaComponent(0.9).setFill()
        let fx = p.x + sin(p.age * 3 + p.vx * 10) * 3
        NSRect(x: fx, y: p.y, width: 2, height: 2).fill()
      case .coin:
        let wd = 4 * abs(cos(p.age * 6))
        p.color.setFill()
        NSBezierPath(ovalIn: NSRect(x: p.x - wd / 2, y: p.y, width: max(1, wd), height: 4)).fill()
      case .note:
        ("♪" as NSString).draw(at: NSPoint(x: p.x, y: p.y), withAttributes: [.font: NSFont.boldSystemFont(ofSize: 9), .foregroundColor: p.color.withAlphaComponent(alpha)])
      default:
        drawExtraParticle(p, alpha: alpha)
      }
    }
    if like != nil { drawBeatDancers(w) }
    drawEffectsOver(w)
    NSGraphicsContext.restoreGraphicsState()
    if like != nil { drawSnake(w) } // serpent doré qui fait le tour de l'écran (titres likés)
    for p in puffs where p.age > 0 {
      let r = 3 + p.age * 30
      NSColor(calibratedHue: p.hue, saturation: 0.8, brightness: 1, alpha: 1 - p.age * 2).setFill()
      let angle = p.hue * .pi * 2
      NSRect(x: p.x + cos(angle) * r, y: p.y + sin(angle) * r * 0.5, width: 3, height: 3).fill()
    }
    guard scrolling else { return }
    // bandeau sombre léger derrière le titre pour qu'il reste lisible sur la scène
    NSColor(white: 0, alpha: 0.35).setFill()
    NSBezierPath(roundedRect: NSRect(x: offset - 6, y: 2, width: textWidth + 12, height: bounds.height - 4), xRadius: 6, yRadius: 6).fill()
    drawTitle()
    if withChase { drawForestLutins() }
  }
}

extension SceneView {
  /// Rend le titre dans trois images (à 2× pour la Touch Bar), une seule fois par chanson.
  private func makeTitleCache() -> TitleCache? {
    let scale: CGFloat = 2, pad: CGFloat = 6
    let size = NSSize(width: ceil(textWidth + pad * 2), height: bounds.height)
    let pw = Int(size.width * scale), ph = Int(size.height * scale)
    guard pw > 0, ph > 0 else { return nil }
    let textH = (text as NSString).size(withAttributes: [.font: font]).height
    let origin = NSPoint(x: pad, y: (size.height - textH) / 2)
    func render(gray: Bool, _ attrs: [NSAttributedString.Key: Any]) -> CGImage? {
      guard let ctx = gray
        ? CGContext(data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)
        : CGContext(data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
      else { return nil }
      ctx.scaleBy(x: scale, y: scale)
      NSGraphicsContext.saveGraphicsState()
      NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
      (text as NSString).draw(at: origin, withAttributes: attrs)
      NSGraphicsContext.restoreGraphicsState()
      return ctx.makeImage()
    }
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(white: 0, alpha: 0.9)
    shadow.shadowBlurRadius = 3
    shadow.shadowOffset = .zero
    guard let sh = render(gray: false, [.font: font, .foregroundColor: NSColor.black, .shadow: shadow]),
          let mk = render(gray: true, [.font: font, .foregroundColor: NSColor.white]),
          let st = render(gray: false, [.font: font, .strokeColor: NSColor(white: 0.05, alpha: 1), .strokeWidth: 3])
    else { return nil }
    // Bords de chaque lettre, pour lui donner sa couleur
    var edges: [CGFloat] = [pad]
    var prefix = ""
    for ch in text {
      prefix.append(ch)
      edges.append(pad + (prefix as NSString).size(withAttributes: [.font: font]).width)
    }
    return TitleCache(shadow: sh, mask: mk, stroke: st, edges: edges, size: size, pad: pad)
  }

  /// Dessine le titre : ombre, puis chaque lettre remplie de sa teinte (masque), puis le contour.
  func drawTitle() {
    if titleCache == nil { titleCache = makeTitleCache() }
    guard let c = titleCache, let ctx = NSGraphicsContext.current?.cgContext else { return }
    let r = CGRect(x: offset - c.pad, y: 0, width: c.size.width, height: c.size.height)
    guard r.maxX > 0, r.minX < bounds.width else { return }
    ctx.interpolationQuality = .none
    ctx.draw(c.shadow, in: r)
    ctx.saveGState()
    ctx.clip(to: r, mask: c.mask)
    for i in 0..<(c.edges.count - 1) {
      let x0 = r.minX + c.edges[i], x1 = r.minX + c.edges[i + 1]
      if x1 < 0 || x0 > bounds.width { continue }
      var hue = (phase + CGFloat(i) * 0.045).truncatingRemainder(dividingBy: 1)
      if hue < 0 { hue += 1 }
      ctx.setFillColor(NSColor(calibratedHue: hue, saturation: 0.85, brightness: 1, alpha: 1).cgColor)
      // un peu de débord pour ne pas laisser de liseré entre deux lettres
      ctx.fill(CGRect(x: x0 - 0.5, y: 0, width: x1 - x0 + 1, height: r.height))
    }
    ctx.restoreGState()
    ctx.draw(c.stroke, in: r)
  }
}

extension SceneView {
  /// Dessine une partie fixe du décor depuis le cache (rendue une seule fois par scène, à 2× pour la Touch Bar).
  func cachedLayer(_ key: String, _ w: CGFloat, _ body: () -> Void) {
    let k = key + "-\(Int(w))"
    let pad: CGFloat = 12, scale: CGFloat = 2
    let rect = CGRect(x: -pad, y: 0, width: bounds.width + pad * 2, height: bounds.height)
    if layerCache[k] == nil {
      guard let ctx = CGContext(data: nil, width: Int(rect.width * scale), height: Int(rect.height * scale), bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
      else { return body() }
      ctx.scaleBy(x: scale, y: scale)
      ctx.translateBy(x: pad, y: 0)
      NSGraphicsContext.saveGraphicsState()
      NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
      body()
      NSGraphicsContext.restoreGraphicsState()
      layerCache[k] = ctx.makeImage()
    }
    guard let img = layerCache[k], let cg = NSGraphicsContext.current?.cgContext else { return body() }
    cg.interpolationQuality = .none
    cg.draw(img, in: rect)
  }
}

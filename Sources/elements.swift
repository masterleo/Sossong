// Éléments de décor tirés des mots du titre (scènes spéciales des titres likés).
import AppKit

enum Element: String, CaseIterable {
  case hearts, flames, rain, snow, moon, sun, galaxy, waves, coins, car, disco, crowns, halos, horns
  case flowers, cat, bananas, rockets, lightning, ghosts, house, notes, crazy, birds
  case ufo, aliens, mushrooms, city, mountains, trees, leaves, skulls, eyes, butterflies, robots, train, plane, ship
  case church, clock, pills, zombies, horse, rats, vegetables, bricks, trapeze, comet, shadows
}

/// Gros effets flashy, calés sur le tempo du morceau.
enum Effect: String, CaseIterable {
  case strobe, fireworks, lasers, pulse, tunnel, glitch, spiral, shake, invert, word, equalizer, rainbow, nuke
}

/// Mots-clés (français, anglais, espagnol ; sans accents) → élément.
private let keywordMap: [String: Element] = {
  let table: [Element: [String]] = [
    .hearts: ["love", "amour", "coeur", "heart", "kiss", "bisou", "baby", "bebe", "amor", "corazon", "lover", "aime", "je t'aime", "romance", "cherie", "darling", "valentine"],
    .flames: ["fire", "feu", "flame", "flamme", "burn", "brule", "chaud", "caliente", "fuego", "inferno", "blaze"],
    .rain: ["rain", "pluie", "tears", "larmes", "cry", "pleure", "lluvia", "storm", "drown", "umbrella"],
    .snow: ["snow", "neige", "winter", "hiver", "cold", "froid", "ice", "glace", "frozen", "christmas", "noel", "nieve"],
    .moon: ["night", "nuit", "moon", "lune", "midnight", "minuit", "dark", "noche", "luna", "sombre", "nights", "soir", "evening"],
    .sun: ["sun", "soleil", "summer", "ete", "sunshine", "sol", "verano", "day", "jour", "morning", "matin", "light", "lumiere", "golden"],
    .galaxy: ["star", "stars", "etoile", "etoiles", "galaxy", "galaxie", "space", "espace", "cosmos", "cosmic", "universe", "univers", "estrella", "planet", "planete", "sky", "ciel", "orbit"],
    .waves: ["sea", "mer", "ocean", "wave", "waves", "vague", "water", "eau", "beach", "plage", "mar", "island", "ile", "surf", "river", "riviere", "playa", "agua"],
    .coins: ["money", "cash", "dollar", "dollars", "euro", "rich", "riche", "gold", "diamond", "diamant", "bling", "dinero", "millionaire", "bank", "paid", "argent", "fric", "oseille"],
    .car: ["car", "drive", "driving", "road", "route", "highway", "ride", "voiture", "race", "speed", "vitesse", "coche", "fast", "cruise", "bolide"],
    .disco: ["dance", "danse", "party", "fete", "club", "disco", "baila", "bailar", "fiesta", "groove", "boogie", "funk", "night fever", "dancing", "dancefloor"],
    .crowns: ["king", "queen", "roi", "reine", "prince", "princess", "princesse", "crown", "couronne", "royal", "rey", "reina", "empire", "throne", "boss"],
    .halos: ["angel", "ange", "heaven", "paradis", "paradise", "god", "dieu", "pray", "priere", "cielo", "holy", "saint", "bless", "grace", "angels"],
    .horns: ["devil", "diable", "demon", "hell", "enfer", "satan", "sin", "peche", "wicked", "evil", "diablo"],
    .flowers: ["flower", "flowers", "fleur", "fleurs", "rose", "roses", "garden", "jardin", "spring", "printemps", "flor", "bloom", "daisy", "lily"],
    .cat: ["cat", "chat", "gato", "kitty", "minou", "pussy", "meow", "miaou"],
    .bananas: ["banana", "banane", "platano", "monkey", "singe", "fruit", "tropical"],
    .rockets: ["rocket", "fusee", "fly", "flying", "voler", "vole", "high", "plane", "avion", "launch", "moonwalk", "astronaut", "astronaute", "jet"],
    .lightning: ["thunder", "tonnerre", "lightning", "eclair", "orage", "electric", "electrique", "heavy", "metal", "rock", "power", "energy", "energie", "shock", "boom", "bang"],
    .ghosts: ["ghost", "fantome", "dead", "death", "mort", "zombie", "spirit", "esprit", "haunted", "skull", "halloween", "fantasma", "muerte"],
    .house: ["home", "maison", "house", "casa", "chez", "room", "chambre", "family", "famille", "village"],
    .notes: ["music", "musique", "song", "chanson", "sing", "chante", "melody", "melodie", "musica", "cancion", "beat", "rhythm", "rythme", "radio", "piano", "guitar", "guitare"],
    .crazy: ["crazy", "fou", "folle", "loco", "loca", "wild", "sauvage", "insane", "madness", "folie", "freak", "hype", "turbo"],
    .birds: ["bird", "birds", "oiseau", "oiseaux", "pajaro", "wings", "ailes", "free", "libre", "freedom", "liberte", "dove", "colombe", "eagle", "aigle"],
    .ufo: ["ufo", "ovni", "alien", "aliens", "extraterrestre", "spaced", "martian"],
    .aliens: ["et", "martien", "invader", "invaders"],
    .mushrooms: ["mushroom", "mushrooms", "champignon", "champignons", "psychedelic", "psychedelique", "trance", "trip", "stoned", "high"],
    .city: ["city", "ville", "downtown", "stadt", "berlin", "paris", "london", "miami", "york", "street", "rue", "avenue", "streets", "urban"],
    .mountains: ["mountain", "mountains", "montagne", "montagnes", "berg", "peak", "sommet", "hill", "colline", "alps", "alpes"],
    .trees: ["tree", "trees", "arbre", "arbres", "forest", "foret", "wald", "jungle", "woods", "bois", "grass", "herbe"],
    .leaves: ["leaf", "leaves", "feuille", "feuilles", "autumn", "automne", "fall", "fallen", "herbst"],
    .skulls: ["skull", "crane", "dying", "grave", "tombe", "deadman", "remains", "kill", "murder"],
    .eyes: ["eye", "eyes", "yeux", "oeil", "augen", "blink", "look", "regard", "see", "vision", "picture", "watch", "hypno"],
    .butterflies: ["butterfly", "butterflies", "papillon", "papillons", "schmetterling", "schmetterlinge", "mariposa"],
    .robots: ["robot", "robots", "android", "cyborg", "machine", "protocol", "digital", "pixel", "bits", "binary", "computer"],
    .train: ["train", "zug", "tren", "railway", "gare", "station", "metro", "voyage", "travel"],
    .plane: ["plane", "airplane", "avion", "flugzeug", "flight", "vol", "america", "airport"],
    .ship: ["ship", "boat", "bateau", "navire", "sail", "sailor", "marin", "pirate", "shanty", "titanic", "captain", "capitaine", "sos"],
    .church: ["church", "eglise", "kirche", "iglesia", "amen", "ameno", "monastere", "chapel", "cathedral", "requiem", "hallelujah", "toccata", "fugue"],
    .clock: ["time", "temps", "zeit", "tiempo", "clock", "horloge", "hour", "heure", "minute", "tuesday", "monday", "friday", "sunday", "days", "forever", "toujours", "demain", "tomorrow", "yesterday", "hier"],
    .pills: ["pill", "pills", "drug", "drugs", "drogue", "medicine", "doctor", "pharmacy", "sicko"],
    .zombies: ["zombie", "zombies", "undead", "monster", "monstre", "animal", "creature", "creatures", "walking"],
    .horse: ["horse", "cheval", "pferd", "caballo", "cowboy", "western", "ride", "noon", "rodeo"],
    .rats: ["rat", "rats", "mouse", "souris", "maus", "chinchilla", "hamster", "trap"],
    .vegetables: ["radish", "radis", "vegetable", "legume", "carrot", "carotte", "potato", "patate", "field", "farm", "ferme"],
    .bricks: ["lego", "brick", "bricks", "brique", "wall", "mur", "block", "blocks", "build", "mess", "fiasco", "collapse", "tetris"],
    .trapeze: ["trapeze", "circus", "cirque", "acrobat", "acrobate", "swing", "balance"],
    .comet: ["comet", "comete", "komet", "orion", "venus", "mars", "jupiter", "saturn", "meteor", "asteroid"],
    .shadows: ["shadow", "shadows", "ombre", "ombres", "schatten", "sombra", "outsider", "footsteps", "silhouette", "fear", "peur"],
  ]
  var m: [String: Element] = [:]
  // Ordre fixe (un mot présent dans deux listes donne toujours le même élément)
  for (e, words) in table.sorted(by: { $0.key.rawValue < $1.key.rawValue }) { for w in words where m[w] == nil { m[w] = e } }
  return m
}()

/// Éléments évoqués par le titre (pas l'artiste : « Johnny Cash » ou « Queen » trompaient) ;
/// s'il n'y en a pas, deux éléments tirés au sort de façon stable.
func elements(forTitle title: String, artist: String, rng: inout SeededRNG) -> Set<Element> {
  let text = title.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).lowercased()
  let words = text.split(whereSeparator: { !$0.isLetter && $0 != "'" }).map(String.init)
  var found = Set(words.compactMap { keywordMap[$0] })
  // Expressions de plusieurs mots
  for (k, e) in keywordMap where k.contains(" ") && text.contains(k) { found.insert(e) }
  // Pluriels simples : « hearts », « fleurs »…
  for w in words where w.hasSuffix("s") { if let e = keywordMap[String(w.dropLast())] { found.insert(e) } }
  // Mots composés : « Ghostbusters », « Heartbeat », « Moonlight »… (mots-clés d'au moins 4 lettres en début de mot)
  for w in words where w.count > 5 {
    for (k, e) in keywordMap where k.count >= 4 && !k.contains(" ") && k != "hell" && w.hasPrefix(k) { found.insert(e) }
  }
  if found.isEmpty {
    var all = Element.allCases
    all.shuffle(using: &rng)
    found = Set(all.prefix(2))
  }
  return found
}

/// Générateur pseudo-aléatoire à graine (SplitMix64) : la même graine donne toujours la même scène.
struct SeededRNG: RandomNumberGenerator {
  var state: UInt64
  init(seed: UInt64) { state = seed }
  mutating func next() -> UInt64 {
    state &+= 0x9E37_79B9_7F4A_7C15
    var z = state
    z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
    z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
    return z ^ (z >> 31)
  }
}

/// Empreinte stable d'un texte (FNV-1a 64 bits), identique d'un lancement à l'autre.
func stableHash(_ s: String) -> UInt64 {
  var h: UInt64 = 0xcbf2_9ce4_8422_2325
  for b in s.utf8 { h ^= UInt64(b); h = h &* 0x0000_0100_0000_01B3 }
  return h
}

/// Ce qui rend la scène d'un titre liké unique.
struct LikeInfo {
  let seed: UInt64
  let elements: Set<Element>
  var effects: Set<Effect> = []
  var base: SceneKind?
  var hues: [CGFloat] = [0.85, 0.12]
  var bpm: CGFloat = 120
  var word: String?
  var story: Story?
  var trackId: String?
}

/// Scène générée automatiquement (titres likés sans scène écrite, par exemple ceux d'un ami).
func likeInfo(title: String, artist: String) -> LikeInfo {
  let seed = stableHash(normalizeKey(title) + "|" + normalizeKey(firstArtist(artist)))
  var rng = SeededRNG(seed: seed)
  var info = LikeInfo(seed: seed, elements: elements(forTitle: title, artist: artist, rng: &rng))
  var fx = Effect.allCases.filter { $0 != .nuke && $0 != .word }
  fx.shuffle(using: &rng)
  info.effects = Set(fx.prefix(3))
  info.hues = [CGFloat.random(in: 0...1, using: &rng), CGFloat.random(in: 0...1, using: &rng)]
  info.bpm = [90, 100, 110, 120, 128, 140].randomElement(using: &rng)!
  let short = title.replacingOccurrences(of: #"\s*[\(\[].*$"#, with: "", options: .regularExpression).uppercased()
  if short.count <= 12 { info.word = short; info.effects.insert(.word) }
  return info
}

/// Scènes écrites à la main pour des titres précis (fichier scenes.json de l'app) :
/// identifiant Spotify → « base|éléments|effets|teinte1,teinte2|tempo|mot ».
let handmadeScenes: [String: String] = {
  guard let url = Bundle.main.url(forResource: "scenes", withExtension: "json"),
        let d = try? Data(contentsOf: url), let m = try? JSONDecoder().decode([String: String].self, from: d) else { return [:] }
  return m
}()

func handmadeLikeInfo(trackId: String, title: String, artist: String) -> LikeInfo? {
  if let story = handmadeStories[trackId] {
    var info = LikeInfo(seed: stableHash(trackId), elements: [])
    info.base = .minimal
    info.story = story
    info.effects = story.effects
    info.hues = story.hues
    info.bpm = realBPM[trackId] ?? story.bpm
    info.trackId = trackId
    return info
  }
  guard let spec = handmadeScenes[trackId] else { return nil }
  let p = spec.components(separatedBy: "|")
  guard p.count >= 5 else { return nil }
  let seed = stableHash(trackId)
  var info = LikeInfo(seed: seed, elements: Set(p[1].split(separator: ",").compactMap { Element(rawValue: String($0)) }))
  info.base = SceneKind(rawName: p[0])
  info.effects = Set(p[2].split(separator: ",").compactMap { Effect(rawValue: String($0)) })
  let h = p[3].split(separator: ",").compactMap { Double($0) }.map { CGFloat($0) }
  if h.count == 2 { info.hues = h }
  info.bpm = realBPM[trackId] ?? CGFloat(Double(p[4]) ?? 120)
  if p.count > 5, !p[5].isEmpty { info.word = p[5]; info.effects.insert(.word) }
  info.trackId = trackId
  return info
}

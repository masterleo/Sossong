// Sossong : annonce à voix haute (et fait défiler dans la Touch Bar) chaque morceau joué sur le Mac,
// comme le VoiceOver de l'iPod shuffle. Source : le « À l'écoute » de macOS (Spotify, SoundCloud,
// YouTube Music, Apple Music, Deezer… y compris dans le navigateur).
import AVFoundation
import Cocoa
import EventKit
import IOKit.pwr_mgt
import NaturalLanguage
import ServiceManagement

// MARK: - « À l'écoute » de macOS (framework privé MediaRemote)

typealias GetInfoFn = @convention(c) (DispatchQueue, @escaping ([String: Any]?) -> Void) -> Void
typealias GetPidFn = @convention(c) (DispatchQueue, @escaping (Int32) -> Void) -> Void

let mediaRemote = CFBundleCreate(kCFAllocatorDefault, NSURL(fileURLWithPath: "/System/Library/PrivateFrameworks/MediaRemote.framework"))
func mrFunction<T>(_ name: String, as: T.Type) -> T? {
  guard let b = mediaRemote, let p = CFBundleGetFunctionPointerForName(b, name as CFString) else { return nil }
  return unsafeBitCast(p, to: T.self)
}
let getNowPlayingInfo = mrFunction("MRMediaRemoteGetNowPlayingInfo", as: GetInfoFn.self)
let getNowPlayingPid = mrFunction("MRMediaRemoteGetNowPlayingApplicationPID", as: GetPidFn.self)
typealias RegisterFn = @convention(c) (DispatchQueue) -> Void
let registerForNotifications = mrFunction("MRMediaRemoteRegisterForNowPlayingNotifications", as: RegisterFn.self)

struct Track: Equatable { let title: String; let artist: String }

/// Le morceau en cours ressemble-t-il à de la musique (pochette carrée ou album) ? Mis à jour par nowPlaying.
var nowPlayingLooksLikeMusic = false

/// Morceau en cours de lecture (nil si rien ne joue), et identifiant de l'app qui le joue.
func nowPlaying(_ done: @escaping (Track?, String?) -> Void) {
  // Test : SOSSONG_NO_MEDIAREMOTE=1 simule un Spotify invisible pour le Mac
  guard let getInfo = getNowPlayingInfo, ProcessInfo.processInfo.environment["SOSSONG_NO_MEDIAREMOTE"] == nil else { return done(nil, nil) }
  getInfo(.main) { info in
    guard let info,
          let rate = info["kMRMediaRemoteNowPlayingInfoPlaybackRate"] as? Double, rate > 0,
          let title = (info["kMRMediaRemoteNowPlayingInfoTitle"] as? String)?.trimmingCharacters(in: .whitespaces), !title.isEmpty
    else { return done(nil, nil) }
    // Chaînes YouTube : « StromaeVEVO », « Stromae - Topic »
    let artist = ((info["kMRMediaRemoteNowPlayingInfoArtist"] as? String) ?? "")
      .replacingOccurrences(of: #"(VEVO| - Topic| - Thème)$"#, with: "", options: .regularExpression)
      .trimmingCharacters(in: .whitespaces)
    let track = Track(title: cleanTitle(title), artist: artist)
    // Indice « musique » : pochette carrée (YouTube Music, SoundCloud…) ou album renseigné ; une vidéo YouTube a une miniature 16:9
    let album = (info["kMRMediaRemoteNowPlayingInfoAlbum"] as? String)?.trimmingCharacters(in: .whitespaces) ?? ""
    let aw = (info["kMRMediaRemoteNowPlayingInfoArtworkDataWidth"] as? NSNumber)?.doubleValue ?? 0
    let ah = (info["kMRMediaRemoteNowPlayingInfoArtworkDataHeight"] as? NSNumber)?.doubleValue ?? 0
    let square = aw > 0 && ah > 0 && aw / ah > 0.8 && aw / ah < 1.25
    nowPlayingLooksLikeMusic = !album.isEmpty || square
    guard let getPid = getNowPlayingPid else { return done(track, nil) }
    getPid(.main) { pid in done(track, NSRunningApplication(processIdentifier: pid)?.bundleIdentifier) }
  }
}

/// Enlève le bruit des titres de vidéos (« (Official Video) », « [Clip officiel] », « | Lyrics »…).
func cleanTitle(_ t: String) -> String {
  var s = t
  let noise = #"\s*[\(\[][^\)\]]*(official|officiel|video|vidéo|clip|lyrics?|paroles|audio|visualizer|hd|4k|remaster(ed)?)[^\)\]]*[\)\]]"#
  s = s.replacingOccurrences(of: noise, with: "", options: [.regularExpression, .caseInsensitive])
  s = s.replacingOccurrences(of: #"\s*\|.*$"#, with: "", options: .regularExpression)
  return s.trimmingCharacters(in: .whitespaces)
}

// MARK: - Langue et voix

let voices = AVSpeechSynthesisVoice.speechVoices().filter {
  !$0.identifier.contains("speech.synthesis.voice") && !$0.identifier.contains("eloquence")
}
let langsWithVoice = Set(voices.map { String($0.language.prefix(2)) })
let preferredRegion = ["fr": "fr-FR", "en": "en-US", "es": "es-ES", "pt": "pt-BR", "zh": "zh-CN", "nl": "nl-NL"]
let preferredName = ["fr-FR": "Thomas", "en-US": "Samantha"]

func detectLanguage(_ track: Track) -> String {
  let r = NLLanguageRecognizer()
  r.languageConstraints = NLLanguage.allCases(in: langsWithVoice)
  r.languageHints = [.english: 0.4, .french: 0.4, .spanish: 0.05, .italian: 0.05, .german: 0.05, .portuguese: 0.05]
  // Titres d'un ou deux mots : trop courts seuls, on y ajoute l'artiste.
  let words = track.title.split(whereSeparator: { !$0.isLetter }).count
  r.processString(words <= 2 ? "\(track.title) \(track.artist)" : track.title)
  if let top = r.languageHypotheses(withMaximum: 3).max(by: { $0.value < $1.value }), top.value >= 0.35 {
    return String(top.key.rawValue.prefix(2))
  }
  return "en"
}

/// Meilleure voix installée pour la langue : Premium > Enhanced > standard.
func bestVoice(_ lang: String) -> AVSpeechSynthesisVoice? {
  func score(_ v: AVSpeechSynthesisVoice) -> Int {
    var s = v.quality.rawValue * 100
    if v.language == preferredRegion[lang] { s += 10 }
    if v.name.hasPrefix(preferredName[v.language] ?? "\u{0}") { s += 1 }
    return s
  }
  return voices.filter { $0.language.hasPrefix(lang) }.max { score($0) < score($1) } ?? AVSpeechSynthesisVoice(language: "en-US")
}

// MARK: - Sources : seulement la musique (pas les vidéos YouTube ordinaires)

let musicApps: Set<String> = ["com.spotify.client", "com.apple.Music", "com.apple.iTunes", "com.github.th-ch.youtube-music",
                              "com.deezer.deezer-desktop", "com.tidal.desktop", "com.soundcloud.desktop"]
let musicSites = ["music.youtube.com", "soundcloud.com", "open.spotify.com", "deezer.com", "music.apple.com", "tidal.com"]
let browserScripts: [String: String] = [
  "com.google.Chrome": "chrome", "com.brave.Browser": "chrome", "com.microsoft.edgemac": "chrome", "company.thebrowser.Browser": "chrome",
  "com.vivaldi.Vivaldi": "chrome", "com.operasoftware.Opera": "chrome", "com.apple.Safari": "safari",
]

/// Onglets ouverts du navigateur : (adresse, titre).
func browserTabs(_ bundleId: String) -> [(String, String)] {
  guard let kind = browserScripts[bundleId] else { return [] }
  let props = kind == "safari" ? "name" : "title"
  let src = """
  set out to ""
  tell application id "\(bundleId)"
    repeat with w in windows
      repeat with t in tabs of w
        set out to out & (URL of t) & tab & (\(props) of t) & linefeed
      end repeat
    end repeat
  end tell
  return out
  """
  var err: NSDictionary?
  guard let s = NSAppleScript(source: src)?.executeAndReturnError(&err).stringValue else { return [] }
  return s.split(separator: "\n").compactMap { l in
    let p = l.split(separator: "\t", maxSplits: 1).map(String.init)
    return p.count == 2 ? (p[0], p[1]) : (p.count == 1 ? (p[0], "") : nil)
  }
}

/// Onglets de Firefox, lus dans sa sauvegarde de session (recovery.jsonlz4, mise à jour toutes les ~15 s) : (adresse, titre).
func firefoxTabs() -> [(String, String)] {
  let fm = FileManager.default
  let root = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/Firefox/Profiles")
  guard let profiles = try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: nil) else { return [] }
  let files = profiles.map { $0.appendingPathComponent("sessionstore-backups/recovery.jsonlz4") }.filter { fm.fileExists(atPath: $0.path) }
  let newest = files.max { a, b in
    let da = (try? fm.attributesOfItem(atPath: a.path)[.modificationDate] as? Date) ?? .distantPast
    let db = (try? fm.attributesOfItem(atPath: b.path)[.modificationDate] as? Date) ?? .distantPast
    return da < db
  }
  guard let file = newest, let data = try? Data(contentsOf: file), data.count > 12,
        data.prefix(8) == Data("mozLz40\0".utf8) else { return [] }
  let src = [UInt8](data.dropFirst(12))
  let size = Int(data[8]) | Int(data[9]) << 8 | Int(data[10]) << 16 | Int(data[11]) << 24
  var out = [UInt8]()
  out.reserveCapacity(size)
  var i = 0
  // Décompression LZ4 (format bloc)
  while i < src.count {
    let token = Int(src[i]); i += 1
    var lit = token >> 4
    if lit == 15 { while i < src.count { let x = Int(src[i]); i += 1; lit += x; if x != 255 { break } } }
    guard i + lit <= src.count else { return [] }
    out.append(contentsOf: src[i..<(i + lit)]); i += lit
    if i >= src.count { break }
    guard i + 1 < src.count else { return [] }
    let off = Int(src[i]) | Int(src[i + 1]) << 8; i += 2
    var ml = token & 15
    if ml == 15 { while i < src.count { let x = Int(src[i]); i += 1; ml += x; if x != 255 { break } } }
    ml += 4
    let start = out.count - off
    guard off > 0, start >= 0 else { return [] }
    for k in 0..<ml { out.append(out[start + k]) }
  }
  guard let json = try? JSONSerialization.jsonObject(with: Data(out)) as? [String: Any],
        let windows = json["windows"] as? [[String: Any]] else { return [] }
  var tabs: [(String, String)] = []
  for w in windows {
    for t in w["tabs"] as? [[String: Any]] ?? [] {
      guard let entries = t["entries"] as? [[String: Any]], !entries.isEmpty else { continue }
      let idx = max(0, min(entries.count - 1, ((t["index"] as? Int) ?? entries.count) - 1))
      tabs.append((entries[idx]["url"] as? String ?? "", entries[idx]["title"] as? String ?? ""))
    }
  }
  return tabs
}

enum SourceVerdict { case music, notMusic, unsure }

let firefoxLike: Set<String> = ["org.mozilla.firefox", "org.mozilla.firefoxdeveloperedition", "org.mozilla.nightly"]

/// Faut-il annoncer ce morceau ? Oui pour les apps et les sites de musique (YouTube Music, SoundCloud…),
/// jamais pour youtube.com (vidéos ordinaires, même musicales).
func sourceVerdict(_ track: Track, app: String?, looksLikeMusic: Bool) -> SourceVerdict {
  guard let app else { return .notMusic }
  if musicApps.contains(app) { return .music }
  let name = NSRunningApplication.runningApplications(withBundleIdentifier: app).first?.localizedName?.lowercased() ?? ""
  if ["youtube music", "soundcloud", "deezer", "spotify"].contains(where: { name.contains($0) }) { return .music }
  let tabs: [(String, String)]
  if browserScripts[app] != nil { tabs = browserTabs(app) }
  else if firefoxLike.contains(app) { tabs = firefoxTabs() }
  else { return .notMusic }
  if tabs.isEmpty { return looksLikeMusic ? .music : .notMusic }
  let isMusic: (String) -> Bool = { url in musicSites.contains { url.contains($0) } }
  let key = String(track.title.lowercased().prefix(24))
  if key.count >= 3, let tab = tabs.first(where: { $0.1.lowercased().contains(key) }) { return isMusic(tab.0) ? .music : .notMusic }
  let musicOpen = tabs.contains { isMusic($0.0) }
  if !musicOpen { return .notMusic }
  let videoOpen = tabs.contains { $0.0.contains("youtube.com/") && !$0.0.contains("music.youtube.com") }
  return videoOpen ? .unsure : .music
}

/// Version simple (oui/non) pour le mode test.
func isMusicSource(_ track: Track, app: String?, looksLikeMusic: Bool) -> Bool {
  sourceVerdict(track, app: app, looksLikeMusic: looksLikeMusic) == .music
}

/// Petit journal des décisions (~/Library/Logs/Sossong.log).
func logSource(_ s: String) {
  let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/Sossong.log")
  let line = "\(Date()) \(s)\n"
  if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(Data(line.utf8)); try? h.close() }
  else { try? line.write(to: url, atomically: true, encoding: .utf8) }
}

let sourceQueue = DispatchQueue(label: "sossong.source")

// MARK: - Spotify : baisser le son pendant l'annonce (les autres sources ne le permettent pas)

let spotifyQueue = DispatchQueue(label: "fr.local.sossong.spotify")

/// Remet le volume de Spotify à v. Spotify arrondit souvent un cran en dessous (50 → 49) :
/// on relit et on corrige, sinon le son baisse d'un cran à chaque annonce.
func setSpotifyVolumeExactly(_ v: Int) {
  _ = spotify("set sound volume to \(v)")
  for k in 1...2 {
    guard let now = spotify("get sound volume")?.int32Value, Int(now) < v else { break }
    _ = spotify("set sound volume to \(v + k)")
  }
  UserDefaults.standard.removeObject(forKey: "spotifyVolumeBeforeDuck")
}

/// Fondu du volume de Spotify de `from` à `to` (à appeler sur spotifyQueue : bloque pendant `duration`).
func fadeSpotifyVolume(from: Int, to: Int, duration: Double) {
  let steps = max(1, min(abs(to - from), Int(duration / 0.05)))
  for i in 1...steps {
    let t = Double(i) / Double(steps)
    let e = t * t * (3 - 2 * t) // courbe douce (smoothstep)
    _ = spotify("set sound volume to \(from + Int((Double(to - from) * e).rounded()))")
    usleep(useconds_t(duration / Double(steps) * 1_000_000))
  }
}

func spotify(_ script: String) -> NSAppleEventDescriptor? {
  var err: NSDictionary?
  return NSAppleScript(source: "tell application \"Spotify\" to \(script)")?.executeAndReturnError(&err)
}

// MARK: - Touch Bar : petite scène puis défilement arc-en-ciel

let itemId = NSTouchBarItem.Identifier("fr.local.sossong.text")
let introDuration: CFTimeInterval = 0 // le titre est dit et défile dès le début du morceau
/// Après le passage du titre, la scène revient et reste encore ce temps-là.
let outroDuration: CFTimeInterval = 40

final class TouchBarTicker: NSObject, NSTouchBarDelegate {
  let view = SceneView(frame: NSRect(x: 0, y: 0, width: 1000, height: 30))
  lazy var bar: NSTouchBar = {
    let b = NSTouchBar()
    b.delegate = self
    b.defaultItemIdentifiers = [itemId]
    return b
  }()
  private var timer: Timer?
  private var outroStart: CFTimeInterval?
  private var shown = false
  private var started: CFTimeInterval = 0
  private var onScroll: (() -> Void)?
  /// 1 fois sur 2, le titre repasse une deuxième fois pendant la scène finale avant qu'elle disparaisse.
  private var replayPending = false

  func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
    let item = NSCustomTouchBarItem(identifier: identifier)
    view.translatesAutoresizingMaskIntoConstraints = false
    view.widthAnchor.constraint(equalToConstant: 1000).isActive = true
    view.heightAnchor.constraint(equalToConstant: 30).isActive = true
    item.view = view
    tbItem = item
    return item
  }
  private weak var tbItem: NSCustomTouchBarItem?

  // MARK: Bandeau à l'écran (Mac sans Touch Bar)

  /// Option du menu : la scène s'affiche aussi dans un bandeau en haut de l'écran, comme une notification.
  var onScreen = UserDefaults.standard.bool(forKey: "sceneOnScreen") {
    didSet { UserDefaults.standard.set(onScreen, forKey: "sceneOnScreen"); if !onScreen { hidePanel() } }
  }
  private let panelScale: CGFloat = 1.3
  private let clip = NSView(frame: NSRect(x: 0, y: 0, width: 720, height: 30))
  private lazy var panel: NSPanel = {
    let pad: CGFloat = 8
    let size = NSSize(width: 720 * panelScale + pad * 2, height: 30 * panelScale + pad * 2)
    let p = NSPanel(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    p.level = .statusBar
    p.isOpaque = false
    p.backgroundColor = .clear
    p.hasShadow = true
    p.ignoresMouseEvents = true
    p.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
    let bg = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
    bg.material = .hudWindow
    bg.state = .active
    bg.wantsLayer = true
    bg.layer?.cornerRadius = 14
    bg.layer?.masksToBounds = true
    // Zone de la scène : 720 × 30 points (largeur visible de la Touch Bar), agrandie ×1,3
    let holder = NSView(frame: NSRect(x: pad, y: pad, width: 720 * panelScale, height: 30 * panelScale))
    holder.wantsLayer = true
    holder.layer?.backgroundColor = NSColor.black.cgColor
    holder.layer?.cornerRadius = 6
    holder.layer?.masksToBounds = true
    holder.setBoundsSize(NSSize(width: 720, height: 30))
    clip.wantsLayer = true
    clip.layer?.masksToBounds = true
    holder.addSubview(clip)
    bg.addSubview(holder)
    p.contentView = bg
    return p
  }()

  private func showPanel() {
    let p = panel
    if view.superview !== clip {
      view.removeFromSuperview()
      view.translatesAutoresizingMaskIntoConstraints = true
      view.frame = NSRect(x: 0, y: 0, width: 1000, height: 30)
      clip.addSubview(view)
    }
    // En haut au centre de l'écran principal, juste sous la barre des menus
    if let sc = NSScreen.main {
      let f = sc.visibleFrame
      p.setFrameOrigin(NSPoint(x: f.midX - p.frame.width / 2, y: f.maxY - p.frame.height - 10))
    }
    if !p.isVisible { p.alphaValue = 0; p.orderFrontRegardless() }
    NSAnimationContext.runAnimationGroup { $0.duration = 0.35; p.animator().alphaValue = 1 }
  }

  private func hidePanel() {
    guard panel.isVisible else { return }
    let p = panel
    NSAnimationContext.runAnimationGroup({ $0.duration = 0.5; p.animator().alphaValue = 0 }) { p.orderOut(nil) }
  }

  /// Remet la scène dans la Touch Bar (si elle avait été prêtée au bandeau).
  private func attachToTouchBar() {
    guard view.superview === clip, let item = tbItem else { return }
    view.removeFromSuperview()
    view.translatesAutoresizingMaskIntoConstraints = false
    item.view = NSView()
    item.view = view
  }

  // API privée (celle des jeux Touch Bar) : notre barre par-dessus celle du système.
  private func call(_ names: [String], _ args: [Any?]) {
    let cls: AnyObject = NSTouchBar.self
    for n in names where cls.responds(to: Selector((n))) {
      if args.count == 2 { _ = cls.perform(Selector((n)), with: args[0], with: args[1]) } else { _ = cls.perform(Selector((n)), with: args[0]) }
      return
    }
  }

  /// Quand le clavier est inactif, la Touch Bar s'éteint avec le rétroéclairage : on signale une
  /// « activité » pour la rallumer (et la garder allumée pendant l'annonce). Rien si l'écran dort.
  private var activityId: IOPMAssertionID = 0
  private var lastWake: CFTimeInterval = 0
  private func wakeTouchBar() {
    guard CGDisplayIsAsleep(CGMainDisplayID()) == 0 else { return }
    lastWake = CACurrentMediaTime()
    _ = IOPMAssertionDeclareUserActivity("Sossong : annonce dans la Touch Bar" as CFString, kIOPMUserActiveLocal, &activityId)
  }

  /// Lance la scène (5 s) puis le défilement ; onScroll est appelé quand le titre commence à arriver.
  func show(_ text: String, like: LikeInfo? = nil, scene: SceneKind? = nil, onScroll: @escaping () -> Void) {
    view.like = like
    view.forcedScene = scene
    view.text = "♪  " + text + "  ♪"
    view.scrolling = false
    view.beatShift = 0
    outroStart = nil
    replayPending = ProcessInfo.processInfo.environment["SOSSONG_REPLAY"].map { $0 == "1" } ?? Bool.random()
    self.onScroll = onScroll
    if onScreen { showPanel() } else { attachToTouchBar() }
    wakeTouchBar()
    if !shown {
      call(["presentSystemModalTouchBar:systemTrayItemIdentifier:", "presentSystemModalFunctionBar:systemTrayItemIdentifier:"], [bar, nil])
      shown = true
    }
    view.resetScene()
    started = CACurrentMediaTime()
    timer?.invalidate()
    // 60 Hz = fréquence max de la Touch Bar. Tolérance 0 + mode .common : une image à chaque rafraîchissement,
    // même quand un menu est ouvert ; l'activité « latencyCritical » empêche App Nap de ralentir le timer.
    if napGuard == nil { napGuard = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .latencyCritical], reason: "Sossong : animation Touch Bar à 60 Hz") }
    let t = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in self?.tick() }
    t.tolerance = 0
    RunLoop.main.add(t, forMode: .common)
    timer = t
  }

  private var napGuard: NSObjectProtocol?

  func hide() {
    timer?.invalidate()
    if let g = napGuard { ProcessInfo.processInfo.endActivity(g); napGuard = nil }
    if shown { call(["dismissSystemModalTouchBar:", "dismissSystemModalFunctionBar:"], [bar]) }
    shown = false
    hidePanel()
  }

  private func tick() {
    view.step()
    if CACurrentMediaTime() - lastWake > 15 { wakeTouchBar() } // la Touch Bar se ternit après ~1 min sans activité
    if let o = outroStart {
      // La scène est revenue après le titre : elle reste 10 s puis la Touch Bar normale réapparaît
      if replayPending, CACurrentMediaTime() - o >= 3 {
        replayPending = false
        outroStart = nil
        view.scrolling = true
        view.offset = view.visibleWidth
      } else if CACurrentMediaTime() - o >= outroDuration { return hide() }
    } else if !view.scrolling {
      if CACurrentMediaTime() - started >= introDuration {
        view.scrolling = true
        view.offset = view.visibleWidth
        onScroll?()
        onScroll = nil
      }
    } else {
      view.offset -= 2.5
      view.phase += 0.008
      if view.offset < -view.textWidth {
        view.scrolling = false
        view.resetScene(keep: true)
        outroStart = CACurrentMediaTime()
      }
    }
    view.needsDisplay = true
  }
}

// MARK: - App (icône 🎧 dans la barre des menus)

final class AppDelegate: NSObject, NSApplicationDelegate, AVSpeechSynthesizerDelegate {
  let synth = AVSpeechSynthesizer()
  let ticker = TouchBarTicker()
  var statusItem: NSStatusItem!
  let currentItem = NSMenuItem(title: "Rien en cours", action: nil, keyEquivalent: "")
  let screenItem = NSMenuItem(title: "Scène à l'écran (sans Touch Bar)", action: #selector(toggleScreen), keyEquivalent: "")
  let muteItem = NSMenuItem(title: "Annonces activées", action: #selector(toggleMute), keyEquivalent: "")
  var muted = false
  var last: Track?
  var lastTrack: Track?
  var restoreSpotifyVolume: Int?
  let likes = SpotifyLikes()
  let likesItem = NSMenuItem(title: "Titres likés : lecture…", action: nil, keyEquivalent: "")
  let refreshItem = NSMenuItem(title: "Actualiser mes likes", action: #selector(refreshLikes), keyEquivalent: "")
  let exportItem = NSMenuItem(title: "Exporter mes likes (CSV sur le Bureau)", action: #selector(exportLikes), keyEquivalent: "")
  let galleryItem = NSMenuItem(title: "Galerie des scènes de mes likes…", action: #selector(openGallery), keyEquivalent: "g")
  let clockItem = NSMenuItem(title: "Afficher l'heure et mes RDV", action: #selector(showClock), keyEquivalent: "h")
  let agenda = Agenda()
  var gallery: GalleryController?
  /// Volume de la voix (0…1), réglable dans le menu.
  var voiceVolume: Float = UserDefaults.standard.object(forKey: "voiceVolume") as? Float ?? 0.65
  let volumeMenu = NSMenu()
  let volumeSlider = NSSlider(value: 65, minValue: 0, maxValue: 100, target: nil, action: nil)
  let volumeLabel = NSTextField(labelWithString: "65 %")
  var galleryOpenedAtLaunch = false

  func applicationDidFinishLaunching(_ n: Notification) {
    synth.delegate = self
    // Sossong quitté en pleine annonce : remet le volume de Spotify d'avant (seulement si Spotify est ouvert)
    if let v = UserDefaults.standard.object(forKey: "spotifyVolumeBeforeDuck") as? Int {
      if NSRunningApplication.runningApplications(withBundleIdentifier: "com.spotify.client").isEmpty {
        UserDefaults.standard.removeObject(forKey: "spotifyVolumeBeforeDuck")
      } else { spotifyQueue.async { setSpotifyVolumeExactly(v) } }
    }
    statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    statusItem.button?.title = "🎧"
    let menu = NSMenu()
    currentItem.isEnabled = false
    menu.addItem(currentItem)
    menu.addItem(NSMenuItem(title: "Répéter le morceau", action: #selector(repeatTrack), keyEquivalent: "r"))
    menu.addItem(clockItem)
    muteItem.state = .on
    menu.addItem(muteItem)
    let volumeItem = NSMenuItem(title: "Volume de la voix", action: nil, keyEquivalent: "")
    // 2026-12-13 : nom du morceau un peu plus fort — l'ancien 50 % par défaut passe à 65 % (une seule fois)
    if !UserDefaults.standard.bool(forKey: "voiceVolumeBumped") {
      if voiceVolume <= 0.5 { voiceVolume = 0.65; UserDefaults.standard.set(voiceVolume, forKey: "voiceVolume") }
      UserDefaults.standard.set(true, forKey: "voiceVolumeBumped")
    }
    // Curseur de volume (0–100 %) dans le sous-menu
    let sliderView = NSView(frame: NSRect(x: 0, y: 0, width: 230, height: 32))
    volumeSlider.frame = NSRect(x: 18, y: 6, width: 150, height: 20)
    volumeSlider.doubleValue = Double(voiceVolume * 100)
    volumeSlider.isContinuous = true
    volumeSlider.target = self
    volumeSlider.action = #selector(voiceSliderMoved(_:))
    volumeLabel.frame = NSRect(x: 172, y: 8, width: 50, height: 16)
    volumeLabel.alignment = .right
    volumeLabel.font = .menuFont(ofSize: 0)
    volumeLabel.stringValue = "\(Int((voiceVolume * 100).rounded())) %"
    sliderView.addSubview(volumeSlider)
    sliderView.addSubview(volumeLabel)
    let sliderItem = NSMenuItem()
    sliderItem.view = sliderView
    volumeMenu.addItem(sliderItem)
    volumeItem.submenu = volumeMenu
    menu.addItem(volumeItem)
    screenItem.state = ticker.onScreen ? .on : .off
    menu.addItem(screenItem)
    menu.addItem(.separator())
    likesItem.isEnabled = false
    for item in [likesItem, galleryItem, refreshItem, exportItem] { menu.addItem(item) }
    menu.addItem(.separator())
    loginItem.state = opensAtLogin ? .on : .off
    menu.addItem(loginItem)
    menu.addItem(NSMenuItem(title: "Quitter Sossong", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    menu.items.forEach { $0.target = $0.action == #selector(NSApplication.terminate(_:)) ? NSApp : self }
    statusItem.menu = menu
    likes.onChange = { [weak self] in self?.updateLikesMenu() }
    updateLikesMenu()
    likes.reload(force: true)
    // Nouveau like dans Spotify : pris en compte en une minute (relecture seulement si la base a changé)
    Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.likes.reload() }
    // Réaction immédiate : macOS prévient dès que le morceau change ; la vérification régulière sert de filet.
    registerForNotifications?(.main)
    observeSpotify()
    for name in ["kMRMediaRemoteNowPlayingInfoDidChangeNotification", "kMRMediaRemoteNowPlayingApplicationIsPlayingDidChangeNotification"] {
      NotificationCenter.default.addObserver(forName: Notification.Name(name), object: nil, queue: .main) { [weak self] _ in self?.poll() }
    }
    Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in self?.poll() }
    poll()
    agenda.requestAccess()
    // Test : --banner affiche tout de suite la scène d'un titre liké dans le bandeau à l'écran
    if CommandLine.arguments.contains("--banner") {
      DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in
        guard let t = likes.tracks.first else { return }
        let artist = t.artists.joined(separator: ", ")
        var info = handmadeLikeInfo(trackId: t.id, title: t.name, artist: artist) ?? likeInfo(title: t.name, artist: artist)
        if let b = realBPM[t.id] { info.bpm = b }
        ticker.onScreen = true
        ticker.show("\(t.name) — \(artist)", like: info) {}
      }
    }
    scheduleHourly()
  }

  /// Toutes les heures pile : l'heure défile dans la Touch Bar avec les prochains RDV du calendrier.
  func scheduleHourly() {
    let cal = Calendar.current
    guard let next = cal.nextDate(after: Date(), matching: DateComponents(minute: 0, second: 0), matchingPolicy: .nextTime) else { return }
    let t = Timer(fire: next, interval: 0, repeats: false) { [weak self] _ in
      if self?.muted == false { self?.showClock() }
      self?.scheduleHourly()
    }
    RunLoop.main.add(t, forMode: .common)
  }

  @objc func showClock() {
    ticker.show(agenda.clockText(), scene: .clock) {}
  }

  func applicationWillTerminate(_ n: Notification) {
    ticker.hide()
    if let v = restoreSpotifyVolume, v >= 0 { setSpotifyVolumeExactly(v) }
  }

  /// Quand un autre lecteur (onglet Firefox en pause…) prend la place du « lecteur en cours » du Mac,
  /// Spotify devient invisible pour MediaRemote. Spotify annonce lui-même chaque changement
  /// (notification distribuée com.spotify.client.PlaybackStateChanged) : on garde son état, sans rien interroger.
  private var spotifyNow: Track?
  func observeSpotify() {
    DistributedNotificationCenter.default().addObserver(forName: Notification.Name("com.spotify.client.PlaybackStateChanged"), object: nil, queue: .main) { [weak self] n in
      let u = n.userInfo ?? [:]
      let name = ((u["Name"] as? String) ?? "").trimmingCharacters(in: .whitespaces)
      let artist = ((u["Artist"] as? String) ?? "").trimmingCharacters(in: .whitespaces)
      self?.spotifyNow = (u["Player State"] as? String) == "Playing" && !name.isEmpty ? Track(title: cleanTitle(name), artist: artist) : nil
      self?.poll()
    }
    // État de départ (Spotify ne prévient qu'au prochain changement) : une seule question, si Spotify est ouvert
    guard NSRunningApplication.runningApplications(withBundleIdentifier: "com.spotify.client").first != nil else { return }
    spotifyQueue.async { [weak self] in
      let r = spotify("if player state is playing then return name of current track & (ASCII character 9) & artist of current track")?.stringValue
      let p = r?.components(separatedBy: "\t") ?? []
      guard p.count == 2, !p[0].isEmpty else { return }
      DispatchQueue.main.async { if self?.spotifyNow == nil { self?.spotifyNow = Track(title: cleanTitle(p[0]), artist: p[1]) } }
    }
  }

  func poll() {
    nowPlaying { [weak self] track, app in
      guard let self else { return }
      guard let track else {
        guard let t = self.spotifyNow else { return }
        nowPlayingLooksLikeMusic = true
        return self.handle(t, app: "com.spotify.client")
      }
      self.handle(track, app: app)
    }
  }

  func handle(_ track: Track, app: String?) {
    do {
      // Annonce tout de suite ; si un site corrige le titre juste après, la nouvelle annonce remplace la précédente.
      guard track != self.last else { return }
      self.last = track
      // Publicités Spotify : pas d'artiste
      if app == "com.spotify.client" && track.artist.isEmpty { return }
      // Seulement la musique : une vidéo YouTube ordinaire n'est pas annoncée
      let hint = nowPlayingLooksLikeMusic
      sourceQueue.async {
        // Si c'est incertain (YouTube et YouTube Music ouverts, onglets pas encore à jour), on réessaie jusqu'à ~18 s
        for attempt in 0..<10 {
          let v = sourceVerdict(track, app: app, looksLikeMusic: hint)
          logSource("\(track.title) | \(track.artist) | \(app ?? "?") | pochette musique: \(hint) | essai \(attempt): \(v)")
          if v == .notMusic { return }
          if v == .music || attempt == 9 {
            if v == .unsure && !hint { return }
            DispatchQueue.main.async { if self.last == track { self.announce(track, app: app) } }
            return
          }
          Thread.sleep(forTimeInterval: 2)
          if !DispatchQueue.main.sync(execute: { self.last == track }) { return }
        }
      }
    }
  }

  func announce(_ track: Track, app: String?) {
    lastTrack = track
    let label = track.artist.isEmpty ? track.title : "\(track.title) — \(track.artist)"
    currentItem.title = label
    if muted { return }
    synth.stopSpeaking(at: .immediate)
    let lang = detectLanguage(track)
    var spotifyId: String?
    if app == "com.spotify.client" { spotifyId = spotify("get id of current track")?.stringValue }
    let likedTrack = likes.likedTrack(title: track.title, artist: track.artist, spotifyId: spotifyId)
    let liked = likedTrack != nil
    var info = likedTrack.map { handmadeLikeInfo(trackId: $0.id, title: track.title, artist: track.artist) ?? likeInfo(title: track.title, artist: track.artist) }
    if let id = likedTrack?.id, let b = realBPM[id] { info?.bpm = b }
    // Beat calé sur le morceau : position de lecture dans Spotify au moment de l'annonce
    let position = app == "com.spotify.client" ? (spotify("get player position")?.doubleValue ?? 0) : 0
    currentItem.title = (liked ? "♥ " : "") + label
    lastShow = (label, info)
    ticker.show(label, like: info) { [weak self] in self?.speak(track, app: app, lang: lang) }
    ticker.view.beatShift = CGFloat(position)
  }
  var lastShow: (String, LikeInfo?)?

  /// Annonce en cours : seule sa fin remet le volume de Spotify.
  var currentUtterance: AVSpeechUtterance?
  var restoreTimer: Timer?

  func speak(_ track: Track, app: String?, lang: String) {
    if app == "com.spotify.client", restoreSpotifyVolume == nil {
      restoreSpotifyVolume = -1 // en cours de lecture du volume
      spotifyQueue.async { [weak self] in
        guard let v = spotify("get sound volume")?.int32Value else { DispatchQueue.main.async { self?.restoreSpotifyVolume = nil }; return }
        // Volume d'origine noté aussi sur disque : si l'app est quittée en pleine annonce, il est remis au prochain lancement
        UserDefaults.standard.set(Int(v), forKey: "spotifyVolumeBeforeDuck")
        // Fondu de sortie de la musique avant le nom du morceau
        fadeSpotifyVolume(from: Int(v), to: Int(Double(v) * 0.6), duration: 0.6)
        DispatchQueue.main.async {
          self?.restoreSpotifyVolume = Int(v)
          if self?.currentUtterance == nil { self?.restoreVolume() } // l'annonce est déjà finie
        }
      }
    }
    let u = AVSpeechUtterance(string: track.artist.isEmpty ? track.title : "\(track.title), \(track.artist)")
    u.voice = bestVoice(lang)
    u.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
    u.volume = voiceVolume
    // Spotify baisse en fondu : la voix attend la fin du fondu
    if app == "com.spotify.client", restoreSpotifyVolume == -1 { u.preUtteranceDelay = 0.6 }
    currentUtterance = u
    synth.stopSpeaking(at: .immediate)
    synth.speak(u)
    // Filet de sécurité : le volume revient quoi qu'il arrive au bout de 20 s
    restoreTimer?.invalidate()
    restoreTimer = Timer.scheduledTimer(withTimeInterval: 20, repeats: false) { [weak self] _ in
      self?.currentUtterance = nil
      self?.restoreVolume()
    }
  }

  func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish u: AVSpeechUtterance) { utteranceEnded(u) }
  func speechSynthesizer(_ s: AVSpeechSynthesizer, didCancel u: AVSpeechUtterance) { utteranceEnded(u) }
  func utteranceEnded(_ u: AVSpeechUtterance) {
    // Une annonce coupée par la suivante ne remet pas le volume : c'est la fin de la dernière qui le fait.
    // (On ne se fie plus à synth.isSpeaking, encore vrai à ce moment-là : le volume restait alors baissé.)
    guard u === currentUtterance else { return }
    currentUtterance = nil
    restoreVolume()
  }
  func restoreVolume() {
    guard let v = restoreSpotifyVolume, v >= 0 else { return }
    restoreSpotifyVolume = nil
    restoreTimer?.invalidate()
    // Fondu d'entrée de la musique après le nom du morceau
    spotifyQueue.async {
      let now = (spotify("get sound volume")?.int32Value).map { Int($0) } ?? Int(Double(v) * 0.6)
      fadeSpotifyVolume(from: now, to: v, duration: 1.5)
      setSpotifyVolumeExactly(v)
    }
  }

  @objc func voiceSliderMoved(_ sender: NSSlider) {
    let pct = Int(sender.doubleValue.rounded())
    voiceVolume = Float(pct) / 100
    volumeLabel.stringValue = "\(pct) %"
    UserDefaults.standard.set(voiceVolume, forKey: "voiceVolume")
    // Aperçu au relâchement du curseur : prononce le titre au nouveau volume
    guard NSApp.currentEvent?.type == .leftMouseUp, let t = lastTrack else { return }
    let u = AVSpeechUtterance(string: t.title); u.voice = bestVoice(detectLanguage(t)); u.volume = voiceVolume
    synth.stopSpeaking(at: .immediate); synth.speak(u)
  }

  @objc func repeatTrack() {
    if let t = lastTrack { let m = muted; muted = false; announce(t, app: nil); muted = m }
  }

  func updateLikesMenu() {
    likesItem.title = likes.lastError.map { "⚠️ " + $0 } ?? "♥ \(likes.tracks.count) titres likés (lus dans Spotify)"
    exportItem.isEnabled = !likes.tracks.isEmpty
    galleryItem.isEnabled = !likes.tracks.isEmpty
    // Lancement avec --gallery : ouvre la galerie dès que les likes sont lus
    if CommandLine.arguments.contains("--gallery"), gallery == nil, !likes.tracks.isEmpty, !galleryOpenedAtLaunch {
      galleryOpenedAtLaunch = true
      openGallery()
    }
  }

  @objc func openGallery() {
    if gallery == nil {
      gallery = GalleryController(tracks: likes.tracks, ticker: ticker)
      gallery?.onClose = { [weak self] in self?.gallery = nil }
    }
    gallery?.show()
  }

  @objc func refreshLikes() {
    likesItem.title = "Lecture des likes…"
    likes.reload(force: true)
  }

  @objc func exportLikes() {
    if let url = likes.exportCSV() { NSWorkspace.shared.activateFileViewerSelecting([url]) }
  }

  /// « Ouvrir à la connexion » : Sossong démarre tout seul avec le Mac (élément d'ouverture de macOS).
  let loginItem = NSMenuItem(title: "Ouvrir à la connexion", action: #selector(toggleLogin), keyEquivalent: "")
  var opensAtLogin: Bool {
    if #available(macOS 13.0, *) { return SMAppService.mainApp.status == .enabled }
    return false
  }
  @objc func toggleLogin() {
    guard #available(macOS 13.0, *) else { return }
    do {
      if opensAtLogin { try SMAppService.mainApp.unregister() } else { try SMAppService.mainApp.register() }
    } catch {
      logSource("Ouvrir à la connexion : \(error.localizedDescription)")
      if SMAppService.mainApp.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
    }
    loginItem.state = opensAtLogin ? .on : .off
  }

  @objc func toggleScreen() {
    ticker.onScreen.toggle()
    screenItem.state = ticker.onScreen ? .on : .off
    // Aperçu immédiat avec le morceau en cours
    if ticker.onScreen, let (label, info) = lastShow { ticker.show(label, like: info) {} }
  }

  @objc func toggleMute() {
    muted.toggle()
    muteItem.state = muted ? .off : .on
    statusItem.button?.title = muted ? "🎧💤" : "🎧"
    if muted { synth.stopSpeaking(at: .immediate); ticker.hide() }
  }
}

// Test sans interface : sossong --dry "titre" "artiste"
if let i = CommandLine.arguments.firstIndex(of: "--dry"), i + 2 < CommandLine.arguments.count {
  let t = Track(title: cleanTitle(CommandLine.arguments[i + 1]), artist: CommandLine.arguments[i + 2])
  let l = detectLanguage(t), v = bestVoice(l)
  print("\(l) | \(v?.name ?? "?") (qualité \(v?.quality.rawValue ?? 0)) | \(t.title), \(t.artist)")
  exit(0)
}
// Test : sossong --elements "titre" "artiste" → éléments et scène d'un titre liké
if let i = CommandLine.arguments.firstIndex(of: "--elements"), i + 2 < CommandLine.arguments.count {
  let info = likeInfo(title: CommandLine.arguments[i + 1], artist: CommandLine.arguments[i + 2])
  let base = ["danse cosmique", "mariage", "lutins coquins", "road trip", "bananes", "vaisseau"]
  print(CommandLine.arguments[i + 1], "→", base[Int(info.seed % 6)], "+", info.elements.map(\.rawValue).sorted().joined(separator: ", "))
  exit(0)
}
// Test : sossong --lights → jeu de lumière de chaque titre liké, et vérification qu'ils sont tous différents
if CommandLine.arguments.contains("--lights") {
  var seen = Set<String>()
  for (id, show) in uniqueLightShows.sorted(by: { $0.key < $1.key }) {
    seen.insert(show.signature)
    print(id, show.kinds.map(\.label).joined(separator: " + "), "| pos", show.anchor, "| couleurs", show.colorMode, "| rythme", show.every, show.offbeat ? "contretemps" : "")
  }
  print("\(uniqueLightShows.count) titres, \(seen.count) jeux de lumière différents")
  exit(0)
}
// Test : sossong --likes → titres likés lus dans l'app Spotify
if CommandLine.arguments.contains("--likes") {
  guard let f = spotifyLibraryFolder() else { print("Spotify introuvable"); exit(1) }
  let start = Date()
  let t = readLocalLikes(f)
  print("\(t.count) titres likés lus en \(Int(Date().timeIntervalSince(start) * 1000)) ms")
  if CommandLine.arguments.contains("--tsv") { for x in t { print([x.id, x.name, x.artists.joined(separator: ", "), x.album].joined(separator: "\t")) }; exit(0) }
  for x in t.prefix(8) { print(" ♥", x.name, "—", x.artists.joined(separator: ", "), "(\(x.album))", x.addedAt) }
  exit(0)
}
// --render out.png id1 id2… : planche des 4 actes de chaque histoire (vérification sans Touch Bar)
if let r = CommandLine.arguments.firstIndex(of: "--render"), r + 1 < CommandLine.arguments.count {
  let out = CommandLine.arguments[r + 1]
  let ids = Array(CommandLine.arguments[(r + 2)...])
  let cellW: CGFloat = 685, cellH: CGFloat = 30, sc: CGFloat = 2
  let rows = ids.count * (ProcessInfo.processInfo.environment["ACT1"] != nil ? 1 : 4)
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(cellW * sc), pixelsHigh: Int(CGFloat(rows) * (cellH + 4) * sc), bitsPerSample: 8,
                             samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  let ctx = NSGraphicsContext(bitmapImageRep: rep)!
  var row = 0
  NSGraphicsContext.current = ctx
  for id in ids {
    guard let info = handmadeLikeInfo(trackId: id, title: "", artist: ""), let story = info.story else { print("pas d'histoire pour", id, handmadeStories.count); continue }
    for act in 0..<(ProcessInfo.processInfo.environment["ACT1"] != nil ? 1 : min(4, story.acts.count)) {
      let v = SceneView(frame: NSRect(x: 0, y: 0, width: cellW, height: cellH))
      v.like = info
      v.resetScene(keep: act > 0)
      let d = outroDuration / Double(max(1, story.acts.count - 1))
      v.time = act == 0 ? 2.6 : CGFloat(d * Double(act - 1) + d * 0.55)
      if let tt = ProcessInfo.processInfo.environment["T"], let tv = Double(tt) { v.time = CGFloat(tv) + CGFloat(act) * 0.13 } // test : moments précis
      if ProcessInfo.processInfo.environment["SCROLL"] != nil { // test : titre en train de défiler
        v.text = "♪  Titre de la chanson — Artiste  ♪"
        v.scrolling = true
        v.offset = CGFloat(60 + act * 90)
      }
      NSGraphicsContext.saveGraphicsState()
      let tr = NSAffineTransform()
      tr.translateX(by: 0, yBy: CGFloat(rows - 1 - row) * (cellH + 4) * sc)
      tr.scale(by: sc)
      tr.concat()
      NSRect(x: 0, y: 0, width: cellW, height: cellH).clip()
      v.draw(v.bounds)
      NSGraphicsContext.restoreGraphicsState()
      row += 1
    }
  }
  try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: out))
  exit(0)
}
if CommandLine.arguments.contains("--scenes") { print("\(handmadeScenes.count) scènes écrites"); exit(0) }
if CommandLine.arguments.contains("--tabs") {
  let tabs = firefoxTabs()
  print("\(tabs.count) onglets Firefox lus")
  for t in tabs where t.0.contains("youtube") || t.0.contains("soundcloud") { print(t.0.prefix(50), "|", t.1.prefix(50)) }
  exit(0)
}
if CommandLine.arguments.contains("--now") {
  nowPlaying { t, app in
    print(t.map { "\($0.title) | \($0.artist)" } ?? "rien", "|", app ?? "?")
    if let t { print("annoncé :", isMusicSource(t, app: app, looksLikeMusic: nowPlayingLooksLikeMusic) ? "oui" : "non (pas une source de musique)") }
    exit(0)
  }
  RunLoop.main.run()
}

// Test : sossong --clock → l'annonce de l'heure et des RDV, tout de suite (30 s)
if CommandLine.arguments.contains("--clock") {
  let tk = TouchBarTicker()
  let ag = Agenda()
  NSApplication.shared.setActivationPolicy(.accessory)
  ag.requestAccess {
    let text = ag.clockText()
    print(text)
    DispatchQueue.main.async { tk.show(text, scene: .clock) {} }
  }
  Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { _ in exit(0) }
  NSApplication.shared.run()
}
if let i = CommandLine.arguments.firstIndex(of: "--show"), i + 1 < CommandLine.arguments.count {
  let tk = TouchBarTicker()
  let text = CommandLine.arguments[i + 1]
  NSApplication.shared.setActivationPolicy(.accessory)
  let likeTest = CommandLine.arguments.contains("--like")
  // --like-id <id Spotify> : scène écrite à la main de ce titre
  var testInfo: LikeInfo? = likeTest ? likeInfo(title: text, artist: "") : nil
  if let j = CommandLine.arguments.firstIndex(of: "--like-id"), j + 1 < CommandLine.arguments.count {
    testInfo = handmadeLikeInfo(trackId: CommandLine.arguments[j + 1], title: text, artist: "")
  }
  DispatchQueue.main.async { tk.show(text, like: testInfo) {} }
  Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { _ in exit(0) }
  NSApplication.shared.run()
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

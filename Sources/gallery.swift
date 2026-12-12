// Galerie : toutes les scènes des titres likés, en grand à l'écran (et en même temps dans la Touch Bar).
import Cocoa

private let baseNames: [String: String] = [
  "dance": "danse cosmique", "wedding": "mariage", "naughty": "lutins coquins", "roadTrip": "road trip",
  "bananaParty": "fête des bananes", "spaceRepair": "réparation du vaisseau", "rocketRepair": "réparation de fusée", "retroPlatform": "jeu de plateforme", "war": "guerre", "none": "scène simple",
]

/// Description lisible de la scène d'un titre liké.
func sceneDescription(_ t: LikedTrack) -> String {
  if let story = handmadeStories[t.id] {
    return story.hero + "  " + story.acts.map(\.caption).joined(separator: " → ")
  }
  guard let spec = handmadeScenes[t.id] else { return "scène automatique (mots du titre)" }
  let p = spec.components(separatedBy: "|")
  guard p.count >= 5 else { return spec }
  var s = (baseNames[p[0]] ?? p[0]) + " · " + p[1].replacingOccurrences(of: ",", with: ", ")
  s += " · effets : " + p[2].replacingOccurrences(of: ",", with: ", ") + " · \(p[4]) BPM"
  if p.count > 5, !p[5].isEmpty { s += " · « \(p[5]) »" }
  return s
}

final class GalleryController: NSObject, NSTableViewDataSource, NSTableViewDelegate, NSWindowDelegate {
  let window: NSWindow
  /// Scène dessinée en 685 × 30 points (taille de la Touch Bar), affichée deux fois plus grande.
  let preview = SceneView(frame: NSRect(x: 0, y: 0, width: 1370, height: 60))
  let table = NSTableView()
  let info = NSTextField(labelWithString: "")
  let autoButton = NSButton(title: "▶︎ Lecture auto", target: nil, action: nil)
  private(set) var tracks: [LikedTrack]
  weak var ticker: TouchBarTicker?
  private var timer: Timer?
  private var index = 0
  private var started = CACurrentMediaTime()
  private var auto = false
  private var outro = false
  var onClose: (() -> Void)?

  init(tracks: [LikedTrack], ticker: TouchBarTicker?) {
    self.tracks = tracks
    self.ticker = ticker
    window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1410, height: 560), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
    super.init()
    window.title = "Sossong — les \(tracks.count) scènes de mes titres likés"
    window.delegate = self
    window.isReleasedWhenClosed = false
    window.backgroundColor = NSColor(calibratedWhite: 0.08, alpha: 1)
    let content = window.contentView!

    preview.setBoundsSize(NSSize(width: 685, height: 30))
    preview.frame.origin = NSPoint(x: 20, y: 480)
    preview.autoresizingMask = [.minYMargin]
    preview.wantsLayer = true
    preview.layer?.cornerRadius = 10
    preview.layer?.masksToBounds = true
    content.addSubview(preview)

    info.frame = NSRect(x: 20, y: 440, width: 1370, height: 30)
    info.autoresizingMask = [.width, .minYMargin]
    info.font = .systemFont(ofSize: 14, weight: .semibold)
    info.textColor = .white
    info.lineBreakMode = .byTruncatingTail
    content.addSubview(info)

    let buttons: [(String, Selector)] = [("◀︎ Précédente", #selector(prev)), ("Suivante ▶︎", #selector(next)), ("↻ Rejouer", #selector(replay))]
    var bx: CGFloat = 20
    for (title, action) in buttons {
      let b = NSButton(title: title, target: self, action: action)
      b.frame = NSRect(x: bx, y: 400, width: 130, height: 32); b.bezelStyle = .rounded; b.autoresizingMask = [.minYMargin]
      content.addSubview(b); bx += 140
    }
    autoButton.target = self; autoButton.action = #selector(toggleAuto)
    autoButton.frame = NSRect(x: bx, y: 400, width: 150, height: 32); autoButton.bezelStyle = .rounded; autoButton.autoresizingMask = [.minYMargin]
    content.addSubview(autoButton)

    let scroll = NSScrollView(frame: NSRect(x: 20, y: 20, width: 1370, height: 370))
    scroll.autoresizingMask = [.width, .height]
    scroll.hasVerticalScroller = true
    for (id, title, width) in [("n", "#", CGFloat(40)), ("title", "Titre", 330), ("artist", "Artiste", 230), ("scene", "Scène", 750)] {
      let col = NSTableColumn(identifier: .init(id)); col.title = title; col.width = width
      table.addTableColumn(col)
    }
    table.dataSource = self
    table.delegate = self
    table.usesAlternatingRowBackgroundColors = true
    table.rowHeight = 20
    scroll.documentView = table
    content.addSubview(scroll)

    window.center()
    timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60, repeats: true) { [weak self] _ in self?.tick() }
    RunLoop.main.add(timer!, forMode: .common) // continue pendant le défilement de la liste
  }

  func show() {
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
    table.reloadData()
    if !tracks.isEmpty { select(0) }
  }

  func windowWillClose(_ n: Notification) {
    timer?.invalidate()
    ticker?.hide()
    onClose?()
  }

  // MARK: Liste

  func numberOfRows(in tableView: NSTableView) -> Int { tracks.count }

  func tableView(_ tableView: NSTableView, viewFor col: NSTableColumn?, row: Int) -> NSView? {
    let t = tracks[row]
    let text: String
    switch col?.identifier.rawValue {
    case "n": text = "\(row + 1)"
    case "title": text = t.name
    case "artist": text = t.artists.joined(separator: ", ")
    default: text = sceneDescription(t)
    }
    let f = NSTextField(labelWithString: text)
    f.lineBreakMode = .byTruncatingTail
    f.font = col?.identifier.rawValue == "scene" ? .systemFont(ofSize: 11) : .systemFont(ofSize: 12)
    return f
  }

  func tableViewSelectionDidChange(_ n: Notification) {
    let r = table.selectedRow
    if r >= 0, r != index { select(r, fromTable: true) }
  }

  // MARK: Lecture

  func select(_ i: Int, fromTable: Bool = false) {
    guard !tracks.isEmpty else { return }
    index = (i + tracks.count) % tracks.count
    let t = tracks[index]
    let artist = t.artists.joined(separator: ", ")
    var like = handmadeLikeInfo(trackId: t.id, title: t.name, artist: artist) ?? likeInfo(title: t.name, artist: artist)
    if let b = realBPM[t.id] { like.bpm = b }
    preview.like = like
    preview.text = "♪  \(t.name) — \(artist)  ♪"
    preview.scrolling = false
    outro = false
    preview.resetScene()
    started = CACurrentMediaTime()
    info.stringValue = "\(index + 1)/\(tracks.count)   \(t.name) — \(artist)      \(sceneDescription(t))"
    ticker?.show("\(t.name) — \(artist)", like: like) {}
    if !fromTable {
      table.selectRowIndexes([index], byExtendingSelection: false)
      table.scrollRowToVisible(index)
    }
  }

  private func tick() {
    preview.step()
    if outro {
      if CACurrentMediaTime() - started >= outroDuration { auto ? select(index + 1) : select(index) }
    } else if !preview.scrolling, CACurrentMediaTime() - started >= introDuration {
      preview.scrolling = true
      preview.offset = preview.visibleWidth
    }
    if preview.scrolling {
      preview.offset -= 2.5
      preview.phase += 0.008
      if preview.offset < -preview.textWidth {
        preview.scrolling = false; preview.resetScene(keep: true); started = CACurrentMediaTime(); outro = true
      }
    }
    preview.needsDisplay = true
  }

  @objc func prev() { select(index - 1) }
  @objc func next() { select(index + 1) }
  @objc func replay() { select(index) }
  @objc func toggleAuto() {
    auto.toggle()
    autoButton.title = auto ? "⏸ Pause auto" : "▶︎ Lecture auto"
  }
}

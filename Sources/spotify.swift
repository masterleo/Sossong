// Titres likés Spotify, lus directement dans les fichiers de l'app Spotify du Mac (aucun compte développeur,
// aucune connexion) : base LevelDB ~/Library/Application Support/Spotify/PersistentCache/Users/<compte>/primary.ldb,
// entrées « !col#col.trk#spotify:track:… » (protobuf : titre, album, artiste, date du like).
// Sur le Mac d'un ami, ce sont automatiquement SES likes qui sont lus.
import Foundation

struct LikedTrack: Codable {
  let id: String
  let name: String
  let artists: [String]
  let album: String
  let addedAt: Date
}

/// Normalise un titre ou un artiste pour comparer d'une source à l'autre (accents, casse, « (feat. …) », « - Remastered »…).
func normalizeKey(_ s: String) -> String {
  var t = s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).lowercased()
  t = t.replacingOccurrences(of: #"[\(\[].*?[\)\]]"#, with: " ", options: .regularExpression)
  t = t.replacingOccurrences(of: #"\s-\s.*$"#, with: " ", options: .regularExpression)
  t = t.replacingOccurrences(of: #"\b(feat|ft)\.?\s.*$"#, with: " ", options: .regularExpression)
  return t.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }.map(String.init).joined()
}

/// Premier artiste d'une chaîne « A, B & C feat. D ».
func firstArtist(_ s: String) -> String {
  s.components(separatedBy: CharacterSet(charactersIn: ",&")).first?
    .replacingOccurrences(of: #"\s(feat|ft|x)\.?\s.*$"#, with: "", options: [.regularExpression, .caseInsensitive]) ?? s
}

// MARK: - Lecture LevelDB (tables .ldb + journal .log) et Snappy

private func varint(_ b: [UInt8], _ i: inout Int) -> UInt64 {
  var r: UInt64 = 0, s: UInt64 = 0
  while i < b.count {
    let c = b[i]; i += 1
    r |= UInt64(c & 0x7f) << s; s += 7
    if c < 0x80 || s > 63 { break }
  }
  return r
}

private func snappy(_ b: [UInt8]) -> [UInt8] {
  var i = 0
  let n = Int(varint(b, &i))
  var out = [UInt8](); out.reserveCapacity(n)
  while i < b.count {
    let t = b[i]; i += 1
    var len = 0, off = 0
    switch t & 3 {
    case 0:
      len = Int(t >> 2)
      if len >= 60 {
        let nb = len - 59; len = 0
        for k in 0..<nb where i + k < b.count { len |= Int(b[i + k]) << (8 * k) }
        i += nb
      }
      len += 1
      guard i + len <= b.count else { return out }
      out.append(contentsOf: b[i..<(i + len)]); i += len
      continue
    case 1:
      guard i < b.count else { return out }
      len = Int((t >> 2) & 7) + 4; off = (Int(t >> 5) << 8) | Int(b[i]); i += 1
    case 2:
      guard i + 2 <= b.count else { return out }
      len = Int(t >> 2) + 1; off = Int(b[i]) | Int(b[i + 1]) << 8; i += 2
    default:
      guard i + 4 <= b.count else { return out }
      len = Int(t >> 2) + 1; off = Int(b[i]) | Int(b[i + 1]) << 8 | Int(b[i + 2]) << 16 | Int(b[i + 3]) << 24; i += 4
    }
    guard off > 0, off <= out.count else { return out }
    for _ in 0..<len { out.append(out[out.count - off]) }
  }
  return out
}

private func readBlock(_ data: [UInt8], _ off: Int, _ size: Int) -> [UInt8]? {
  guard off >= 0, off + size < data.count else { return nil }
  let raw = Array(data[off..<(off + size)])
  return data[off + size] == 1 ? snappy(raw) : raw
}

private func blockEntries(_ blk: [UInt8], _ visit: ([UInt8], [UInt8]) -> Void) {
  guard blk.count >= 4 else { return }
  let nrest = Int(UInt32(blk[blk.count - 4]) | UInt32(blk[blk.count - 3]) << 8 | UInt32(blk[blk.count - 2]) << 16 | UInt32(blk[blk.count - 1]) << 24)
  let end = blk.count - 4 - 4 * nrest
  guard end > 0 else { return }
  var i = 0
  var key = [UInt8]()
  while i < end {
    let shared = Int(varint(blk, &i)), nons = Int(varint(blk, &i)), vl = Int(varint(blk, &i))
    guard shared <= key.count, i + nons + vl <= blk.count else { return }
    key = Array(key[0..<shared]) + blk[i..<(i + nons)]; i += nons
    visit(key, Array(blk[i..<(i + vl)])); i += vl
  }
}

private let likePrefix = Array("!col#col.trk#".utf8)

private func hasPrefix(_ k: [UInt8]) -> Bool { k.count > likePrefix.count && Array(k[0..<likePrefix.count]) == likePrefix }

/// Parcourt les entrées « titres likés » d'une table .ldb (clés internes : 8 octets de séquence en fin).
private func scanTable(_ path: String, _ db: inout [[UInt8]: [UInt8]]) {
  guard let d = FileManager.default.contents(atPath: path), d.count > 48 else { return }
  let data = [UInt8](d)
  let foot = Array(data[(data.count - 48)...])
  var i = 0
  _ = varint(foot, &i); _ = varint(foot, &i)
  let io = Int(varint(foot, &i)), isz = Int(varint(foot, &i))
  guard let index = readBlock(data, io, isz) else { return }
  blockEntries(index) { _, handle in
    var j = 0
    let bo = Int(varint(handle, &j)), bs = Int(varint(handle, &j))
    guard let blk = readBlock(data, bo, bs) else { return }
    blockEntries(blk) { k, v in
      guard k.count > 8 else { return }
      let user = Array(k[0..<(k.count - 8)])
      if hasPrefix(user) { db[user] = k[k.count - 8] == 0 ? nil : v } // type 0 = suppression
    }
  }
}

/// Rejoue le journal .log (écritures récentes pas encore dans les tables).
private func scanLog(_ path: String, _ db: inout [[UInt8]: [UInt8]]) {
  guard let d = FileManager.default.contents(atPath: path) else { return }
  let data = [UInt8](d)
  var i = 0
  var rec = [UInt8]()
  while i + 7 <= data.count {
    let left = 32768 - (i % 32768)
    if left < 7 { i += left; continue }
    let len = Int(data[i + 4]) | Int(data[i + 5]) << 8, typ = data[i + 6]
    guard i + 7 + len <= data.count else { break }
    let payload = data[(i + 7)..<(i + 7 + len)]; i += 7 + len
    if typ == 1 || typ == 2 { rec = Array(payload) } else { rec += payload }
    guard typ == 1 || typ == 4, rec.count >= 12 else { continue }
    var j = 12
    let count = Int(rec[8]) | Int(rec[9]) << 8 | Int(rec[10]) << 16 | Int(rec[11]) << 24
    for _ in 0..<count {
      guard j < rec.count else { break }
      let t = rec[j]; j += 1
      let kl = Int(varint(rec, &j)); guard j + kl <= rec.count else { break }
      let k = Array(rec[j..<(j + kl)]); j += kl
      if t == 1 {
        let vl = Int(varint(rec, &j)); guard j + vl <= rec.count else { break }
        if hasPrefix(k) { db[k] = Array(rec[j..<(j + vl)]) }
        j += vl
      } else if hasPrefix(k) {
        db[k] = nil
      }
    }
  }
}

/// Décode une entrée protobuf de la collection : 1 uri, 2 titre, 4 album, 8 artiste(s), 9 date du like.
private func decodeTrack(_ b: [UInt8]) -> LikedTrack? {
  var i = 0
  var uri = "", name = "", album = "", artists: [String] = [], added: UInt64 = 0
  while i < b.count {
    let tag = varint(b, &i), field = tag >> 3, wire = tag & 7
    switch wire {
    case 0:
      let v = varint(b, &i)
      if field == 9 { added = v }
    case 2:
      let l = Int(varint(b, &i)); guard i + l <= b.count else { return nil }
      let s = String(decoding: b[i..<(i + l)], as: UTF8.self); i += l
      switch field { case 1: uri = s; case 2: name = s; case 4: album = s; case 8: artists.append(s); default: break }
    case 1: i += 8
    case 5: i += 4
    default: return nil
    }
  }
  guard uri.hasPrefix("spotify:track:"), !name.isEmpty else { return nil }
  return LikedTrack(id: String(uri.dropFirst(14)), name: name, artists: artists, album: album, addedAt: Date(timeIntervalSince1970: TimeInterval(added)))
}

/// Dossier de la base du compte Spotify utilisé en dernier sur ce Mac.
func spotifyLibraryFolder() -> URL? {
  let base = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/Spotify/PersistentCache/Users")
  let users = (try? FileManager.default.contentsOfDirectory(at: base, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
  return users.map { $0.appendingPathComponent("primary.ldb") }
    .filter { FileManager.default.fileExists(atPath: $0.path) }
    .max { a, b in
      let da = (try? a.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
      let db = (try? b.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
      return da < db
    }
}

func readLocalLikes(_ folder: URL) -> [LikedTrack] {
  let files = ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).sorted()
  var db: [[UInt8]: [UInt8]] = [:]
  for f in files where f.hasSuffix(".ldb") { scanTable(folder.appendingPathComponent(f).path, &db) }
  for f in files where f.hasSuffix(".log") { scanLog(folder.appendingPathComponent(f).path, &db) }
  return db.values.compactMap(decodeTrack).sorted { $0.addedAt > $1.addedAt }
}

// MARK: - Titres likés

final class SpotifyLikes {
  private(set) var tracks: [LikedTrack] = []
  private var ids = Set<String>()
  private var keys = Set<String>()
  private(set) var lastError: String?
  private var lastStamp: Date?
  /// Appelé (sur le fil principal) quand la liste change.
  var onChange: (() -> Void)?

  var isAvailable: Bool { spotifyLibraryFolder() != nil }

  /// Relit les likes si la base de Spotify a changé (lecture en arrière-plan).
  func reload(force: Bool = false) {
    guard let folder = spotifyLibraryFolder() else {
      lastError = "App Spotify introuvable sur ce Mac"
      DispatchQueue.main.async { self.onChange?() }
      return
    }
    let stamp = (try? folder.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate)
    if !force, let stamp, stamp == lastStamp { return }
    DispatchQueue.global(qos: .utility).async {
      let t = readLocalLikes(folder)
      DispatchQueue.main.async {
        self.lastStamp = stamp
        self.tracks = t
        self.ids = Set(t.map(\.id))
        self.keys = Set(t.flatMap { tr in tr.artists.map { normalizeKey(tr.name) + "|" + normalizeKey($0) } })
        self.lastError = t.isEmpty ? "Aucun titre liké trouvé (lancez Spotify une fois)" : nil
        self.onChange?()
      }
    }
  }

  /// Titre liké correspondant au morceau (identifiant Spotify, sinon titre + artiste), ou nil.
  func likedTrack(title: String, artist: String, spotifyId: String?) -> LikedTrack? {
    if let id = spotifyId?.components(separatedBy: ":").last, let t = tracks.first(where: { $0.id == id }) { return t }
    guard !artist.isEmpty else { return nil }
    let key = normalizeKey(title) + "|" + normalizeKey(firstArtist(artist))
    return tracks.first { tr in tr.artists.contains { normalizeKey(tr.name) + "|" + normalizeKey($0) == key } }
  }

  /// Le morceau est-il dans les titres likés ? (identifiant Spotify, sinon titre + artiste, quelle que soit la source)
  func isLiked(title: String, artist: String, spotifyId: String?) -> Bool {
    if let id = spotifyId?.components(separatedBy: ":").last, ids.contains(id) { return true }
    guard !artist.isEmpty else { return false }
    return keys.contains(normalizeKey(title) + "|" + normalizeKey(firstArtist(artist)))
  }

  /// Exporte les titres likés en CSV sur le Bureau ; renvoie le fichier créé.
  func exportCSV() -> URL? {
    func q(_ s: String) -> String { "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
    let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd HH:mm"
    var csv = "Titre,Artistes,Album,Liké le,Lien\n"
    for t in tracks {
      csv += [q(t.name), q(t.artists.joined(separator: ", ")), q(t.album), q(df.string(from: t.addedAt)), q("https://open.spotify.com/track/\(t.id)")].joined(separator: ",") + "\n"
    }
    let url = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0].appendingPathComponent("Mes titres likés Spotify.csv")
    do { try ("\u{FEFF}" + csv).write(to: url, atomically: true, encoding: .utf8); return url } catch { return nil }
  }
}

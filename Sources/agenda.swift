// Prochains rendez-vous, lus dans le Calendrier du Mac (iCloud, Google, Exchange… tous les comptes qui y sont ajoutés).
import EventKit
import Foundation

final class Agenda {
  let store = EKEventStore()
  private(set) var granted = false

  /// Demande l'accès au calendrier (une seule fois : macOS mémorise la réponse).
  func requestAccess(_ done: (() -> Void)? = nil) {
    let finish: (Bool) -> Void = { ok in self.granted = ok; done?() }
    store.requestAccess(to: .event) { ok, _ in finish(ok) }
  }

  /// Les prochains RDV des 48 prochaines heures (pas ceux qui durent toute la journée, sauf aujourd'hui).
  func upcoming(limit: Int = 3) -> [EKEvent] {
    guard granted else { return [] }
    let now = Date()
    let pred = store.predicateForEvents(withStart: now, end: now.addingTimeInterval(48 * 3600), calendars: nil)
    return store.events(matching: pred)
      .filter { ev in
        if ev.isAllDay { return Calendar.current.isDateInToday(ev.startDate) }
        return ev.startDate >= now.addingTimeInterval(-60)
      }
      .sorted { $0.startDate < $1.startDate }
      .prefix(limit).map { $0 }
  }

  /// « 14 h 00 · Prochains RDV : 15:30 Réunion · demain 09:00 Dentiste »
  func clockText() -> String {
    let now = Date()
    let hm = DateFormatter(); hm.locale = Locale(identifier: "fr_FR"); hm.dateFormat = "HH:mm"
    let big = DateFormatter(); big.locale = Locale(identifier: "fr_FR"); big.dateFormat = "H 'h' mm"
    let day = DateFormatter(); day.locale = Locale(identifier: "fr_FR"); day.dateFormat = "EEEE d MMMM"
    var s = "⏰ " + big.string(from: now) + "  ·  " + day.string(from: now)
    guard granted else { return s + "  ·  (autoriser Sossong à lire le Calendrier pour voir les RDV)" }
    let evs = upcoming()
    if evs.isEmpty { return s + "  ·  Aucun RDV dans les 48 prochaines heures" }
    let cal = Calendar.current
    let items = evs.map { ev -> String in
      let title = (ev.title ?? "RDV").trimmingCharacters(in: .whitespaces)
      if ev.isAllDay { return "aujourd'hui : " + title }
      let when = cal.isDateInToday(ev.startDate) ? hm.string(from: ev.startDate)
        : cal.isDateInTomorrow(ev.startDate) ? "demain " + hm.string(from: ev.startDate)
        : day.string(from: ev.startDate) + " " + hm.string(from: ev.startDate)
      return when + " " + title
    }
    s += "  ·  Prochains RDV : " + items.joined(separator: "  ·  ")
    return s
  }
}

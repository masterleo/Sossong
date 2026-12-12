import NaturalLanguage
extension NLLanguage {
  /// Langues NaturalLanguage dont le code (2 lettres) a une voix installée.
  static func allCases(in codes: Set<String>) -> [NLLanguage] {
    let all: [NLLanguage] = [.english, .french, .spanish, .italian, .german, .portuguese, .dutch, .swedish, .norwegian, .danish, .finnish, .polish, .czech, .slovak, .hungarian, .romanian, .croatian, .bulgarian, .ukrainian, .russian, .greek, .turkish, .arabic, .hebrew, .hindi, .thai, .vietnamese, .indonesian, .malay, .japanese, .korean, .simplifiedChinese, .traditionalChinese, .catalan]
    return all.filter { codes.contains(String($0.rawValue.prefix(2))) }
  }
}

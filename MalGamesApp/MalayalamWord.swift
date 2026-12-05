import Foundation

struct MalayalamWord: Identifiable, Hashable, Codable {
    let id: String
    let english: String
    let malayalam: String
    let emote: String
    let transliteration: String
    let category: String
    let audioFileName: String?

    var characters: [String] {
        malayalam
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .map { String($0) }
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    init(
        id: String? = nil,
        english: String,
        malayalam: String,
        emote: String = "✨",
        transliteration: String = "",
        category: String = "General",
        audioFileName: String? = nil
    ) {
        let cleanedEnglish = english.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedMalayalam = malayalam.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedEmote = emote.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackId = "\(category.lowercased())_\(cleanedEnglish.lowercased().replacingOccurrences(of: " ", with: "_"))_\(cleanedMalayalam)"

        let trimmedId = id?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.id = trimmedId.isEmpty ? fallbackId : trimmedId
        self.english = cleanedEnglish
        self.malayalam = cleanedMalayalam
        self.emote = cleanedEmote.isEmpty ? "✨" : cleanedEmote
        self.transliteration = transliteration.trimmingCharacters(in: .whitespacesAndNewlines)
        self.category = category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "General" : category.trimmingCharacters(in: .whitespacesAndNewlines)

        let trimmedAudio = audioFileName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.audioFileName = trimmedAudio.isEmpty ? nil : trimmedAudio
    }

    static let shortWords: [MalayalamWord] = [
        MalayalamWord(english: "Mother", malayalam: "അമ്മ", emote: "👩🏽", transliteration: "amma", category: "Family"),
        MalayalamWord(english: "Elephant", malayalam: "ആന", emote: "🐘", transliteration: "aana", category: "Animals"),
        MalayalamWord(english: "Rain", malayalam: "മഴ", emote: "🌧️", transliteration: "mazha", category: "Nature"),
        MalayalamWord(english: "Flower", malayalam: "പൂവ്", emote: "🌸", transliteration: "poovu", category: "Nature"),
        MalayalamWord(english: "Tree", malayalam: "മരം", emote: "🌳", transliteration: "maram", category: "Nature"),
        MalayalamWord(english: "House", malayalam: "വീട്", emote: "🏠", transliteration: "veedu", category: "Home"),
        MalayalamWord(english: "Eye", malayalam: "കണ്ണ്", emote: "👁️", transliteration: "kannu", category: "Body"),
        MalayalamWord(english: "Hand", malayalam: "കൈ", emote: "✋🏽", transliteration: "kai", category: "Body"),
        MalayalamWord(english: "Leg", malayalam: "കാല്", emote: "🦵🏽", transliteration: "kaal", category: "Body"),
        MalayalamWord(english: "Ear", malayalam: "ചെവി", emote: "👂🏽", transliteration: "chevi", category: "Body"),
        MalayalamWord(english: "Nose", malayalam: "മൂക്ക്", emote: "👃🏽", transliteration: "mookku", category: "Body"),
        MalayalamWord(english: "Mouth", malayalam: "വായ", emote: "👄", transliteration: "vaaya", category: "Body"),
        MalayalamWord(english: "Head", malayalam: "തല", emote: "🧠", transliteration: "thala", category: "Body"),
        MalayalamWord(english: "Milk", malayalam: "പാല്", emote: "🥛", transliteration: "paalu", category: "Food"),
        MalayalamWord(english: "Fire", malayalam: "തീ", emote: "🔥", transliteration: "thee", category: "Nature"),
        MalayalamWord(english: "Fish", malayalam: "മീൻ", emote: "🐟", transliteration: "meen", category: "Animals"),
        MalayalamWord(english: "Bird", malayalam: "കിളി", emote: "🐦", transliteration: "kili", category: "Animals"),
        MalayalamWord(english: "Cow", malayalam: "പശു", emote: "🐄", transliteration: "pashu", category: "Animals"),
        MalayalamWord(english: "Goat", malayalam: "ആട്", emote: "🐐", transliteration: "aadu", category: "Animals"),
        MalayalamWord(english: "Tiger", malayalam: "പുലി", emote: "🐅", transliteration: "puli", category: "Animals"),
        MalayalamWord(english: "Deer", malayalam: "മാൻ", emote: "🦌", transliteration: "maan", category: "Animals"),
        MalayalamWord(english: "Fox", malayalam: "നരി", emote: "🦊", transliteration: "nari", category: "Animals"),
        MalayalamWord(english: "Crow", malayalam: "കാക്ക", emote: "🐦‍⬛", transliteration: "kaka", category: "Animals"),
        MalayalamWord(english: "Peacock", malayalam: "മയിൽ", emote: "🦚", transliteration: "mayil", category: "Animals"),
        MalayalamWord(english: "Egg", malayalam: "മുട്ട", emote: "🥚", transliteration: "motta", category: "Food"),
        MalayalamWord(english: "Tea", malayalam: "ചായ", emote: "🍵", transliteration: "chaya", category: "Food"),
        MalayalamWord(english: "Coffee", malayalam: "കാപ്പി", emote: "☕", transliteration: "kappi", category: "Food"),
        MalayalamWord(english: "Appam", malayalam: "അപ്പം", emote: "🥞", transliteration: "appam", category: "Food"),
        MalayalamWord(english: "Ground", malayalam: "നിലം", emote: "🌍", transliteration: "nilam", category: "Nature"),
        MalayalamWord(english: "Air", malayalam: "വായു", emote: "💨", transliteration: "vayu", category: "Nature"),
        MalayalamWord(english: "Hill", malayalam: "മല", emote: "⛰️", transliteration: "malam", category: "Nature"),
        MalayalamWord(english: "Forest", malayalam: "കാട്", emote: "🌲", transliteration: "kadu", category: "Nature"),
        MalayalamWord(english: "Sea", malayalam: "കടൽ", emote: "🌊", transliteration: "kadal", category: "Nature"),
        MalayalamWord(english: "Stream", malayalam: "അരുവി", emote: "🏞️", transliteration: "aruvi", category: "Nature"),
        MalayalamWord(english: "Leaf", malayalam: "ഇല", emote: "🍃", transliteration: "ila", category: "Nature"),
        MalayalamWord(english: "Fruit", malayalam: "പഴം", emote: "🍌", transliteration: "pazham", category: "Food"),
        MalayalamWord(english: "Mango", malayalam: "മാങ്ങ", emote: "🥭", transliteration: "maanga", category: "Food"),
        MalayalamWord(english: "Jackfruit", malayalam: "ചക്ക", emote: "🍈", transliteration: "chakka", category: "Food"),
        MalayalamWord(english: "Coconut", malayalam: "തേങ്ങ", emote: "🥥", transliteration: "thenga", category: "Food"),
        MalayalamWord(english: "Rice", malayalam: "അരി", emote: "🌾", transliteration: "ari", category: "Food"),
        MalayalamWord(english: "Salt", malayalam: "ഉപ്പ്", emote: "🧂", transliteration: "uppu", category: "Food"),
        MalayalamWord(english: "Ghee", malayalam: "നെയ്യ്", emote: "🧈", transliteration: "neyyu", category: "Food"),
        MalayalamWord(english: "Stone", malayalam: "കല്ല്", emote: "🪨", transliteration: "kallu", category: "Nature"),
        MalayalamWord(english: "Pen", malayalam: "പേന", emote: "🖊️", transliteration: "pena", category: "Objects"),
        MalayalamWord(english: "Umbrella", malayalam: "കുട", emote: "☂️", transliteration: "kuda", category: "Objects"),
        MalayalamWord(english: "Knife", malayalam: "കത്തി", emote: "🔪", transliteration: "kathi", category: "Objects")
    ]
}

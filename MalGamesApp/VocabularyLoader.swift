import Foundation

enum VocabularyLoadError: LocalizedError {
    case fileNotFound(String)
    case unreadableFile(String)
    case emptyVocabulary(String)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let name):
            return "Could not find '\(name)' in the app bundle. Verify it is added to Copy Bundle Resources."
        case .unreadableFile(let name):
            return "Could not read '\(name)' as UTF-8 text."
        case .emptyVocabulary(let name):
            return "No valid vocabulary rows were found in '\(name)'."
        }
    }
}

struct VocabularyLoader {
    /// Returns the built-in short vocabulary list for code-only mode.
    static func defaultWords() -> [MalayalamWord] {
        MalayalamWord.shortWords
    }

    /// Loads vocabulary from one or more CSV filenames (with or without `.csv`) in `Bundle.main`.
    static func loadCSVFiles(named fileNames: [String]) throws -> [MalayalamWord] {
        var allWords: [MalayalamWord] = []
        var seenIDs = Set<String>()

        for name in fileNames {
            let loaded = try loadCSVFile(named: name)
            for word in loaded where !seenIDs.contains(word.id) {
                seenIDs.insert(word.id)
                allWords.append(word)
            }
        }

        return allWords
    }

    /// Loads vocabulary from a single CSV file in `Bundle.main`.
    static func loadCSVFile(named fileName: String) throws -> [MalayalamWord] {
        let baseName: String
        let ext: String

        if fileName.lowercased().hasSuffix(".csv") {
            baseName = String(fileName.dropLast(4))
            ext = "csv"
        } else {
            baseName = fileName
            ext = "csv"
        }

        guard let url = Bundle.main.url(forResource: baseName, withExtension: ext) else {
            throw VocabularyLoadError.fileNotFound(fileName)
        }

        guard let rawContent = try? String(contentsOf: url, encoding: .utf8) else {
            throw VocabularyLoadError.unreadableFile(fileName)
        }

        let rows = parseCSV(rawContent)
        guard !rows.isEmpty else {
            throw VocabularyLoadError.emptyVocabulary(fileName)
        }

        let words = mapRowsToWords(rows: rows, fallbackCategory: baseName)
        guard !words.isEmpty else {
            throw VocabularyLoadError.emptyVocabulary(fileName)
        }

        return words
    }

    // MARK: - CSV Parsing

    private static func parseCSV(_ text: String) -> [[String]] {
        let normalized = text
            .replacingOccurrences(of: "\u{FEFF}", with: "")
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var insideQuotes = false

        var index = normalized.startIndex
        while index < normalized.endIndex {
            let char = normalized[index]

            if char == "\"" {
                let nextIndex = normalized.index(after: index)
                if insideQuotes && nextIndex < normalized.endIndex && normalized[nextIndex] == "\"" {
                    currentField.append("\"")
                    index = nextIndex
                } else {
                    insideQuotes.toggle()
                }
            } else if char == "," && !insideQuotes {
                currentRow.append(currentField)
                currentField = ""
            } else if char == "\n" && !insideQuotes {
                currentRow.append(currentField)
                if currentRow.contains(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
                    rows.append(currentRow)
                }
                currentRow = []
                currentField = ""
            } else {
                currentField.append(char)
            }

            index = normalized.index(after: index)
        }

        if !currentField.isEmpty || !currentRow.isEmpty {
            currentRow.append(currentField)
            if currentRow.contains(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
                rows.append(currentRow)
            }
        }

        return rows
    }

    // MARK: - Row Mapping

    private static func mapRowsToWords(rows: [[String]], fallbackCategory: String) -> [MalayalamWord] {
        guard let firstRow = rows.first else { return [] }

        let loweredHeaders = firstRow.map {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        }

        let hasHeaderRow = loweredHeaders.contains(where: {
            ["malayalam", "word", "english", "meaning", "transliteration", "emote", "emoji", "category", "id"].contains($0)
        })

        let dataRows = hasHeaderRow ? Array(rows.dropFirst()) : rows

        let idIdx = columnIndex(in: loweredHeaders, candidates: ["id"])
        let englishIdx = columnIndex(in: loweredHeaders, candidates: ["english", "meaning", "translation", "definition"])
        let malayalamIdx = columnIndex(in: loweredHeaders, candidates: ["malayalam", "word", "term", "script"])
        let emoteIdx = columnIndex(in: loweredHeaders, candidates: ["emote", "emoji", "icon"])
        let transliterationIdx = columnIndex(in: loweredHeaders, candidates: ["transliteration", "pronunciation", "romanized", "ipa"])
        let categoryIdx = columnIndex(in: loweredHeaders, candidates: ["category", "topic", "group", "set"])
        let audioIdx = columnIndex(in: loweredHeaders, candidates: ["audio", "audio_file", "audiofile", "audiofilename", "sound"])

        return dataRows.compactMap { cols in
            let id: String?
            let english: String
            let malayalam: String
            let emote: String
            let transliteration: String
            let category: String
            let audio: String?

            if hasHeaderRow {
                let rawId = value(at: idIdx, in: cols)
                id = rawId.isEmpty ? nil : rawId
                english = value(at: englishIdx, in: cols)
                malayalam = value(at: malayalamIdx, in: cols)
                let rawEmote = value(at: emoteIdx, in: cols)
                emote = rawEmote.isEmpty ? "✨" : rawEmote
                transliteration = value(at: transliterationIdx, in: cols)
                let rawCat = value(at: categoryIdx, in: cols)
                category = rawCat.isEmpty ? fallbackCategory : rawCat
                let rawAudio = value(at: audioIdx, in: cols)
                audio = rawAudio.isEmpty ? nil : rawAudio
            } else {
                // Default positional fallback: id, english, malayalam, emote, transliteration, category, audio
                id = cols.count >= 6 ? value(at: 0, in: cols).nilIfEmpty : nil
                english = cols.count >= 6 ? value(at: 1, in: cols) : value(at: 0, in: cols)
                malayalam = cols.count >= 6 ? value(at: 2, in: cols) : value(at: 1, in: cols)
                emote = cols.count >= 6 ? (value(at: 3, in: cols).nilIfEmpty ?? "✨") : "✨"
                transliteration = cols.count >= 6 ? value(at: 4, in: cols) : value(at: 2, in: cols)
                category = cols.count >= 6 ? (value(at: 5, in: cols).nilIfEmpty ?? fallbackCategory) : fallbackCategory
                audio = cols.count >= 7 ? value(at: 6, in: cols).nilIfEmpty : nil
            }

            guard !malayalam.isEmpty, !english.isEmpty else {
                return nil
            }

            return MalayalamWord(
                id: id,
                english: english,
                malayalam: malayalam,
                emote: emote,
                transliteration: transliteration,
                category: category,
                audioFileName: audio
            )
        }
    }

    private static func columnIndex(in headers: [String], candidates: [String]) -> Int? {
        for candidate in candidates {
            if let idx = headers.firstIndex(of: candidate) {
                return idx
            }
        }
        return nil
    }

    private static func value(at index: Int?, in row: [String]) -> String {
        guard let index, row.indices.contains(index) else { return "" }
        return row[index].trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}

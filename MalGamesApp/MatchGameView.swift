import SwiftUI

struct MatchGameView: View {
    let words: [MalayalamWord]

    @State private var targetWord: MalayalamWord?
    @State private var choices: [MalayalamWord] = []
    @State private var selectedChoiceID: String?
    @State private var isCorrectSelection: Bool?
    @State private var score = 0
    @State private var streak = 0
    @State private var roundCount = 0
    @State private var showTransliterationHint = false

    private let choiceCount = 4
    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        VStack(spacing: 24) {
            headerStats

            if let target = targetWord {
                targetPromptCard(for: target)

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(choices) { choice in
                        malayalamTileButton(for: choice, target: target)
                    }
                }

                feedbackBanner(target: target)
            } else {
                ContentUnavailableView(
                    "No Vocabulary Available",
                    systemImage: "character.book.closed",
                    description: Text("Add words to your CSV bundle or restart the round.")
                )
            }

            Spacer(minLength: 8)
        }
        .padding()
        .navigationTitle("Match")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showTransliterationHint.toggle()
                } label: {
                    Image(systemName: showTransliterationHint ? "eye.fill" : "eye.slash")
                }
                .accessibilityLabel("Toggle transliteration hint")
            }
        }
        .onAppear {
            if targetWord == nil {
                startNewRound()
            }
        }
    }

    private var headerStats: some View {
        HStack {
            Label("Score: \(score)", systemImage: "star.fill")
                .font(.headline)
                .foregroundStyle(.orange)

            Spacer()

            Label("Streak: \(streak)", systemImage: "flame.fill")
                .font(.headline)
                .foregroundStyle(streak > 0 ? .red : .secondary)

            Spacer()

            Text("Round \(max(roundCount, 1))")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 4)
    }

    private func targetPromptCard(for word: MalayalamWord) -> some View {
        VStack(spacing: 12) {
            Text(word.emote)
                .font(.system(size: 72))
                .accessibilityHidden(true)

            Text(word.english)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)

            if showTransliterationHint && !word.transliteration.isEmpty {
                Text(word.transliteration)
                    .font(.subheadline.italic())
                    .foregroundStyle(.secondary)
            }

            Text("Tap the matching Malayalam word")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }

    private func malayalamTileButton(for choice: MalayalamWord, target: MalayalamWord) -> some View {
        let isSelected = selectedChoiceID == choice.id
        let isTarget = choice.id == target.id

        let fillColor: Color = {
            guard isSelected else { return Color(uiColor: .systemBackground) }
            return isTarget ? Color.green.opacity(0.22) : Color.red.opacity(0.22)
        }()

        let borderColor: Color = {
            guard isSelected else { return Color(uiColor: .separator) }
            return isTarget ? .green : .red
        }()

        return Button {
            handleSelection(choice, target: target)
        } label: {
            VStack(spacing: 6) {
                Text(choice.malayalam)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 84)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(fillColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(borderColor, lineWidth: isSelected ? 2.5 : 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(isCorrectSelection == true)
    }

    @ViewBuilder
    private func feedbackBanner(target: MalayalamWord) -> some View {
        if let isCorrect = isCorrectSelection {
            HStack(spacing: 12) {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "arrow.triangle.2.circlepath")
                    .font(.title3)
                    .foregroundStyle(isCorrect ? .green : .orange)

                VStack(alignment: .leading, spacing: 2) {
                    Text(isCorrect ? "Correct! \(target.malayalam)" : "Not quite — try another tile")
                        .font(.subheadline.weight(.semibold))
                    if isCorrect && !target.transliteration.isEmpty {
                        Text("\(target.english) (\(target.transliteration))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if isCorrect {
                    Button("Next") {
                        startNewRound()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
            )
        }
    }

    private func handleSelection(_ choice: MalayalamWord, target: MalayalamWord) {
        selectedChoiceID = choice.id

        if choice.id == target.id {
            isCorrectSelection = true
            score += 10 + (streak * 2)
            streak += 1

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                if targetWord?.id == target.id && isCorrectSelection == true {
                    startNewRound()
                }
            }
        } else {
            isCorrectSelection = false
            streak = 0
        }
    }

    private func startNewRound() {
        guard !words.isEmpty else {
            targetWord = nil
            choices = []
            return
        }

        roundCount += 1
        selectedChoiceID = nil
        isCorrectSelection = nil

        let pool = words.count > 1 ? words.filter { $0.id != targetWord?.id } : words
        let nextTarget = pool.randomElement() ?? words[0]
        targetWord = nextTarget

        let distractors = Array(
            words
                .filter { $0.id != nextTarget.id }
                .shuffled()
                .prefix(max(0, choiceCount - 1))
        )

        choices = ([nextTarget] + distractors).shuffled()
    }
}

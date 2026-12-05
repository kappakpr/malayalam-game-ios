import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            MatchGameView(words: MalayalamWord.shortWords)
        }
    }
}

#Preview {
    ContentView()
}

import SwiftUI

// キャラクターの感情状態を定義
enum Emotion {
    case normal
    case smile
    case thinking
}

// キャラクターの口の状態を定義
enum MouthState {
    case closed
    case open
}

struct CharacterView: View {
    var emotion: Emotion
    var mouthState: MouthState
    var isBlinking: Bool

    var body: some View {
        Live2DView(modelName: "Girl")
            .frame(width: 250, height: 400)
    }
}

#Preview {
    // プレビューで動作確認ができる
    CharacterView(emotion: .smile, mouthState: .open, isBlinking: false)
}

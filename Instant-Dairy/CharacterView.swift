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
    // このViewが表示すべきキャラクターの状態
    var emotion: Emotion
    var mouthState: MouthState
    var isBlinking: Bool
    
    // 現在の状態に応じて、表示すべき画像ファイル名を計算する
    var currentImageName: String {
        if isBlinking {
            switch emotion {
            case .normal:   return "pinkGirl_original_blink"
            case .smile:    return "pinkGirl_smile_blink"
            case .thinking: return "pinkGirl_thinking_blink"
            }
        }
        
        switch mouthState {
        case .closed:
            switch emotion {
            case .normal:   return "pinkGirl_original"
            case .smile:    return "pinkGirl_smile"
            case .thinking: return "pinkGirl_thinking"
            }
        case .open:
            switch emotion {
            case .normal:   return "pinkGirl_original_mouth"
            case .smile:    return "pinkGirl_smile_mouth"
            case .thinking: return "pinkGirl_thinking_mouth"
            }
        }
    }
    
    var body: some View {
        // 計算されたファイル名の画像を表示する
        Image(currentImageName)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 250) // 表示サイズを調整
    }
}

#Preview {
    // プレビューで動作確認ができる
    CharacterView(emotion: .smile, mouthState: .open, isBlinking: false)
}

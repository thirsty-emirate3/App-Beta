import SwiftUI

struct TalkView: View {
    @Environment(\.modelContext) private var modelContext
    
    @StateObject private var speechRecognizer = SpeechRecognizer()
    @StateObject private var geminiService = GeminiAPIService()
    @StateObject private var ttsManager = TextToSpeechManager()
    
    // --- 状態管理 ---
    @State private var conversationHistory: [String] = [] // 会話履歴
    @State private var statusMessage = "タップして会話を開始"
    @State private var currentEmotion: Emotion = .normal
    @State private var isBlinking = false
    
    // --- 会話の状態 ---
    enum ConversationState {
        case idle, userTurn, aiTurn
    }
    @State private var conversationState: ConversationState = .idle

    var body: some View {
        VStack {
            Spacer()

            CharacterView(
                emotion: currentEmotion,
                // AIのターン（喋っている間）だけ口を開ける
                mouthState: conversationState == .aiTurn && ttsManager.isSpeaking ? .open : .closed,
                isBlinking: isBlinking
            )

            Text(statusMessage)
                .padding()
            
            Spacer()
        }
        .onTapGesture {
            // アイドル状態の時だけ会話を開始
            guard conversationState == .idle else { return }
            Task {
                await startConversation()
            }
        }
        .task {
            await blinkTask()
        }
    }
    
    func startConversation() async {
        statusMessage = "準備中..."
        
        do {
            try await speechRecognizer.requestPermissions()
            conversationState = .userTurn // あなたのターン
            
            while true { // ターン制のループ
                
                if conversationState == .userTurn {
                    statusMessage = "話してください..."
                    
                    let userText = try await speechRecognizer.transcribe()
                    if userText.isEmpty { continue } // 何も話さなかった場合は、もう一度自分のターン
                    
                    conversationHistory.append("User: \(userText)")
                    conversationState = .aiTurn
                }
                
                if conversationState == .aiTurn {
                    statusMessage = "考え中..."
                    
                    // これまでの会話履歴を全てAIに渡す
                    let fullConversation = conversationHistory.joined(separator: "\n")
                    
                    let (_, score, reply) = try await geminiService.generateDiaryAndScore(
                        from: fullConversation,
                        modelContext: modelContext
                    )
                    
                    // 感情を更新
                    updateEmotion(with: score)
                    
                    // AIの返事を履歴に追加し、喋らせる
                    conversationHistory.append("AI: \(reply)")
                    statusMessage = reply
                    await ttsManager.speak(text: reply)
                    
                    // 喋り終えたら、またあなたのターン
                    conversationState = .userTurn
                }
            }
        } catch {
            statusMessage = "エラー: \(error.localizedDescription)"
            conversationState = .idle
        }
    }

    func blinkTask() async {
        // ... (変更なし) ...
    }
    
    func updateEmotion(with score: Int) {
        // ... (変更なし) ...
    }
}

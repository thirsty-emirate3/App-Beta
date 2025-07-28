import SwiftUI

enum Emotion {
    case normal
    case smile
    case thinking
}

enum MouthState {
    case open
    case closed
}

struct TalkView: View {
    @Environment(\.modelContext) private var modelContext
    //テストでは３０秒
    @State private var totalTime: Int = 30
    @State private var remainingSeconds: Int = 30
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    @StateObject private var speechRecognizer = SpeechRecognizer()
    @StateObject private var geminiService = GeminiAPIService()
    @StateObject private var ttsManager = TextToSpeechManager()
    
    @State private var conversationHistory: [String] = []
    @State private var statusMessage = "タップして会話を開始"
    @State private var currentEmotion: Emotion = .normal
    @State private var isBlinking = false
    @AppStorage("isLockdownEnabled") private var isLockdownEnabled: Bool = false
    
    enum ConversationState {
        case idle, userTurn, aiTurn, summarizing, finished
    }
    @State private var conversationState: ConversationState = .idle
    
    var mouthState: MouthState {
        if conversationState == .userTurn { return .open }
        if ttsManager.isSpeaking { return .open } // AIが喋っている間も口を開けるように修正
        return .closed
    }
    
    var body: some View {
        VStack {
            Text(timeString)
                .font(.title)
                .fontWeight(.semibold)
                .opacity(conversationState != .idle && conversationState != .finished ? 1.0 : 0.0)
                .padding()

            Spacer()

            CharacterView()
                .frame(width: 300, height: 400) // 適宜調整

            Text(statusMessage)
                .padding()
            
            Spacer()
        }
        .onTapGesture {
            guard conversationState == .idle else { return }
            Task {
                await startConversation()
            }
        }
        .task { await blinkTask() }
        .onReceive(timer) { _ in
            // 1. AIが話している間はタイマーを止め、ユーザーのターン中のみ進めるように修正
            if conversationState == .userTurn && !ttsManager.isSpeaking && remainingSeconds > 0 {
                remainingSeconds -= 1
            }
        }
    }
    
    func startConversation() async {
        let questions = [
            "What was the best part of your day?",
            "Did anything interesting happen today?",
            "How are you feeling today?",
            "What did you have for lunch?"
        ]
        // 配列からランダムな質問を選ぶ
        let firstQuestion = questions.randomElement() ?? "How was your day?"
        conversationHistory = ["AI: \(firstQuestion)"]
            remainingSeconds = totalTime
            currentEmotion = .normal
            conversationState = .aiTurn
            
            do {
                try await speechRecognizer.requestPermissions()
                
                // --- ターン制の会話ループ ---
                while remainingSeconds > 0 {
                    
                    if conversationState == .aiTurn {
                        let lastMessage = conversationHistory.last ?? ""
                        let replyToSpeak = lastMessage.replacingOccurrences(of: "AI: ", with: "")
                        statusMessage = replyToSpeak
                        
                        try? await Task.sleep(for: .milliseconds(500))
                        await ttsManager.speak(text: replyToSpeak)
                        
                        // 喋り終えたらユーザーのターンへ
                        conversationState = .userTurn
                    }
                    
                    // ユーザーのターンだが、時間が残っていなければループを抜ける
                    guard remainingSeconds > 0 else { break }
                    
                    if conversationState == .userTurn {
                        statusMessage = "話してください..."
                        let userText = try await speechRecognizer.transcribe()
                        
                        // 無音検知で即座に返ってきた空のテキストは無視する
                        if userText.trimmingCharacters(in: .whitespaces).isEmpty { continue }
                        
                        conversationHistory.append("User: \(userText)")
                        
                        // ユーザーが話したら、AIのターンへ
                        conversationState = .aiTurn
                        statusMessage = "考え中..."
                        
                        let reply = try await geminiService.generateReply(history: conversationHistory.joined(separator: "\n"))
                        conversationHistory.append("AI: \(reply)")
                    }
                }
                
                // --- 時間切れ後のまとめ処理 ---
                conversationState = .summarizing
                statusMessage = "会話をまとめています..."
                
                let finalScore = try await geminiService.summarizeAndSaveDiary(history: conversationHistory.joined(separator: "\n"), modelContext: modelContext)
                
                updateEmotion(with: finalScore)
                statusMessage = "日記が作成されました！"
                
            } catch {
                statusMessage = "エラー: \(error.localizedDescription)"
            }
            
            conversationState = .finished
        }

    // まばたき専用のタスク
    func blinkTask() async {
        // このViewが表示されている間、ずっとループ
        while true {
            // 会話中でない時だけまばたきする
            if conversationState == .idle || conversationState == .finished {
                do {
                    // 3〜5秒ランダムな間隔をあける
                    try await Task.sleep(for: .seconds(Double.random(in: 3...5)))
                    
                    // 0.1秒だけ目を閉じる
                    isBlinking = true
                    try await Task.sleep(for: .seconds(0.1))
                    isBlinking = false
                    
                } catch {
                    // Viewが閉じるなどしてタスクがキャンセルされたらループを抜ける
                    break
                }
            } else {
                // 会話中は1秒待って、再度ループの条件を確認する
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }
    
    // スコアに応じて感情を変化させる関数
    func updateEmotion(with score: Int) {
        if score >= 90 {
            currentEmotion = .smile
        } else if score < 70 {
            currentEmotion = .thinking
        } else {
            currentEmotion = .normal
        }
    }

    // 秒数を「分:秒」の文字列に変換する
    var timeString: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

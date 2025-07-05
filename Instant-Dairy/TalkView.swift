import SwiftUI

struct TalkView: View {
    @Environment(\.modelContext) private var modelContext
    
    @StateObject private var speechRecognizer = SpeechRecognizer()
    @StateObject private var geminiService = GeminiAPIService()
    
    @State private var isRecording = false
    @State private var statusMessage = "会話を開始するには、画面をタップしてください"
    @State private var errorMessage: String? = nil

    var body: some View {
        VStack {
            Spacer()

            Image(systemName: "ladybug.fill")
                .font(.system(size: 150))
                .foregroundStyle(.teal)
                .symbolEffect(.pulse, options: .repeating, isActive: isRecording)

            Text(statusMessage)
                .padding()

            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .padding()
            }

            Spacer()
        }
        .onTapGesture {
            if !isRecording {
                Task {
                    await startConversation()
                }
            }
        }
    }
    
    func startConversation() async {
        isRecording = true
        statusMessage = "話してください..."
        
        do {
            // 1. タイムアウト処理をバックグラウンドで開始
                    Task {
                        // 10秒待つ（テスト用。最終的には180秒にする）
                        try? await Task.sleep(for: .seconds(10))
                        
                        // 2. 時間が来たら、録音を停止する
                        // stopRecording()はメインスレッドで呼ばれる必要があるかもしれないので、念のためMainActor.runを使う
                        await MainActor.run {
                            // まだ録音中であれば停止する
                            if isRecording {
                                speechRecognizer.stopRecording()
                            }
                        }
                    }
            let transcribedText = try await speechRecognizer.transcribe()
                    
                    isRecording = false
                    statusMessage = "日記を生成中..."
                    
                    // geminiServiceの呼び出しもdo-catchの中に含める
                    try await geminiService.generateDiaryAndScore(
                        from: transcribedText,
                        modelContext: modelContext
                    )
                    
                    statusMessage = "日記が作成されました！カレンダーを確認してください。"
                    
                } catch {
                    isRecording = false
                    statusMessage = "エラーが発生しました:\(error.localizedDescription)"
        }
    }
}

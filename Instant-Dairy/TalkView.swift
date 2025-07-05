import SwiftUI

struct TalkView: View {
    //@State private var remainingSeconds = 180
    //テストよう
    @State private var remainingSeconds = 20
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // 1. @StateObject をつけて、Viewがこのオブジェクトを正しく管理できるようにする
    @StateObject private var speechRecognizer = SpeechRecognizer()

    var body: some View {
        VStack {
            Text(timeString)
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 40)

            Spacer()

            Image(systemName: "ladybug.fill")
                .font(.system(size: 150))
                .foregroundStyle(.teal)
            
            // 4. 認識結果をテスト表示するためのテキスト（あとで消します）
            Text(speechRecognizer.transcribedText)
                .padding()

            Spacer()
        }
        .onReceive(timer) { _ in
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                timer.upstream.connect().cancel()
                // 3. タイマーが0になったら録音を停止する
                speechRecognizer.stopRecording()
            }
        }
        .onAppear {
            // 2. 画面が表示されたら、許可を求め、録音を開始する
            speechRecognizer.requestAuthorization()
            speechRecognizer.startRecording()
        }
    }

    var timeString: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    TalkView()
}

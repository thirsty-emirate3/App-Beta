import Speech
import AVFoundation // マイクを扱うために必要

// @Publishedプロパティを使うために、ObservableObjectに準拠させる
class SpeechRecognizer: NSObject, ObservableObject {
    
    // 最終的に変換されたテキストをViewに通知するためのプロパティ
    @Published var transcribedText: String = ""
    
    // Appleの音声認識エンジン
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))!
    // マイクからの音声入力を処理するエンジン
    private let audioEngine = AVAudioEngine()
    // 音声認識のリクエスト
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    // 認識タスクの状態を管理
    private var recognitionTask: SFSpeechRecognitionTask?

    // 録音を開始するメインの関数
    func startRecording() {
        // 以前のタスクが残っていればキャンセル
        if recognitionTask != nil {
            recognitionTask?.cancel()
            recognitionTask = nil
        }
        
        // アプリのオーディオセッションを設定
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("オーディオセッションの設定に失敗しました")
            return
        }
        
        // 認識リクエストを作成
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { fatalError("リクエストを作成できませんでした") }
        recognitionRequest.shouldReportPartialResults = true // 途中結果も取得する設定（今回は使わないが一般的）
        
        // 認識タスクを作成し、結果を処理
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { result, error in
            if let result = result {
                // 認識が完了したら、最終的なテキストをプロパティに格納
                if result.isFinal {
                    self.transcribedText = result.bestTranscription.formattedString
                }
            }
            
            if error != nil {
                // エラーがあればエンジンを停止
                self.audioEngine.stop()
                self.audioEngine.inputNode.removeTap(onBus: 0)
                self.recognitionRequest = nil
                self.recognitionTask = nil
            }
        }
        
        // マイク入力を準備
        let recordingFormat = audioEngine.inputNode.outputFormat(forBus: 0)
        audioEngine.inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        // エンジンを起動
        do {
            try audioEngine.start()
        } catch {
            print("オーディオエンジンの起動に失敗しました")
        }
    }
    
    // 録音を停止する関数
    func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0) // マイクからの入力受付を停止
        recognitionRequest?.endAudio() // 音声の終わりを通知
    }
    
    // 許可を求める関数（変更なし）
    func requestAuthorization() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            // ...
        }
    }
}

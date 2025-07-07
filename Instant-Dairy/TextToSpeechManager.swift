import AVFoundation

class TextToSpeechManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    
    private var synthesizer = AVSpeechSynthesizer()
    
    @Published var isSpeaking = false
    
    // 2. 話し終わったことを通知するための continuation を追加
    private var continuation: CheckedContinuation<Void, Never>?
    
    override init() {
        super.init()
        synthesizer.delegate = self
    }
    
    // 1. speak関数をasyncに変更
    func speak(text: String) async {
        // 新しい発言リクエストの前に、前の発言が残っていればキャンセルする
        synthesizer.stopSpeaking(at: .immediate)
        
        // checkedContinuationを使って、話し終わるまで待機可能にする
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            utterance.rate = 0.5
            utterance.pitchMultiplier = 1.1
            
            synthesizer.speak(utterance)
        }
    }
    
    // --- AVSpeechSynthesizerDelegate のメソッド ---
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        isSpeaking = true
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        isSpeaking = false
        // 3. 話し終わったら、待機していた処理を再開させる
        continuation?.resume()
        continuation = nil
    }
}

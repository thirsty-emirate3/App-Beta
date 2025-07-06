import AVFoundation

class TextToSpeechManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    
    private var synthesizer = AVSpeechSynthesizer()
    
    // Viewに「今喋っているかどうか」を通知するためのプロパティ
    @Published var isSpeaking = false
    
    override init() {
        super.init()
        // デリゲートを設定して、喋り始めと終わりを検知できるようにする
        synthesizer.delegate = self
    }
    
    // この関数を呼ぶと、テキストを読み上げてくれる
    func speak(text: String) {
        let utterance = AVSpeechUtterance(string: text)
        // 日本語の音声を設定
        utterance.voice = AVSpeechSynthesisVoice(language: "ja-JP")
        utterance.rate = 0.5 // 少しゆっくりめに
        utterance.pitchMultiplier = 1.1 // 少し高めの声に
        
        synthesizer.speak(utterance)
    }
    
    // --- AVSpeechSynthesizerDelegate のメソッド ---
    
    // 読み上げが始まった時に呼ばれる
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        isSpeaking = true
    }
    
    // 読み上げが終わった時に呼ばれる
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        isSpeaking = false
    }
}

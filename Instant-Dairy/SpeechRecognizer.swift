import Speech
import AVFoundation

class SpeechRecognizer: NSObject, ObservableObject {
    
    enum RecognizerError: Error {
        case nilRecognizer, notAuthorized, notPermitted, audioError(String)
    }
    
    private var audioEngine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let recognizer: SFSpeechRecognizer?
    
    // 無音検知用のタイマー
    private var silenceTimer: Timer?
    
    override init() {
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        super.init()
    }
    
    func requestPermissions() async throws {
        guard await SFSpeechRecognizer.hasAuthorizationToRecognize() else {
            throw RecognizerError.notAuthorized
        }
        await AVAudioApplication.requestRecordPermission()
        guard AVAudioApplication.shared.recordPermission == .granted else {
            throw RecognizerError.notPermitted
        }
    }
    
    func transcribe() async throws -> String {
        guard let recognizer = recognizer, recognizer.isAvailable else {
            throw RecognizerError.nilRecognizer
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            do {
                let (audioEngine, request) = try Self.prepareEngine()
                self.audioEngine = audioEngine
                self.request = request
                
                self.task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                    guard let self = self else { return }
                    
                    // 無音検知タイマーをリセット
                    self.resetSilenceTimer(continuation: continuation, result: result)
                    
                    if let error = error {
                        self.stopAll(continuation: continuation, error: error)
                        return
                    }
                    
                    if let result = result, result.isFinal {
                        continuation.resume(returning: result.bestTranscription.formattedString)
                        self.stopAll()
                    }
                }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    // 無音検知タイマーを管理する関数
    private func resetSilenceTimer(continuation: CheckedContinuation<String, Error>?, result: SFSpeechRecognitionResult?) {
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            
            // 1.5秒間、新しい音声が来なかったら「話し終えた」と判断
            if let result = result {
                continuation?.resume(returning: result.bestTranscription.formattedString)
            } else {
                continuation?.resume(returning: "")
            }
            self.stopAll()
        }
    }
    
    func stopAll(continuation: CheckedContinuation<String, Error>? = nil, error: Error? = nil) {
        if let error = error {
            continuation?.resume(throwing: error)
        }
        silenceTimer?.invalidate()
        request?.endAudio()
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        task?.finish()
        
        request = nil
        task = nil
        audioEngine = nil
    }
    
    private static func prepareEngine() throws -> (AVAudioEngine, SFSpeechAudioBufferRecognitionRequest) {
        // ... (この関数の中身は変更なし)
        let audioEngine = AVAudioEngine()
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true // 途中結果も取得するように変更
        
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        return (audioEngine, request)
    }
}


extension SFSpeechRecognizer {
    static func hasAuthorizationToRecognize() async -> Bool {
        await withCheckedContinuation { continuation in
            requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }
}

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
    
    private var continuation: CheckedContinuation<String, Error>?
    private var silenceTimer: Timer? // 無音を検知するためのタイマー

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
        reset()
        
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            
            do {
                let (audioEngine, request) = try Self.prepareEngine()
                self.audioEngine = audioEngine
                self.request = request
                
                self.task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
                    guard let self = self else { return }
                    
                    if let result = result {
                        // ユーザーが話している間は、無音タイマーをリセットし続ける
                        self.resetSilenceTimer(with: result.bestTranscription.formattedString)
                        
                        if result.isFinal {
                            self.finish(with: .success(result.bestTranscription.formattedString))
                        }
                    } else if let error = error {
                        self.finish(with: .failure(error))
                    }
                }
            } catch {
                self.finish(with: .failure(error))
            }
        }
    }
    
    // ユーザーが話し終えたことを検知するためのタイマーを管理
    private func resetSilenceTimer(with text: String) {
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: false) { [weak self] _ in
            // 1.5秒間、新しい音声が来なかったら「話し終えた」と判断して処理を完了させる
            self?.finish(with: .success(text))
        }
    }
    
    private func finish(with result: Result<String, Error>) {
        if let continuation = self.continuation {
            switch result {
            case .success(let transcribedText):
                continuation.resume(returning: transcribedText)
            case .failure(let error):
                continuation.resume(throwing: error)
            }
            self.continuation = nil
        }
        reset()
    }
    
    func stopRecording() { // 外部から強制的に止める場合
        finish(with: .success(""))
    }
    
    private func reset() {
        silenceTimer?.invalidate()
        task?.cancel()
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        request = nil
        task = nil
    }
    
    private static func prepareEngine() throws -> (AVAudioEngine, SFSpeechAudioBufferRecognitionRequest) {
        let audioEngine = AVAudioEngine()
        let request = SFSpeechAudioBufferRecognitionRequest()
        // 途中結果を取得して、無音検知に使う
        request.shouldReportPartialResults = true
        
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .measurement, options: .duckOthers)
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

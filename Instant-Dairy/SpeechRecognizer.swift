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
    
    override init() {
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        super.init()
    }
    
    // 1. 許可申請だけを行う関数を新設
    func requestPermissions() async throws {
        guard await SFSpeechRecognizer.hasAuthorizationToRecognize() else {
            throw RecognizerError.notAuthorized
        }
        
        await AVAudioApplication.requestRecordPermission()
        guard await AVAudioApplication.shared.recordPermission == .granted else {
            throw RecognizerError.notPermitted
        }
    }
    
    // 2. 許可がある前提で、録音と文字起こしだけを行う関数に修正
    func transcribe() async throws -> String {
        guard let recognizer = recognizer, recognizer.isAvailable else {
            throw RecognizerError.nilRecognizer
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            do {
                let (audioEngine, request) = try Self.prepareEngine()
                self.audioEngine = audioEngine
                self.request = request
                
                self.task = recognizer.recognitionTask(with: request) { result, error in
                    if let error = error {
                        self.stopRecording()
                        continuation.resume(throwing: error)
                        return
                    }
                    
                    if let result = result, result.isFinal {
                        continuation.resume(returning: result.bestTranscription.formattedString)
                        self.stopRecording()
                    }
                }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    func stopRecording() {
        request?.endAudio()
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        task?.finish()
        
        request = nil
        task = nil
        audioEngine = nil
    }
    
    private static func prepareEngine() throws -> (AVAudioEngine, SFSpeechAudioBufferRecognitionRequest) {
        let audioEngine = AVAudioEngine()
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = false
        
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

// 拡張機能は変更なし
extension SFSpeechRecognizer {
    static func hasAuthorizationToRecognize() async -> Bool {
        await withCheckedContinuation { continuation in
            requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }
}

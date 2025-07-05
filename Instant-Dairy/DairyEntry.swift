import Foundation
import SwiftData

@Model
final class DiaryEntry {
    var id: UUID                 // ユニークなID
    var date: Date               // 日付
    var diaryText: String        // 日本語の日記
    var score: Int               // スコア
    var englishTranscription: String // 元の英語テキスト

    init(date: Date, diaryText: String, score: Int, englishTranscription: String) {
        self.id = UUID()
        self.date = date
        self.diaryText = diaryText
        self.score = score
        self.englishTranscription = englishTranscription
    }
}

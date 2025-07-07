// DiaryEntry.swift を丸ごと置き換え

import Foundation
import SwiftData

@Model
final class DiaryEntry {
    var id: UUID
    var date: Date
    var score: Int
    var originalText: String
    var revisedText: String
    var feedback: String
    var diaryJP: String // 2. 日本語の日記を保存するプロパティを追加

    init(date: Date, score: Int, originalText: String, revisedText: String, feedback: String, diaryJP: String) {
        self.id = UUID()
        self.date = date
        self.score = score
        self.originalText = originalText
        self.revisedText = revisedText
        self.feedback = feedback
        self.diaryJP = diaryJP
    }
}

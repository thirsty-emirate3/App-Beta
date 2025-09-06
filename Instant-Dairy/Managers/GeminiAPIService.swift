import Foundation
import GoogleGenerativeAI
import SwiftData

enum GeminiError: Error {
    case failedToParseJSON
    case apiError(String)
}

// 4. 新しい構造体を定義（古いReplyResultは削除）
struct ReplyResultEN: Codable {
    let reply_en: String
}

// 2. 日記用のレスポンス構造体
struct DiaryResultEN: Codable {
    let score: Int
    let diary_jp: [String]
    let revised_en: String
    let feedback_jp: [String]
}

@MainActor
class GeminiAPIService: ObservableObject {

    private func getModel() -> GenerativeModel {
        return GenerativeModel(name: "gemini-1.5-flash-latest", apiKey: APIKeyManager.apiKey)
    }

    // 3. 会話の「返事」だけを生成する新しい関数
    func generateReply(history: String) async throws -> String {
        let model = getModel()
        let prompt = """
        You are a friendly, empathetic listener. Your goal is to have a natural, supportive conversation with the user about their day.
                Based on the user's last statement, provide a short, natural reply in English.
                - Show empathy and understanding.
                - Sometimes, ask a simple, specific follow-up question (what, where, when, who, how) to learn more details about their day.
                - Do not ask generic questions like "why?" or "tell me more." Be specific.
                - It's okay to not ask a question every time. A simple supportive comment is also great.
                
                Your reply must be in a JSON format with a key "reply_en". Example: {"reply_en": "Wow, a tennis match! That sounds intense. How did you feel after the game?"}


        Conversation History:
        \(history)
        """
        
        let response = try await model.generateContent(prompt)
        

        guard let responseText = response.text,
              let jsonString = extractJSONString(from: responseText),
              let jsonData = jsonString.data(using: .utf8) else {
            throw GeminiError.failedToParseJSON
        }
        
        
        let result = try JSONDecoder().decode(ReplyResultEN.self, from: jsonData)
        return result.reply_en
    }

    // 4. 会話全体を「まとめて日記にする」新しい関数
    func summarizeAndSaveDiary(history: String, modelContext: ModelContext) async throws -> Int {
        let model = getModel()
        // ユーザーの発言だけを抜き出す
        let userTranscript = history.components(separatedBy: .newlines).filter { $0.starts(with: "User:") }.map { $0.dropFirst(6) }.joined(separator: " ")
        
        guard !userTranscript.isEmpty else { return 0 }
        
        let prompt = """
        あなたは明るく親しみやすい英語の先生です。生徒が話した英語を添削し、フィードバックをしてください。

        出力は以下のJSON形式でお願いします。
        {
          "score": <0から100までの整数値のスコア>,
          "diary_jp": "<今日の出来事を3〜5個の箇条書きでまとめた、可愛らしい雰囲気の日本語の日記。各項目の先頭には、関連する絵文字を一つ追加してください。>",
          "revised_en": "<生徒が話した英語を自然で流暢な英語に修正した文章>",
          "feedback_jp": "<具体的な修正点を「元の文 -> 修正後の文」の形式でいくつか挙げた、 дружелюбный（友好的な）口調の日本語のフィードバック>"
        }

        生徒の英語:
        "\(userTranscript)"
        """

        let response = try await model.generateContent(prompt)
        
        
        guard let responseText = response.text,
              let jsonString = extractJSONString(from: responseText),
              let jsonData = jsonString.data(using: .utf8) else {
            throw GeminiError.failedToParseJSON
        }
        
        let result = try JSONDecoder().decode(DiaryResultEN.self, from: jsonData)
        
        let newEntry = DiaryEntry(
                date: Date(),
                score: result.score,
                originalText: userTranscript,
                revisedText: result.revised_en,
                // 受け取ったリストを、改行で区切られた1つの文章に結合する
                feedback: result.feedback_jp.joined(separator: "\n"),
                diaryJP: result.diary_jp.joined(separator: "\n")
            )
            
        
        modelContext.insert(newEntry)
        print("添削日記とスコアをデータベースに保存しました。")
        
        return result.score
    }
    // ... (extractJSONString関数は変更なし) ...
    private func extractJSONString(from text: String) -> String? {
        if let range = text.range(of: "```json\\n(.*?)\\n```", options: .regularExpression) {
            return String(text[range].dropFirst(7).dropLast(3))
        }
        if let range = text.range(of: "\\{(?:[^{}]|\\{(?:[^{}]|\\{[^{}]*\\})*\\})*\\}", options: .regularExpression) {
            return String(text[range])
        }
        return nil
    }
}

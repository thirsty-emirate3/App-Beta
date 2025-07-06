import Foundation
import GoogleGenerativeAI
import SwiftData

enum GeminiError: Error {
    case failedToExtractJSON
    case apiError(String)
}

@MainActor
class GeminiAPIService: ObservableObject {

    // 1. 戻り値に reply_jp を追加
    func generateDiaryAndScore(from text: String, modelContext: ModelContext) async throws -> (diary: String, score: Int, reply: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            print("テキストが空のため、APIリクエストをキャンセルしました。")
            return ("", 0, "")
        }

        let model = GenerativeModel(
            name: "gemini-1.5-flash-latest",
            apiKey: APIKeyManager.apiKey
        )
        
        // 2. プロンプトに「reply_jp」の項目を追加
        let prompt = """
        あなたは親しみやすい英語の先生です。以下の英会話のテキストを評価し、フレンドリーな相槌を返してください。
        評価基準は、文法、語彙、流暢さです。
        
        出力は、必ずJSONオブジェクトのみを含むコードブロックとしてください。JSON以外のテキストは絶対に出力しないでください。
        JSONフォーマット:
        {
          "score": <0から100までの整数値のスコア>,
          "diary_jp": "<会話内容を元にした、感情が伝わる自然な日本語の日記。改行は\\nを使ってください。>",
          "reply_jp": "<英会話の内容に対する、短い一行のフレンドリーな日本語の相槌や返事>"
        }

        英会話テキスト：
        "\(text)"
        """
        
        do {
            let response = try await model.generateContent(prompt)
            
            if let responseText = response.text,
               let jsonString = extractJSONString(from: responseText) {
                
                let jsonData = Data(jsonString.utf8)
                let decoder = JSONDecoder()
                let result = try decoder.decode(APIResult.self, from: jsonData)
                
                let newEntry = DiaryEntry(
                    date: Date(),
                    diaryText: result.diary_jp,
                    score: result.score,
                    englishTranscription: text
                )
                
                modelContext.insert(newEntry)
                print("日記とスコアをデータベースに保存しました。")
                
                // 3. 最後に、受け取った日記・スコア・返事を返す
                return (result.diary_jp, result.score, result.reply_jp)
                
            } else {
                 print("レスポンスから有効なJSONを抽出できませんでした。")
                 throw GeminiError.failedToExtractJSON
            }
        } catch {
            print("APIリクエストに失敗しました: \(error)")
            throw GeminiError.apiError(error.localizedDescription)
        }
    }
    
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

// 4. APIResultにも reply_jp を追加
struct APIResult: Codable {
    let score: Int
    let diary_jp: String
    let reply_jp: String
}

import Foundation
import GoogleGenerativeAI
import SwiftData

@MainActor
class GeminiAPIService: ObservableObject {

    // async の後ろに throws を追加
    func generateDiaryAndScore(from text: String, modelContext: ModelContext) async throws {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            print("テキストが空のため、APIリクエストをキャンセルしました。")
            return
        }

        let model = GenerativeModel(
            name: "gemini-1.5-flash-latest",
            apiKey: APIKeyManager.apiKey
        )
        
        // プロンプトを微修正
        let prompt = """
        あなたは厳しい英語の先生です。以下の英会話のテキストを評価してください。
        評価基準は、文法、語彙、流暢さです。
        
        出力は、必ずJSONオブジェクトのみを含むコードブロックとしてください。JSON以外のテキストは絶対に出力しないでください。
        JSONフォーマット:
        {
          "score": <0から100までの整数値のスコア>,
          "diary_jp": "<会話内容を元にした、感情が伝わる自然な日本語の日記。改行は\\nを使ってください。>"
        }

        英会話テキスト：
        "\(text)"
        """
        
        // do-catchブロックを削除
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
            
        } else {
             print("レスポンスから有効なJSONを抽出できませんでした。")
        }
    }
    
    // ... (extractJSONString関数とAPIResultは変更なし) ...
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

struct APIResult: Codable {
    let score: Int
    let diary_jp: String
}

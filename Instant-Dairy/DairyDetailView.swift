import SwiftUI

struct DiaryDetailView: View {
    // 1. 表示すべき日記データを、前の画面から受け取る
    let entry: DiaryEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // イラスト（今は仮）
                Image(systemName: "ladybug.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(scoreColor(for: entry.score))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical)

                // 日付とスコア
                HStack {
                    Text(entry.date, style: .date)
                        .font(.headline)
                    Spacer()
                    Text("\(entry.score)点")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(scoreColor(for: entry.score))
                }
                
                // 日本語の日記
                Text(entry.diaryText)
                    .lineSpacing(6)

                // 元の英語テキスト
                VStack(alignment: .leading) {
                    Text("元の会話")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(entry.englishTranscription)
                        .font(.caption)
                        .italic()
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("日記の詳細")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func scoreColor(for score: Int) -> Color {
        if score >= 90 { return .yellow }
        if score >= 80 { return .gray }
        if score >= 70 { return .orange }
        return .primary
    }
}

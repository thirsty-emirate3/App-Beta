import SwiftUI

struct DiaryDetailView: View {
    let entry: DiaryEntry
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            scoreColor(for: entry.score)
                .opacity(0.3)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // スコアを囲むカラフルな円
                    Circle()
                        .fill(scoreColor(for: entry.score).gradient)
                        .frame(width: 120, height: 120)
                        .overlay(
                            Text("\(entry.score)")
                                .font(.system(size: 60, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .shadow(radius: 3)
                        )
                        .padding(.top)

                    // 今日の日記（箇条書き、可愛いフォント、絵文字）
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "calendar.day.badge")
                            Text("今日のできごと")
                        }
                        .font(.headline)
                        .foregroundStyle(.secondary)

                        Text(entry.diaryJP)
                            .font(.system(.body, design: .rounded)) // 可愛いフォント
                            .lineSpacing(5)
                    }
                    .cardStyle()

                    // AIのフィードバック（日本語）
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "bubble.left.fill")
                            Text("先生からのフィードバック")
                        }
                        .font(.headline)
                        .foregroundStyle(.secondary)

                        Text(entry.feedback)
                            .font(.callout)
                            .foregroundStyle(colorScheme == .dark ? .white : .black)
                    }
                    .cardStyle()

                    // 英語原文 vs 添削文
                    VStack(alignment: .leading, spacing: 15) {
                        VStack(alignment: .leading) {
                            Text("あなたの英語")
                                .font(.caption).bold().foregroundStyle(.secondary)
                            Text(entry.originalText)
                                .font(.footnote)
                                .italic()
                        }
                        Divider()
                        VStack(alignment: .leading) {
                            Text("修正後の英語")
                                .font(.caption).bold().foregroundStyle(.secondary)
                            Text(entry.revisedText)
                                .font(.footnote)
                                .foregroundStyle(scoreColor(for: entry.score))
                        }
                    }
                    .cardStyle()
                }
                .padding()
            }
        }
        .navigationTitle(entry.date.formatted(date: .long, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func scoreColor(for score: Int) -> Color {
        switch score {
        case 90...100: return .pink.opacity(0.8)
        case 80..<90:  return .orange.opacity(0.8)
        case 70..<80:  return .mint.opacity(0.8)
        default:       return .gray.opacity(0.6)
        }
    }
}

struct CardViewModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial)
            .cornerRadius(15)
            .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardViewModifier())
    }
}

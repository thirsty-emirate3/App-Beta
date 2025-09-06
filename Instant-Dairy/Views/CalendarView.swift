import SwiftUI
import SwiftData

struct CalendarView: View {
    // 1. SwiftDataから全ての日記データを自動で取得する
    @Query(sort: \DiaryEntry.date, order: .reverse) private var diaryEntries: [DiaryEntry]
    
    // 現在表示している月
    @State private var currentMonth = Date()

    var body: some View {
        VStack {
            // 月の表示と、月を切り替えるためのボタン
            HStack {
                Button(action: { changeMonth(by: -1) }) {
                    Image(systemName: "chevron.left")
                }
                Spacer()
                Text(monthTitle(from: currentMonth))
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button(action: { changeMonth(by: 1) }) {
                    Image(systemName: "chevron.right")
                }
            }
            .padding()

            // 曜日のヘッダー
            HStack {
                ForEach(["日", "月", "火", "水", "木", "金", "土"], id: \.self) { day in
                    Text(day)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 8)

            // 日付のグリッド表示
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(Array(generateDates(for: currentMonth).enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        let entry = findEntry(for: date)
                        DateCell(date: date, entry: entry)
                    } else {
                        // 月の始まりの空白を埋めるための空のビュー
                        Rectangle().fill(Color.clear)
                    }
                }
            }
        }
        .navigationTitle("カレンダー")
    }
    
    // --- 以下はカレンダー表示のためのヘルパー関数 ---
    
    private func monthTitle(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY年 M月"
        return formatter.string(from: date)
    }

    private func changeMonth(by amount: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: amount, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    private func generateDates(for month: Date) -> [Date?] {
        let calendar = Calendar.current
        guard let monthInterval = calendar.dateInterval(of: .month, for: month) else { return [] }

        let firstDayOfMonth = monthInterval.start.startOfDay // ← 普通のletに変更

        guard let firstWeekday = calendar.ordinality(of: .weekday, in: .weekOfMonth, for: firstDayOfMonth) else {
            return []
        }

        var dates: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        
        let daysInMonth = calendar.range(of: .day, in: .month, for: month)!.count
        for day in 1...daysInMonth {
            dates.append(calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth)!)
        }
        
        return dates
    }

    private func findEntry(for date: Date) -> DiaryEntry? {
        diaryEntries.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
}

// カレンダーの日付マス一つ一つを表すビュー
struct DateCell: View {
    let date: Date
    let entry: DiaryEntry?

    var body: some View {
        VStack {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.footnote)
                .foregroundStyle(isToday ? .white : .primary)
                .frame(width: 24, height: 24)
                .background(isToday ? Color.red : Color.clear)
                .clipShape(Circle())

            if let entry = entry {
                // 日記がある場合は、NavigationLinkで詳細画面に飛べるようにする
                NavigationLink(destination: DiaryDetailView(entry: entry)) {
                    Image(systemName: "ladybug.fill")
                        .font(.title2)
                        .foregroundStyle(scoreColor(for: entry.score))
                        .overlay(
                            Circle()
                                .stroke(scoreColor(for: entry.score), lineWidth: 2)
                                .frame(width: 40, height: 40)
                        )
                }
            } else {
                // 日記がない場合は、透明なアイコンで場所だけ確保
                Image(systemName: "ladybug.fill")
                    .font(.title2)
                    .opacity(0)
            }
        }
        .frame(height: 60)
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    private func scoreColor(for score: Int) -> Color {
        if score >= 90 { return .yellow }
        if score >= 80 { return .gray }
        if score >= 70 { return .orange }
        return .secondary.opacity(0.5)
    }
}

// 日付の拡張
extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
}

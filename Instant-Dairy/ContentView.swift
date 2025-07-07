import SwiftUI
import SwiftData

struct ContentView: View {
    // 1. 設定画面で保存した値を読み込む
    @AppStorage("isLockdownEnabled") private var isLockdownEnabled: Bool = false
    @AppStorage("lockdownTimeInterval") private var lockdownTimeInterval: Double = 0
    
    // 2. 今日、すでに日記が作成されたかを確認する
    @Query private var diaryEntries: [DiaryEntry]
    private var hasCreatedDiaryToday: Bool {
        // 今日の日付の日記があるかどうかをチェック
        diaryEntries.contains { entry in
            Calendar.current.isDateInToday(entry.date)
        }
    }
    
    // 3. ロックダウンが有効かどうかを判断する
    private var isLockdownActive: Bool {
        // 設定がONで、まだ今日の日記を書いていない場合のみチェック
        guard isLockdownEnabled, !hasCreatedDiaryToday else {
            return false
        }
        
        let now = Date()
        let lockdownTime = Date(timeIntervalSince1970: lockdownTimeInterval)
        
        // 現在時刻とロック時刻の「時」と「分」を比較
        let nowComponents = Calendar.current.dateComponents([.hour, .minute], from: now)
        let lockdownComponents = Calendar.current.dateComponents([.hour, .minute], from: lockdownTime)
        
        // 現在時刻がロック時刻を過ぎていれば、ロックダウンを有効にする
        if let nowHour = nowComponents.hour, let nowMinute = nowComponents.minute,
           let lockHour = lockdownComponents.hour, let lockMinute = lockdownComponents.minute {
            return (nowHour > lockHour) || (nowHour == lockHour && nowMinute >= lockMinute)
        }
        
        return false
    }

    var body: some View {
        // 4. ロックダウンが有効ならTalkViewだけを、そうでなければタブバー全体を表示
        if isLockdownActive {
            // ロックダウン中は会話画面に直行
            TalkView()
        } else {
            // 通常時はタブバーを表示
            TabView {
                TalkView()
                    .tabItem {
                        Label("Talk", systemImage: "mic.fill")
                    }
                
                NavigationStack {
                    CalendarView()
                }
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                
                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gear")
                    }
            }
        }
    }
}

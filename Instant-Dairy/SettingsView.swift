import SwiftUI
struct SettingsView: View {
    @AppStorage("isLockdownEnabled") private var isLockdownEnabled: Bool = false
    @State private var lockdownTime: Date = Date() // 初期値は後で読み込むので仮でOK

    var body: some View {
        NavigationStack {
            Form {
                Toggle("日記タイムを有効にする", isOn: $isLockdownEnabled)
                if isLockdownEnabled {
                    DatePicker("ロック時刻", selection: $lockdownTime, displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle("設定")
            // --- ▼ ここから追加 ▼ ---
            .onAppear {
                // 画面が表示された時に、保存された時刻を読み込む
                let savedTimeInterval = UserDefaults.standard.double(forKey: "lockdownTime")
                // 保存された値がなければ、夜22時に設定
                self.lockdownTime = savedTimeInterval == 0 ? Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date() : Date(timeIntervalSince1970: savedTimeInterval)
            }
            .onChange(of: lockdownTime) {
                // 時刻が変更されたら、その都度保存する
                UserDefaults.standard.set(lockdownTime.timeIntervalSince1970, forKey: "lockdownTime")
            }
            // --- ▲ ここまで追加 ▲ ---
        }
    }
}

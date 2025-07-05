import SwiftUI
import SwiftData

@main
struct Instant_DiaryApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            DiaryEntry.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // --- ↓ここからが新しいデータリセット処理 ---
            #if DEBUG // デバッグ中のみこの処理を実行
            let context = container.mainContext
            let fetchDescriptor = FetchDescriptor<DiaryEntry>()
            if let entries = try? context.fetch(fetchDescriptor) {
                print("\(entries.count)件のデータを削除します。")
                for entry in entries {
                    context.delete(entry)
                }
            }
            #endif
            // --- ↑ここまで ---
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}

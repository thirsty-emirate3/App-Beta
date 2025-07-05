//
//  ContentView.swift
//  Instant-Dairy
//
//  Created by 須崎陽翔 on 2025/07/03.
//
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TalkView() // ←新しい画面に置き換える
                .tabItem {
                    Label("Talk", systemImage: "mic.fill")
                }
            NavigationStack{
                CalendarView() // ←新しい画面に置き換える
            }
            .tabItem {
                    Label("Calendar", systemImage: "calendar")
            }
        }
    }
}

#Preview {
    ContentView()
}


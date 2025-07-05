//
//  DairyDetailView.swift
//  Instant-Dairy
//
//  Created by 須崎陽翔 on 2025/07/04.
//

import SwiftUI

struct DairyDetailView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 大きなSF Symbol
                Image(systemName: "photo.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                    .padding(.top, 20)
                
                // 日付とスコア
                VStack(spacing: 8) {
                    Text("2025年7月4日")
                        .font(.title2)
                        .fontWeight(.medium)
                    
                    HStack(spacing: 4) {
                        Text("95点")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                        
                        Text("✨")
                            .font(.title2)
                    }
                }
                
                // AIフィードバックセクション
                VStack(spacing: 20) {
                    // 改善点
                    FeedbackSection(
                        title: "改善点",
                        icon: "exclamationmark.triangle.fill",
                        iconColor: .orange,
                        content: "写真の構図をもう少し工夫してみましょう。被写体をより魅力的に見せるために、背景とのバランスを意識して撮影することをお勧めします。"
                    )
                    
                    // 良かった点
                    FeedbackSection(
                        title: "良かった点",
                        icon: "checkmark.circle.fill",
                        iconColor: .green,
                        content: "光の使い方が素晴らしいです！自然光を効果的に活用して、被写体の表情が美しく表現されています。色合いもとても良いですね。"
                    )
                }
                .padding(.horizontal)
                
                // 日記本文
                VStack(alignment: .leading, spacing: 16) {
                    Text("今日の日記")
                        .font(.title3)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    Text(diaryContent)
                        .font(.body)
                        .lineSpacing(6)
                        .padding(.horizontal)
                }
                
                Spacer(minLength: 40)
            }
        }
        .navigationTitle("日記詳細")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var diaryContent: String {
        """
        今日は久しぶりに友達とカフェでお茶をしました。新しいカフェがオープンしたということで、とても楽しみにしていました。
        
        店内は明るくて居心地が良く、窓から差し込む自然光がとても美しかったです。友達との会話も弾んで、あっという間に時間が過ぎてしまいました。
        
        特に印象的だったのは、注文したケーキの見た目の美しさです。まるで芸術作品のような出来栄えで、写真に収めたくなるほどでした。味も期待以上で、また来たいと思える素敵な場所でした。
        
        帰り道、夕日がとても綺麗だったので、思わず立ち止まって写真を撮りました。今日一日、心が温かくなるような時間を過ごすことができて、とても充実した一日でした。
        """
    }
}

struct FeedbackSection: View {
    let title: String
    let icon: String
    let iconColor: Color
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.title3)
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Text(content)
                .font(.body)
                .lineSpacing(4)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationView {
        DairyDetailView()
    }
}

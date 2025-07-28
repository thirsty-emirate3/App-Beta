import SwiftUI
import UIKit

struct CharacterView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        return L2DViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // 更新処理が必要な場合に記述（基本的には空でOK）
    }
}

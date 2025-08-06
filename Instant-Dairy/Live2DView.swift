import SwiftUI
import MetalKit

struct Live2DView: UIViewRepresentable {
    let modelName: String
    private let device = MTLCreateSystemDefaultDevice()!
    @State private var renderer: Live2DRenderer?

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: device)
        view.preferredFramesPerSecond = 60
        view.enableSetNeedsDisplay = false
        view.isPaused = false
        renderer = Live2DRenderer(device: device, modelDir: Bundle.main.path(forResource: modelName, ofType: nil)!)
        view.delegate = context.coordinator
        return view
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        // 外部から mouthValue を渡したい場合は binding で管理し、renderer?.update(_:mouthValue:) を呼び出す
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, MTKViewDelegate {
        var parent: Live2DView
        init(_ parent: Live2DView) {
            self.parent = parent
        }
        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
        func draw(in view: MTKView) {
            let deltaTime: Float = 1.0 / 60.0
            parent.renderer?.update(deltaTime, mouthValue: 0.0) // 口パク値は適宜更新
            parent.renderer?.draw(in: view)
        }
    }
}

import { useEffect, useRef } from 'react'
import * as PIXI from 'pixi.js'
import { Live2DModel } from 'pixi-live2d-display'

export default function SimpleLive2D() {
  const containerRef = useRef<HTMLDivElement>(null)
  const appRef = useRef<PIXI.Application | null>(null)
  const modelRef = useRef<Live2DModel | null>(null)

  useEffect(() => {
    // デバッグログ（混在検出）
    console.log('PIXI.VERSION =', PIXI.VERSION)
    console.log('Live2DModel version =', (Live2DModel as any).version || 'unknown')
    console.log('CubismCore loaded =', !!(window as any).Live2DCubismCore)

    const el = containerRef.current!
    const app = new PIXI.Application({
      backgroundAlpha: 0,
      resizeTo: el,  // ← 親要素サイズに追従
      antialias: true
    })
    appRef.current = app
    el.appendChild(app.view as HTMLCanvasElement)

    // ステージはイベント拾わない（無限ヒットテスト回避）
    app.stage.eventMode = 'none'

    // Live2D 読み込み
    ;(async () => {
      // 既に読み込んでいるなら二重ロードしない
      if ((window as any).Live2DCubismCore == null) {
        console.warn('live2dcubismcore が読み込まれていません。index.html を確認してください。')
      }

      const model = await Live2DModel.from('/live2d/Girl/Girl.model3.json', { autoInteract: false })
      modelRef.current = model

      // モデルだけが pointer を受ける
      model.eventMode = 'static'
      model.cursor = 'pointer'

      // クリックでモーション（適宜差し替え）
      model.on('pointertap', () => {
        // 例）表情切り替えやモーション再生など
        // model.motion('TapBody') など、プロジェクト側の利用に合わせて実装
        console.log('tap!')
      })

      app.stage.addChild(model)
      fitAndCenter()

      window.addEventListener('resize', fitAndCenter)

      function fitAndCenter() {
        const w = app.renderer.width
        const h = app.renderer.height

        // モデルの自然サイズ
        const bounds = model.getBounds()
        const scale = Math.min((w * 0.6) / bounds.width, (h * 0.8) / bounds.height) // 画面に対して6割程度

        model.scale.set(scale)

        // 中央配置（getBounds は scale 反映後に再取得）
        const b = model.getBounds()
        model.position.set(w / 2 - b.width / 2 - b.x, h / 2 - b.height / 2 - b.y)
      }
    })()

    return () => {
      window.removeEventListener('resize', () => {})
      if (modelRef.current) {
        modelRef.current.destroy({ children: true })
        modelRef.current = null
      }
      app.destroy(true)
      appRef.current = null
    }
  }, [])

  return (
    <div ref={containerRef} style={{ width: '100vw', height: '100vh', overflow: 'hidden', touchAction: 'none' }} />
  )
}
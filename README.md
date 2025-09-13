# Instant Diary - Live2D AI Diary App

Live2DとAIを使った日記アプリです。

## 使用方法

### 開発サーバー起動
```bash
npm run dev
```

### 依存関係のインストール
```bash
npm run install-deps
```

### ビルド
```bash
npm run build
```

### プレビュー
```bash
npm run preview
```

## アクセス
- ローカル: http://localhost:5173/
- ネットワーク: `npm run dev -- --host` で起動後、表示されるIPアドレス

## 機能
- Live2Dモデル表示
- AI会話機能
- 音声合成
- 日記保存

## 必要な環境変数
`.env`ファイルに以下を設定:
```
VITE_GEMINI_API_KEY=your_gemini_api_key_here
```


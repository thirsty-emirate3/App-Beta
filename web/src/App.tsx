import React, { useState } from 'react';
import './App.css';
import SimpleLive2D from './components/SimpleLive2D';

function App() {
  const [live2dStatus, setLive2dStatus] = useState('Live2Dモデルを読み込み中...');

  return (
    <div className="app-container">
      <header className="app-header">
        <h1>Instant Diary {live2dStatus.includes('完了') ? '✅' : ''}</h1>
        <p>{live2dStatus}</p>
      </header>
      <main className="app-main">
        <div className="live2d-section">
          <SimpleLive2D />
        </div>
        <div className="talk-panel-section">
          <div className="talk-panel-placeholder">
            <p>会話パネル（まだ無効状態）</p>
            <button disabled>話す</button>
          </div>
        </div>
      </main>
    </div>
  );
}

export default App;
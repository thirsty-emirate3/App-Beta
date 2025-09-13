import React, { useEffect, useRef, useState } from 'react';
import * as PIXI from 'pixi.js';
import { Live2DModel } from 'pixi-live2d-display';

interface Live2DCanvasProps {
  onModelLoaded?: (model: Live2DModel) => void;
  onMouthOpenChange?: (callback: (value: number) => void) => void;
}

export const Live2DCanvas: React.FC<Live2DCanvasProps> = ({
  onModelLoaded,
  onMouthOpenChange,
}) => {
  const canvasRef = useRef<HTMLDivElement>(null);
  const appRef = useRef<PIXI.Application | null>(null);
  const modelRef = useRef<Live2DModel | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // まばたきと呼吸のアニメーション
  useEffect(() => {
    if (!modelRef.current) return;

    const model = modelRef.current;
    let blinkTimer: number;
    let breathTimer: number;
    let blinkInterval: number;
    let breathInterval: number;

    // まばたきアニメーション
    const startBlinking = () => {
      const blink = () => {
        // まばたきのアニメーション
        model.internalModel.coreModel.setParameterValueById('ParamEyeLOpen', 0);
        model.internalModel.coreModel.setParameterValueById('ParamEyeROpen', 0);
        
        setTimeout(() => {
          model.internalModel.coreModel.setParameterValueById('ParamEyeLOpen', 1);
          model.internalModel.coreModel.setParameterValueById('ParamEyeROpen', 1);
        }, 100);
      };

      // 3-5秒間隔でまばたき
      const scheduleBlink = () => {
        blinkInterval = setTimeout(() => {
          blink();
          scheduleBlink();
        }, 3000 + Math.random() * 2000);
      };

      scheduleBlink();
    };

    // 呼吸アニメーション
    const startBreathing = () => {
      let breathPhase = 0;
      const breathSpeed = 0.02;
      
      const breathe = () => {
        breathPhase += breathSpeed;
        const breathValue = Math.sin(breathPhase) * 0.1 + 0.1; // 0.0-0.2の範囲
        model.internalModel.coreModel.setParameterValueById('ParamBreath', breathValue);
        
        breathTimer = requestAnimationFrame(breathe);
      };

      breathe();
    };

    startBlinking();
    startBreathing();

    return () => {
      if (blinkInterval) clearTimeout(blinkInterval);
      if (breathTimer) cancelAnimationFrame(breathTimer);
    };
  }, [modelRef.current]);

  // 口パク制御
  useEffect(() => {
    if (!onMouthOpenChange || !modelRef.current) return;

    const model = modelRef.current;
    
    // 口パクの値を更新する関数
    const updateMouthOpen = (value: number) => {
      model.internalModel.coreModel.setParameterValueById('ParamMouthOpenY', value);
    };

    // 外部から口パク値を制御できるようにコールバックを設定
    onMouthOpenChange(updateMouthOpen);
  }, [onMouthOpenChange, modelRef.current]);

  useEffect(() => {
    const initLive2D = async () => {
      try {
        setIsLoading(true);
        setError(null);

        // PIXIアプリケーションを作成
        const app = new PIXI.Application({
          width: window.innerWidth,
          height: window.innerHeight * 0.7, // 画面の70%
          backgroundColor: 0x000000,
          backgroundAlpha: 0, // 透明背景
          antialias: true,
        });

        if (canvasRef.current) {
          canvasRef.current.appendChild(app.view as HTMLCanvasElement);
          appRef.current = app;
        }

        // Live2Dモデルを読み込み
        const model = await Live2DModel.from('/models/Girl/Girl.model3.json');
        
        // モデルを画面中央に配置
        model.x = app.screen.width / 2;
        model.y = app.screen.height / 2;
        model.anchor.set(0.5, 0.5);

        // 画面サイズに合わせてスケール調整
        const scale = Math.min(
          (app.screen.width * 0.8) / model.width,
          (app.screen.height * 0.8) / model.height
        );
        model.scale.set(scale);

        app.stage.addChild(model);
        modelRef.current = model;

        // モデル読み込み完了のコールバック
        if (onModelLoaded) {
          onModelLoaded(model);
        }

        setIsLoading(false);
      } catch (err) {
        console.error('Failed to load Live2D model:', err);
        setError('Live2Dモデルの読み込みに失敗しました');
        setIsLoading(false);
      }
    };

    initLive2D();

    // リサイズ処理
    const handleResize = () => {
      if (appRef.current && modelRef.current) {
        const app = appRef.current;
        const model = modelRef.current;
        
        app.renderer.resize(window.innerWidth, window.innerHeight * 0.7);
        
        // モデルを再配置
        model.x = app.screen.width / 2;
        model.y = app.screen.height / 2;
        
        const scale = Math.min(
          (app.screen.width * 0.8) / model.width,
          (app.screen.height * 0.8) / model.height
        );
        model.scale.set(scale);
      }
    };

    window.addEventListener('resize', handleResize);

    return () => {
      window.removeEventListener('resize', handleResize);
      if (appRef.current) {
        appRef.current.destroy(true);
        appRef.current = null;
      }
    };
  }, [onModelLoaded]);

  return (
    <div 
      ref={canvasRef} 
      style={{
        width: '100vw',
        height: '70vh',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: 'transparent',
      }}
    >
      {isLoading && (
        <div style={{ color: 'white', fontSize: '18px' }}>
          Live2Dモデルを読み込み中...
        </div>
      )}
      {error && (
        <div style={{ color: 'red', fontSize: '18px', textAlign: 'center' }}>
          {error}
        </div>
      )}
    </div>
  );
};
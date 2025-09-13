export class AudioMeter {
  private audioContext: AudioContext | null = null;
  private analyser: AnalyserNode | null = null;
  private dataArray: Uint8Array | null = null;
  private animationId: number | null = null;
  private onAmplitudeChange: (amplitude: number) => void;

  constructor(onAmplitudeChange: (amplitude: number) => void) {
    this.onAmplitudeChange = onAmplitudeChange;
  }

  async initialize(): Promise<void> {
    try {
      this.audioContext = new (window.AudioContext || (window as any).webkitAudioContext)();
      this.analyser = this.audioContext.createAnalyser();
      this.analyser.fftSize = 256;
      this.analyser.smoothingTimeConstant = 0.8;
      
      const bufferLength = this.analyser.frequencyBinCount;
      this.dataArray = new Uint8Array(bufferLength);
    } catch (error) {
      console.error('Failed to initialize audio meter:', error);
      throw error;
    }
  }

  connectToAudioElement(audioElement: HTMLAudioElement): void {
    if (!this.audioContext || !this.analyser) {
      throw new Error('AudioMeter not initialized');
    }

    const source = this.audioContext.createMediaElementSource(audioElement);
    source.connect(this.analyser);
    this.analyser.connect(this.audioContext.destination);
  }

  startMonitoring(): void {
    if (!this.analyser || !this.dataArray) {
      throw new Error('AudioMeter not initialized');
    }

    const monitor = () => {
      this.analyser!.getByteFrequencyData(this.dataArray!);
      
      // 周波数データから振幅を計算（0.0-1.0）
      let sum = 0;
      for (let i = 0; i < this.dataArray!.length; i++) {
        sum += this.dataArray![i];
      }
      const amplitude = sum / (this.dataArray!.length * 255);
      
      this.onAmplitudeChange(amplitude);
      
      this.animationId = requestAnimationFrame(monitor);
    };

    monitor();
  }

  stopMonitoring(): void {
    if (this.animationId) {
      cancelAnimationFrame(this.animationId);
      this.animationId = null;
    }
  }

  dispose(): void {
    this.stopMonitoring();
    if (this.audioContext && this.audioContext.state !== 'closed') {
      this.audioContext.close();
    }
    this.audioContext = null;
    this.analyser = null;
    this.dataArray = null;
  }
}

// 音声合成の振幅を監視するためのヘルパー関数
export function createSpeechAmplitudeMonitor(
  onAmplitudeChange: (amplitude: number) => void
): AudioMeter {
  return new AudioMeter(onAmplitudeChange);
}
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  resolve: {
    dedupe: ['pixi.js']
  },
  server: {
    port: 3000,
    host: true, // 外部アクセスを許可
    cors: true,
  },
  build: {
    target: 'es2015',
    rollupOptions: {
      output: {
        manualChunks: {
          'pixi': ['pixi.js'],
        },
      },
    },
  },
  assetsInclude: ['**/*.moc3', '**/*.model3.json', '**/*.cdi3.json', '**/*.physics3.json', '**/*.motionsync3.json', '**/*.png'],
  optimizeDeps: {
    include: ['pixi.js'],
  },
})
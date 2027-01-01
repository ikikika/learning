import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'
import { VitePWA } from 'vite-plugin-pwa'

export default defineConfig({
  worker: { format: 'es' },
  plugins: [
    react(),
    VitePWA({
      includeAssets: ['favicon.svg'],
      manifest: {
        name: 'Voice Scribe',
        short_name: 'Scribe',
        description: 'Offline speech-to-text with an online AI assistant',
        theme_color: '#4f46e5',
        background_color: '#121419',
        display: 'standalone',
        icons: [{ src: 'favicon.svg', sizes: 'any', type: 'image/svg+xml', purpose: 'any' }],
      },
      workbox: {
        globPatterns: ['**/*.{js,mjs,css,html,svg,wasm}'],
        // The ONNX runtime is about 29 MB and must be precached for offline transcription.
        maximumFileSizeToCacheInBytes: 40 * 1024 * 1024,
      },
    }),
  ],
})

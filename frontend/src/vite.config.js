import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    host: '0.0.0.0',
    port: 5173,
    strictPort: false,
    allowedHosts: [
      'localhost',
      '127.0.0.1',
      'unblended-wispy-glorify.ngrok-free.dev',
      '.ngrok-free.dev',
      '.loca.lt',
      'unblended-wispy-glorify.ngrok-free.dev'
    ]
  }
})
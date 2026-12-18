/* global process */
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'
import tailwindcss from '@tailwindcss/vite'

const BACKEND_TARGET = process.env.VITE_PROXY_TARGET || 'http://127.0.0.1:8000'
// Extra host names Vite may answer to (comma-separated, a leading dot allows subdomains).
// Vite rejects any other Host header; GitHub Codespaces forwards the dev server as
// https://<codespace>-5173.app.github.dev, so the dev container sets '.app.github.dev'.
const EXTRA_ALLOWED_HOSTS = (process.env.VITE_ALLOWED_HOSTS || '')
  .split(',')
  .map((host) => host.trim())
  .filter(Boolean)

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    // Google Sign-In only accepts the origins registered in Google Cloud
    // (http://localhost:5173). Never drift to another port: fail instead.
    // 'localhost' unless VITE_DEV_HOST says otherwise (the Codespaces dev container
    // sets 127.0.0.1, the address its port forwarding connects to).
    host: process.env.VITE_DEV_HOST || 'localhost',
    allowedHosts: EXTRA_ALLOWED_HOSTS.length > 0 ? EXTRA_ALLOWED_HOSTS : undefined,
    port: 5173,
    strictPort: true,
    // The Python backend and virtualenvs live in this repo; do not watch them.
    watch: {
      ignored: ['**/backend/**', '**/backend_env/**', '**/dist/**'],
    },
    // One Django backend for every proxied path. Override to point the dev
    // server at another backend, e.g. a test instance (scripts/dev.sh sets it).
    // Vite answers 502 when nothing listens there: start it with scripts/dev.sh.
    proxy: {
      '/api': { target: BACKEND_TARGET, changeOrigin: true },
      // Django's /health/, /health/live/, /health/ready/: lets scripts and
      // developers check the backend through this dev server too.
      '/health': { target: BACKEND_TARGET, changeOrigin: true },
    },
  },
})

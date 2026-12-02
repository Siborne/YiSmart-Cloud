import { defineConfig, loadEnv } from 'vite'
import uni from '@dcloudio/vite-plugin-uni'
import path from 'path'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd())
  return {
    plugins: [uni()],
    server: {
      host: '127.0.0.1',
      port: 5181,
      strictPort: true
    },
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src')
      }
    },
    define: {
      __API_BASE__: JSON.stringify(env.VITE_API_BASE || 'http://127.0.0.1:8080')
    }
  }
})

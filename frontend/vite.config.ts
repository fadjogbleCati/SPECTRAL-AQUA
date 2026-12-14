import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// Dev server proxies API + SignalR to the C# water gateway on :5081.
// Ports differ from the irrigation demo (5080/5173) so both can run side by side.
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    port: 5174,
    strictPort: true,
    // drill-down panel bundles the real PLC source from ../plc-matlab (see src/source.ts)
    fs: { allow: ['..'] },
    proxy: {
      '/api': 'http://localhost:5081',
      '/hubs': { target: 'http://localhost:5081', ws: true },
    },
  },
  build: { outDir: '../backend/WaterGateway/wwwroot', emptyOutDir: true },
})

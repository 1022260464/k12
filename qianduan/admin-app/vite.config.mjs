import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    proxy: {
      "/api": {
        target: "http://localhost:8080",
        changeOrigin: true,
      },
      "/assets/experience": {
        target: "http://127.0.0.1:5173",
        changeOrigin: true,
      },
    },
  },
});

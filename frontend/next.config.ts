/**
 * Run `build` or `dev` with `SKIP_ENV_VALIDATION` to skip env validation.
 * Useful especially for Docker builds.
 */
import "./src/env.js";
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  reactCompiler: true,
  /**
   * Polling é necessário no Docker (Windows/macOS): bind mounts não disparam
   * eventos inotify, então o watcher nativo do Turbopack/Webpack não vê mudanças.
   */
  watchOptions: {
    pollIntervalMs: 1000,
  },
  webpack: (config, { dev }) => {
    if (dev) {
      config.watchOptions = {
        poll: 1000,
        aggregateTimeout: 300,
      };
    }
    return config;
  },
};

export default nextConfig;

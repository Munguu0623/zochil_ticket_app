import { defineConfig } from 'vitest/config'

export default defineConfig({
  test: {
    environment:   'node',
    testTimeout:   15_000,
    globalSetup:   './src/test/global-setup.ts',
    env: { NODE_ENV: 'test' },
  },
})

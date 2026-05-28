import 'dotenv/config'
import { serve } from '@hono/node-server'
import app from './app.js'
import { logger } from './lib/logger.js'

const PORT = Number(process.env.PORT) || 3000

serve({ fetch: app.fetch, port: PORT }, (info) => {
  logger.info({ port: info.port }, `Zochil API running on port ${info.port}`)
  if (process.env.NODE_ENV !== 'production') {
    logger.info(`Swagger UI: http://localhost:${info.port}/docs`)
  }
})

export default app

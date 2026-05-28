import { OpenAPIHono } from '@hono/zod-openapi'
import { swaggerUI } from '@hono/swagger-ui'
import { cors } from 'hono/cors'
import { secureHeaders } from 'hono/secure-headers'
import { serveStatic } from '@hono/node-server/serve-static'
import authRouter    from './routes/auth.js'
import ticketsRouter  from './routes/tickets.js'
import eventsRouter   from './routes/events.js'
import meRouter       from './routes/me.js'
import profileRouter  from './routes/profile.js'
import { logger } from './lib/logger.js'

const app = new OpenAPIHono()

// ── Middleware ────────────────────────────────────────────────────────────────
app.use('*', async (c, next) => {
  const start = Date.now()
  await next()
  logger.info({
    method: c.req.method,
    path:   c.req.path,
    status: c.res.status,
    ms:     Date.now() - start,
  })
})

app.use('*', secureHeaders())
app.use('*', cors({
  origin:       process.env.ALLOWED_ORIGINS === '*' || !process.env.ALLOWED_ORIGINS
    ? '*'
    : process.env.ALLOWED_ORIGINS.split(','),
  allowHeaders: ['Content-Type', 'Authorization'],
}))

// ── Routes ────────────────────────────────────────────────────────────────────
app.get('/health', (c) => c.json({ status: 'ok', time: new Date().toISOString() }))
app.route('/', authRouter)
app.route('/', ticketsRouter)
app.route('/', eventsRouter)
app.route('/', meRouter)
app.route('/', profileRouter)

// ── OpenAPI ───────────────────────────────────────────────────────────────────
;(app as any).openAPIRegistry.registerComponent('securitySchemes', 'bearerAuth', {
  type: 'http', scheme: 'bearer', bearerFormat: 'JWT',
})
app.doc('/openapi.json', {
  openapi: '3.0.0',
  info: { title: 'Zochil Inspector API', version: '1.0.0', description: 'Mobile ticket verification backend' },
})
if (process.env.NODE_ENV !== 'production') {
  app.get('/docs', swaggerUI({ url: '/openapi.json' }))
}

// ── Static web frontend ───────────────────────────────────────────────────────
app.use('/assets/*', serveStatic({ root: './public' }))
app.use('/canvaskit/*', serveStatic({ root: './public' }))
app.use('/icons/*', serveStatic({ root: './public' }))
app.use('*.js', serveStatic({ root: './public' }))
app.use('*.css', serveStatic({ root: './public' }))
app.use('*.png', serveStatic({ root: './public' }))
app.use('*.ico', serveStatic({ root: './public' }))
app.use('*.json', serveStatic({ root: './public' }))
app.use('*.wasm', serveStatic({ root: './public' }))
app.get('/', serveStatic({ root: './public', path: 'index.html' }))
// SPA fallback — serve index.html for any non-API route
app.get('*', async (c, next) => {
  const path = c.req.path
  // Let API-like paths 404 normally
  if (path.startsWith('/auth') || path.startsWith('/tickets') ||
      path.startsWith('/events') || path.startsWith('/me') ||
      path.startsWith('/profile') || path.startsWith('/health') ||
      path.startsWith('/openapi') || path.startsWith('/docs')) {
    return next()
  }
  return serveStatic({ root: './public', path: 'index.html' })(c, next)
})

// ── Error handling ────────────────────────────────────────────────────────────
app.onError((err, c) => {
  logger.error({ err: err.message, stack: err.stack }, 'Unhandled error')
  return c.json({ error: 'Internal server error' }, 500)
})
app.notFound((c) => c.json({ error: 'Route not found' }, 404))

export default app

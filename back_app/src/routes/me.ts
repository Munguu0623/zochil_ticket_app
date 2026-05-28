import { createRoute, OpenAPIHono } from '@hono/zod-openapi'
import { and, eq, gte } from 'drizzle-orm'
import { z } from 'zod'
import { db } from '../db/db.js'
import { inspectors, scanLogs } from '../db/schema.js'
import { authMiddleware } from '../middleware/auth.js'

const router = new OpenAPIHono<{ Variables: { inspector: { sub: string; email: string; name: string } } }>()
router.use('/auth/me', authMiddleware)

const MeResponse = z.object({
  id:    z.string().uuid(),
  name:  z.string(),
  email: z.string().email(),
  gate:  z.string(),
  stats: z.object({
    todayScans:  z.number().int().nonnegative(),
    validToday:  z.number().int().nonnegative(),
    successRate: z.number().int().min(0).max(100),
  }),
})

const ErrorResponse = z.object({ error: z.string() })

const meRoute = createRoute({
  method:   'get',
  path:     '/auth/me',
  tags:     ['Auth'],
  summary:  "Current inspector profile with today's stats",
  security: [{ bearerAuth: [] }],
  responses: {
    200: { content: { 'application/json': { schema: MeResponse } }, description: 'Profile' },
    401: { content: { 'application/json': { schema: ErrorResponse } }, description: 'Unauthorized' },
    404: { content: { 'application/json': { schema: ErrorResponse } }, description: 'Not found' },
  },
})

router.openapi(meRoute, async (c) => {
  const { sub } = c.get('inspector')

  const [inspector] = await db
    .select({ id: inspectors.id, name: inspectors.name, email: inspectors.email, gate: inspectors.gate })
    .from(inspectors)
    .where(eq(inspectors.id, sub))
    .limit(1)

  if (!inspector) return c.json({ error: 'Inspector not found' }, 404)

  const todayStart = new Date()
  todayStart.setHours(0, 0, 0, 0)

  const scansToday = await db
    .select({ result: scanLogs.result })
    .from(scanLogs)
    .where(and(eq(scanLogs.inspectorId, sub), gte(scanLogs.scannedAt, todayStart)))

  const todayScans  = scansToday.length
  const validToday  = scansToday.filter(s => s.result === 'valid').length
  const successRate = todayScans > 0 ? Math.round((validToday / todayScans) * 100) : 0

  return c.json({
    id:    inspector.id,
    name:  inspector.name,
    email: inspector.email,
    gate:  inspector.gate,
    stats: { todayScans, validToday, successRate },
  }, 200)
})

export default router

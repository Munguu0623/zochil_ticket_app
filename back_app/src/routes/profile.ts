import { createRoute, OpenAPIHono } from '@hono/zod-openapi'
import { and, eq, gte } from 'drizzle-orm'
import { z } from 'zod'
import { db } from '../db/db.js'
import { inspectors, scanLogs } from '../db/schema.js'
import { authMiddleware, type JwtPayload } from '../middleware/auth.js'

const router = new OpenAPIHono<{ Variables: { inspector: JwtPayload } }>()
router.use('/profile', authMiddleware)

const ProfileResponse = z.object({
  id:     z.string().uuid(),
  name:   z.string(),
  email:  z.string().email(),
  gate:   z.string(),
  role:   z.string(),
  status: z.string(),
  stats:  z.object({
    todayScans:   z.number().int().nonnegative(),
    validToday:   z.number().int().nonnegative(),
    usedToday:    z.number().int().nonnegative(),
    invalidToday: z.number().int().nonnegative(),
    successRate:  z.number().int().min(0).max(100),
  }),
  settings: z.object({
    language:       z.string(),
    theme:          z.string(),
    hapticsEnabled: z.boolean(),
    apiEnvironment: z.string(),
  }),
})

const ErrorResponse = z.object({ error: z.string() })

const profileRoute = createRoute({
  method:   'get',
  path:     '/profile',
  tags:     ['Profile'],
  summary:  'Current inspector profile, settings, and scan stats',
  security: [{ bearerAuth: [] }],
  responses: {
    200: { content: { 'application/json': { schema: ProfileResponse } }, description: 'Profile overview' },
    401: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Unauthorized' },
    404: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Not found' },
  },
})

router.openapi(profileRoute, async (c) => {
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

  const todayScans   = scansToday.length
  const validToday   = scansToday.filter((s) => s.result === 'valid').length
  const usedToday    = scansToday.filter((s) => s.result === 'used').length
  const invalidToday = scansToday.filter((s) => s.result !== 'valid' && s.result !== 'used').length
  const successRate  = todayScans > 0 ? Math.round((validToday / todayScans) * 100) : 0

  return c.json({
    ...inspector,
    role:   'Тасалбар шалгагч',
    status: 'active',
    stats:  { todayScans, validToday, usedToday, invalidToday, successRate },
    settings: {
      language:       'Монгол',
      theme:          'Авто',
      hapticsEnabled: true,
      apiEnvironment: process.env.NODE_ENV === 'production' ? 'Production' : 'Local',
    },
  }, 200)
})

export default router

import { createRoute, OpenAPIHono } from '@hono/zod-openapi'
import { and, count, desc, eq, gte } from 'drizzle-orm'
import { z } from 'zod'
import { db } from '../db/db.js'
import { events, scanLogs, tickets } from '../db/schema.js'
import { authMiddleware } from '../middleware/auth.js'
import { logger } from '../lib/logger.js'

const router = new OpenAPIHono<{ Variables: { inspector: { sub: string; email: string; name: string } } }>()
router.use('/events', authMiddleware)

const EventItem = z.object({
  id:           z.string().uuid(),
  name:         z.string(),
  venue:        z.string(),
  startsAt:     z.string().datetime(),
  capacity:     z.number().int().nonnegative(),
  soldCount:    z.number().int().nonnegative(),
  scannedToday: z.number().int().nonnegative(),
  validToday:   z.number().int().nonnegative(),
  usedToday:    z.number().int().nonnegative(),
  invalidToday: z.number().int().nonnegative(),
})

const EventsResponse = z.object({ events: z.array(EventItem) })
const ErrorResponse  = z.object({ error: z.string() })

const listRoute = createRoute({
  method:   'get',
  path:     '/events',
  tags:     ['Events'],
  summary:  "List events with today's scan counts",
  security: [{ bearerAuth: [] }],
  responses: {
    200: { content: { 'application/json': { schema: EventsResponse } }, description: 'Events with stats' },
    401: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Unauthorized' },
  },
})

router.openapi(listRoute, async (c) => {
  const todayStart = new Date()
  todayStart.setHours(0, 0, 0, 0)

  const eventRows = await db
    .select({ id: events.id, name: events.name, venue: events.venue, startsAt: events.startsAt, capacity: events.capacity })
    .from(events)
    .orderBy(desc(events.startsAt))

  const result = await Promise.all(
    eventRows.map(async (ev) => {
      const [{ soldCount }] = await db
        .select({ soldCount: count() })
        .from(tickets)
        .where(eq(tickets.eventId, ev.id))

      const scansToday = await db
        .select({ result: scanLogs.result })
        .from(scanLogs)
        .innerJoin(tickets, eq(scanLogs.ticketId, tickets.id))
        .where(and(eq(tickets.eventId, ev.id), gte(scanLogs.scannedAt, todayStart)))

      const validToday   = scansToday.filter(r => r.result === 'valid').length
      const usedToday    = scansToday.filter(r => r.result === 'used').length
      const invalidToday = scansToday.filter(r => r.result !== 'valid' && r.result !== 'used').length

      return {
        id:           ev.id,
        name:         ev.name,
        venue:        ev.venue,
        startsAt:     ev.startsAt.toISOString(),
        capacity:     ev.capacity,
        soldCount,
        scannedToday: validToday + usedToday + invalidToday,
        validToday,
        usedToday,
        invalidToday,
      }
    }),
  )

  logger.info({ count: result.length }, 'events: listed')
  return c.json({ events: result }, 200)
})

export default router

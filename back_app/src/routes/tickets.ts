import { createRoute, OpenAPIHono } from '@hono/zod-openapi'
import { eq, desc } from 'drizzle-orm'
import { z } from 'zod'
import { db } from '../db/db.js'
import { tickets, events, inspectors, scanLogs } from '../db/schema.js'
import type { Ticket, Event, Inspector } from '../db/schema.js'
import { authMiddleware } from '../middleware/auth.js'
import { verifyRateLimit } from '../middleware/rateLimit.js'
import { logger } from '../lib/logger.js'

const router = new OpenAPIHono<{ Variables: { inspector: { sub: string; email: string; name: string } } }>()

router.use('/tickets/verify', authMiddleware)
router.use('/tickets/history', authMiddleware)

// ── Shared sub-schemas ────────────────────────────────────────────────────────

const TicketDetail = z.object({
  code:       z.string(),
  holderName: z.string(),
  seat:       z.string().nullable(),
  eventName:  z.string(),
})

const ErrorResponse = z.object({ error: z.string() })

// ── POST /tickets/verify ──────────────────────────────────────────────────────

const VerifyBody = z.object({
  code:      z.string().min(1).max(64).trim(),
  eventId:   z.string().uuid().optional(),
  scannedAt: z.string().datetime().optional(), // ISO timestamp of the actual offline scan
})

const VerifyResponse = z.discriminatedUnion('status', [
  z.object({ status: z.literal('valid'),   ticket: TicketDetail.extend({ scannedAt: z.string() }) }),
  z.object({ status: z.literal('used'),    ticket: TicketDetail, firstScannedAt: z.string().nullable(), firstScannedBy: z.string() }),
  z.object({ status: z.literal('invalid'), reason: z.string() }),
  z.object({ status: z.literal('expired'), reason: z.string() }),
])

const verifyRoute = createRoute({
  method:  'post',
  path:    '/tickets/verify',
  tags:    ['Tickets'],
  summary: 'Verify a ticket by QR code — idempotent',
  security: [{ bearerAuth: [] }],
  request: { body: { content: { 'application/json': { schema: VerifyBody } } } },
  responses: {
    200: { content: { 'application/json': { schema: VerifyResponse } }, description: 'Verification result' },
    401: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Unauthorized' },
    429: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Too many requests' },
  },
})

router.use('/tickets/verify', verifyRateLimit)

router.openapi(verifyRoute, async (c) => {
  const { code, eventId, scannedAt } = c.req.valid('json')
  const inspector = c.get('inspector')
  const scanTime = scannedAt ? new Date(scannedAt) : undefined

  const result = await db.transaction(async (tx) => {
    const now = new Date()

    // Lock the ticket row to prevent concurrent double-scans
    const [ticket] = await tx
      .select()
      .from(tickets)
      .where(eq(tickets.code, code))
      .for('update')
      .limit(1)

    if (!ticket) {
      await insertLog(tx, null, code, inspector.sub, 'invalid', scanTime)
      logger.info({ code, inspectorId: inspector.sub }, 'verify: not found')
      return { status: 'invalid' as const, reason: 'unknown_code' }
    }

    if (eventId && ticket.eventId !== eventId) {
      await insertLog(tx, ticket.id, code, inspector.sub, 'invalid', scanTime)
      logger.info({ code, ticketId: ticket.id, eventId, inspectorId: inspector.sub }, 'verify: wrong event')
      return { status: 'invalid' as const, reason: 'wrong_event' }
    }

    const [event] = await tx
      .select()
      .from(events)
      .where(eq(events.id, ticket.eventId))
      .limit(1)

    if (ticket.status === 'expired' || ticket.expiresAt <= now) {
      if (ticket.status !== 'expired') {
        await tx
          .update(tickets)
          .set({ status: 'expired' })
          .where(eq(tickets.id, ticket.id))
      }
      await insertLog(tx, ticket.id, code, inspector.sub, 'expired', scanTime)
      logger.info({ code, ticketId: ticket.id, inspectorId: inspector.sub }, 'verify: expired')
      return { status: 'expired' as const, reason: 'expired' }
    }

    if (ticket.status === 'invalid') {
      await insertLog(tx, ticket.id, code, inspector.sub, 'invalid', scanTime)
      logger.info({ code, ticketId: ticket.id, inspectorId: inspector.sub }, 'verify: invalid ticket')
      return { status: 'invalid' as const, reason: 'invalid_ticket' }
    }

    if (ticket.status === 'used') {
      const firstScannedByName = await resolveInspectorName(tx, ticket.firstScannedBy)
      await insertLog(tx, ticket.id, code, inspector.sub, 'used', scanTime)
      logger.info({ code, ticketId: ticket.id, inspectorId: inspector.sub }, 'verify: already used')
      return {
        status:         'used' as const,
        ticket:         ticketDetail(ticket, event),
        firstScannedAt: ticket.firstScannedAt?.toISOString() ?? null,
        firstScannedBy: firstScannedByName,
      }
    }

    // First-time valid scan — atomically mark as used
    await tx
      .update(tickets)
      .set({ status: 'used', firstScannedAt: now, firstScannedBy: inspector.sub })
      .where(eq(tickets.id, ticket.id))

    await insertLog(tx, ticket.id, code, inspector.sub, 'valid', scanTime)
    logger.info({ code, ticketId: ticket.id, inspectorId: inspector.sub }, 'verify: valid')

    return {
      status: 'valid' as const,
      ticket: { ...ticketDetail(ticket, event), scannedAt: now.toISOString() },
    }
  })

  return c.json(result, 200)
})

// ── GET /tickets/history ──────────────────────────────────────────────────────

const HistoryResponse = z.object({
  scans: z.array(z.object({
    id:             z.string(),
    ticketCode:     z.string(),
    holderName:     z.string().nullable(),
    seat:           z.string().nullable(),
    result:         z.string(),
    scannedAt:      z.string(),
    firstScannedAt: z.string().nullable(),
    firstScannedBy: z.string().nullable(),
  })),
  total: z.number(),
})

const historyRoute = createRoute({
  method:  'get',
  path:    '/tickets/history',
  tags:    ['Tickets'],
  summary: 'Scan history for the authenticated inspector (last 200)',
  security: [{ bearerAuth: [] }],
  responses: {
    200: { content: { 'application/json': { schema: HistoryResponse } }, description: 'Scan history' },
    401: { content: { 'application/json': { schema: ErrorResponse } },   description: 'Unauthorized' },
  },
})

router.openapi(historyRoute, async (c) => {
  const inspector = c.get('inspector')

  const rows = await db
    .select({
      id:               scanLogs.id,
      ticketCode:       scanLogs.ticketCode,
      holderName:       tickets.holderName,
      seat:             tickets.seat,
      result:           scanLogs.result,
      scannedAt:        scanLogs.scannedAt,
      firstScannedAt:   tickets.firstScannedAt,
      firstScannedByName: inspectors.name,
    })
    .from(scanLogs)
    .leftJoin(tickets, eq(scanLogs.ticketId, tickets.id))
    .leftJoin(inspectors, eq(tickets.firstScannedBy, inspectors.id))
    .where(eq(scanLogs.inspectorId, inspector.sub))
    .orderBy(desc(scanLogs.scannedAt))
    .limit(200)

  return c.json({
    scans: rows.map((r) => ({
      id:             r.id,
      ticketCode:     r.ticketCode,
      holderName:     r.holderName ?? null,
      seat:           r.seat ?? null,
      result:         r.result,
      scannedAt:      r.scannedAt ? new Date(r.scannedAt).toISOString() : '',
      firstScannedAt: r.firstScannedAt?.toISOString() ?? null,
      firstScannedBy: r.firstScannedByName ?? null,
    })),
    total: rows.length,
  }, 200)
})

// ── Helpers ───────────────────────────────────────────────────────────────────

type Tx = Parameters<Parameters<(typeof db)['transaction']>[0]>[0]

async function insertLog(
  tx: Tx,
  ticketId: string | null,
  ticketCode: string,
  inspectorId: string,
  result: 'valid' | 'used' | 'invalid' | 'expired',
  scannedAt?: Date,
) {
  await tx.insert(scanLogs).values({
    ticketId, ticketCode, inspectorId, result,
    ...(scannedAt ? { scannedAt } : {}),
  })
}

async function resolveInspectorName(tx: Tx, inspectorId: string | null): Promise<string> {
  if (!inspectorId) return 'Unknown'
  const [row] = await tx
    .select({ name: inspectors.name })
    .from(inspectors)
    .where(eq(inspectors.id, inspectorId))
    .limit(1)
  return row?.name ?? 'Unknown'
}

function ticketDetail(ticket: Ticket, event: Event | undefined) {
  return {
    code:       ticket.code,
    holderName: ticket.holderName,
    seat:       ticket.seat ?? null,
    eventName:  event ? `${event.name} · ${event.venue}` : '',
  }
}

export default router

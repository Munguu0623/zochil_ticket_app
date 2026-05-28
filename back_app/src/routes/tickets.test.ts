/**
 * Integration tests for the ticket verification API.
 * Requires a running PostgreSQL instance (see .env.example).
 * A fresh seed is applied automatically via vitest globalSetup.
 */
import 'dotenv/config'
import { describe, it, expect, beforeAll } from 'vitest'
import { eq } from 'drizzle-orm'
import app from '../app.js'
import { db } from '../db/db.js'
import { events, tickets } from '../db/schema.js'

let token: string
let eventId: string

beforeAll(async () => {
  const res = await app.request('/auth/login', {
    method:  'POST',
    headers: { 'Content-Type': 'application/json' },
    body:    JSON.stringify({ email: 'bat.erdene@zochil.mn', password: 'Inspector123!' }),
  })
  expect(res.status).toBe(200)
  const data = await res.json() as { token: string }
  token = data.token

  const [event] = await db.select({ id: events.id }).from(events).limit(1)
  expect(event?.id).toBeTruthy()
  eventId = event.id
})

// ── helpers ───────────────────────────────────────────────────────────────────

const authHeaders = () => ({
  'Content-Type': 'application/json',
  Authorization: `Bearer ${token}`,
})

const verify = (code: string, body: Record<string, unknown> = {}) =>
  app.request('/tickets/verify', {
    method:  'POST',
    headers: authHeaders(),
    body:    JSON.stringify({ code, ...body }),
  })

// ── Auth ──────────────────────────────────────────────────────────────────────

describe('POST /auth/login', () => {
  it('returns token for valid credentials', async () => {
    const res  = await app.request('/auth/login', {
      method:  'POST',
      headers: { 'Content-Type': 'application/json' },
      body:    JSON.stringify({ email: 'bat.erdene@zochil.mn', password: 'Inspector123!' }),
    })
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(typeof body.token).toBe('string')
    expect(body.inspector.email).toBe('bat.erdene@zochil.mn')
  })

  it('returns 401 for wrong password', async () => {
    const res = await app.request('/auth/login', {
      method:  'POST',
      headers: { 'Content-Type': 'application/json' },
      body:    JSON.stringify({ email: 'bat.erdene@zochil.mn', password: 'wrong' }),
    })
    expect(res.status).toBe(401)
  })

  it('returns 401 for unknown email', async () => {
    const res = await app.request('/auth/login', {
      method:  'POST',
      headers: { 'Content-Type': 'application/json' },
      body:    JSON.stringify({ email: 'nobody@example.com', password: 'Inspector123!' }),
    })
    expect(res.status).toBe(401)
  })
})

// ── Verify ────────────────────────────────────────────────────────────────────

describe('POST /tickets/verify', () => {
  it('returns 401 with no token', async () => {
    const res = await app.request('/tickets/verify', {
      method:  'POST',
      headers: { 'Content-Type': 'application/json' },
      body:    JSON.stringify({ code: 'ZCL-A4-0012' }),
    })
    expect(res.status).toBe(401)
  })

  it('returns valid for a fresh ticket', async () => {
    const res  = await verify('ZCL-A4-0012')
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(body.status).toBe('valid')
    expect(body.ticket.holderName).toBeTruthy()
    expect(body.ticket.scannedAt).toBeTruthy()
  })

  it('is idempotent — returns used on re-scan of same ticket', async () => {
    // ZCL-A4-0012 was already scanned in the previous test
    const res  = await verify('ZCL-A4-0012')
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(body.status).toBe('used')
    expect(body.firstScannedBy).toBeTruthy()
  })

  it('returns used for a pre-seeded used ticket', async () => {
    const res  = await verify('ZCL-C12-0008')
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(body.status).toBe('used')
    expect(body.ticket.holderName).toBe('Сүхбаатар Очирхүү')
    expect(body.firstScannedBy).toBeTruthy()
  })

  it('returns expired for an expired ticket', async () => {
    const res  = await verify('ZCL-EXP-0001')
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(body.status).toBe('expired')
    expect(body.reason).toBeTruthy()
  })

  it('expires a ticket by expiresAt even if its stored status is still valid', async () => {
    await db.insert(tickets).values({
      code: 'ZCL-DYN-EXP',
      eventId,
      holderName: 'Dynamic Expiry',
      seat: 'Sec T - Row 1 - Seat 1',
      status: 'valid',
      expiresAt: new Date(Date.now() - 60_000),
    })

    const res = await verify('ZCL-DYN-EXP', { eventId })
    const body = await res.json() as any

    expect(res.status).toBe(200)
    expect(body.status).toBe('expired')
    expect(body.reason).toBe('expired')

    const [ticket] = await db
      .select({ status: tickets.status })
      .from(tickets)
      .where(eq(tickets.code, 'ZCL-DYN-EXP'))
      .limit(1)
    expect(ticket.status).toBe('expired')
  })

  it('rejects a valid ticket scanned for the wrong event', async () => {
    const res = await verify('ZCL-A2-0004', { eventId: '11111111-1111-4111-8111-111111111111' })
    const body = await res.json() as any

    expect(res.status).toBe(200)
    expect(body.status).toBe('invalid')
    expect(body.reason).toBe('wrong_event')
  })

  it('allows only one valid result for concurrent scans of the same ticket', async () => {
    const responses = await Promise.all(
      Array.from({ length: 5 }, () => verify('ZCL-B7-0022', { eventId })),
    )
    const bodies = await Promise.all(responses.map((res) => res.json() as Promise<any>))
    const statuses = bodies.map((body) => body.status)

    expect(statuses.filter((status) => status === 'valid')).toHaveLength(1)
    expect(statuses.filter((status) => status === 'used')).toHaveLength(4)
  })

  it('returns invalid for an unknown code', async () => {
    const res  = await verify('NOT-A-REAL-CODE-XYZ')
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(body.status).toBe('invalid')
    expect(body.reason).toBe('unknown_code')
  })

  it('returns invalid for an explicitly invalid ticket', async () => {
    const res  = await verify('ZCL-INV-0001')
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(body.status).toBe('invalid')
  })
})

// ── History ───────────────────────────────────────────────────────────────────

describe('GET /tickets/history', () => {
  it('returns the scan history for the authenticated inspector', async () => {
    const res  = await app.request('/tickets/history', { headers: authHeaders() })
    const body = await res.json() as any
    expect(res.status).toBe(200)
    expect(Array.isArray(body.scans)).toBe(true)
    expect(typeof body.total).toBe('number')
  })

  it('returns 401 without token', async () => {
    const res = await app.request('/tickets/history')
    expect(res.status).toBe(401)
  })
})

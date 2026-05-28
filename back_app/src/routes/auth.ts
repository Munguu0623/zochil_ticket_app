import { createRoute, OpenAPIHono } from '@hono/zod-openapi'
import bcrypt from 'bcrypt'
import jwt from 'jsonwebtoken'
import { eq } from 'drizzle-orm'
import { z } from 'zod'
import { db } from '../db/db.js'
import { inspectors } from '../db/schema.js'
import { authMiddleware, type JwtPayload } from '../middleware/auth.js'
import { loginRateLimit } from '../middleware/rateLimit.js'
import { logger } from '../lib/logger.js'

const router = new OpenAPIHono<{ Variables: { inspector: JwtPayload } }>()

// ── Schemas ──────────────────────────────────────────────────────────────────

const LoginBody = z.object({
  email:    z.string().email(),
  password: z.string().min(1),
})

const LoginResponse = z.object({
  token:     z.string(),
  expiresAt: z.string(),
  inspector: z.object({
    id:    z.string(),
    name:  z.string(),
    email: z.string(),
    gate:  z.string(),
  }),
})

const LogoutResponse = z.object({ success: z.boolean() })
const ErrorResponse = z.object({ error: z.string() })

// ── Route ────────────────────────────────────────────────────────────────────

const loginRoute = createRoute({
  method:  'post',
  path:    '/auth/login',
  tags:    ['Auth'],
  summary: 'Inspector login — returns JWT',
  request: { body: { content: { 'application/json': { schema: LoginBody } } } },
  responses: {
    200: { content: { 'application/json': { schema: LoginResponse } }, description: 'Login successful' },
    401: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Invalid credentials' },
    422: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Validation error' },
    429: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Too many requests' },
  },
})

const logoutRoute = createRoute({
  method:  'post',
  path:    '/auth/logout',
  tags:    ['Auth'],
  summary: 'Inspector logout',
  security: [{ bearerAuth: [] }],
  responses: {
    200: { content: { 'application/json': { schema: LogoutResponse } }, description: 'Logout successful' },
    401: { content: { 'application/json': { schema: ErrorResponse } },  description: 'Unauthorized' },
  },
})

router.use('/auth/login', loginRateLimit)
router.use('/auth/logout', authMiddleware)

router.openapi(loginRoute, async (c) => {
  const { email, password } = c.req.valid('json')

  const [inspector] = await db
    .select()
    .from(inspectors)
    .where(eq(inspectors.email, email.toLowerCase()))
    .limit(1)

  // Use the same error message for both "not found" and "wrong password"
  // to prevent email enumeration
  if (!inspector || !(await bcrypt.compare(password, inspector.passwordHash))) {
    logger.warn({ email }, 'Failed login attempt')
    return c.json({ error: 'Invalid credentials' }, 401)
  }

  const expiresIn = 8 * 60 * 60 // 8 hours
  const expiresAt = new Date(Date.now() + expiresIn * 1000).toISOString()

  const token = jwt.sign(
    { sub: inspector.id, email: inspector.email, name: inspector.name },
    process.env.JWT_SECRET!,
    { expiresIn },
  )

  logger.info({ inspectorId: inspector.id, gate: inspector.gate }, 'Inspector logged in')

  return c.json({
    token,
    expiresAt,
    inspector: {
      id:    inspector.id,
      name:  inspector.name,
      email: inspector.email,
      gate:  inspector.gate,
    },
  }, 200)
})

router.openapi(logoutRoute, async (c) => {
  const inspector = c.get('inspector')
  logger.info({ inspectorId: inspector.sub }, 'Inspector logged out')

  return c.json({ success: true }, 200)
})

export default router

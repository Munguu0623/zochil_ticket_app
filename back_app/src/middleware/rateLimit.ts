import { createMiddleware } from 'hono/factory'

interface RateLimitOptions {
  windowMs: number
  max: number
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  keyFn: (c: any) => string
}

function makeRateLimiter(opts: RateLimitOptions) {
  const store = new Map<string, { count: number; resetAt: number }>()

  return createMiddleware(async (c, next) => {
    const key = opts.keyFn(c)
    const now = Date.now()
    const entry = store.get(key)

    if (!entry || now > entry.resetAt) {
      store.set(key, { count: 1, resetAt: now + opts.windowMs })
      return next()
    }

    if (entry.count >= opts.max) {
      return c.json({ error: 'Too many requests' }, 429)
    }

    entry.count++
    return next()
  })
}

export const loginRateLimit = makeRateLimiter({
  windowMs: 10 * 60 * 1000,
  max: 10,
  keyFn: (c) => c.req.header('x-forwarded-for') ?? 'local',
})

export const verifyRateLimit = makeRateLimiter({
  windowMs: 60 * 1000,
  max: 120,
  keyFn: (c) => c.get('inspector')?.sub ?? 'anon',
})

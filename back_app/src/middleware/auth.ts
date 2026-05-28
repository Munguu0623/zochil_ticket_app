import { createMiddleware } from 'hono/factory'
import jwt from 'jsonwebtoken'

export interface JwtPayload {
  sub: string
  email: string
  name: string
}

export const authMiddleware = createMiddleware<{
  Variables: { inspector: JwtPayload }
}>(async (c, next) => {
  const header = c.req.header('Authorization')
  if (!header?.startsWith('Bearer ')) {
    return c.json({ error: 'Unauthorized' }, 401)
  }

  const token = header.slice(7)
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET!) as JwtPayload
    c.set('inspector', payload)
    await next()
  } catch {
    return c.json({ error: 'Invalid or expired token' }, 401)
  }
})

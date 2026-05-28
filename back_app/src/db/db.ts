import { drizzle } from 'drizzle-orm/postgres-js'
import sql from './client.js'
import * as schema from './schema.js'

export const db = drizzle(sql, { schema })

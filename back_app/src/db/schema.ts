import { pgTable, uuid, text, integer, timestamp } from 'drizzle-orm/pg-core'
import { relations } from 'drizzle-orm'

export const inspectors = pgTable('inspectors', {
  id:           uuid('id').primaryKey().defaultRandom(),
  email:        text('email').notNull().unique(),
  passwordHash: text('password_hash').notNull(),
  name:         text('name').notNull(),
  gate:         text('gate').notNull().default('Main Gate'),
  createdAt:    timestamp('created_at', { withTimezone: true }).defaultNow(),
})

export const events = pgTable('events', {
  id:       uuid('id').primaryKey().defaultRandom(),
  name:     text('name').notNull(),
  venue:    text('venue').notNull(),
  startsAt: timestamp('starts_at', { withTimezone: true }).notNull(),
  capacity: integer('capacity').notNull(),
})

export const tickets = pgTable('tickets', {
  id:             uuid('id').primaryKey().defaultRandom(),
  code:           text('code').notNull().unique(),
  eventId:        uuid('event_id').notNull().references(() => events.id),
  holderName:     text('holder_name').notNull(),
  seat:           text('seat'),
  status:         text('status').notNull().default('valid'),
  firstScannedAt: timestamp('first_scanned_at', { withTimezone: true }),
  firstScannedBy: uuid('first_scanned_by').references(() => inspectors.id),
  expiresAt:      timestamp('expires_at', { withTimezone: true }).notNull(),
})

export const scanLogs = pgTable('scan_logs', {
  id:          uuid('id').primaryKey().defaultRandom(),
  ticketId:    uuid('ticket_id').references(() => tickets.id),
  ticketCode:  text('ticket_code').notNull(),
  inspectorId: uuid('inspector_id').notNull().references(() => inspectors.id),
  scannedAt:   timestamp('scanned_at', { withTimezone: true }).defaultNow(),
  result:      text('result').notNull(),
})

export const ticketRelations = relations(tickets, ({ one }) => ({
  event:          one(events,     { fields: [tickets.eventId],       references: [events.id] }),
  firstInspector: one(inspectors, { fields: [tickets.firstScannedBy], references: [inspectors.id] }),
}))

export const scanLogRelations = relations(scanLogs, ({ one }) => ({
  ticket:    one(tickets,    { fields: [scanLogs.ticketId],    references: [tickets.id] }),
  inspector: one(inspectors, { fields: [scanLogs.inspectorId], references: [inspectors.id] }),
}))

export type Inspector = typeof inspectors.$inferSelect
export type Event     = typeof events.$inferSelect
export type Ticket    = typeof tickets.$inferSelect
export type ScanLog   = typeof scanLogs.$inferSelect

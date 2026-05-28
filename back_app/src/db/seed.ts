import 'dotenv/config'
import bcrypt from 'bcrypt'
import { readFileSync } from 'fs'
import { fileURLToPath } from 'url'
import { dirname, join } from 'path'
import sql from './client.js'
import { db } from './db.js'
import * as schema from './schema.js'

const __dirname = dirname(fileURLToPath(import.meta.url))

async function seed() {
  // Apply schema (idempotent — uses CREATE TABLE IF NOT EXISTS)
  const ddl = readFileSync(join(__dirname, 'schema.sql'), 'utf-8')
  await sql.unsafe(ddl)
  console.log('✓ Schema applied')

  // Wipe existing rows in dependency order
  await db.delete(schema.scanLogs)
  await db.delete(schema.tickets)
  await db.delete(schema.events)
  await db.delete(schema.inspectors)

  // ── Inspectors ──────────────────────────────────────────────────────────────
  const [hash1, hash2] = await Promise.all([
    bcrypt.hash('Inspector123!', 12),
    bcrypt.hash('Inspector456!', 12),
  ])

  const [inspector1, inspector2] = await db
    .insert(schema.inspectors)
    .values([
      { email: 'bat.erdene@zochil.mn', passwordHash: hash1, name: 'Бат-Эрдэнэ Б.',  gate: 'West Gate'  },
      { email: 'enkhjargal@zochil.mn', passwordHash: hash2, name: 'Энхжаргал Д.',    gate: 'South Gate' },
    ])
    .returning()

  console.log('✓ Inspectors seeded')

  // ── Events ───────────────────────────────────────────────────────────────────
  const now = Date.now()

  const [eventHU, eventPT] = await db
    .insert(schema.events)
    .values([
      {
        name:     'The HU · Rumble of Thunder Live',
        venue:    'Steppe Arena, Улаанбаатар',
        startsAt: new Date(now + 2 * 60 * 60 * 1000),   // 2 цагийн дараа
        capacity: 9000,
      },
      {
        name:     'Playtime Live',
        venue:    'Playtime Field, Nalaikh',
        startsAt: new Date(now + 26 * 60 * 60 * 1000),  // маргааш орой
        capacity: 2000,
      },
    ])
    .returning()

  console.log('✓ Events seeded (2)')

  const exp24h  = new Date(now + 24 * 60 * 60 * 1000)   // 24 цагийн дараа дуусна
  const expPast = new Date(now -  1 * 60 * 60 * 1000)   // 1 цагийн өмнө дууссан
  const scan1hAgo = new Date(now - 60 * 60 * 1000)

  // ── The HU — тасалбарууд (10) ────────────────────────────────────────────────
  // Valid (5)
  const huValid = await db.insert(schema.tickets).values([
    { code: 'ZCL-A4-0012',  eventId: eventHU.id, holderName: 'Тэмүүлэн Цэрэндорж', seat: 'Sec A · Эгнээ 4 · Суудал 12',  status: 'valid', expiresAt: exp24h },
    { code: 'ZCL-B7-0022',  eventId: eventHU.id, holderName: 'Болор-Эрдэнэ Г.',    seat: 'Sec B · Эгнээ 7 · Суудал 22',  status: 'valid', expiresAt: exp24h },
    { code: 'ZCL-A2-0004',  eventId: eventHU.id, holderName: 'Анар Хатанбаатар',   seat: 'Sec A · Эгнээ 2 · Суудал 4',   status: 'valid', expiresAt: exp24h },
    { code: 'ZCL-D18-0033', eventId: eventHU.id, holderName: 'Эрдэнэ-Очир Ц.',    seat: 'Sec D · Эгнээ 18 · Суудал 33', status: 'valid', expiresAt: exp24h },
    { code: 'ZCL-VIP-0001', eventId: eventHU.id, holderName: 'Батболд Нарантуяа',  seat: 'VIP · Эгнээ 1 · Суудал 1',     status: 'valid', expiresAt: exp24h },
  ]).returning()

  // Used (3) — inspector1 нь 2-г, inspector2 нь 1-г сканнасан
  const huUsed = await db.insert(schema.tickets).values([
    {
      code: 'ZCL-C12-0008', eventId: eventHU.id, holderName: 'Сүхбаатар Очирхүү',
      seat: 'Sec C · Эгнээ 12 · Суудал 8', status: 'used', expiresAt: exp24h,
      firstScannedAt: scan1hAgo, firstScannedBy: inspector1.id,
    },
    {
      code: 'ZCL-B3-0019', eventId: eventHU.id, holderName: 'Мөнхбаяр Э.',
      seat: 'Sec B · Эгнээ 3 · Суудал 19', status: 'used', expiresAt: exp24h,
      firstScannedAt: scan1hAgo, firstScannedBy: inspector1.id,
    },
    {
      code: 'ZCL-A1-0007', eventId: eventHU.id, holderName: 'Уянга Дамдинсүрэн',
      seat: 'Sec A · Эгнээ 1 · Суудал 7', status: 'used', expiresAt: exp24h,
      firstScannedAt: new Date(now - 90 * 60 * 1000), firstScannedBy: inspector2.id,
    },
  ]).returning()

  // Expired (1)
  await db.insert(schema.tickets).values({
    code: 'ZCL-EXP-0001', eventId: eventHU.id, holderName: 'Хугацаа Дууссан',
    seat: 'Sec C · Эгнээ 5 · Суудал 10', status: 'expired', expiresAt: expPast,
  })

  // Invalid (1)
  await db.insert(schema.tickets).values({
    code: 'ZCL-INV-0001', eventId: eventHU.id, holderName: 'Хүчингүй Тасалбар',
    seat: null, status: 'invalid', expiresAt: exp24h,
  })

  // ── Playtime — тасалбарууд (7) ──────────────────────────────────────────────
  // Valid (3)
  await db.insert(schema.tickets).values([
    { code: 'PT-A1-001',  eventId: eventPT.id, holderName: 'Номинчимэг Батмөнх',  seat: 'Sec A · Эгнээ 1 · Суудал 1',  status: 'valid', expiresAt: exp24h },
    { code: 'PT-B3-005',  eventId: eventPT.id, holderName: 'Ганбаатар Тогтохсүрэн', seat: 'Sec B · Эгнээ 3 · Суудал 5', status: 'valid', expiresAt: exp24h },
    { code: 'PT-VIP-001', eventId: eventPT.id, holderName: 'Оюун-Эрдэнэ Дорж',    seat: 'VIP · Эгнээ 1 · Суудал 3',   status: 'valid', expiresAt: exp24h },
  ])

  // Used (2) — inspector1 болон inspector2 тус тус нэгийг сканнасан
  const ptUsed = await db.insert(schema.tickets).values([
    {
      code: 'PT-C3-008', eventId: eventPT.id, holderName: 'Мөнхцэцэг Энхбаяр',
      seat: 'Sec C · Эгнээ 3 · Суудал 8', status: 'used', expiresAt: exp24h,
      firstScannedAt: new Date(now - 30 * 60 * 1000), firstScannedBy: inspector1.id,
    },
    {
      code: 'PT-D4-012', eventId: eventPT.id, holderName: 'Баярсайхан Нямдорж',
      seat: 'Sec D · Эгнээ 4 · Суудал 12', status: 'used', expiresAt: exp24h,
      firstScannedAt: new Date(now - 45 * 60 * 1000), firstScannedBy: inspector2.id,
    },
  ]).returning()

  // Expired (1)
  await db.insert(schema.tickets).values({
    code: 'PT-EXP-001', eventId: eventPT.id, holderName: 'Хугацаа Дууссан',
    seat: 'Sec B · Эгнээ 2 · Суудал 6', status: 'expired', expiresAt: expPast,
  })

  // Invalid (1)
  await db.insert(schema.tickets).values({
    code: 'PT-INV-001', eventId: eventPT.id, holderName: 'Хүчингүй Тасалбар',
    seat: null, status: 'invalid', expiresAt: exp24h,
  })

  console.log('✓ Tickets seeded (17)')

  // ── Scan logs — history дэлгэц дээр харагдах дата ───────────────────────────
  // Inspector1 (bat.erdene / West Gate) — The HU event-ийн 2 тасалбар + Playtime 1
  await db.insert(schema.scanLogs).values([
    {
      ticketId: huUsed[0].id, ticketCode: huUsed[0].code,
      inspectorId: inspector1.id,
      scannedAt: scan1hAgo,
      result: 'valid',
    },
    {
      ticketId: huUsed[1].id, ticketCode: huUsed[1].code,
      inspectorId: inspector1.id,
      scannedAt: new Date(scan1hAgo.getTime() + 5 * 60 * 1000),
      result: 'valid',
    },
    {
      ticketId: ptUsed[0].id, ticketCode: ptUsed[0].code,
      inspectorId: inspector1.id,
      scannedAt: new Date(now - 30 * 60 * 1000),
      result: 'valid',
    },
  ])

  // Inspector2 (enkhjargal / South Gate) — The HU 1 + Playtime 1
  await db.insert(schema.scanLogs).values([
    {
      ticketId: huUsed[2].id, ticketCode: huUsed[2].code,
      inspectorId: inspector2.id,
      scannedAt: new Date(now - 90 * 60 * 1000),
      result: 'valid',
    },
    {
      ticketId: ptUsed[1].id, ticketCode: ptUsed[1].code,
      inspectorId: inspector2.id,
      scannedAt: new Date(now - 45 * 60 * 1000),
      result: 'valid',
    },
  ])

  console.log('✓ Scan logs seeded (5)')
  console.log()
  console.log('  Inspector accounts:')
  console.log('    bat.erdene@zochil.mn  / Inspector123!  (West Gate)')
  console.log('    enkhjargal@zochil.mn  / Inspector456!  (South Gate)')
  console.log()
  console.log('  Events:')
  console.log('    The HU · Rumble of Thunder Live — Steppe Arena')
  console.log('    Playtime Live — Blue Sky Convention Center')
  console.log()
  console.log('  The HU ticket codes:')
  console.log('    Valid:   ZCL-A4-0012  ZCL-B7-0022  ZCL-A2-0004  ZCL-D18-0033  ZCL-VIP-0001')
  console.log('    Used:    ZCL-C12-0008  ZCL-B3-0019  ZCL-A1-0007')
  console.log('    Expired: ZCL-EXP-0001')
  console.log('    Invalid: ZCL-INV-0001')
  console.log()
  console.log('  Playtime ticket codes:')
  console.log('    Valid:   PT-A1-001  PT-B3-005  PT-VIP-001')
  console.log('    Used:    PT-C3-008  PT-D4-012')
  console.log('    Expired: PT-EXP-001')
  console.log('    Invalid: PT-INV-001')

  await sql.end()
}

seed().catch((e) => { console.error(e); process.exit(1) })

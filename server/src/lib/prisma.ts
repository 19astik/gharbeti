import 'dotenv/config';
import fs from 'node:fs';
import path from 'node:path';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../generated/prisma/client';

const connectionString = process.env.DATABASE_URL;

if (!connectionString) {
  throw new Error('DATABASE_URL is missing');
}

const caPath = path.resolve(
  process.cwd(),
  'certs/supabase-ca.crt'
);

const caCertificate = fs.readFileSync(caPath, 'utf8');

const adapter = new PrismaPg({
  connectionString,
  ssl: {
    ca: caCertificate,
    rejectUnauthorized: true,
  },
});

export const prisma = new PrismaClient({ adapter });
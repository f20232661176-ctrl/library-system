// Shared database connection. Files starting with _ are not public URLs on Vercel.
import { createClient } from '@supabase/supabase-js';

let client;

export function db() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SECRET_KEY;
  if (!url || !key) {
    throw new Error('Missing SUPABASE_URL or SUPABASE_SECRET_KEY in Vercel environment variables');
  }
  client ??= createClient(url, key, { auth: { persistSession: false } });
  return client;
}

// Run a Supabase query and throw if it failed
export async function run(query) {
  const { data, error } = await query;
  if (error) throw error;
  return data;
}

// Wraps every API route: checks the method and turns errors into clean messages
export function route(method, handler) {
  return async (req, res) => {
    if (req.method !== method) {
      return res.status(405).json({ error: 'Method not allowed' });
    }
    try {
      res.status(200).json(await handler(req, res));
    } catch (err) {
      console.error(err);
      if (err.status) {
        return res.status(err.status).json({ error: err.message });
      }
      // 23505 = a UNIQUE rule was broken. The rule name is inside the message.
      if (err.code === '23505') {
        const text = String(err.message);
        if (text.includes('uq_one_open_loan')) return res.status(400).json({ error: 'This book is already on loan to this member' });
        if (text.includes('uq_active_book')) return res.status(409).json({ error: 'A book with this title and year is already in the catalog' });
        if (text.includes('uq_members_email')) return res.status(409).json({ error: 'That email is already registered' });
        return res.status(409).json({ error: 'That record already exists' });
      }
      // 23503 = a foreign key points to a row that does not exist
      if (err.code === '23503') {
        return res.status(400).json({ error: 'A linked record does not exist' });
      }
      // 23514 = a CHECK rule was broken
      if (err.code === '23514') {
        return res.status(400).json({ error: 'That value is not allowed by the database rules' });
      }
      // P0001 = our own "raise exception" messages from the database
      const status = err.code === 'P0001' ? 400 : 500;
      res.status(status).json({ error: err.message || 'Something went wrong' });
    }
  };
}

// Make sure a value from the browser is a positive whole number
export function positiveInt(value, name) {
  const n = Number(value);
  if (!Number.isInteger(n) || n < 1) {
    throw Object.assign(new Error(`Choose a valid ${name}`), { code: 'P0001' });
  }
  return n;
}

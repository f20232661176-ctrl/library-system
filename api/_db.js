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
      if (err.code === '23505') {
        if (err.constraint === 'uq_one_open_loan') {
          return res.status(400).json({ error: 'This member already has this book' });
        }
        return res.status(409).json({ error: 'That record already exists' });
      }
      if (err.code === '23503') {
        return res.status(400).json({ error: 'That book or staff member does not exist' });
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

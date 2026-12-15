import { db, run, route } from './_db.js';
import { requireAdmin } from './_auth.js';
import { reports } from './_reports.js';

// /api/reports        -> list of queries
// /api/reports?id=... -> rows of one query
export default route('GET', async (req) => {
  requireAdmin(req);
  const { id } = req.query;
  if (!id) return reports;
  if (!reports.some((r) => r.id === id)) {
    throw Object.assign(new Error('Unknown query'), { code: 'P0001' });
  }
  return run(db().from(id).select('*'));
});

import { db, run, route } from './_db.js';
import { requireAdmin } from './_auth.js';

export default route('GET', async (req) => {
  requireAdmin(req);
  const [stats, categories, overdue] = await Promise.all([
    run(db().from('v_stats').select('*').single()),
    run(db().from('v_category_counts').select('*')),
    run(db().from('v_loans').select('*').eq('status', 'Overdue').order('due_date')),
  ]);
  return { stats, categories, overdue };
});

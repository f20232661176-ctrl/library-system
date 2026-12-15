import { db, run, route } from './_db.js';
import { requireAdmin } from './_auth.js';

export default route('GET', async (req) => {
  requireAdmin(req);
  return run(db().from('v_loans').select('*').order('loan_date', { ascending: false }).order('loan_id', { ascending: false }));
});

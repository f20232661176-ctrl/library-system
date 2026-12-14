import { db, run, route } from './_db.js';

export default route('GET', async () => {
  return run(db().from('v_loans').select('*').order('loan_date', { ascending: false }).order('loan_id', { ascending: false }));
});

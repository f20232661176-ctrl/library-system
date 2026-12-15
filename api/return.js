import { db, run, route, positiveInt } from './_db.js';
import { requireAdmin } from './_auth.js';

export default route('POST', async (req) => {
  requireAdmin(req);
  const fine = await run(db().rpc('return_book', {
    p_loan_id: positiveInt((req.body || {}).loanId, 'loan'),
  }));
  return { fine };
});

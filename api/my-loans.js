import { db, run, route } from './_db.js';
import { requireMember } from './_auth.js';

export default route('GET', async (req) => {
  const { memberId } = requireMember(req);
  return run(db().from('v_loans').select('*').eq('member_id', memberId)
    .order('loan_date', { ascending: false }).order('loan_id', { ascending: false }));
});

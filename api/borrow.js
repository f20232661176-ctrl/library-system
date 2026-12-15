import { db, run, route, positiveInt } from './_db.js';
import { requireSession } from './_auth.js';

export default route('POST', async (req) => {
  const body = req.body || {};
  const session = requireSession(req);
  const memberId = session.role === 'member'
    ? session.memberId
    : positiveInt(body.memberId, 'member');
  const staff = await run(db().from('staff').select('staff_id').order('staff_id').limit(1).maybeSingle());
  if (!staff) throw Object.assign(new Error('The library has no staff account configured'), { code: 'P0001' });
  const loanId = await run(db().rpc('borrow_book', {
    p_book_id: positiveInt(body.bookId, 'book'),
    p_member_id: memberId,
    p_staff_id: session.role === 'admin' && body.staffId
      ? positiveInt(body.staffId, 'staff member')
      : staff.staff_id,
  }));
  return { loanId };
});

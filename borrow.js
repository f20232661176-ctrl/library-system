import { db, run, route, positiveInt } from './_db.js';

export default route('POST', async (req) => {
  const body = req.body || {};
  const loanId = await run(db().rpc('borrow_book', {
    p_book_id: positiveInt(body.bookId, 'book'),
    p_member_id: positiveInt(body.memberId, 'member'),
    p_staff_id: positiveInt(body.staffId, 'staff member'),
  }));
  return { loanId };
});

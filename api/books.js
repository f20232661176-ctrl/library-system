import { db, run, route } from './_db.js';

// Books plus the member and staff lists needed by the borrow form
export default route('GET', async () => {
  const [books, members, staff] = await Promise.all([
    run(db().from('v_books').select('*').order('title')),
    run(db().from('members').select('member_id, full_name').order('full_name')),
    run(db().from('staff').select('staff_id, full_name').order('staff_id')),
  ]);
  return { books, members, staff };
});

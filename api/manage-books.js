import { db, run, route, positiveInt } from './_db.js';
import { requireAdmin } from './_auth.js';

export default route('GET', async (req) => {
  requireAdmin(req);
  const [categories, authors, archived, members, staff] = await Promise.all([
    run(db().from('categories').select('name').order('name')),
    run(db().from('authors').select('name').order('name')),
    run(db().from('v_archived_books').select('*').order('title')),
    run(db().from('members').select('member_id, full_name, email').order('full_name')),
    run(db().from('staff').select('staff_id, full_name').order('staff_id')),
  ]);
  return {
    categories: categories.map((item) => item.name),
    authors: authors.map((item) => item.name),
    archived,
    members,
    staff,
  };
});

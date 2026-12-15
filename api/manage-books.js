import { db, run, route, positiveInt } from './_db.js';
import { requireAdmin } from './_auth.js';

export default route('GET', async (req) => {
  requireAdmin(req);
  const [categories, authors] = await Promise.all([
    run(db().from('categories').select('name').order('name')),
    run(db().from('authors').select('name').order('name')),
  ]);
  return { categories: categories.map((item) => item.name), authors: authors.map((item) => item.name) };
});

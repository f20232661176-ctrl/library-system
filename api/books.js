import { db, run, route } from './_db.js';

export default route('GET', async () => {
  const books = await run(db().from('v_books').select('*').order('title'));
  return { books };
});

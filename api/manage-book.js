import { route } from './_db.js';
import { requireAdmin } from './_auth.js';
import { deleteBook, saveBook } from './_manage-books.js';

export default route('POST', async (req) => {
  requireAdmin(req);
  const body = req.body || {};
  if (body.action === 'delete') return deleteBook(body);
  if (body.action === 'save') return saveBook(body);
  throw Object.assign(new Error('Choose a valid book action'), { code: 'P0001' });
});

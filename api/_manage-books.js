import { db, run, positiveInt } from './_db.js';

const text = (value, label, max = 120) => {
  if (typeof value !== 'string' || !value.trim() || value.trim().length > max) {
    throw Object.assign(new Error(`Enter a valid ${label}`), { code: 'P0001' });
  }
  return value.trim();
};

// One database function does all the steps, so a failed save changes nothing
export async function saveBook(body) {
  const title = text(body.title, 'title');
  const authors = text(body.authors, 'authors', 1000).split(',').map((name) => name.trim()).filter(Boolean);
  if (!authors.length || authors.some((name) => name.length > 120)) {
    throw Object.assign(new Error('Enter one or more authors, separated by commas'), { code: 'P0001' });
  }
  const category = String(body.category || '').trim();
  if (category.length > 120) {
    throw Object.assign(new Error('Enter a valid category'), { code: 'P0001' });
  }
  const year = positiveInt(body.publishedYear, 'publication year');
  if (year < 1400 || year > 2100) {
    throw Object.assign(new Error('Publication year must be between 1400 and 2100'), { code: 'P0001' });
  }
  const bookId = await run(db().rpc('save_book', {
    p_book_id: body.bookId ? positiveInt(body.bookId, 'book') : null,
    p_title: title,
    p_authors: authors,
    p_category: category,
    p_year: year,
    p_total: positiveInt(body.totalCopies, 'copy count'),
  }));
  return { bookId };
}

// "Delete" archives the book, so old loan records stay correct
export async function deleteBook(body) {
  const bookId = positiveInt(body.bookId, 'book');
  await run(db().rpc('archive_book', { p_book_id: bookId }));
  return { bookId };
}

export async function restoreBook(body) {
  const bookId = positiveInt(body.bookId, 'book');
  await run(db().rpc('restore_book', { p_book_id: bookId }));
  return { bookId };
}

import { db, run, positiveInt } from './_db.js';

const text = (value, label, max = 120) => {
  if (typeof value !== 'string' || !value.trim() || value.trim().length > max) {
    throw Object.assign(new Error(`Enter a valid ${label}`), { code: 'P0001' });
  }
  return value.trim();
};

async function categoryId(name) {
  let row = await run(db().from('categories').select('category_id').eq('name', name).maybeSingle());
  if (!row) row = await run(db().from('categories').insert({ name }).select('category_id').single());
  return row.category_id;
}

async function authorIds(value) {
  const names = [...new Set(value.split(',').map((name) => name.trim()).filter(Boolean))];
  if (!names.length || names.some((name) => name.length > 120)) {
    throw Object.assign(new Error('Enter one or more authors, separated by commas'), { code: 'P0001' });
  }
  const ids = [];
  for (const name of names) {
    let author = await run(db().from('authors').select('author_id').eq('name', name).maybeSingle());
    if (!author) author = await run(db().from('authors').insert({ name, country: 'Unknown' }).select('author_id').single());
    ids.push(author.author_id);
  }
  return ids;
}

export async function saveBook(body) {
  const title = text(body.title, 'title');
  const category = text(body.category, 'category');
  const authorNames = text(body.authors, 'authors', 1000);
  const year = positiveInt(body.publishedYear, 'publication year');
  if (year < 1400 || year > 2100) {
    throw Object.assign(new Error('Publication year must be between 1400 and 2100'), { code: 'P0001' });
  }
  const totalCopies = positiveInt(body.totalCopies, 'copy count');
  const authors = await authorIds(authorNames);
  const category_id = await categoryId(category);
  const bookId = body.bookId ? positiveInt(body.bookId, 'book') : null;
  let book;
  if (bookId) {
    await run(db().rpc('set_book_copy_count', { p_book_id: bookId, p_total_copies: totalCopies }));
    book = await run(db().from('books').update({
      title,
      published_year: year,
      category_id,
    }).eq('book_id', bookId).select('book_id').single());
    await run(db().from('book_authors').delete().eq('book_id', bookId));
  } else {
    book = await run(db().from('books').insert({
      title,
      published_year: year,
      category_id,
      total_copies: totalCopies,
      available_copies: totalCopies,
    }).select('book_id').single());
  }
  await run(db().from('book_authors').insert(authors.map((author_id) => ({ book_id: book.book_id, author_id }))));
  return { bookId: book.book_id };
}

export async function deleteBook(body) {
  const bookId = positiveInt(body.bookId, 'book');
  const loans = await run(db().from('loans').select('loan_id').eq('book_id', bookId).limit(1));
  if (loans.length) {
    throw Object.assign(new Error('Books with loan history cannot be deleted'), { status: 409 });
  }
  const deleted = await run(db().from('books').delete().eq('book_id', bookId).select('book_id').maybeSingle());
  if (!deleted) throw Object.assign(new Error('Book not found'), { status: 404 });
  return { bookId };
}

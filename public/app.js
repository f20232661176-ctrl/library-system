const view = document.getElementById('view');
const nav = document.getElementById('nav');
const colors = {
  Database: '#2b4acb', 'Computer Science': '#17795e', Programming: '#7b3fa0', Fiction: '#c23b32',
  Science: '#0e7490', History: '#a35a12', Poetry: '#a8326a', Uncategorised: '#5c6580',
};
let library = { books: [] };
let session = null;
let visit = 0;
let myBooks = new Set(); // ids of books the signed-in member has on loan
let accountMode = 'member-login';

const esc = (value) => String(value ?? '').replace(/[&<>"']/g, (c) => ({
  '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
}[c]));

async function loadMyBooks() {
  const loans = session?.role === 'member' ? await api('my-loans') : [];
  myBooks = new Set(loans.filter((loan) => !loan.return_date).map((loan) => loan.book_id));
}

async function api(path, body) {
  const res = await fetch('/api/' + path, body && {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({ error: 'The server did not answer. Check the Vercel logs.' }));
  if (!res.ok) {
    // an expired sign-in: show the signed-out menu again
    if (res.status === 401 && path !== 'auth') session = null;
    throw new Error(data.error);
  }
  return data;
}

function toast(message, bad = false) {
  const element = document.getElementById('toast');
  element.textContent = message;
  element.className = 'show' + (bad ? ' bad' : '');
  clearTimeout(element.timer);
  element.timer = setTimeout(() => (element.className = ''), 4000);
}

function table(rows) {
  if (!rows.length) return '<p class="muted">No rows yet.</p>';
  const columns = Object.keys(rows[0]);
  return `<div class="table"><table><thead><tr>${columns.map((col) => `<th>${esc(col)}</th>`).join('')}</tr></thead>
    <tbody>${rows.map((row) => `<tr>${columns.map((col) => `<td>${esc(row[col])}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`;
}

function updateNav(active) {
  const links = session?.role === 'admin'
    ? [['dashboard', 'Overview'], ['books', 'Catalog'], ['admin', 'Manage books'], ['loans', 'Loans'], ['lab', 'Join Lab'], ['account', 'Account']]
    : [['dashboard', 'Browse'], ['books', 'Books'], ...(session?.role === 'member' ? [['myloans', 'My loans']] : []), ['account', 'Account']];
  nav.innerHTML = links.map(([hash, label]) => `<a href="#${hash}" class="${hash === active ? 'on' : ''}">${label}</a>`).join('');
}

const pages = {
  async dashboard() {
    const [{ books }] = await Promise.all([api('books'), loadMyBooks()]);
    library = { books };
    if (session?.role === 'admin') {
      const dashboard = await api('dashboard');
      const max = Math.max(1, ...dashboard.categories.map((category) => category.books));
      return () => {
        view.innerHTML = `
          <div class="eyebrow">ADMINISTRATION</div><h1>Library overview</h1>
          <p class="muted">Monitor circulation and keep the catalog up to date.</p>
          <div class="stats">
            ${[
              [dashboard.stats.titles, 'book titles'], [dashboard.stats.copies_available, 'copies available'],
              [dashboard.stats.members, 'members'], [dashboard.stats.books_out, 'books out'],
              [dashboard.stats.overdue, 'overdue'],
            ].map(([number, label]) => `<div><span class="num">${number}</span>${label}</div>`).join('')}
          </div>
          <h2>Books by category</h2>
          ${dashboard.categories.map((category) => `<div class="bar"><span>${esc(category.category)}</span>
            <span><i style="width:${(category.books / max) * 100}%;background:${colors[category.category] || '#5c6580'}"></i></span>
            <b>${category.books}</b></div>`).join('')}
          <h2>Overdue books</h2>
          ${table(dashboard.overdue.map((loan) => ({ Book: loan.title, Member: loan.member, 'Due date': loan.due_date, 'Fine (Rs)': loan.fine })))}`;
      };
    }
    return () => {
      const featured = books.slice(0, 4);
      view.innerHTML = `
        <section class="welcome">
          <div><div class="eyebrow">YOUR CAMPUS LIBRARY</div><h1>A good book is waiting.</h1>
          <p class="muted">Explore the collection, borrow a book, and keep track of your returns in one place.</p>
          <a class="button-link" href="#books">Explore all books</a></div>
          <div class="welcome-mark" aria-hidden="true">Aa</div>
        </section>
        <div class="section-heading"><div><div class="eyebrow">THE COLLECTION</div><h2>Books to discover</h2></div><a href="#books">Browse catalog →</a></div>
        <div class="grid">${featured.map((book) => bookCard(book)).join('') || '<p class="muted">The catalog is empty.</p>'}</div>
        ${session?.role === 'member' ? `<p class="member-note">Signed in as ${esc(session.name)}. <a href="#myloans">View your loans</a></p>` : ''}`;
    };
  },

  async books() {
    const [{ books }] = await Promise.all([api('books'), loadMyBooks()]);
    library = { books };
    const categories = [...new Set(books.map((book) => book.category))].sort();
    return () => {
      view.innerHTML = `
        <div class="eyebrow">THE COLLECTION</div><h1>Browse books</h1>
        <p class="muted">Find your next read by title, author, or category.</p>
        <div class="tools">
          <input id="search" type="search" placeholder="Search title or author" aria-label="Search title or author">
          <select id="category" aria-label="Category"><option value="">All categories</option>${categories.map((category) => `<option>${esc(category)}</option>`).join('')}</select>
        </div><div class="grid" id="grid"></div>`;
      const draw = () => {
        const query = document.getElementById('search').value.toLowerCase();
        const category = document.getElementById('category').value;
        const matches = books.filter((book) => (!category || book.category === category)
          && `${book.title} ${book.authors}`.toLowerCase().includes(query));
        document.getElementById('grid').innerHTML = matches.map(bookCard).join('')
          || '<p class="muted">No books match. Try another search.</p>';
      };
      document.getElementById('search').oninput = draw;
      document.getElementById('category').onchange = draw;
      draw();
    };
  },

  async myloans() {
    const loans = await api('my-loans');
    return () => {
      view.innerHTML = `<div class="eyebrow">YOUR ACCOUNT</div><h1>My loans</h1>
        <p class="muted">You can borrow up to three books at a time. Return books at the library.</p>
        ${table(loans.map((loan) => ({
          Book: loan.title, Borrowed: loan.loan_date, Due: loan.due_date,
          Returned: loan.return_date || '—', Status: loan.status, 'Fine (Rs)': loan.fine,
        })))}`;
    };
  },

  async account() {
    return drawAccount;
  },

  async admin() {
    if (session?.role !== 'admin') throw new Error('Administrator access required');
    const [{ books }, options] = await Promise.all([api('books'), api('manage-books')]);
    library = { books };
    return () => {
      view.innerHTML = `
        <div class="eyebrow">ADMINISTRATION</div><h1>Manage catalog</h1>
        <p class="muted">Add books, update details, and manage available copy counts.</p>
        <section class="admin-layout">
          <form id="book-form" class="panel">
            <h2 id="book-form-title">Add a book</h2>
            <input type="hidden" name="bookId">
            <label>Title<input name="title" required maxlength="120"></label>
            <label>Author(s)<input name="authors" list="author-options" required placeholder="Separate multiple names with commas"></label>
            <datalist id="author-options">${options.authors.map((name) => `<option value="${esc(name)}">`).join('')}</datalist>
            <label>Category (optional)<input name="category" list="category-options" maxlength="120"></label>
            <datalist id="category-options">${options.categories.map((name) => `<option value="${esc(name)}">`).join('')}</datalist>
            <div class="form-row">
              <label>Published year<input name="publishedYear" type="number" min="1400" max="2100" required></label>
              <label>Total copies<input name="totalCopies" type="number" min="1" required></label>
            </div>
            <div class="actions"><button type="button" class="plain" id="reset-book">Clear</button><button type="submit">Save book</button></div>
          </form>
          <section><h2>Current books</h2>
            <div class="admin-book-list">${books.map((book) => `
              <article class="admin-book">
                <div><h3>${esc(book.title)}</h3><p>${esc(book.authors)} · ${esc(book.category)} · ${book.available_copies}/${book.total_copies} available</p></div>
                <div class="actions"><button class="plain" data-edit-book="${book.book_id}">Edit</button><button class="danger" data-delete-book="${book.book_id}">Delete</button></div>
              </article>`).join('') || '<p class="muted">No books in the catalog.</p>'}
            </div>
            ${options.archived.length ? `<h2 class="archived-heading">Archived books</h2>
            <div class="admin-book-list">${options.archived.map((book) => `
              <article class="admin-book">
                <div><h3>${esc(book.title)}</h3><p>${esc(book.published_year)} · hidden from the catalog, loan history kept</p></div>
                <div class="actions"><button class="plain" data-restore-book="${book.book_id}">Restore</button></div>
              </article>`).join('')}
            </div>` : ''}
          </section>
        </section>`;
      const form = document.getElementById('book-form');
      form.onsubmit = saveBookForm;
      document.getElementById('reset-book').onclick = () => resetBookForm();
    };
  },

  async loans() {
    if (session?.role !== 'admin') throw new Error('Administrator access required');
    const [loans, { books }, options] = await Promise.all([api('loans'), api('books'), api('manage-books')]);
    const choice = (value, label) => `<option value="${value}">${esc(label)}</option>`;
    return () => {
      view.innerHTML = `<div class="eyebrow">ADMINISTRATION</div><h1>All loans</h1>
        <p class="muted">Issue books at the desk and record returns. Late fines are calculated automatically.</p>
        <form id="issue-form" class="panel issue-form">
          <label>Member<select name="memberId" required><option value="">Choose a member</option>${options.members.map((m) => choice(m.member_id, `${m.full_name} (${m.email})`)).join('')}</select></label>
          <label>Book<select name="bookId" required><option value="">Choose a book</option>${books.filter((b) => b.available_copies).map((b) => choice(b.book_id, b.title)).join('')}</select></label>
          <label>Issued by<select name="staffId" required>${options.staff.map((s) => choice(s.staff_id, s.full_name)).join('')}</select></label>
          <button type="submit">Issue book</button>
        </form>
        <div class="table"><table><thead><tr><th>Book</th><th>Member</th><th>Issued by</th><th>Borrowed</th><th>Due</th><th>Returned</th><th>Status</th><th>Fine (Rs)</th><th></th></tr></thead>
          <tbody>${loans.map((loan) => `<tr>
            <td>${esc(loan.title)}</td><td>${esc(loan.member)}</td><td>${esc(loan.issued_by)}</td>
            <td>${esc(loan.loan_date)}</td><td>${esc(loan.due_date)}</td><td>${esc(loan.return_date || '')}</td>
            <td><span class="stamp ${esc(loan.status)}">${esc(loan.status)}</span></td><td>${esc(loan.fine)}</td>
            <td>${loan.return_date ? '' : `<button data-return="${loan.loan_id}">Return</button>`}</td></tr>`).join('')}
          </tbody></table></div>`;
      document.getElementById('issue-form').onsubmit = issueBookForm;
    };
  },

  async lab() {
    if (session?.role !== 'admin') throw new Error('Administrator access required');
    const reports = await api('reports');
    return () => {
      view.innerHTML = `<div class="eyebrow">DATABASE LAB</div><h1>Query reports</h1>
        <p class="muted">Explore the database queries and the rows they return.</p>
        <div class="lab"><ul>${reports.map((report) => `<li><button data-report="${esc(report.id)}">${esc(report.kind)}</button></li>`).join('')}</ul><section id="result"></section></div>`;
      const show = async (id) => {
        const report = reports.find((item) => item.id === id);
        view.querySelectorAll('[data-report]').forEach((button) => button.classList.toggle('on', button.dataset.report === id));
        const box = document.getElementById('result');
        box.dataset.id = id;
        box.innerHTML = `<h3>${esc(report.title)}</h3><p>${esc(report.note)}</p><pre>${esc(report.sql)}</pre><p class="muted">Running...</p>`;
        try {
          const rows = await api('reports?id=' + encodeURIComponent(id));
          if (box.dataset.id === id) box.lastElementChild.outerHTML = `<p class="muted">${rows.length} rows</p>${table(rows)}`;
        } catch (error) {
          if (box.dataset.id === id) box.lastElementChild.textContent = error.message;
        }
      };
      view.querySelectorAll('[data-report]').forEach((button) => (button.onclick = () => show(button.dataset.report)));
      show(reports[0].id);
    };
  },
};

function bookCard(book) {
  const borrow = session?.role === 'member'
    ? myBooks.has(book.book_id)
      ? `<a class="small-link" href="#myloans">Borrowed by you</a>`
      : `<button data-borrow-book="${book.book_id}" ${book.available_copies ? '' : 'disabled'}>${book.available_copies ? 'Borrow' : 'Unavailable'}</button>`
    : session?.role === 'admin'
      ? `<a class="small-link" href="#admin">Manage</a>`
      : `<a class="small-link" href="#account">Sign in to borrow</a>`;
  return `<article class="book" style="--c:${colors[book.category] || '#5c6580'}">
    <h3>${esc(book.title)}</h3><p>${esc(book.authors)}</p><p>${esc(book.category)} · ${esc(book.published_year)}</p>
    <footer><span>${book.available_copies} of ${book.total_copies} available</span>${borrow}</footer>
  </article>`;
}

function drawAccount() {
  if (session) {
    view.innerHTML = `<div class="eyebrow">ACCOUNT</div><h1>Welcome, ${esc(session.name || 'Administrator')}</h1>
      <p class="muted">${session.role === 'admin' ? 'Administrator' : esc(session.email)}</p>
      <section class="panel account-panel"><p>You are signed in as <strong>${session.role === 'admin' ? 'administrator' : 'library member'}</strong>.</p>
        <button id="signout">Sign out</button></section>`;
    return;
  }
  const isAdmin = accountMode === 'admin';
  const isRegister = accountMode === 'register';
  view.innerHTML = `<div class="eyebrow">ACCOUNT ACCESS</div><h1>${isAdmin ? 'Administrator sign in' : isRegister ? 'Create a member account' : 'Member sign in'}</h1>
    <p class="muted">${isAdmin ? 'Use the administrator password configured for this library.' : 'Sign in to borrow books and see your loans.'}</p>
    <form id="account-form" class="panel account-panel">
      ${isRegister ? `<label>Full name<input name="name" autocomplete="name" required maxlength="120"></label>
        <label>City<input name="city" autocomplete="address-level2" required maxlength="120"></label>` : ''}
      ${isAdmin ? '' : '<label>Email<input name="email" type="email" autocomplete="email" required maxlength="254"></label>'}
      <label>${isAdmin ? 'Administrator password' : 'Password'}<input name="password" type="password" autocomplete="${isRegister ? 'new-password' : 'current-password'}" minlength="${isRegister ? '10' : '1'}" required></label>
      <button type="submit">${isAdmin ? 'Sign in as administrator' : isRegister ? 'Create account' : 'Sign in'}</button>
      <div class="account-switch">
        ${!isAdmin && !isRegister ? '<button type="button" class="text-button" data-account-mode="register">Create a member account</button>' : ''}
        ${!isAdmin ? '<button type="button" class="text-button" data-account-mode="admin">Administrator sign in</button>' : ''}
        ${isAdmin || isRegister ? '<button type="button" class="text-button" data-account-mode="member-login">Back to member sign in</button>' : ''}
      </div>
    </form>`;
  document.getElementById('account-form').onsubmit = submitAccountForm;
}

async function submitAccountForm(event) {
  event.preventDefault();
  const form = event.currentTarget;
  const button = form.querySelector('[type=submit]');
  button.disabled = true;
  const data = Object.fromEntries(new FormData(form));
  const body = accountMode === 'admin'
    ? { action: 'login', role: 'admin', password: data.password }
    : accountMode === 'register'
      ? { action: 'register', ...data }
      : { action: 'login', role: 'member', ...data };
  try {
    ({ session } = await api('auth', body));
    toast(accountMode === 'register' ? 'Your account is ready' : 'Signed in');
    location.hash = session.role === 'admin' ? '#dashboard' : '#myloans';
    render();
  } catch (error) {
    toast(error.message, true);
    button.disabled = false;
  }
}

async function saveBookForm(event) {
  event.preventDefault();
  const form = event.currentTarget;
  const button = form.querySelector('[type=submit]');
  button.disabled = true;
  const body = Object.fromEntries(new FormData(form));
  body.bookId = body.bookId || undefined;
  body.publishedYear = Number(body.publishedYear);
  body.totalCopies = Number(body.totalCopies);
  try {
    await api('manage-book', { action: 'save', ...body });
    toast(body.bookId ? 'Book updated' : 'Book added');
    render();
  } catch (error) {
    toast(error.message, true);
    button.disabled = false;
  }
}

async function issueBookForm(event) {
  event.preventDefault();
  const form = event.currentTarget;
  const button = form.querySelector('[type=submit]');
  button.disabled = true;
  const data = Object.fromEntries(new FormData(form));
  try {
    await api('borrow', { memberId: Number(data.memberId), bookId: Number(data.bookId), staffId: Number(data.staffId) });
    toast('Book issued. It is due back in 14 days.');
    render();
  } catch (error) {
    toast(error.message, true);
    button.disabled = false;
  }
}

function resetBookForm() {
  const form = document.getElementById('book-form');
  form.reset();
  form.elements.bookId.value = '';
  document.getElementById('book-form-title').textContent = 'Add a book';
}

async function render() {
  const name = pages[location.hash.slice(1)] ? location.hash.slice(1) : 'dashboard';
  const mine = ++visit;
  updateNav(name);
  view.innerHTML = '<p class="muted">Loading...</p>';
  try {
    if (name === 'myloans' && session?.role !== 'member') throw new Error('Sign in with a member account to view your loans');
    const draw = await pages[name]();
    if (mine === visit) draw();
  } catch (error) {
    updateNav(name);
    if (mine === visit) view.innerHTML = `<h1>Could not load</h1><p>${esc(error.message)}</p>${!session ? '<a href="#account">Go to account</a>' : ''}`;
  }
}

view.addEventListener('click', async (event) => {
  const target = event.target;
  const borrowButton = target.closest('[data-borrow-book]');
  const returnButton = target.closest('[data-return]');
  const editButton = target.closest('[data-edit-book]');
  const deleteButton = target.closest('[data-delete-book]');
  const modeButton = target.closest('[data-account-mode]');

  if (modeButton) {
    accountMode = modeButton.dataset.accountMode;
    drawAccount();
  }
  if (borrowButton) {
    borrowButton.disabled = true;
    try {
      await api('borrow', { bookId: Number(borrowButton.dataset.borrowBook) });
      toast('Book borrowed. It is due back in 14 days.');
      render();
    } catch (error) {
      toast(error.message, true);
      borrowButton.disabled = false;
    }
  }
  if (returnButton) {
    returnButton.disabled = true;
    try {
      const { fine } = await api('return', { loanId: Number(returnButton.dataset.return) });
      toast(fine ? `Returned. Fine to collect: Rs ${fine}` : 'Returned on time. No fine');
      render();
    } catch (error) {
      toast(error.message, true);
      returnButton.disabled = false;
    }
  }
  if (editButton) {
    const book = library.books.find((item) => item.book_id === Number(editButton.dataset.editBook));
    const form = document.getElementById('book-form');
    form.elements.bookId.value = book.book_id;
    form.elements.title.value = book.title;
    form.elements.authors.value = book.authors;
    form.elements.category.value = book.category === 'Uncategorised' ? '' : book.category;
    form.elements.publishedYear.value = book.published_year;
    form.elements.totalCopies.value = book.total_copies;
    document.getElementById('book-form-title').textContent = 'Edit book';
    form.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }
  if (deleteButton) {
    if (!confirm('Delete this book from the catalog? It is archived, so its loan history is kept and you can restore it.')) return;
    deleteButton.disabled = true;
    try {
      await api('manage-book', { action: 'delete', bookId: Number(deleteButton.dataset.deleteBook) });
      toast('Book removed from the catalog');
      render();
    } catch (error) {
      toast(error.message, true);
      deleteButton.disabled = false;
    }
  }
  const restoreButton = target.closest('[data-restore-book]');
  if (restoreButton) {
    restoreButton.disabled = true;
    try {
      await api('manage-book', { action: 'restore', bookId: Number(restoreButton.dataset.restoreBook) });
      toast('Book restored');
      render();
    } catch (error) {
      toast(error.message, true);
      restoreButton.disabled = false;
    }
  }
  if (target.closest('#signout')) {
    try {
      await api('auth', { action: 'logout' });
      session = null;
      accountMode = 'member-login';
      toast('Signed out');
      location.hash = '#dashboard';
      render();
    } catch (error) {
      toast(error.message, true);
    }
  }
});

window.addEventListener('hashchange', render);
try {
  ({ session } = await api('session'));
} catch (error) {
  toast(error.message, true);
}
render();

// Front end: asks our API for data and draws the four pages.
const view = document.getElementById('view');
const dialog = document.getElementById('borrow');
const form = document.getElementById('borrow-form');
const colors = {
  'Database': '#2b4acb', 'Computer Science': '#17795e', 'Programming': '#7b3fa0', 'Fiction': '#c23b32',
  'Science': '#0e7490', 'History': '#a35a12', 'Poetry': '#a8326a', 'Uncategorised': '#5c6580',
};
let library = null; // books, members, staff
let chosenBook = null;

// Stop text from the database being treated as HTML
const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

async function api(path, body) {
  const res = await fetch('/api/' + path, body && {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({ error: 'The server did not answer. Check the Vercel logs.' }));
  if (!res.ok) throw new Error(data.error);
  return data;
}

function toast(message, bad) {
  const t = document.getElementById('toast');
  t.textContent = message;
  t.className = 'show' + (bad ? ' bad' : '');
  clearTimeout(t.timer);
  t.timer = setTimeout(() => (t.className = ''), 4000);
}

function table(rows) {
  if (!rows.length) return '<p class="muted">No rows yet.</p>';
  const cols = Object.keys(rows[0]);
  const cell = (v) => (v === null ? '<span class="null">NULL</span>' : esc(v));
  return `<div class="table"><table><thead><tr>${cols.map((c) => `<th>${esc(c)}</th>`).join('')}</tr></thead>
    <tbody>${rows.map((r) => `<tr>${cols.map((c) => `<td>${cell(r[c])}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`;
}

const pages = {
  async dashboard() {
    const [d, b] = await Promise.all([api('dashboard'), api('books')]);
    library = b;
    const max = Math.max(1, ...d.categories.map((c) => c.books));
    const stat = (n, label, cls = '') => `<div class="${cls}"><span class="num">${n}</span>${label}</div>`;
    return () => {
      view.innerHTML = `
        <h1>What's on the shelf today</h1>
        <p class="muted">Pick a book to borrow it. Faded books have no copy left.</p>
        <div class="shelf">${b.books.map((k, i) => `
          <button class="spine ${k.available_copies ? '' : 'out'}" data-book="${k.book_id}" title="${esc(k.title)}"
            style="background:${colors[k.category] || '#5c6580'};height:${190 + (i * 47) % 80}px">${esc(k.title)}</button>`).join('')}
        </div>
        <div class="stats">
          ${stat(d.stats.titles, 'book titles')}
          ${stat(d.stats.copies_available, 'copies available')}
          ${stat(d.stats.members, 'members')}
          ${stat(d.stats.books_out, 'books out')}
          ${stat(d.stats.overdue, 'overdue', 'late')}
        </div>
        <h2>Books in each category</h2>
        ${d.categories.map((c) => `<div class="bar"><span>${esc(c.category)}</span>
          <span><i style="width:${(c.books / max) * 100}%;background:${colors[c.category] || '#5c6580'}"></i></span><b>${c.books}</b></div>`).join('')}
        <h2>Overdue books</h2>
        ${table(d.overdue.map((l) => ({ Book: l.title, Member: l.member, 'Due date': l.due_date, 'Fine (Rs)': l.fine })))}`;
    };
  },

  async books() {
    library = await api('books');
    const cats = [...new Set(library.books.map((b) => b.category))].sort();
    return () => {
      view.innerHTML = `
        <h1>Books</h1>
        <div class="tools">
          <input id="search" type="search" placeholder="Search by title or author" aria-label="Search by title or author">
          <select id="category" aria-label="Category"><option value="">All categories</option>${cats.map((c) => `<option>${esc(c)}</option>`).join('')}</select>
        </div>
        <div class="grid" id="grid"></div>`;
      const draw = () => {
        const q = document.getElementById('search').value.toLowerCase();
        const cat = document.getElementById('category').value;
        const list = library.books.filter((b) => (!cat || b.category === cat) && `${b.title} ${b.authors}`.toLowerCase().includes(q));
        document.getElementById('grid').innerHTML = list.map((b) => `
          <article class="book" style="--c:${colors[b.category] || '#5c6580'}">
            <h3>${esc(b.title)}</h3>
            <p>${esc(b.authors)}</p>
            <p>${esc(b.category)}, ${b.published_year}</p>
            <footer>
              <span>${b.available_copies} of ${b.total_copies} left</span>
              <button data-book="${b.book_id}" ${b.available_copies ? '' : 'disabled'}>Borrow</button>
            </footer>
          </article>`).join('') || '<p class="muted">No books match. Try another word.</p>';
      };
      document.getElementById('search').oninput = draw;
      document.getElementById('category').onchange = draw;
      draw();
    };
  },

  async loans() {
    const loans = await api('loans');
    return () => {
      view.innerHTML = `
        <h1>Loans</h1>
        <p class="muted">Press Return when a book comes back. The database works out the fine.</p>
        <div class="table"><table>
          <thead><tr><th>Book</th><th>Member</th><th>Issued by</th><th>Borrowed</th><th>Due</th><th>Returned</th><th>Status</th><th>Fine (Rs)</th><th></th></tr></thead>
          <tbody>${loans.map((l) => `<tr>
            <td>${esc(l.title)}</td><td>${esc(l.member)}</td><td>${esc(l.issued_by)}</td>
            <td>${l.loan_date}</td><td>${l.due_date}</td><td>${l.return_date || ''}</td>
            <td><span class="stamp ${l.status}">${l.status}</span></td><td>${l.fine}</td>
            <td>${l.return_date ? '' : `<button data-return="${l.loan_id}">Return</button>`}</td></tr>`).join('')}
          </tbody></table></div>`;
    };
  },

  async lab() {
    const reports = await api('reports');
    return () => {
      view.innerHTML = `
        <h1>Join Lab</h1>
        <p class="muted">Choose a query to see the SQL and the rows it returns from the live database.</p>
        <div class="lab">
          <ul>${reports.map((r) => `<li><button data-report="${r.id}">${esc(r.kind)}</button></li>`).join('')}</ul>
          <section id="result"></section>
        </div>`;
      const show = async (id) => {
        const r = reports.find((x) => x.id === id);
        view.querySelectorAll('[data-report]').forEach((b) => b.classList.toggle('on', b.dataset.report === id));
        const box = document.getElementById('result');
        box.dataset.id = id;
        box.innerHTML = `<h3>${esc(r.title)}</h3><p>${esc(r.note)}</p><pre>${esc(r.sql)}</pre><p class="muted">Running...</p>`;
        try {
          const rows = await api('reports?id=' + id);
          if (box.dataset.id !== id) return; // another query was clicked meanwhile
          box.lastElementChild.outerHTML = `<p class="muted">${rows.length} rows</p>${table(rows)}`;
        } catch (e) {
          box.lastElementChild.textContent = e.message;
        }
      };
      view.querySelectorAll('[data-report]').forEach((b) => (b.onclick = () => show(b.dataset.report)));
      show(reports[0].id);
    };
  },
};

let visit = 0;
async function render() {
  const name = pages[location.hash.slice(1)] ? location.hash.slice(1) : 'dashboard';
  const mine = ++visit;
  document.querySelectorAll('nav a').forEach((a) => a.classList.toggle('on', a.hash === '#' + name));
  view.innerHTML = '<p class="muted">Loading...</p>';
  try {
    const draw = await pages[name]();
    if (mine === visit) draw(); // ignore slow pages the user already left
  } catch (e) {
    if (mine === visit) view.innerHTML = `<h1>Could not load</h1><p>${esc(e.message)}</p>`;
  }
}

view.addEventListener('click', async (event) => {
  const borrowBtn = event.target.closest('[data-book]');
  const returnBtn = event.target.closest('[data-return]');
  if (borrowBtn) {
    const book = library.books.find((b) => b.book_id === Number(borrowBtn.dataset.book));
    if (!book.available_copies) return toast('No copy of this book is available', true);
    chosenBook = book.book_id;
    document.getElementById('borrow-title').textContent = book.title;
    form.memberId.innerHTML = library.members.map((m) => `<option value="${m.member_id}">${esc(m.full_name)}</option>`).join('');
    form.staffId.innerHTML = library.staff.map((s) => `<option value="${s.staff_id}">${esc(s.full_name)}</option>`).join('');
    dialog.showModal();
  }
  if (returnBtn) {
    returnBtn.disabled = true;
    try {
      const { fine } = await api('return', { loanId: Number(returnBtn.dataset.return) });
      toast(fine ? `Returned. Fine to collect: Rs ${fine}` : 'Returned on time. No fine');
      render();
    } catch (e) {
      returnBtn.disabled = false;
      toast(e.message, true);
    }
  }
});

document.getElementById('cancel').onclick = () => dialog.close();
form.onsubmit = async (event) => {
  event.preventDefault();
  const button = form.querySelector('[type=submit]');
  button.disabled = true;
  try {
    await api('borrow', { bookId: chosenBook, memberId: Number(form.memberId.value), staffId: Number(form.staffId.value) });
    dialog.close();
    toast('Book borrowed');
    render();
  } catch (e) {
    dialog.close();
    toast(e.message, true);
  }
  button.disabled = false;
};

window.addEventListener('hashchange', render);
render();

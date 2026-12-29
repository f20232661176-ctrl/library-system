import { db, run, route } from './_db.js';
import { checkPassword, clearSession, hashPassword, sameSecret, setSession } from './_auth.js';

const invalidCredentials = () => Object.assign(new Error('Email or password is incorrect'), { status: 401 });
const requiredText = (value, label, max = 120) => {
  if (typeof value !== 'string' || !value.trim() || value.trim().length > max) {
    throw Object.assign(new Error(`Enter a valid ${label}`), { code: 'P0001' });
  }
  return value.trim();
};

export default route('POST', async (req, res) => {
  const body = req.body || {};
  if (body.action === 'logout') {
    clearSession(res);
    return { session: null };
  }

  if (body.action === 'login' && body.role === 'admin') {
    const expected = process.env.ADMIN_PASSWORD;
    if (!expected) throw new Error('Set ADMIN_PASSWORD in the server environment');
    const password = String(body.password || '');
    if (password.length > 128 || !sameSecret(password, expected)) throw invalidCredentials();
    setSession(res, { role: 'admin' });
    return { session: { role: 'admin' } };
  }

  if (body.action === 'login' && body.role === 'member') {
    const email = requiredText(body.email, 'email', 254).toLowerCase();
    const password = String(body.password || '');
    if (password.length > 128) throw invalidCredentials();
    const member = await run(db().from('members').select('member_id, full_name, email').eq('email', email).maybeSingle());
    const account = member && await run(db().from('member_accounts').select('password_hash').eq('member_id', member.member_id).maybeSingle());
    if (!account || !(await checkPassword(password, account.password_hash))) throw invalidCredentials();
    setSession(res, { role: 'member', memberId: member.member_id, name: member.full_name, email: member.email });
    return { session: { role: 'member', name: member.full_name, email: member.email } };
  }

  if (body.action === 'register') {
    const name = requiredText(body.name, 'name');
    const email = requiredText(body.email, 'email', 254).toLowerCase();
    const city = requiredText(body.city, 'city');
    const password = String(body.password || '');
    if (password.length < 10 || password.length > 128) {
      throw Object.assign(new Error('Password must be between 10 and 128 characters'), { code: 'P0001' });
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      throw Object.assign(new Error('Enter a valid email address'), { code: 'P0001' });
    }
    // the member row and the password are saved in one transaction
    const memberId = await run(db().rpc('register_member', {
      p_name: name,
      p_email: email,
      p_city: city,
      p_password_hash: await hashPassword(password),
    }));
    setSession(res, { role: 'member', memberId, name, email });
    return { session: { role: 'member', name, email } };
  }

  throw Object.assign(new Error('Choose a valid authentication action'), { code: 'P0001' });
});

import { createHmac, randomBytes, scrypt as scryptCallback, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';

const scrypt = promisify(scryptCallback);
const cookieName = 'library_session_v2';
const sessionLifetime = 60 * 60 * 24 * 7;

function secret() {
  const value = process.env.SESSION_SECRET;
  if (!value || value.length < 32) {
    throw new Error('Set SESSION_SECRET to a random value of at least 32 characters');
  }
  return value;
}

function sign(value) {
  return createHmac('sha256', secret()).update(value).digest('base64url');
}

export function getSession(req) {
  const cookie = (req.headers.cookie || '').split(';').map((part) => part.trim())
    .find((part) => part.startsWith(`${cookieName}=`));
  if (!cookie) return null;

  let token;
  try {
    token = decodeURIComponent(cookie.slice(cookieName.length + 1));
  } catch {
    return null;
  }
  const [payload, signature] = token.split('.');
  if (!payload || !signature) return null;
  const expected = Buffer.from(sign(payload));
  const received = Buffer.from(signature);
  if (expected.length !== received.length || !timingSafeEqual(expected, received)) return null;

  try {
    const session = JSON.parse(Buffer.from(payload, 'base64url').toString());
    if (!Number.isFinite(session.expiresAt) || session.expiresAt <= Date.now()) return null;
    if (session.role === 'member' && Number.isInteger(session.memberId)) return session;
    if (session.role === 'admin') return session;
  } catch {
    return null;
  }
  return null;
}

export function setSession(res, session) {
  const payload = Buffer.from(JSON.stringify({
    ...session,
    expiresAt: Date.now() + sessionLifetime * 1000,
  })).toString('base64url');
  const token = `${payload}.${sign(payload)}`;
  const secure = process.env.NODE_ENV === 'production' ? '; Secure' : '';
  res.setHeader('Set-Cookie', `${cookieName}=${encodeURIComponent(token)}; HttpOnly; Path=/; SameSite=Lax; Max-Age=${sessionLifetime}${secure}`);
}

export function clearSession(res) {
  const secure = process.env.NODE_ENV === 'production' ? '; Secure' : '';
  res.setHeader('Set-Cookie', `${cookieName}=; HttpOnly; Path=/; SameSite=Lax; Max-Age=0${secure}`);
}

export function requireSession(req) {
  const session = getSession(req);
  if (!session) throw Object.assign(new Error('Please sign in first'), { status: 401 });
  return session;
}

export function requireAdmin(req) {
  const session = requireSession(req);
  if (session.role !== 'admin') {
    throw Object.assign(new Error('Administrator access required'), { status: 403 });
  }
  return session;
}

export function requireMember(req) {
  const session = requireSession(req);
  if (session.role !== 'member') {
    throw Object.assign(new Error('Member account required'), { status: 403 });
  }
  return session;
}

export async function hashPassword(password) {
  const salt = randomBytes(16).toString('hex');
  const derived = await scrypt(password, salt, 64);
  return `${salt}:${derived.toString('hex')}`;
}

export async function checkPassword(password, stored) {
  const [salt, hash] = (stored || '').split(':');
  if (!salt || !hash || !/^[a-f0-9]{128}$/.test(hash)) return false;
  const derived = await scrypt(password, salt, 64);
  return timingSafeEqual(derived, Buffer.from(hash, 'hex'));
}

export function sameSecret(provided, expected) {
  const left = Buffer.from(provided);
  const right = Buffer.from(expected);
  return left.length === right.length && timingSafeEqual(left, right);
}

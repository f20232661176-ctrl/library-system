import { route } from './_db.js';
import { getSession } from './_auth.js';

export default route('GET', async (req) => {
  const session = getSession(req);
  if (!session) return { session: null };
  return {
    session: session.role === 'admin'
      ? { role: 'admin' }
      : { role: 'member', name: session.name, email: session.email },
  };
});

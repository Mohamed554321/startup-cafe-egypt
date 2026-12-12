import { createClient } from '@supabase/supabase-js';

// بيتحقق من التوكن ويرجّع { supabase, user } أو null
export async function authenticate(request) {
  const header = request.headers.get('authorization') || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return null;

  const supabase = createClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    {
      global: { headers: { Authorization: `Bearer ${token}` } },
      auth: { persistSession: false, autoRefreshToken: false },
    }
  );

  const { data, error } = await supabase.auth.getUser(token);
  if (error || !data.user) return null;
  return { supabase, user: data.user };
}

// للتوافق مع الكود القديم (pulse)
export async function getUserClient(request) {
  const auth = await authenticate(request);
  return auth ? auth.supabase : null;
}

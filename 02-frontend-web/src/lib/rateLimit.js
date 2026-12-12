import { createClient } from '@supabase/supabase-js';
import { NextResponse } from 'next/server';

let admin;
function getAdmin() {
  if (!admin) {
    admin = createClient(
      process.env.NEXT_PUBLIC_SUPABASE_URL,
      process.env.SUPABASE_SERVICE_ROLE_KEY,
      {
        auth: { persistSession: false, autoRefreshToken: false },
        global: { fetch: (url, opts) => fetch(url, { ...opts, cache: 'no-store' }) },
      }
    );
  }
  return admin;
}

export async function rateLimit(userId, route, { max = 10, windowSeconds = 60 } = {}) {
  const { data, error } = await getAdmin().rpc('check_rate_limit', {
    p_user: userId,
    p_route: route,
    p_max: max,
    p_window_seconds: windowSeconds,
  });

  if (error || !data?.length) {
    console.error('rateLimit error', error);
    return NextResponse.json({ error: 'Service temporarily unavailable' }, { status: 503 });
  }

  const r = data[0];
  if (!r.allowed) {
    return NextResponse.json(
      { error: 'Too many requests', retry_after: r.retry_after },
      { status: 429, headers: { 'Retry-After': String(r.retry_after) } }
    );
  }
  return null;
}

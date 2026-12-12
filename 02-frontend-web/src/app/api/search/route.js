import { NextResponse } from 'next/server';
import { authenticate } from '../../../lib/supabaseRequest';
import { rateLimit } from '../../../lib/rateLimit';

export const dynamic = 'force-dynamic';

// GET /api/search?q=كلمة&limit=10
export async function GET(request) {
  const auth = await authenticate(request);
  if (!auth) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const limited = await rateLimit(auth.user.id, 'search', { max: 30, windowSeconds: 60 });
  if (limited) return limited;

  const { searchParams } = new URL(request.url);
  const q = (searchParams.get('q') || '').trim();
  const limit = Number.parseInt(searchParams.get('limit') || '10', 10) || 10;

  if (q.length < 2 || q.length > 100) {
    return NextResponse.json({ error: 'q must be 2-100 characters' }, { status: 400 });
  }

  const { data, error } = await auth.supabase.rpc('search_all', { q, max_per_type: limit });
  if (error) {
    console.error(error);
    return NextResponse.json({ error: 'Search failed' }, { status: 500 });
  }
  return NextResponse.json({ query: q, count: data.length, results: data });
}

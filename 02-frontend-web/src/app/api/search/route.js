import { NextResponse } from 'next/server';
import { getUserClient } from '../../../lib/supabaseRequest';

export const dynamic = 'force-dynamic';

// GET /api/search?q=كلمة&limit=10
export async function GET(request) {
  const supabase = await getUserClient(request);
  if (!supabase) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const { searchParams } = new URL(request.url);
  const q = (searchParams.get('q') || '').trim();
  const limit = Number.parseInt(searchParams.get('limit') || '10', 10) || 10;

  if (q.length < 2 || q.length > 100) {
    return NextResponse.json({ error: 'q must be 2-100 characters' }, { status: 400 });
  }

  const { data, error } = await supabase.rpc('search_all', { q, max_per_type: limit });
  if (error) {
    console.error(error);
    return NextResponse.json({ error: 'Search failed' }, { status: 500 });
  }
  return NextResponse.json({ query: q, count: data.length, results: data });
}

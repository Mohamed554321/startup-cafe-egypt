import { NextResponse } from 'next/server';
import { getUserClient } from '../../../lib/supabaseRequest';

export const dynamic = 'force-dynamic';

// GET /api/pulse
export async function GET(request) {
  const supabase = await getUserClient(request);
  if (!supabase) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const { data, error } = await supabase.rpc('governorate_pulse');
  if (error) {
    console.error(error);
    return NextResponse.json({ error: 'Pulse failed' }, { status: 500 });
  }
  return NextResponse.json({ governorates: data });
}

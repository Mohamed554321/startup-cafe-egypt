import { createClient } from '@supabase/supabase-js';

const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);
const { data, error } = await supabase.auth.signInWithPassword({
  email: 'seed1@example.com', password: process.env.SEED_PASSWORD,
});
if (error) throw error;

const headers = { Authorization: `Bearer ${data.session.access_token}` };
const counts = {};
for (let i = 1; i <= 35; i++) {
  const res = await fetch('http://localhost:3000/api/search?q=' + encodeURIComponent('تطوير'), { headers });
  counts[res.status] = (counts[res.status] || 0) + 1;
  if (res.status === 429) console.log(`الطلب ${i}: 429 | Retry-After = ${res.headers.get('retry-after')} ثانية`);
}
console.log('النتيجة:', counts);

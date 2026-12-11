import { createClient } from '@supabase/supabase-js';

const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);
const { data, error } = await supabase.auth.signInWithPassword({
  email: 'seed1@example.com', password: process.env.SEED_PASSWORD,
});
if (error) throw error;

const headers = { Authorization: `Bearer ${data.session.access_token}` };
for (const path of ['/api/search?q=' + encodeURIComponent('تطوير'), '/api/pulse']) {
  const res = await fetch('http://localhost:3000' + path, { headers });
  console.log(path, res.status);
  console.log(await res.text());
}

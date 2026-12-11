import { createClient } from '@supabase/supabase-js';

const { NEXT_PUBLIC_SUPABASE_URL: url, SUPABASE_SERVICE_ROLE_KEY: key, SEED_PASSWORD: password } = process.env;
if (!url || !key || !password) throw new Error('ناقص متغير في ملف .env.local');

const db = createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false } });

function check({ data, error }, step) {
  if (error) throw new Error(`${step}: ${error.message}`);
  return data;
}

const users = [
  { email: 'seed1@example.com', full_name: 'أحمد تجريبي', user_type: 'talent', governorate: 'الغربية', specialty: 'تطوير ويب', skills: ['React', 'Node.js'], bio: 'مطور ويب', is_open_to_work: true },
  { email: 'seed2@example.com', full_name: 'سارة تجريبي', user_type: 'founder', governorate: 'القاهرة', specialty: 'تسويق', skills: ['Marketing'], bio: 'مؤسسة شركة ناشئة', startup_name: 'مزرعتي', startup_description: 'تكنولوجيا زراعية' },
  { email: 'seed3@example.com', full_name: 'محمود تجريبي', user_type: 'investor', governorate: 'الإسكندرية', specialty: 'استثمار', skills: ['Fintech'], bio: 'مستثمر ملائكي' },
];

const posts = [
  { id: '00000000-0000-4000-8000-000000000001', author: 0, title: 'ابحث عن شريك تقني', content: 'محتاجين مطور للانضمام لفريق ناشئ', category: 'general', tags: ['تطوير', 'React'] },
  { id: '00000000-0000-4000-8000-000000000002', author: 1, title: 'إطلاق مزرعتي', content: 'أول نسخة من منصتنا الزراعية', category: 'general', tags: ['زراعة'] },
];

const organizations = [
  { id: '00000000-0000-4000-8000-000000000101', name: 'حاضنة تجريبية', type: 'incubator', description: 'دعم الشركات الناشئة', governorate: 'الغربية', specialty: 'تكنولوجيا', tags: ['احتضان'] },
  { id: '00000000-0000-4000-8000-000000000102', name: 'صندوق تجريبي', type: 'investor', description: 'استثمار مبكر', governorate: 'القاهرة', specialty: 'Fintech', tags: ['تمويل'] },
];

const existing = check(await db.auth.admin.listUsers({ page: 1, perPage: 1000 }), 'listUsers').users;
const ids = [];

for (const { email, ...profile } of users) {
  let user = existing.find((u) => u.email === email);
  if (!user) {
    user = check(await db.auth.admin.createUser({
      email, password, email_confirm: true, user_metadata: { full_name: profile.full_name },
    }), `createUser ${email}`).user;
  }
  check(await db.from('profiles').upsert({ id: user.id, ...profile }), `profile ${email}`);
  ids.push(user.id);
}

check(await db.from('posts').upsert(posts.map(({ author, ...p }) => ({ ...p, author_id: ids[author], created_at: new Date().toISOString() }))), 'posts');
check(await db.from('ecosystem_directory').upsert(organizations), 'ecosystem_directory');

console.log('تم رفع الداتا التجريبية');

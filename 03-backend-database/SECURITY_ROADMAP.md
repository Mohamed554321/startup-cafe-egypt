# Security Roadmap & Phase 1 Architecture

- **Phase 1 (MVP):** Relies on managed OAuth (Google Sign-In) and Email authentication provided by Supabase Auth, paired with Row-Level Security (RLS) policies ensuring users can only modify their own profiles and posts.
- **Phase 2 (Public Scaling):** Before public commercial scaling, a dedicated Security Specialist will be onboarded to conduct penetration testing, rate-limit tuning, and infrastructure hardening.

# SECURITY_ROADMAP.md — Startup Café Egypt

آخر تحديث: 11 ديسمبر 2026 | المسؤول: عضو ب (Backend & Database) | المرجع: W4-T3-B

الخطة دي مبنية على مراجعة جداول الداتابيز وسياسات RLS الحالية على Supabase، وعلى اللي اتنفذ في الأسبوع الرابع.

## 1) الوضع الحالي

| الجدول | RLS مكتوبة له | ملاحظة |
|---|---|---|
| profiles | SELECT + UPDATE own | مفيش INSERT (الإنشاء غالبًا من trigger أو service role) |
| posts | SELECT / INSERT / UPDATE / DELETE own | سليم |
| comments | SELECT / INSERT / DELETE own | مفيش UPDATE (مقصود) |
| likes | SELECT / INSERT / DELETE own | سليم |
| conversations | SELECT member + INSERT ×2 | في سياسة زيادة (مشكلة 2) |
| messages | SELECT / INSERT member + UPDATE ×2 | تكرار وصلاحية زيادة (مشكلة 3) |
| ecosystem_directory | SELECT فقط | الكتابة من service role فقط (سليم) |

**اللي اتعمل في الأسبوع الرابع:**
- دالتا `search_all` و`governorate_pulse` بصلاحية `SECURITY INVOKER`، يعني RLS بيتطبق على المستخدم اللي بيستدعيهم.
- الصلاحية على الدالتين اتسحبت من `anon` ومتاحة لـ `authenticated` فقط.
- دالة البحث مش بترجّع رقم التليفون.
- الـ API بيرفض أي طلب من غير توكن (401)، وبيتحقق من طول `q` (2 إلى 100 حرف) وبيحدد `limit` بحد أقصى 50.
- البحث بيتعامل مع الرموز `%` و`_` كنص عادي، مش كأنها أوامر.
- مفتاح `service_role` موجود في `.env.local` وسكربت الـ seed فقط، مش في كود المتصفح.

## 2) المشاكل المعروفة (مرتبة بالأولوية)

### 🔴 عالية

**1. أي مستخدم مسجل بيقدر يقرأ رقم تليفون أي مستخدم**
السياسة `profiles_select_authenticated` بتسمح بقراءة كل الأعمدة، ومنها `phone`.
- **الحل المقترح:** نقل `phone` لجدول `profile_private` فيه RLS بتسمح لصاحب الرقم بس.
- **ملحوظة:** تغيير في الهيكل ومحتاج تنسيق مع الـ frontend. متتنفذش من غير اتفاق مع التيم.
- **حل بديل:** `REVOKE` على مستوى العمود هيكسّر أي استعلام `select('*')` على الجدول، فمش مناسب هنا.

**2. سياسة `conversations_insert_self` بتضعف سياسة `conversations_insert_member`**
السياسات من نوع PERMISSIVE بتتجمع بـ OR، فالشرط `user_one <> user_two` اللي في السياسة التانية بيتخطاه. وكمان ممكن تتكرر نفس المحادثة بين نفس الشخصين.
```sql
drop policy if exists conversations_insert_self on public.conversations;

-- منع تكرار المحادثة بين نفس الشخصين (لو فيه تكرار موجود هيفشل، نظّفه الأول)
create unique index if not exists conversations_pair_uidx
  on public.conversations (least(user_one, user_two), greatest(user_one, user_two));
```

**3. المستلم بيقدر يعدّل محتوى الرسالة، مش `read_at` بس**
فيه سياستين UPDATE متطابقتين على `messages`، ومفيش حاجة بتحدد العمود المسموح تعديله.
```sql
drop policy if exists messages_update_read_by_receiver on public.messages;

revoke update on public.messages from authenticated;
grant update (read_at) on public.messages to authenticated;
```

**4. التأكد إن RLS مفعّلة على كل الجداول**
وجود policies مش معناه إن RLS شغالة. لو الجدول RLS عليه مقفولة، السياسات بتتجاهل. شغّل:
```sql
select relname, relrowsecurity
from pg_class
where relnamespace = 'public'::regnamespace and relkind = 'r';
```
أي جدول `relrowsecurity = false` لازم يتصلح فورًا:
```sql
alter table public.<table_name> enable row level security;
```

### 🟠 متوسطة

**5. المستخدم يقدر يغيّر `user_type` بتاعه بنفسه**
السياسة `profiles_update_own` مش بتحدد الأعمدة. لو `user_type` مرتبط بصلاحيات أو بشارة "مستثمر"، لازم يتمنع التعديل بـ `revoke update` على العمود، أو يتحكم فيه trigger.

**6. مفيش حدود على طول المحتوى**
المستخدم يقدر يكتب بوست أو تعليق أو رسالة بأي حجم.
```sql
alter table public.posts    add constraint posts_content_len    check (char_length(content) <= 10000);
alter table public.comments add constraint comments_content_len check (char_length(content) <= 2000);
alter table public.messages add constraint messages_content_len check (char_length(content) <= 5000);
```
لو فيه صفوف أطول من كده بالفعل، الأمر هيفشل.

**7. مفيش Rate Limiting على `/api/search` و`/api/pulse`**
قبل الإطلاق نضيف حد للطلبات (لكل مستخدم أو IP) باستخدام Upstash Ratelimit أو Vercel، وممكن نعمل cache لنتيجة `/api/pulse` لأنها نادرًا بتتغير.

**8. إعدادات Supabase Auth**
- تفعيل تأكيد الإيميل.
- رفع الحد الأدنى لطول الباسورد وتفعيل Leaked Password Protection.
- ضبط Redirect URLs على دومين الموقع الفعلي بس.

### 🟡 منخفضة / قبل الإطلاق

**9. إدارة الأسرار**
- `.env.local` لازم يكون في `.gitignore`.
- لو `service_role` اتسرّب في أي commit، يتغيّر فورًا من إعدادات المشروع.
- مفاتيح الإنتاج تتحط في Environment Variables بتاعة الاستضافة، مش في ملفات.

**10. بيانات الـ seed التجريبية**
مستخدمين `seed1..3@example.com` لازم يتمسحوا قبل الإطلاق، ومتبقاش في الإنتاج بنفس الباسورد.

**11. Storage (صور البروفايل `avatar_url`)**
لو اتفعّل رفع الصور، لازم نكتب سياسات على الـ bucket (المستخدم يرفع في مساره بس، وحد أقصى للحجم والنوع).

**12. فحص دوري**
تشغيل **Security Advisor** و**Performance Advisor** من لوحة Supabase بعد كل تغيير في الـ schema أو السياسات، وقبل أي إطلاق.

## 3) خطة التنفيذ

| المرحلة | المهام |
|---|---|
| الآن (قبل التسليم) | مشكلة 4 (فحص RLS) + مشكلة 2 + مشكلة 3 |
| الأسبوع الجاير | مشكلة 1 (مع الـ frontend) + مشكلة 5 + مشكلة 6 |
| قبل الإطلاق | مشاكل 7 إلى 12 |

## 4) ملاحظات

- أي تعديل على الـ policies يتجرب على حسابين مختلفين على الأقل (صاحب البيانات ومستخدم تاني) قبل الاعتماد عليه.
- الدوال الجديدة في `week4_search_and_pulse.sql` بتشتغل بصلاحيات المستخدم. أي دالة تتضاف بعد كده بـ `SECURITY DEFINER` لازم تتراجع بعناية.

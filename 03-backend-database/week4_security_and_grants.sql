-- 1. منح صلاحيات الـ Schema والجداول لدور service_role وباقي الأدوار (للسماح بتشغيل الـ Seed)
grant usage on schema public to postgres, anon, authenticated, service_role;
grant all on all tables in schema public to postgres, anon, authenticated, service_role;
grant all on all sequences in schema public to postgres, anon, authenticated, service_role;
grant all on all functions in schema public to postgres, anon, authenticated, service_role;

-- 2. إصلاح مشكلة 2: إلغاء سياسة المحادثات المكررة ومنع تكرار نفس المحادثة بين شخصين
drop policy if exists conversations_insert_self on public.conversations;

create unique index if not exists conversations_pair_uidx
  on public.conversations (least(user_one, user_two), greatest(user_one, user_two));

-- 3. إصلاح مشكلة 3: منع المستلم من تعديل نص الرسالة وتحديد التعديل لعمود read_at فقط
drop policy if exists messages_update_read_by_receiver on public.messages;

revoke update on public.messages from authenticated;
grant update (read_at) on public.messages to authenticated;
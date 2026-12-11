-- دالة البحث الشامل (تعمل بصلاحيات المستخدم المستدعي SECURITY INVOKER)
create or replace function public.search_all(search_query text, result_limit int default 20)
returns table (
  result_type text,
  id uuid,
  title text,
  snippet text,
  tags text[],
  governorate text
)
language plpgsql
security invoker
as $$
declare
  escaped_query text;
  safe_limit int;
begin
  -- التعامل مع الرموز الخاصة % و _ كنص عادي
  escaped_query := '%' || replace(replace(replace(trim(search_query), '\', '\\'), '%', '\%'), '_', '\_') || '%';
  safe_limit := least(greatest(coalesce(result_limit, 20), 1), 50);

  return query
  (
    select
      'post'::text as result_type,
      p.id,
      coalesce(left(p.content, 60), '') as title,
      coalesce(left(p.content, 160), '') as snippet,
      coalesce(p.ai_tags, '{}'::text[]) as tags,
      p.governorate
    from public.posts p
    where p.content ilike escaped_query escape '\'
       or array_to_string(p.ai_tags, ' ') ilike escaped_query escape '\'
       or p.governorate ilike escaped_query escape '\'
    limit safe_limit
  )
  union all
  (
    select
      'talent'::text as result_type,
      pr.id,
      coalesce(pr.full_name, 'عضو') as title,
      coalesce(pr.bio, '') as snippet,
      coalesce(pr.skills, '{}'::text[]) as tags,
      pr.governorate
    from public.profiles pr
    where pr.full_name ilike escaped_query escape '\'
       or pr.bio ilike escaped_query escape '\'
       or array_to_string(pr.skills, ' ') ilike escaped_query escape '\'
       or pr.governorate ilike escaped_query escape '\'
    limit safe_limit
  )
  union all
  (
    select
      'organization'::text as result_type,
      ed.id,
      ed.name as title,
      coalesce(ed.entity_type, '') as snippet,
      coalesce(ed.sectors, '{}'::text[]) as tags,
      coalesce(ed.governorates[1], 'غير محدد') as governorate
    from public.ecosystem_directory ed
    where ed.name ilike escaped_query escape '\'
       or ed.entity_type ilike escaped_query escape '\'
       or array_to_string(ed.sectors, ' ') ilike escaped_query escape '\'
       or array_to_string(ed.governorates, ' ') ilike escaped_query escape '\'
    limit safe_limit
  )
  limit safe_limit;
end;
$$;

-- دالة إحصائيات المحافظات
create or replace function public.governorate_pulse()
returns table (
  governorate text,
  members bigint,
  startups bigint,
  open_to_work bigint,
  organizations bigint,
  posts bigint
)
language sql
security invoker
as $$
  with all_govs as (
    select distinct coalesce(nullif(trim(p.governorate), ''), 'غير محدد') as gov from public.profiles p
    union
    select distinct coalesce(nullif(trim(po.governorate), ''), 'غير محدد') as gov from public.posts po
    union
    select distinct coalesce(nullif(trim(g), ''), 'غير محدد') as gov from public.ecosystem_directory ed, unnest(ed.governorates) as g
  )
  select
    ag.gov as governorate,
    (select count(*) from public.profiles p where coalesce(nullif(trim(p.governorate), ''), 'غير محدد') = ag.gov) as members,
    (select count(*) from public.profiles p where coalesce(nullif(trim(p.governorate), ''), 'غير محدد') = ag.gov and p.user_type = 'founder') as startups,
    (select count(*) from public.profiles p where coalesce(nullif(trim(p.governorate), ''), 'غير محدد') = ag.gov and p.open_to_work = true) as open_to_work,
    (select count(*) from public.ecosystem_directory ed where ag.gov = any(ed.governorates)) as organizations,
    (select count(*) from public.posts po where coalesce(nullif(trim(po.governorate), ''), 'غير محدد') = ag.gov) as posts
  from all_govs ag
  order by members desc, posts desc;
$$;

-- تقييد الصلاحيات للمسجلين فقط وسحبها من anon
revoke all on function public.search_all(text, int) from public, anon;
grant execute on function public.search_all(text, int) to authenticated, service_role;

revoke all on function public.governorate_pulse() from public, anon;
grant execute on function public.governorate_pulse() to authenticated, service_role;
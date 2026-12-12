


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pg_trgm" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE OR REPLACE FUNCTION "public"."ar_normalize"("t" "text") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE PARALLEL SAFE
    AS $$
  select translate(lower(coalesce(t, '')), 'أإآىة', 'ااايه');
$$;


ALTER FUNCTION "public"."ar_normalize"("t" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_unread_counts"() RETURNS TABLE("conversation_id" "uuid", "unread_count" bigint)
    LANGUAGE "sql" STABLE
    SET "search_path" TO ''
    AS $$
  select m.conversation_id, count(*)::bigint
  from public.messages m
  where m.read_at is null
    and m.sender_id <> auth.uid()
  group by m.conversation_id;
$$;


ALTER FUNCTION "public"."get_unread_counts"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."governorate_pulse"() RETURNS TABLE("governorate" "text", "members" bigint, "startups" bigint, "open_to_work" bigint, "organizations" bigint, "posts" bigint)
    LANGUAGE "sql" STABLE
    AS $$
  with u as (
    select coalesce(nullif(trim(pr.governorate), ''), 'غير محدد') as g,
           count(*) as members,
           count(*) filter (where nullif(trim(pr.startup_name), '') is not null) as startups,
           count(*) filter (where pr.is_open_to_work) as open_to_work
      from public.profiles pr group by 1
  ), e as (
    select coalesce(nullif(trim(ed.governorate), ''), 'غير محدد') as g, count(*) as organizations
      from public.ecosystem_directory ed group by 1
  ), p as (
    select coalesce(nullif(trim(a.governorate), ''), 'غير محدد') as g, count(*) as posts
      from public.posts po left join public.profiles a on a.id = po.author_id group by 1
  )
  select g, coalesce(u.members, 0), coalesce(u.startups, 0), coalesce(u.open_to_work, 0),
         coalesce(e.organizations, 0), coalesce(p.posts, 0)
    from u full join e using (g) full join p using (g)
   order by 2 desc, 5 desc;
$$;


ALTER FUNCTION "public"."governorate_pulse"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."handle_new_user"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
begin
  insert into public.profiles (id, full_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name'),
    coalesce(new.raw_user_meta_data->>'avatar_url', new.raw_user_meta_data->>'picture')
  );
  return new;
end;
$$;


ALTER FUNCTION "public"."handle_new_user"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."list_my_conversations"() RETURNS TABLE("conversation_id" "uuid", "created_at" timestamp with time zone, "other_user_id" "uuid", "other_full_name" "text", "other_avatar_url" "text", "other_user_type" "text", "last_message_content" "text", "last_message_at" timestamp with time zone, "last_message_sender_id" "uuid", "unread_count" bigint)
    LANGUAGE "sql" STABLE
    SET "search_path" TO ''
    AS $$
  select
    c.id,
    c.created_at,
    o.id,
    o.full_name,
    o.avatar_url,
    o.user_type,
    lm.content,
    lm.created_at,
    lm.sender_id,
    (select count(*) from public.messages m
      where m.conversation_id = c.id
        and m.read_at is null
        and m.sender_id <> auth.uid())::bigint
  from public.conversations c
  join public.profiles o
    on o.id = case when c.user_one = auth.uid() then c.user_two else c.user_one end
  left join lateral (
    select m.content, m.created_at, m.sender_id
    from public.messages m
    where m.conversation_id = c.id
    order by m.created_at desc
    limit 1
  ) lm on true
  where auth.uid() in (c.user_one, c.user_two)
  order by coalesce(lm.created_at, c.created_at) desc;
$$;


ALTER FUNCTION "public"."list_my_conversations"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."mark_conversation_read"("p_conversation_id" "uuid") RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO ''
    AS $$
declare
  n integer;
begin
  update public.messages m
     set read_at = now()
   where m.conversation_id = p_conversation_id
     and m.sender_id <> auth.uid()
     and m.read_at is null
     and exists (
       select 1 from public.conversations c
       where c.id = p_conversation_id
         and auth.uid() in (c.user_one, c.user_two)
     );
  get diagnostics n = row_count;
  return n;
end;
$$;


ALTER FUNCTION "public"."mark_conversation_read"("p_conversation_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."my_conversations"() RETURNS TABLE("id" "uuid", "created_at" timestamp with time zone, "other_user_id" "uuid", "other_full_name" "text", "other_avatar_url" "text", "last_message_content" "text", "last_message_at" timestamp with time zone, "last_message_sender_id" "uuid", "unread_count" bigint)
    LANGUAGE "sql" STABLE
    SET "search_path" TO 'public'
    AS $$
  select
    c.id,
    c.created_at,
    o.id,
    o.full_name,
    o.avatar_url,
    lm.content,
    lm.created_at,
    lm.sender_id,
    (select count(*) from public.messages m
      where m.conversation_id = c.id and m.read_at is null and m.sender_id <> auth.uid())
  from public.conversations c
  join public.profiles o
    on o.id = case when c.user_one = auth.uid() then c.user_two else c.user_one end
  left join lateral (
    select m.content, m.created_at, m.sender_id
    from public.messages m
    where m.conversation_id = c.id
    order by m.created_at desc
    limit 1
  ) lm on true
  where auth.uid() in (c.user_one, c.user_two)
  order by coalesce(lm.created_at, c.created_at) desc;
$$;


ALTER FUNCTION "public"."my_conversations"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."search_all"("q" "text", "max_per_type" integer DEFAULT 10) RETURNS TABLE("result_type" "text", "id" "uuid", "title" "text", "snippet" "text", "tags" "text"[], "governorate" "text")
    LANGUAGE "plpgsql" STABLE
    AS $$
#variable_conflict use_column
declare
  pattern text;
  lim int := least(greatest(coalesce(max_per_type, 10), 1), 50);
begin
  if length(trim(coalesce(q, ''))) < 2 then
    return;
  end if;

  -- نعطّل الرموز الخاصة % و _ لو المستخدم كتبها
  pattern := '%' || replace(replace(replace(public.ar_normalize(trim(q)),
             '\', '\\'), '%', '\%'), '_', '\_') || '%';

  return query
  (select 'post'::text, p.id, p.title, left(p.content, 160), p.tags, a.governorate
     from public.posts p
     left join public.profiles a on a.id = p.author_id
    where public.search_doc(array[p.title, p.content, p.category], p.tags) like pattern
    order by p.created_at desc nulls last
    limit lim)
  union all
  (select coalesce(pr.user_type, 'user'), pr.id, pr.full_name, left(pr.bio, 160), pr.skills, pr.governorate
     from public.profiles pr
    where public.search_doc(array[pr.full_name, pr.bio, pr.specialty, pr.startup_name, pr.startup_description], pr.skills) like pattern
    order by pr.created_at desc nulls last
    limit lim)
  union all
  (select coalesce(e.type, 'organization'), e.id, e.name, left(e.description, 160), e.tags, e.governorate
     from public.ecosystem_directory e
    where public.search_doc(array[e.name, e.description, e.specialty, e.type], e.tags) like pattern
    order by e.name
    limit lim);
end;
$$;


ALTER FUNCTION "public"."search_all"("q" "text", "max_per_type" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."search_doc"("parts" "text"[], "tags" "text"[]) RETURNS "text"
    LANGUAGE "sql" IMMUTABLE PARALLEL SAFE
    AS $$
  select public.ar_normalize(array_to_string(parts || coalesce(tags, '{}'::text[]), ' '));
$$;


ALTER FUNCTION "public"."search_doc"("parts" "text"[], "tags" "text"[]) OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."comments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "post_id" "uuid" NOT NULL,
    "author_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "comments_content_check" CHECK ((("char_length"("content") >= 1) AND ("char_length"("content") <= 2000)))
);


ALTER TABLE "public"."comments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."conversations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_one" "uuid" NOT NULL,
    "user_two" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    CONSTRAINT "conversations_distinct_users" CHECK (("user_one" <> "user_two"))
);


ALTER TABLE "public"."conversations" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."ecosystem_directory" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "type" "text",
    "description" "text",
    "website" "text",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "specialty" "text",
    "governorate" "text",
    "tags" "text"[] DEFAULT '{}'::"text"[] NOT NULL
);


ALTER TABLE "public"."ecosystem_directory" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."likes" (
    "post_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."likes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "read_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages" REPLICA IDENTITY FULL;


ALTER TABLE "public"."messages" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."posts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "author_id" "uuid",
    "title" "text",
    "content" "text",
    "category" "text",
    "tags" "text"[] DEFAULT '{}'::"text"[],
    "image_url" "text",
    "created_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."posts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "id" "uuid" NOT NULL,
    "full_name" "text",
    "avatar_url" "text",
    "user_type" "text",
    "bio" "text",
    "startup_name" "text",
    "startup_description" "text",
    "startup_stage" "text",
    "portfolio_url" "text",
    "is_open_to_work" boolean DEFAULT false,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "governorate" "text",
    "city" "text",
    "university" "text",
    "faculty" "text",
    "phone" "text",
    "specialty" "text",
    "skills" "text"[] DEFAULT '{}'::"text"[] NOT NULL
);


ALTER TABLE "public"."profiles" OWNER TO "postgres";


ALTER TABLE ONLY "public"."comments"
    ADD CONSTRAINT "comments_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."conversations"
    ADD CONSTRAINT "conversations_pair_ordered" CHECK (("user_one" < "user_two")) NOT VALID;



ALTER TABLE ONLY "public"."conversations"
    ADD CONSTRAINT "conversations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."ecosystem_directory"
    ADD CONSTRAINT "ecosystem_directory_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."likes"
    ADD CONSTRAINT "likes_pkey" PRIMARY KEY ("post_id", "user_id");



ALTER TABLE "public"."messages"
    ADD CONSTRAINT "messages_content_len" CHECK ((("char_length"("content") >= 1) AND ("char_length"("content") <= 2000))) NOT VALID;



ALTER TABLE ONLY "public"."messages"
    ADD CONSTRAINT "messages_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."posts"
    ADD CONSTRAINT "posts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");



CREATE INDEX "comments_post_idx" ON "public"."comments" USING "btree" ("post_id", "created_at");



CREATE UNIQUE INDEX "conversations_pair_uidx" ON "public"."conversations" USING "btree" (LEAST("user_one", "user_two"), GREATEST("user_one", "user_two"));



CREATE UNIQUE INDEX "conversations_pair_uniq" ON "public"."conversations" USING "btree" ("user_one", "user_two");



CREATE INDEX "conversations_user_one_idx" ON "public"."conversations" USING "btree" ("user_one");



CREATE INDEX "conversations_user_two_idx" ON "public"."conversations" USING "btree" ("user_two");



CREATE INDEX "ecosystem_governorate_idx" ON "public"."ecosystem_directory" USING "btree" ("governorate");



CREATE INDEX "ecosystem_search_idx" ON "public"."ecosystem_directory" USING "gin" ("public"."search_doc"(ARRAY["name", "description", "specialty", "type"], "tags") "extensions"."gin_trgm_ops");



CREATE INDEX "ecosystem_specialty_idx" ON "public"."ecosystem_directory" USING "btree" ("lower"("specialty"));



CREATE INDEX "ecosystem_tags_gin_idx" ON "public"."ecosystem_directory" USING "gin" ("tags");



CREATE INDEX "ecosystem_type_idx" ON "public"."ecosystem_directory" USING "btree" ("type");



CREATE INDEX "likes_user_idx" ON "public"."likes" USING "btree" ("user_id");



CREATE INDEX "messages_conv_created_idx" ON "public"."messages" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_unread_idx" ON "public"."messages" USING "btree" ("conversation_id") WHERE ("read_at" IS NULL);



CREATE INDEX "posts_author_idx" ON "public"."posts" USING "btree" ("author_id");



CREATE INDEX "posts_category_idx" ON "public"."posts" USING "btree" ("category");



CREATE INDEX "posts_created_at_idx" ON "public"."posts" USING "btree" ("created_at" DESC);



CREATE INDEX "posts_search_idx" ON "public"."posts" USING "gin" ("public"."search_doc"(ARRAY["title", "content", "category"], "tags") "extensions"."gin_trgm_ops");



CREATE INDEX "posts_tags_gin_idx" ON "public"."posts" USING "gin" ("tags");



CREATE INDEX "profiles_governorate_idx" ON "public"."profiles" USING "btree" ("governorate");



CREATE INDEX "profiles_open_to_work_idx" ON "public"."profiles" USING "btree" ("is_open_to_work") WHERE ("is_open_to_work" = true);



CREATE INDEX "profiles_search_idx" ON "public"."profiles" USING "gin" ("public"."search_doc"(ARRAY["full_name", "bio", "specialty", "startup_name", "startup_description"], "skills") "extensions"."gin_trgm_ops");



CREATE INDEX "profiles_skills_gin_idx" ON "public"."profiles" USING "gin" ("skills");



CREATE INDEX "profiles_specialty_idx" ON "public"."profiles" USING "btree" ("lower"("specialty"));



ALTER TABLE ONLY "public"."comments"
    ADD CONSTRAINT "comments_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."comments"
    ADD CONSTRAINT "comments_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "public"."posts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."conversations"
    ADD CONSTRAINT "conversations_user_one_fkey" FOREIGN KEY ("user_one") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."conversations"
    ADD CONSTRAINT "conversations_user_two_fkey" FOREIGN KEY ("user_two") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."likes"
    ADD CONSTRAINT "likes_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "public"."posts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."likes"
    ADD CONSTRAINT "likes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."messages"
    ADD CONSTRAINT "messages_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "public"."conversations"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."messages"
    ADD CONSTRAINT "messages_sender_id_fkey" FOREIGN KEY ("sender_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."posts"
    ADD CONSTRAINT "posts_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY ("id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE "public"."comments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "comments_delete_own" ON "public"."comments" FOR DELETE TO "authenticated" USING (("author_id" = "auth"."uid"()));



CREATE POLICY "comments_insert_own" ON "public"."comments" FOR INSERT TO "authenticated" WITH CHECK (("author_id" = "auth"."uid"()));



CREATE POLICY "comments_select_authenticated" ON "public"."comments" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."conversations" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "conversations_insert_member" ON "public"."conversations" FOR INSERT TO "authenticated" WITH CHECK (((("auth"."uid"() = "user_one") OR ("auth"."uid"() = "user_two")) AND ("user_one" <> "user_two")));



CREATE POLICY "conversations_select_member" ON "public"."conversations" FOR SELECT TO "authenticated" USING (((( SELECT "auth"."uid"() AS "uid") = "user_one") OR (( SELECT "auth"."uid"() AS "uid") = "user_two")));



ALTER TABLE "public"."ecosystem_directory" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "ecosystem_select_authenticated" ON "public"."ecosystem_directory" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."likes" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "likes_delete_own" ON "public"."likes" FOR DELETE TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "likes_insert_own" ON "public"."likes" FOR INSERT TO "authenticated" WITH CHECK (("user_id" = "auth"."uid"()));



CREATE POLICY "likes_select_authenticated" ON "public"."likes" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."messages" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_insert_member" ON "public"."messages" FOR INSERT TO "authenticated" WITH CHECK ((("sender_id" = ( SELECT "auth"."uid"() AS "uid")) AND (EXISTS ( SELECT 1
   FROM "public"."conversations" "c"
  WHERE (("c"."id" = "messages"."conversation_id") AND ((( SELECT "auth"."uid"() AS "uid") = "c"."user_one") OR (( SELECT "auth"."uid"() AS "uid") = "c"."user_two")))))));



CREATE POLICY "messages_mark_read_recipient" ON "public"."messages" FOR UPDATE TO "authenticated" USING ((("sender_id" <> "auth"."uid"()) AND (EXISTS ( SELECT 1
   FROM "public"."conversations" "c"
  WHERE (("c"."id" = "messages"."conversation_id") AND (("auth"."uid"() = "c"."user_one") OR ("auth"."uid"() = "c"."user_two"))))))) WITH CHECK (("sender_id" <> "auth"."uid"()));



CREATE POLICY "messages_select_member" ON "public"."messages" FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."conversations" "c"
  WHERE (("c"."id" = "messages"."conversation_id") AND ((( SELECT "auth"."uid"() AS "uid") = "c"."user_one") OR (( SELECT "auth"."uid"() AS "uid") = "c"."user_two"))))));



ALTER TABLE "public"."posts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "posts_delete_own" ON "public"."posts" FOR DELETE TO "authenticated" USING (("author_id" = "auth"."uid"()));



CREATE POLICY "posts_insert_own" ON "public"."posts" FOR INSERT TO "authenticated" WITH CHECK (("author_id" = "auth"."uid"()));



CREATE POLICY "posts_select_authenticated" ON "public"."posts" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "posts_update_own" ON "public"."posts" FOR UPDATE TO "authenticated" USING (("author_id" = "auth"."uid"())) WITH CHECK (("author_id" = "auth"."uid"()));



ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "profiles_select_authenticated" ON "public"."profiles" FOR SELECT TO "authenticated" USING (true);



CREATE POLICY "profiles_update_own" ON "public"."profiles" FOR UPDATE TO "authenticated" USING (("id" = "auth"."uid"())) WITH CHECK (("id" = "auth"."uid"()));





ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";






ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."messages";



GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";



















































































































































































































































GRANT ALL ON FUNCTION "public"."ar_normalize"("t" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."ar_normalize"("t" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."ar_normalize"("t" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_unread_counts"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_unread_counts"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_unread_counts"() TO "anon";
GRANT ALL ON FUNCTION "public"."get_unread_counts"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."governorate_pulse"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."governorate_pulse"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."governorate_pulse"() TO "anon";
GRANT ALL ON FUNCTION "public"."governorate_pulse"() TO "service_role";



GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "anon";
GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."list_my_conversations"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."list_my_conversations"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."list_my_conversations"() TO "anon";
GRANT ALL ON FUNCTION "public"."list_my_conversations"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."mark_conversation_read"("p_conversation_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."mark_conversation_read"("p_conversation_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."mark_conversation_read"("p_conversation_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."mark_conversation_read"("p_conversation_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."my_conversations"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."my_conversations"() TO "anon";
GRANT ALL ON FUNCTION "public"."my_conversations"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."search_all"("q" "text", "max_per_type" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."search_all"("q" "text", "max_per_type" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."search_all"("q" "text", "max_per_type" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."search_all"("q" "text", "max_per_type" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."search_doc"("parts" "text"[], "tags" "text"[]) TO "anon";
GRANT ALL ON FUNCTION "public"."search_doc"("parts" "text"[], "tags" "text"[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."search_doc"("parts" "text"[], "tags" "text"[]) TO "service_role";


















GRANT ALL ON TABLE "public"."comments" TO "anon";
GRANT ALL ON TABLE "public"."comments" TO "authenticated";
GRANT ALL ON TABLE "public"."comments" TO "service_role";



GRANT ALL ON TABLE "public"."conversations" TO "anon";
GRANT ALL ON TABLE "public"."conversations" TO "authenticated";
GRANT ALL ON TABLE "public"."conversations" TO "service_role";



GRANT ALL ON TABLE "public"."ecosystem_directory" TO "anon";
GRANT ALL ON TABLE "public"."ecosystem_directory" TO "authenticated";
GRANT ALL ON TABLE "public"."ecosystem_directory" TO "service_role";



GRANT ALL ON TABLE "public"."likes" TO "anon";
GRANT ALL ON TABLE "public"."likes" TO "authenticated";
GRANT ALL ON TABLE "public"."likes" TO "service_role";



GRANT ALL ON TABLE "public"."messages" TO "anon";
GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."messages" TO "authenticated";
GRANT ALL ON TABLE "public"."messages" TO "service_role";



GRANT UPDATE("read_at") ON TABLE "public"."messages" TO "authenticated";



GRANT ALL ON TABLE "public"."posts" TO "anon";
GRANT ALL ON TABLE "public"."posts" TO "authenticated";
GRANT ALL ON TABLE "public"."posts" TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "anon";
GRANT ALL ON TABLE "public"."profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."profiles" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLES TO "service_role";
































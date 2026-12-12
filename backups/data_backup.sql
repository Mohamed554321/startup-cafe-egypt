SET session_replication_role = replica;

--
-- PostgreSQL database dump
--

-- \restrict ZYZzyy0IgXbeZxmAgR8gRrVQePImOFybu13EU1eNGDnwsOHW0VeF2zLMwaTr7FF

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: custom_oauth_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."users" ("instance_id", "id", "aud", "role", "email", "encrypted_password", "email_confirmed_at", "invited_at", "confirmation_token", "confirmation_sent_at", "recovery_token", "recovery_sent_at", "email_change_token_new", "email_change", "email_change_sent_at", "last_sign_in_at", "raw_app_meta_data", "raw_user_meta_data", "is_super_admin", "created_at", "updated_at", "phone", "phone_confirmed_at", "phone_change", "phone_change_token", "phone_change_sent_at", "email_change_token_current", "email_change_confirm_status", "banned_until", "reauthentication_token", "reauthentication_sent_at", "is_sso_user", "deleted_at", "is_anonymous") VALUES
	('00000000-0000-0000-0000-000000000000', 'f1d0022b-7e61-4722-85d8-90b20cd22310', 'authenticated', 'authenticated', 'seed1@example.com', '$2a$10$Hn0T86JDXatIEnafrJAv/ODWnskG4IBcpp8hTKP3AfbunA4aHYVua', '2026-12-11 18:58:00.773686+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-12-11 19:13:44.158698+00', '{"provider": "email", "providers": ["email"]}', '{"full_name": "أحمد تجريبي", "email_verified": true}', NULL, '2026-12-11 18:58:00.714131+00', '2026-12-11 19:13:44.209424+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '9485057d-d357-4b61-802f-d631f70bf264', 'authenticated', 'authenticated', 'elgazar23456@example.com', '$2a$10$mpyj9q.BuEVBq5u4h9Olyu8c50CCY/.Av5Mz2CqWy227M36EAILJC', '2026-12-10 23:13:32.019845+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-12-11 00:31:07.429741+00', '{"provider": "email", "providers": ["email"]}', '{"email_verified": true}', NULL, '2026-12-10 23:13:32.007673+00', '2026-12-11 00:31:07.463841+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', 'authenticated', 'authenticated', 'elgazar12345@example.com', '$2a$10$DoveO.fackS.uoa3PjR9VuT9FoPVeqa3QvAtHekqLPPNKWAB6sAOm', '2026-12-10 23:08:14.727889+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-12-11 00:01:36.159793+00', '{"provider": "email", "providers": ["email"]}', '{"email_verified": true}', NULL, '2026-12-10 23:08:14.709024+00', '2026-12-11 01:00:16.275266+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '337402fd-4be1-4a56-87dd-a3ba19720ff2', 'authenticated', 'authenticated', 'seed2@example.com', '$2a$10$JuDUgTInjPfISK.S0LMub.1tpWasJmoZMCBCcTMWrW0MkGl/IwJHG', '2026-12-11 19:10:16.497179+00', NULL, '', NULL, '', NULL, '', '', NULL, NULL, '{"provider": "email", "providers": ["email"]}', '{"full_name": "سارة تجريبي", "email_verified": true}', NULL, '2026-12-11 19:10:16.483196+00', '2026-12-11 19:10:16.498131+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', 'ab135092-c159-4bf6-9fbe-81376410a085', 'authenticated', 'authenticated', 'seed3@example.com', '$2a$10$1HMmmAHm7hxPvpzrQCPDhOCDHmjeohVbDEHRodqr9GFELX9PIQfJS', '2026-12-11 19:10:16.91068+00', NULL, '', NULL, '', NULL, '', '', NULL, NULL, '{"provider": "email", "providers": ["email"]}', '{"full_name": "محمود تجريبي", "email_verified": true}', NULL, '2026-12-11 19:10:16.90681+00', '2026-12-11 19:10:16.911456+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false);


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."identities" ("provider_id", "user_id", "identity_data", "provider", "last_sign_in_at", "created_at", "updated_at", "id") VALUES
	('267f2629-5cfb-45e3-a427-5bb9847bbfe5', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', '{"sub": "267f2629-5cfb-45e3-a427-5bb9847bbfe5", "email": "elgazar12345@example.com", "email_verified": false, "phone_verified": false}', 'email', '2026-12-10 23:08:14.723832+00', '2026-12-10 23:08:14.723889+00', '2026-12-10 23:08:14.723889+00', '931b02e0-6ef5-4227-a3d1-6bba962c63d1'),
	('9485057d-d357-4b61-802f-d631f70bf264', '9485057d-d357-4b61-802f-d631f70bf264', '{"sub": "9485057d-d357-4b61-802f-d631f70bf264", "email": "elgazar23456@example.com", "email_verified": false, "phone_verified": false}', 'email', '2026-12-10 23:13:32.015764+00', '2026-12-10 23:13:32.015819+00', '2026-12-10 23:13:32.015819+00', 'a1fd014b-ff9a-476d-9724-16e91b275676'),
	('f1d0022b-7e61-4722-85d8-90b20cd22310', 'f1d0022b-7e61-4722-85d8-90b20cd22310', '{"sub": "f1d0022b-7e61-4722-85d8-90b20cd22310", "email": "seed1@example.com", "email_verified": false, "phone_verified": false}', 'email', '2026-12-11 18:58:00.760429+00', '2026-12-11 18:58:00.760505+00', '2026-12-11 18:58:00.760505+00', 'd170f257-b574-489d-b1a1-4d5e3899b89f'),
	('337402fd-4be1-4a56-87dd-a3ba19720ff2', '337402fd-4be1-4a56-87dd-a3ba19720ff2', '{"sub": "337402fd-4be1-4a56-87dd-a3ba19720ff2", "email": "seed2@example.com", "email_verified": false, "phone_verified": false}', 'email', '2026-12-11 19:10:16.494153+00', '2026-12-11 19:10:16.494212+00', '2026-12-11 19:10:16.494212+00', '738d4f09-b7ed-4f20-bff7-bf71490aa5a2'),
	('ab135092-c159-4bf6-9fbe-81376410a085', 'ab135092-c159-4bf6-9fbe-81376410a085', '{"sub": "ab135092-c159-4bf6-9fbe-81376410a085", "email": "seed3@example.com", "email_verified": false, "phone_verified": false}', 'email', '2026-12-11 19:10:16.908411+00', '2026-12-11 19:10:16.908458+00', '2026-12-11 19:10:16.908458+00', '1ee35471-1f78-4429-8402-4b80e06f1332');


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."sessions" ("id", "user_id", "created_at", "updated_at", "factor_id", "aal", "not_after", "refreshed_at", "user_agent", "ip", "tag", "oauth_client_id", "refresh_token_hmac_key", "refresh_token_counter", "scopes") VALUES
	('1abea6d4-0a57-4343-9bc4-3cc3ef9b0a15', '9485057d-d357-4b61-802f-d631f70bf264', '2026-12-11 00:31:07.429838+00', '2026-12-11 00:31:07.429838+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '105.34.61.207', NULL, NULL, NULL, NULL, NULL),
	('291fffbb-cbce-419d-b29e-48ba6f34e1a2', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', '2026-12-11 00:01:36.159919+00', '2026-12-11 01:00:16.292467+00', NULL, 'aal1', NULL, '2026-12-11 01:00:16.29236', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '197.32.100.39', NULL, NULL, NULL, NULL, NULL),
	('50060163-eb9b-43e4-af49-2df1106bdb4e', 'f1d0022b-7e61-4722-85d8-90b20cd22310', '2026-12-11 19:13:44.158813+00', '2026-12-11 19:13:44.158813+00', NULL, 'aal1', NULL, NULL, 'node', '196.139.93.70', NULL, NULL, NULL, NULL, NULL);


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."mfa_amr_claims" ("session_id", "created_at", "updated_at", "authentication_method", "id") VALUES
	('291fffbb-cbce-419d-b29e-48ba6f34e1a2', '2026-12-11 00:01:36.215443+00', '2026-12-11 00:01:36.215443+00', 'password', '5017df70-0ae2-4ee9-bda5-87e33e432f59'),
	('1abea6d4-0a57-4343-9bc4-3cc3ef9b0a15', '2026-12-11 00:31:07.474376+00', '2026-12-11 00:31:07.474376+00', 'password', '27544b62-1f35-402c-8e39-e47921e3901d'),
	('50060163-eb9b-43e4-af49-2df1106bdb4e', '2026-12-11 19:13:44.214732+00', '2026-12-11 19:13:44.214732+00', 'password', 'e30752d9-2b85-4360-9323-473a309c6026');


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_recovery_code_sets; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_recovery_codes; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_authorizations; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_client_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_consents; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."refresh_tokens" ("instance_id", "id", "token", "user_id", "revoked", "created_at", "updated_at", "parent", "session_id") VALUES
	('00000000-0000-0000-0000-000000000000', 2, 'k6ng7vk2yd4b', '9485057d-d357-4b61-802f-d631f70bf264', false, '2026-12-11 00:31:07.448392+00', '2026-12-11 00:31:07.448392+00', NULL, '1abea6d4-0a57-4343-9bc4-3cc3ef9b0a15'),
	('00000000-0000-0000-0000-000000000000', 1, 'sa7344wst4y4', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', true, '2026-12-11 00:01:36.193666+00', '2026-12-11 01:00:16.249169+00', NULL, '291fffbb-cbce-419d-b29e-48ba6f34e1a2'),
	('00000000-0000-0000-0000-000000000000', 3, 'itfp5qzucu2i', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', false, '2026-12-11 01:00:16.267615+00', '2026-12-11 01:00:16.267615+00', 'sa7344wst4y4', '291fffbb-cbce-419d-b29e-48ba6f34e1a2'),
	('00000000-0000-0000-0000-000000000000', 4, '5spzk2r225of', 'f1d0022b-7e61-4722-85d8-90b20cd22310', false, '2026-12-11 19:13:44.191402+00', '2026-12-11 19:13:44.191402+00', NULL, '50060163-eb9b-43e4-af49-2df1106bdb4e');


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: scim_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: scim_users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: webauthn_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: webauthn_credentials; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."profiles" ("id", "full_name", "avatar_url", "user_type", "bio", "startup_name", "startup_description", "startup_stage", "portfolio_url", "is_open_to_work", "created_at", "governorate", "city", "university", "faculty", "phone", "specialty", "skills") VALUES
	('267f2629-5cfb-45e3-a427-5bb9847bbfe5', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, false, '2026-12-10 23:08:14.707798+00', NULL, NULL, NULL, NULL, NULL, NULL, '{}'),
	('9485057d-d357-4b61-802f-d631f70bf264', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, false, '2026-12-10 23:13:32.006525+00', NULL, NULL, NULL, NULL, NULL, NULL, '{}'),
	('f1d0022b-7e61-4722-85d8-90b20cd22310', 'أحمد تجريبي', NULL, 'talent', 'مطور ويب', NULL, NULL, NULL, NULL, true, '2026-12-11 18:58:00.712907+00', 'الغربية', NULL, NULL, NULL, NULL, 'تطوير ويب', '{React,Node.js}'),
	('337402fd-4be1-4a56-87dd-a3ba19720ff2', 'سارة تجريبي', NULL, 'founder', 'مؤسسة شركة ناشئة', 'مزرعتي', 'تكنولوجيا زراعية', NULL, NULL, false, '2026-12-11 19:10:16.481936+00', 'القاهرة', NULL, NULL, NULL, NULL, 'تسويق', '{Marketing}'),
	('ab135092-c159-4bf6-9fbe-81376410a085', 'محمود تجريبي', NULL, 'investor', 'مستثمر ملائكي', NULL, NULL, NULL, NULL, false, '2026-12-11 19:10:16.906494+00', 'الإسكندرية', NULL, NULL, NULL, NULL, 'استثمار', '{Fintech}');


--
-- Data for Name: posts; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."posts" ("id", "author_id", "title", "content", "category", "tags", "image_url", "created_at") VALUES
	('00000000-0000-4000-8000-000000000001', 'f1d0022b-7e61-4722-85d8-90b20cd22310', 'ابحث عن شريك تقني', 'محتاجين مطور للانضمام لفريق ناشئ', 'general', '{تطوير,React}', NULL, '2026-12-11 19:10:15.651+00'),
	('00000000-0000-4000-8000-000000000002', '337402fd-4be1-4a56-87dd-a3ba19720ff2', 'إطلاق مزرعتي', 'أول نسخة من منصتنا الزراعية', 'general', '{زراعة}', NULL, '2026-12-11 19:10:15.653+00');


--
-- Data for Name: comments; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: conversations; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."conversations" ("id", "user_one", "user_two", "created_at") VALUES
	('d5a28e16-4745-4425-8594-062f48a32673', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', '9485057d-d357-4b61-802f-d631f70bf264', '2026-12-11 00:24:06.984104+00');


--
-- Data for Name: ecosystem_directory; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."ecosystem_directory" ("id", "name", "type", "description", "website", "created_at", "specialty", "governorate", "tags") VALUES
	('00000000-0000-4000-8000-000000000101', 'حاضنة تجريبية', 'incubator', 'دعم الشركات الناشئة', NULL, '2026-12-11 19:10:17.498911+00', 'تكنولوجيا', 'الغربية', '{احتضان}'),
	('00000000-0000-4000-8000-000000000102', 'صندوق تجريبي', 'investor', 'استثمار مبكر', NULL, '2026-12-11 19:10:17.498911+00', 'Fintech', 'القاهرة', '{تمويل}');


--
-- Data for Name: likes; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: messages; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."messages" ("id", "conversation_id", "sender_id", "content", "created_at", "read_at") VALUES
	('4e0ff05a-87dc-4f22-bcbc-e7f13f229921', 'd5a28e16-4745-4425-8594-062f48a32673', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', 'jojooo tevooo', '2026-12-11 00:26:07.146669+00', '2026-12-11 00:32:53.114801+00'),
	('167635d4-790f-4382-9c4c-7c328727713d', 'd5a28e16-4745-4425-8594-062f48a32673', '267f2629-5cfb-45e3-a427-5bb9847bbfe5', 'helloooooo', '2026-12-11 00:35:02.714431+00', '2026-12-11 00:35:03.490765+00');


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

INSERT INTO "storage"."buckets" ("id", "name", "owner", "created_at", "updated_at", "public", "avif_autodetection", "file_size_limit", "allowed_mime_types", "owner_id", "type", "versioning_status", "lifecycle_configuration", "lifecycle_configuration_generation") VALUES
	('avatars', 'avatars', NULL, '2026-12-10 14:09:48.893472+00', '2026-12-10 14:09:48.893472+00', true, false, NULL, NULL, NULL, 'STANDARD', 'DISABLED', NULL, NULL),
	('post-images', 'post-images', NULL, '2026-12-10 14:09:48.893472+00', '2026-12-10 14:09:48.893472+00', true, false, NULL, NULL, NULL, 'STANDARD', 'DISABLED', NULL, NULL),
	('portfolio-assets', 'portfolio-assets', NULL, '2026-12-10 14:09:48.893472+00', '2026-12-10 14:09:48.893472+00', true, false, NULL, NULL, NULL, 'STANDARD', 'DISABLED', NULL, NULL);


--
-- Data for Name: bucket_lifecycle_states; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: buckets_analytics; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: buckets_vectors; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: lifecycle_abandoned_artifacts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: vector_indexes; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: supabase_auth_admin
--

SELECT pg_catalog.setval('"auth"."refresh_tokens_id_seq"', 4, true);


--
-- PostgreSQL database dump complete
--

-- \unrestrict ZYZzyy0IgXbeZxmAgR8gRrVQePImOFybu13EU1eNGDnwsOHW0VeF2zLMwaTr7FF

RESET ALL;

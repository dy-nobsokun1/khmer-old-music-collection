-- Archive dump made 2026-12-04 05:16 UTC
-- Your schemas, tables, functions, policies, triggers, grants and rows, plus storage bucket settings and policies.
-- No user accounts, no keys, no photo files. Email columns are replaced with placeholders.
begin;
set local check_function_bodies = off;
set local search_path = public, extensions;

create extension if not exists pgcrypto with schema extensions;
create extension if not exists "uuid-ossp" with schema extensions;

CREATE OR REPLACE FUNCTION public.is_reviewer()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (select 1 from public.reviewers where user_id = (select auth.uid()));
$function$
;

CREATE OR REPLACE FUNCTION public.review_entry(entry_id uuid, decision text, note text DEFAULT NULL::text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  -- Check reviewer permission
  IF NOT public.is_reviewer() THEN
    RETURN false;
  END IF;

  -- Validate decision
  IF decision NOT IN ('published', 'returned') THEN
    RETURN false;
  END IF;

  -- Update entry
  UPDATE public.entries
  SET
    status = decision,
    review_note = CASE
      WHEN decision = 'returned' THEN note
      ELSE NULL
    END
  WHERE id = entry_id
    AND status = 'pending';

  RETURN FOUND;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.preserve_entry_owner()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
BEGIN
  IF NEW.owner IS DISTINCT FROM OLD.owner THEN
    RAISE EXCEPTION 'Entry ownership cannot be changed'
      USING errcode = '23514';
  END IF;

  RETURN NEW;
END;
$function$
;

create table public.entries (
  id uuid default gen_random_uuid() not null,
  created_at timestamp with time zone default now() not null,
  owner uuid not null,
  title text not null,
  slug text not null,
  artist text not null,
  release_year integer,
  release_date text,
  pressing text,
  duration text not null,
  genre text not null,
  sub_genres text,
  vinyl_image text,
  theme text not null,
  vinyl boolean not null,
  status text default 'pending'::text not null,
  review_note text,
  constraint entries_pkey PRIMARY KEY (id),
  constraint entries_slug_key UNIQUE (slug)
);

create table public.reviewers (
  user_id uuid not null,
  constraint reviewers_pkey PRIMARY KEY (user_id)
);

create table public.profiles (
  id uuid not null,
  display_name text,
  avatar_path text,
  constraint profiles_pkey PRIMARY KEY (id)
);

insert into public.entries (id, created_at, owner, title, slug, artist, release_year, release_date, pressing, duration, genre, sub_genres, vinyl_image, theme, vinyl, status, review_note) overriding system value select id, created_at, owner, title, slug, artist, release_year, release_date, pressing, duration, genre, sub_genres, vinyl_image, theme, vinyl, status, review_note from json_populate_recordset(null::public.entries, '[{"id":"c925be3c-c49e-4160-a373-378feac3d4e8","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"សំបូរមាស","slug":"som-bour-meas","artist":"ស៊ីន ស៊ីសាមុត (Sinn Sisamouth)","release_year":null,"release_date":"Unknown","pressing":"Olympic · 45-8013-B","duration":"Unknown","genre":"Khmer Traditional","sub_genres":"Kbach Folk, Khmer Folk, Romantic","vinyl_image":"/images/vinyl 2.png","theme":"mustard","vinyl":true,"status":"published","review_note":null}, 
 {"id":"c174316f-0c02-4180-ac77-012e4cef28a1","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"អូនព្រមស្ម័គ្រ","slug":"oun-proam-smuhk","artist":"ហួយ មាស (Huoy Meas)","release_year":1975,"release_date":"Unknown","pressing":"Unknown","duration":"02:13","genre":"Khmer Traditional","sub_genres":"Khmer Folk, Romantic, Traditional","vinyl_image":"/images/vinyl 3.png","theme":"cream","vinyl":true,"status":"published","review_note":null}, 
 {"id":"c50b4ef5-ee9d-4030-bbb8-262adc2fee21","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"ថ្ងៃជ័យ","slug":"tngai-chey","artist":"ស៊ីន ស៊ីសាមុត (Sinn Sisamouth)","release_year":1965,"release_date":"Unknown","pressing":"Unknown","duration":"05:01","genre":"Khmer Traditional","sub_genres":"Khmer Folk, Traditional","vinyl_image":"/images/vinyl 5.png","theme":"deepRed","vinyl":true,"status":"published","review_note":null}, 
 {"id":"f7dff9fb-f6e3-47d8-9686-48ce589e7bbb","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"បេឡា ចា៎ ចា៎ ចា៎","slug":"bela-cha-cha-cha","artist":"ប៉ែន រ៉ន (Pen Ran)","release_year":1966,"release_date":"1966","pressing":"Angkor · 45 RPM Vinyl","duration":"02:55","genre":"Khmer Pop","sub_genres":"Cha Cha Cha, Afro-Cuban, Khmer Golden Era","vinyl_image":"/images/vinyl 6.png","theme":"forest","vinyl":true,"status":"published","review_note":null}, 
 {"id":"643973d3-8fae-40e3-b17a-c826300ce46e","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"អង់តូនីញែតា","slug":"antonietta","artist":"ស៊ីន ស៊ីសាមុត (Sinn Sisamouth)","release_year":1967,"release_date":"Unknown","pressing":"Wat Phnom","duration":"02:33","genre":"Khmer Rock","sub_genres":null,"vinyl_image":"/images/vinyl 7.png","theme":"deepRed","vinyl":true,"status":"published","review_note":null}, 
 {"id":"8c06f63f-d0e4-413a-ba5c-90e95eb60236","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"ម៉ារីណា","slug":"marina","artist":"ស៊ីន ស៊ីសាមុត (Sinn Sisamouth)","release_year":1968,"release_date":"Unknown","pressing":"Wat Phnom Record","duration":"02:45","genre":"Latin","sub_genres":null,"vinyl_image":"/images/vinyl 8.png","theme":"deepRed","vinyl":true,"status":"published","review_note":null}, 
 {"id":"33e5ffcf-ce1e-44ef-bd0a-af4aa4e22c28","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"ស្រឡាញ់ពេញចិត្ត","slug":"love-satisfaction","artist":"ស៊ីន ស៊ីសាមុត (Sinn Sisamouth)","release_year":1966,"release_date":"Unknown","pressing":"Wat Phnom Record","duration":"02:49","genre":"Rock and Roll","sub_genres":null,"vinyl_image":"/images/vinyl 9.png","theme":"forest","vinyl":true,"status":"published","review_note":null}, 
 {"id":"261ce15b-809d-4105-9528-7488fd3c5b19","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"រំពឹង រំពឹង","slug":"rom-ping-rom-ping","artist":"រស់ សេរីសុទ្ធា (Ros Serey Sothea)","release_year":1971,"release_date":"Unknown","pressing":"Monorom","duration":"04:23","genre":"Slow Rock","sub_genres":null,"vinyl_image":"/images/vinyl 11.png","theme":"forest","vinyl":true,"status":"published","review_note":null}, 
 {"id":"370ccfb5-2981-431b-8c73-4222327deef4","created_at":"2026-10-03T16:22:21.259827+00:00","owner":"ae5e2dca-828e-497a-9997-a0844b1e1e55","title":"ចំបុីសៀមរាប","slug":"champey-siemreap","artist":"Sinn Sisamouth (ស៊ីន ស៊ីសាមុត)","release_year":1975,"release_date":null,"pressing":"Wat Phnom Records, catalogue number 45-5084","duration":"2:42","genre":"Latin","sub_genres":null,"vinyl_image":"https://hqnkktyhdskhajyizcwk.supabase.co/storage/v1/object/public/photos/ae5e2dca-828e-497a-9997-a0844b1e1e55/43ca8f5e-f467-4fba-92b4-840061502848.jpg","theme":"cream","vinyl":true,"status":"published","review_note":null}, 
 {"id":"1d65f31d-6bc2-47f3-8eb0-e029d7e15847","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"អូនចង់រាំលេង","slug":"oun-chong-rom-leng","artist":"រស់ សេរីសុទ្ធា (Ros Sereysothea)","release_year":1970,"release_date":"Unknown","pressing":"Thas Meas Record","duration":"3:16","genre":"Cambodian Vintage Rock","sub_genres":null,"vinyl_image":"/images/vinyl 10.png","theme":"deepRed","vinyl":true,"status":"published","review_note":null}, 
 {"id":"007cbbc7-631f-4562-94b4-791dd60e0e66","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"មករាំជាមួយច័ន្ទឆាយា","slug":"mok-rom-chea-muoy-chan-chhaya","artist":"ស៊ីន ស៊ីសាមុត (Sinn Sisamouth)","release_year":1975,"release_date":"Unknown","pressing":"Unknown","duration":"02:32","genre":"Khmer Pop","sub_genres":"Cha Cha Cha, Afro-Cuban, Khmer Golden Era","vinyl_image":"/images/vinyl 1.png","theme":"forest","vinyl":true,"status":"published","review_note":null}, 
 {"id":"057a8906-e74e-4e44-a51b-b9f7f7d2afec","created_at":"2026-09-26T10:56:18.44866+00:00","owner":"66327821-9a12-45ee-8736-226b275401cd","title":"សូមបងឡើងរាំ","slug":"som-bong-lerng-rom","artist":"ប៉ែន រ៉ន (Pen Ran)","release_year":1975,"release_date":"Unknown","pressing":"វិមានឯករាជ្យ · 45-2970 · Side A","duration":"02:48","genre":"Khmer Pop","sub_genres":"Cha Cha Cha, Afro-Cuban, Khmer Golden Era","vinyl_image":"/images/vinyl 4.png","theme":"forest","vinyl":true,"status":"published","review_note":null}, 
 {"id":"e23713b1-f74c-4f62-9fb7-e2b21dcbaec1","created_at":"2026-10-25T11:49:38.576289+00:00","owner":"2f083a23-7f84-4567-b2d6-fe6777227729","title":"បទចម្រៀងសាកល្បង","slug":"security-test-pending-20261025-01","artist":"ស៊ីន ស៊ីសាមុត (Sinn Sisamouth)","release_year":1965,"release_date":null,"pressing":null,"duration":"02:32","genre":"Khmer Pop","sub_genres":null,"vinyl_image":"/images/vinyl 1.png","theme":"forest","vinyl":true,"status":"returned","review_note":null}, 
 {"id":"903749ae-a4e9-4857-99c0-12a418e7535d","created_at":"2026-11-23T03:01:25.936506+00:00","owner":"e7fe3b71-263b-44bd-8893-4822f196d769","title":"មុំមាសស្នេហ៍","slug":"mom-meas-sneh","artist":"Sinn Sisamouth (ស៊ីន ស៊ីសាមុត)","release_year":1970,"release_date":null,"pressing":"ភួងម្លិះ (Phourng Mliss), Y 1971","duration":"3:15","genre":"Khmer Pop","sub_genres":null,"vinyl_image":"https://hqnkktyhdskhajyizcwk.supabase.co/storage/v1/object/public/photos/e7fe3b71-263b-44bd-8893-4822f196d769/dd1070ee-b654-4f6b-8a0c-7616dabeca06.jpg","theme":"forest","vinyl":true,"status":"published","review_note":null}, 
 {"id":"e4b88398-f2e3-4dad-91d8-71931afa2608","created_at":"2026-11-08T03:19:57.875651+00:00","owner":"42c41e4f-d8ca-4339-ac87-32a4d4190a7a","title":"នារី High Show","slug":"high-show2","artist":"Thanz - សុថាន","release_year":null,"release_date":null,"pressing":null,"duration":"1:58","genre":"Rock and Roll","sub_genres":null,"vinyl_image":"https://hqnkktyhdskhajyizcwk.supabase.co/storage/v1/object/public/photos/42c41e4f-d8ca-4339-ac87-32a4d4190a7a/f00ed6ed-8905-45b9-87d3-baa2634ca0fc.png","theme":"cream","vinyl":true,"status":"returned","review_note":"This is not it big dawg"}, 
 {"id":"e066b81f-452c-45c0-a5d6-25bcb10f2131","created_at":"2026-11-08T02:58:18.258525+00:00","owner":"e00508d6-9b3c-4faf-9b87-ef45fd546abb","title":"ដាក់សេ្នហ៍","slug":"enchant","artist":"Nick IT","release_year":1988,"release_date":null,"pressing":null,"duration":"2:45","genre":"Khmer Pop","sub_genres":null,"vinyl_image":"https://hqnkktyhdskhajyizcwk.supabase.co/storage/v1/object/public/photos/e00508d6-9b3c-4faf-9b87-ef45fd546abb/31f8ce1f-24cc-4b1f-aada-0742f6fd58c0.jpg","theme":"charcoal","vinyl":true,"status":"returned","review_note":"this is wrong"}, 
 {"id":"4df0ebf8-3bfc-412a-b1b8-ac77aa29ae40","created_at":"2026-11-08T05:40:42.261451+00:00","owner":"42c41e4f-d8ca-4339-ac87-32a4d4190a7a","title":"នារី High Show V2","slug":"high-show-v2","artist":"Thanz","release_year":null,"release_date":null,"pressing":null,"duration":"2:05","genre":"Khmer Rock","sub_genres":null,"vinyl_image":"https://hqnkktyhdskhajyizcwk.supabase.co/storage/v1/object/public/photos/42c41e4f-d8ca-4339-ac87-32a4d4190a7a/fbfa3df7-fc3d-420d-8db0-639797668670.png","theme":"cream","vinyl":true,"status":"returned","review_note":"this is not a valid entries"}]');

insert into public.reviewers (user_id) overriding system value select user_id from json_populate_recordset(null::public.reviewers, '[{"user_id":"06d79acb-2f29-4684-ae90-222a19b541bd"}, 
 {"user_id":"66327821-9a12-45ee-8736-226b275401cd"}]');

insert into public.profiles (id, display_name, avatar_path) overriding system value select id, display_name, avatar_path from json_populate_recordset(null::public.profiles, '[{"id":"66327821-9a12-45ee-8736-226b275401cd","display_name":"Nobsokun","avatar_path":"66327821-9a12-45ee-8736-226b275401cd/01c1dea0-ddd0-49e6-9d1b-33abd399ad3c.jpg"}, 
 {"id":"e7fe3b71-263b-44bd-8893-4822f196d769","display_name":"Michael","avatar_path":"e7fe3b71-263b-44bd-8893-4822f196d769/0bd76d31-3155-436e-a51a-f311129ea109.jpg"}]');

alter table public.entries add constraint entries_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'published'::text, 'returned'::text]))) NOT VALID;
alter table public.profiles add constraint profiles_display_name_check CHECK (((display_name IS NULL) OR ((display_name = btrim(display_name)) AND ((char_length(display_name) >= 1) AND (char_length(display_name) <= 80))))) NOT VALID;
alter table public.profiles add constraint profiles_check CHECK (((avatar_path IS NULL) OR (avatar_path ~ (('^'::text || (id)::text) || '/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}[.](jpg|png|webp)$'::text)))) NOT VALID;
alter table public.entries add constraint entries_owner_fkey FOREIGN KEY (owner) REFERENCES auth.users(id) NOT VALID;
alter table public.reviewers add constraint reviewers_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) NOT VALID;
alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE NOT VALID;

alter table public.entries enable row level security;
alter table public.reviewers enable row level security;
alter table public.profiles enable row level security;

drop policy if exists "anyone can read published entries" on public.entries;
create policy "anyone can read published entries" on public.entries as PERMISSIVE for SELECT to public
  using (((status = 'published'::text) OR (( SELECT auth.uid() AS uid) = owner) OR ( SELECT is_reviewer() AS is_reviewer)));

drop policy if exists "owners add their own entries" on public.entries;
create policy "owners add their own entries" on public.entries as PERMISSIVE for INSERT to authenticated
  with check (((( SELECT auth.uid() AS uid) = owner) AND (status = 'pending'::text)));

drop policy if exists "owners delete their own entries" on public.entries;
create policy "owners delete their own entries" on public.entries as PERMISSIVE for DELETE to public
  using ((auth.uid() = owner));

drop policy if exists "owners edit their own entries" on public.entries;
create policy "owners edit their own entries" on public.entries as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = owner))
  with check (((( SELECT auth.uid() AS uid) = owner) AND ((status = 'pending'::text) OR ( SELECT is_reviewer() AS is_reviewer))));

drop policy if exists archive_profile_insert on public.profiles;
create policy archive_profile_insert on public.profiles as PERMISSIVE for INSERT to authenticated
  with check ((id = ( SELECT auth.uid() AS uid)));

drop policy if exists archive_profile_read on public.profiles;
create policy archive_profile_read on public.profiles as PERMISSIVE for SELECT to anon, authenticated
  using (true);

drop policy if exists archive_profile_update on public.profiles;
create policy archive_profile_update on public.profiles as PERMISSIVE for UPDATE to authenticated
  using ((id = ( SELECT auth.uid() AS uid)))
  with check ((id = ( SELECT auth.uid() AS uid)));

drop policy if exists archive_avatar_guard on storage.objects;
create policy archive_avatar_guard on storage.objects as RESTRICTIVE for ALL to public
  using (((bucket_id <> 'avatars'::text) OR ((( SELECT auth.uid() AS uid))::text = (storage.foldername(name))[1])))
  with check (((bucket_id <> 'avatars'::text) OR (name ~ (('^'::text || (( SELECT auth.uid() AS uid))::text) || '/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}[.](jpg|png|webp)$'::text))));

drop policy if exists archive_avatar_owner on storage.objects;
create policy archive_avatar_owner on storage.objects as PERMISSIVE for ALL to authenticated
  using (((bucket_id = 'avatars'::text) AND ((( SELECT auth.uid() AS uid))::text = (storage.foldername(name))[1])))
  with check (((bucket_id = 'avatars'::text) AND (name ~ (('^'::text || (( SELECT auth.uid() AS uid))::text) || '/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}[.](jpg|png|webp)$'::text))));

drop policy if exists "contributors delete their own photos" on storage.objects;
create policy "contributors delete their own photos" on storage.objects as PERMISSIVE for DELETE to authenticated
  using (((bucket_id = 'photos'::text) AND ((storage.foldername(name))[1] = ( SELECT (auth.uid())::text AS uid))));

drop policy if exists "contributors upload into their own folder" on storage.objects;
create policy "contributors upload into their own folder" on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'photos'::text) AND ((storage.foldername(name))[1] = ( SELECT (auth.uid())::text AS uid))));

CREATE TRIGGER preserve_entry_owner AFTER UPDATE ON public.entries FOR EACH ROW EXECUTE FUNCTION preserve_entry_owner();

revoke all on table public.entries from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to authenticated;
revoke all on table public.reviewers from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.reviewers to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.reviewers to authenticated;
revoke all on table public.profiles from anon, authenticated;

revoke all on function is_reviewer() from public, anon, authenticated;
grant execute on function is_reviewer() to public;
grant execute on function is_reviewer() to anon;
grant execute on function is_reviewer() to authenticated;
revoke all on function review_entry(uuid,text,text) from public, anon, authenticated;
grant execute on function review_entry(uuid,text,text) to authenticated;
revoke all on function preserve_entry_owner() from public, anon, authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('avatars', 'avatars', 't', '5242880', '{image/jpeg,image/png,image/webp}') on conflict (id) do nothing;
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('photos', 'photos', 't', '5242880', '{image/jpeg,image/png,image/webp}') on conflict (id) do nothing;

commit;
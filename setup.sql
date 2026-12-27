-- التوقيت +03 (دمشق). غيّره إذا توقيتكم مختلف.
create table settings(id int primary key default 1 check(id=1), vote_from timestamptz not null, vote_until timestamptz not null);
insert into settings values(1,'2026-12-29 08:00+03','2027-01-01 00:00+03');
create table admins(id uuid primary key);
create table profiles(id uuid primary key references auth.users on delete cascade,
  name text not null, bio text, avatar text check(avatar like 'https://%'),
  linkedin text check(linkedin ~ '^https://([a-z]+\.)?linkedin\.com/'), instagram text);
create table posts(id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles on delete cascade, day int not null check(day between 1 and 12),
  url text not null check(url ~ '^https://([a-z]+\.)?linkedin\.com/'), shot text check(shot like 'https://%'), unique(user_id,day));
create table votes(voter uuid not null references auth.users, category text check(category in ('post','idea','heart','hook','avatar')),
  owner uuid not null references profiles on delete cascade, post_id uuid references posts on delete cascade,
  primary key(voter,category));

create function is_admin() returns boolean language sql security definer set search_path=public as
$$select exists(select 1 from admins where id=auth.uid())$$;
create function editing() returns boolean language sql security definer set search_path=public as
$$select now() < vote_from from settings$$;
create function voting() returns boolean language sql security definer set search_path=public as
$$select now() >= vote_from and now() < vote_until from settings$$;

alter table settings enable row level security; alter table admins enable row level security;
alter table profiles enable row level security; alter table posts enable row level security; alter table votes enable row level security;
create policy r on settings for select using(true);
create policy a on settings for update using(is_admin());
create policy r on profiles for select using(true);
create policy i on profiles for insert with check(id=auth.uid() and editing());
create policy u on profiles for update using(id=auth.uid() and editing());
create policy d on profiles for delete using(is_admin());
create policy r on posts for select using(true);
create policy i on posts for insert with check(user_id=auth.uid() and editing());
create policy u on posts for update using(user_id=auth.uid() and editing()) with check(user_id=auth.uid());
create policy d on posts for delete using(is_admin() or (user_id=auth.uid() and editing()));
create policy r on votes for select using(voter=auth.uid());
create policy i on votes for insert with check(voter=auth.uid() and owner<>auth.uid() and voting()
  and ((category='avatar' and post_id is null) or exists(select 1 from posts p where p.id=post_id and p.user_id=owner)));
create policy d on votes for delete using(voter=auth.uid() and voting());

-- النتائج: للجميع بعد إغلاق التصويت، وللأدمن بأي وقت
create function results() returns table(category text, owner uuid, post_id uuid, n bigint)
language sql security definer set search_path=public as
$$select category, owner, post_id, count(*) from votes
  where is_admin() or (select now()>=vote_until from settings) group by 1,2,3$$;

insert into storage.buckets(id,name,public) values('media','media',true);
create policy up on storage.objects for insert to authenticated
  with check(bucket_id='media' and (storage.foldername(name))[1]=auth.uid()::text and public.editing());

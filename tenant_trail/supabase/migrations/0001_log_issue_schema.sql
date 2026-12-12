create extension if not exists pgcrypto;

do $$
declare
  missing_items text[] := array[]::text[];
begin
  if to_regclass('public.profiles') is null then
    missing_items := array_append(missing_items, 'table public.profiles');
  else
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'profiles' and column_name = 'id'
    ) then
      missing_items := array_append(missing_items, 'public.profiles.id');
    end if;
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'profiles' and column_name = 'full_name'
    ) then
      missing_items := array_append(missing_items, 'public.profiles.full_name');
    end if;
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'profiles' and column_name = 'avatar_url'
    ) then
      missing_items := array_append(missing_items, 'public.profiles.avatar_url');
    end if;
  end if;

  if to_regclass('public.units') is null then
    missing_items := array_append(missing_items, 'table public.units');
  else
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'units' and column_name = 'id'
    ) then
      missing_items := array_append(missing_items, 'public.units.id');
    end if;
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'units' and column_name = 'landlord_id'
    ) then
      missing_items := array_append(missing_items, 'public.units.landlord_id');
    end if;
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'units' and column_name = 'unit_number'
    ) then
      missing_items := array_append(missing_items, 'public.units.unit_number');
    end if;
  end if;

  if to_regclass('public.unit_members') is null then
    missing_items := array_append(missing_items, 'table public.unit_members');
  else
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'unit_members' and column_name = 'unit_id'
    ) then
      missing_items := array_append(missing_items, 'public.unit_members.unit_id');
    end if;
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'unit_members' and column_name = 'tenant_id'
    ) then
      missing_items := array_append(missing_items, 'public.unit_members.tenant_id');
    end if;
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'unit_members' and column_name = 'status'
    ) then
      missing_items := array_append(missing_items, 'public.unit_members.status');
    end if;
  end if;

  if array_length(missing_items, 1) is not null then
    raise exception
      'Cannot apply P4 Log Issue migration: missing P1/P2/P3 prerequisite schema item(s): %. Apply canonical profiles/units/unit_members migrations first.',
      array_to_string(missing_items, ', ');
  end if;
end;
$$;

create sequence if not exists public.issue_ticket_seq start 1;

create table if not exists public.issues (
  id uuid primary key default gen_random_uuid(),
  ticket_no text not null default '',
  unit_id uuid not null references public.units(id) on delete cascade,
  reported_by uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  category text not null,
  description text not null default '',
  urgency text not null check (urgency in ('low', 'mid', 'high')),
  status text not null default 'reported'
    check (status in ('reported', 'acknowledged', 'scheduled', 'in_progress', 'resolved', 'declined')),
  is_draft boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists issues_unit_draft_created_idx
  on public.issues (unit_id, is_draft, created_at desc);

create index if not exists issues_author_draft_updated_idx
  on public.issues (reported_by, is_draft, updated_at desc);

create table if not exists public.issue_photos (
  id uuid primary key default gen_random_uuid(),
  issue_id uuid not null references public.issues(id) on delete cascade,
  storage_path text not null unique,
  uploaded_by uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists issue_photos_issue_id_idx
  on public.issue_photos (issue_id, created_at asc);

create or replace function public.set_issue_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_issues_updated_at on public.issues;
create trigger trg_issues_updated_at
  before update on public.issues
  for each row
  execute function public.set_issue_updated_at();

create or replace function public.guard_issue_update()
returns trigger
language plpgsql
as $$
begin
  if new.id <> old.id then
    raise exception 'Issue id cannot be changed.';
  end if;

  if new.reported_by <> old.reported_by then
    raise exception 'Issue author (reported_by) cannot be changed.';
  end if;

  if new.created_at <> old.created_at then
    raise exception 'Issue created_at timestamp cannot be changed.';
  end if;

  if old.is_draft = false and new.is_draft = true then
    raise exception 'Published issues cannot be reverted to drafts.';
  end if;

  if old.is_draft = false and new.unit_id <> old.unit_id then
    raise exception 'Issue unit_id cannot be changed after publishing.';
  end if;

  if old.is_draft = true and new.is_draft = false then
    if new.unit_id <> old.unit_id then
      raise exception 'Publishing a draft cannot change unit_id.';
    end if;
    if new.status <> 'reported' then
      raise exception 'Published drafts must start with status = reported.';
    end if;
    if coalesce(trim(new.title), '') = ''
       or coalesce(trim(new.category), '') = ''
       or char_length(trim(new.description)) < 10 then
      raise exception 'Draft must have title, category, and at least 10 characters of description before publishing.';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_issues_guard_update on public.issues;
create trigger trg_issues_guard_update
  before update on public.issues
  for each row
  execute function public.guard_issue_update();

create or replace function public.assign_issue_ticket_no()
returns trigger
language plpgsql
as $$
begin
  if new.is_draft = false and coalesce(new.ticket_no, '') = '' then
    new.ticket_no := 'TT-' || lpad(nextval('public.issue_ticket_seq')::text, 4, '0');
  end if;
  return new;
end;
$$;

drop trigger if exists trg_issues_ticket_no on public.issues;
create trigger trg_issues_ticket_no
  before insert or update on public.issues
  for each row
  execute function public.assign_issue_ticket_no();

create or replace function public.user_can_access_unit(target_unit_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select
    exists (
      select 1
      from public.units u
      where u.id = target_unit_id
        and u.landlord_id = auth.uid()
    )
    or exists (
      select 1
      from public.unit_members um
      where um.unit_id = target_unit_id
        and um.tenant_id = auth.uid()
        and um.status = 'active'
    );
$$;

create or replace function public.user_can_read_issue(target_issue_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.issues i
    where i.id = target_issue_id
      and (
        (i.is_draft = true and i.reported_by = auth.uid())
        or (i.is_draft = false and public.user_can_access_unit(i.unit_id))
      )
  );
$$;

create or replace function public.user_can_upload_issue_photo(target_issue_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.issues i
    where i.id = target_issue_id
      and (
        (i.is_draft = true and i.reported_by = auth.uid())
        or (i.is_draft = false and public.user_can_access_unit(i.unit_id))
      )
  );
$$;

alter table public.issues enable row level security;
alter table public.issue_photos enable row level security;

drop policy if exists "issues_select_policy" on public.issues;
create policy "issues_select_policy"
  on public.issues
  for select
  to authenticated
  using (
    (is_draft = true and reported_by = auth.uid())
    or (is_draft = false and public.user_can_access_unit(unit_id))
  );

drop policy if exists "issues_insert_policy" on public.issues;
create policy "issues_insert_policy"
  on public.issues
  for insert
  to authenticated
  with check (
    reported_by = auth.uid()
    and is_draft = true
    and status = 'reported'
    and coalesce(ticket_no, '') = ''
    and public.user_can_access_unit(unit_id)
  );

drop policy if exists "issues_update_own_draft_policy" on public.issues;
create policy "issues_update_own_draft_policy"
  on public.issues
  for update
  to authenticated
  using (
    is_draft = true
    and reported_by = auth.uid()
  )
  with check (
    reported_by = auth.uid()
    and status = 'reported'
    and public.user_can_access_unit(unit_id)
  );

drop policy if exists "issues_delete_own_draft_policy" on public.issues;
create policy "issues_delete_own_draft_policy"
  on public.issues
  for delete
  to authenticated
  using (
    is_draft = true
    and reported_by = auth.uid()
  );

drop policy if exists "issue_photos_select_policy" on public.issue_photos;
create policy "issue_photos_select_policy"
  on public.issue_photos
  for select
  to authenticated
  using (public.user_can_read_issue(issue_id));

drop policy if exists "issue_photos_insert_policy" on public.issue_photos;
create policy "issue_photos_insert_policy"
  on public.issue_photos
  for insert
  to authenticated
  with check (
    uploaded_by = auth.uid()
    and public.user_can_upload_issue_photo(issue_id)
  );

drop policy if exists "issue_photos_delete_own_draft_policy" on public.issue_photos;
create policy "issue_photos_delete_own_draft_policy"
  on public.issue_photos
  for delete
  to authenticated
  using (
    uploaded_by = auth.uid()
    and exists (
      select 1
      from public.issues i
      where i.id = issue_photos.issue_id
        and i.is_draft = true
        and i.reported_by = auth.uid()
    )
  );

insert into storage.buckets (id, name, public)
values ('issue-photos', 'issue-photos', false)
on conflict (id) do update set public = false;

drop policy if exists "issue_photos_storage_select" on storage.objects;
create policy "issue_photos_storage_select"
  on storage.objects
  for select
  to authenticated
  using (
    bucket_id = 'issue-photos'
    and array_length(storage.foldername(name), 1) = 1
    and name ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|jpeg|png|webp)$'
    and public.user_can_read_issue(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "issue_photos_storage_insert" on storage.objects;
create policy "issue_photos_storage_insert"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'issue-photos'
    and array_length(storage.foldername(name), 1) = 1
    and name ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|jpeg|png|webp)$'
    and public.user_can_upload_issue_photo(((storage.foldername(name))[1])::uuid)
  );

drop policy if exists "issue_photos_storage_delete" on storage.objects;
create policy "issue_photos_storage_delete"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'issue-photos'
    and array_length(storage.foldername(name), 1) = 1
    and name ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|jpeg|png|webp)$'
    and exists (
      select 1
      from public.issues i
      where i.id = ((storage.foldername(name))[1])::uuid
        and i.is_draft = true
        and i.reported_by = auth.uid()
    )
  );

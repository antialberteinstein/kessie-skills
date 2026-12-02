# Authorization patterns by platform

## Postgres / Supabase (RLS)

```sql
begin;
create table public.items (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 category_id uuid not null,
 amount bigint not null check (amount > 0),
 created_at timestamptz default clock_timestamp(),
 unique(owner_id, id),
 foreign key(owner_id, category_id) references public.categories(owner_id, id)  -- blocks cross-account references
);
alter table public.items enable row level security;
create policy own_items on public.items for all to authenticated
 using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);

create function public.keep_created_at() returns trigger language plpgsql set search_path = '' as $$
begin
 if tg_op = 'INSERT' then new.created_at = pg_catalog.clock_timestamp(); else new.created_at = old.created_at; end if;
 return new;
end $$;
create trigger items_created_at before insert or update on public.items for each row execute function public.keep_created_at();
revoke execute on function public.keep_created_at() from public;
grant select, insert, update, delete on public.items to authenticated;
commit;
```

Test (run on an isolated Postgres, after bootstrapping a simulated `auth.users`, an `auth.uid()` that reads `request.jwt.claim.sub`, and the `authenticated`/`anon` roles):

```sql
\set ON_ERROR_STOP on
begin;
-- seed 2 users + categories
set local role authenticated;
set local request.jwt.claim.sub = '<owner-uuid>';
do $$ begin
  -- valid insert; then: if (select count(*) from public.items) <> 1 then raise exception '...'; end if;
  -- reference another user's category → expect foreign_key_violation
end $$;
set local request.jwt.claim.sub = '<other-uuid>';
do $$ begin
  if exists(select 1 from public.items) then raise exception 'Other user can read'; end if;
end $$;
reset role; set local role anon;
do $$ begin perform 1 from public.items; raise exception 'Anon can read';
exception when insufficient_privilege then null; end $$;
reset role; rollback;
\echo 'items authz passed'
```

Note: a PostgREST upsert runs BEFORE INSERT and then BEFORE UPDATE on conflict, so the trigger that keeps `created_at` must handle both.

## Firebase (Firestore Security Rules)

```
match /users/{uid}/items/{itemId} {
  allow read, delete: if request.auth != null && request.auth.uid == uid;
  allow create, update: if request.auth != null && request.auth.uid == uid
    && request.resource.data.amount is int && request.resource.data.amount > 0
    && exists(/databases/$(database)/documents/users/$(uid)/categories/$(request.resource.data.categoryId))
    && (resource == null || request.resource.data.createdAt == resource.data.createdAt);
}
```

Test with `@firebase/rules-unit-testing` on the Emulator Suite: the owner is allowed; another user is denied; signed-out is denied; wrongly typed data is denied; `createdAt` can't be changed.

## Custom backend (REST/RPC)

- Auth middleware attaches `userId` to the context. **Every query** has a `where owner_id = :userId` condition, wrapped in a repository so it can't be forgotten.
- DB constraints as above (composite FK, check). Never trust an `owner_id` sent by the client; always take it from the token.
- API tests: 401 without a token; 404 (not 403, to avoid revealing existence) when accessing someone else's record; 422 for invalid data.

## Minimum authorization test list (all platforms)

- [ ] Owner: can create, read, update, delete.
- [ ] Others: can't read, update or delete the owner's records.
- [ ] Can't create a record pointing to someone else's resource.
- [ ] Anonymous: denied.
- [ ] Business constraints block invalid data at the data layer.
- [ ] Immutable fields (created_at, owner) can't change through update or upsert.
- [ ] Privileged functions or endpoints: only allowed roles can call them.

## Many users sharing data (team / organization / tenant)

Data belongs to the organization, not to individuals. Read and write rights follow **membership** and role.

```sql
begin;
create table public.orgs (id uuid primary key default gen_random_uuid(), name text not null);
create table public.memberships (
 org_id uuid not null references public.orgs(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 role text not null check (role in ('owner','admin','member')),
 primary key (org_id, user_id)
);
create table public.projects (
 id uuid primary key default gen_random_uuid(),
 org_id uuid not null references public.orgs(id) on delete cascade,
 name text not null
);
-- Security definer helpers avoid recursive RLS on memberships.
create function public.is_member(target uuid) returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.memberships m where m.org_id = target and m.user_id = (select auth.uid()))
$$;
create function public.has_role(target uuid, roles text[]) returns boolean language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.memberships m where m.org_id = target and m.user_id = (select auth.uid()) and m.role = any(roles))
$$;
revoke execute on function public.is_member(uuid), public.has_role(uuid, text[]) from public;
grant execute on function public.is_member(uuid), public.has_role(uuid, text[]) to authenticated;
alter table public.orgs enable row level security;
alter table public.memberships enable row level security;
alter table public.projects enable row level security;
create policy org_read on public.orgs for select to authenticated using (public.is_member(id));
create policy membership_read on public.memberships for select to authenticated using (public.is_member(org_id));
create policy membership_manage on public.memberships for all to authenticated
 using (public.has_role(org_id, array['owner','admin'])) with check (public.has_role(org_id, array['owner','admin']));
create policy project_read on public.projects for select to authenticated using (public.is_member(org_id));
create policy project_write on public.projects for insert to authenticated with check (public.is_member(org_id));
create policy project_update on public.projects for update to authenticated using (public.is_member(org_id)) with check (public.is_member(org_id));
create policy project_delete on public.projects for delete to authenticated using (public.has_role(org_id, array['owner','admin']));
grant select, insert, update, delete on public.orgs, public.memberships, public.projects to authenticated;
commit;
```

Additional required tests: members can read their organization's data · **outsiders see nothing** · a member can't delete (only owner/admin) · a member can't raise their own role · a record can't be moved to an organization you don't belong to (`with check`) · leaving the organization revokes access immediately. Creating an organization together with its first owner membership should go through an RPC (security definer) so it is atomic.

Firebase: store `members/{uid}: role` in the organization document, and have the rule check `get(/databases/$(database)/documents/orgs/$(orgId)).data.members[request.auth.uid]`. Custom backend: middleware loads the membership, and queries always filter by the `org_id` taken from the membership, never from data the client sends.

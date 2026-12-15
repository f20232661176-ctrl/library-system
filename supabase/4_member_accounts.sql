-- Run once on an existing database to enable member registration and sign-in.
create table if not exists member_accounts (
  member_id     int primary key references members(member_id) on delete cascade,
  email         text not null unique,
  password_hash text not null
);

alter table member_accounts enable row level security;
revoke all on member_accounts from anon, authenticated;
grant select, insert, update, delete on member_accounts to service_role;
grant usage, select on all sequences in schema public to service_role;

notify pgrst, 'reload schema';

create table if not exists public.jobs (
  id text primary key,
  is_published boolean not null default false,
  published_at timestamptz not null default now(),
  job_data jsonb not null,
  constraint jobs_data_is_object
    check (jsonb_typeof(job_data) = 'object'),
  constraint jobs_data_id_matches
    check (job_data ->> 'id' = id)
);

create index if not exists jobs_published_at_idx
  on public.jobs (published_at desc)
  where is_published = true;

alter table public.jobs enable row level security;

revoke insert, update, delete on public.jobs from anon, authenticated;
grant select on public.jobs to anon, authenticated;

create policy "Anyone can read published jobs"
  on public.jobs
  for select
  to anon, authenticated
  using (is_published = true);

with p as (
  insert into public.projects (account_id, name, token_hash, token_prefix)
  values
    ('64c6a1f6-ba4d-4659-992b-c62272b1ba9c', 'Project Alpha', md5(random()::text), 'agnt_alpha'),
    ('64c6a1f6-ba4d-4659-992b-c62272b1ba9c', 'Project Beta',  md5(random()::text), 'agnt_beta')
  returning id, name
),
a as (select id from p where name = 'Project Alpha'),
b as (select id from p where name = 'Project Beta'),
la as (
  insert into public.logs (project_id, level, message, metadata, logged_at, received_at)
  select
    (select id from a),
    (array['info', 'warn', 'error', 'debug'])[1 + (g % 4)],
    'Alpha log #' || g,
    jsonb_build_object('seq', g),
    now() - (g * interval '3 minutes'),
    now() - (g * interval '3 minutes')
  from generate_series(1, 21) as g
  returning 1
),
lb as (
  insert into public.logs (project_id, level, message, metadata, logged_at, received_at)
  select
    (select id from b),
    (array['info', 'warn', 'error', 'debug'])[1 + (g % 4)],
    'Beta log #' || g,
    jsonb_build_object('seq', g),
    now() - (g * interval '2 minutes'),
    now() - (g * interval '2 minutes')
  from generate_series(1, 35) as g
  returning 1
)
select (select count(*) from la) as alpha_logs,
       (select count(*) from lb) as beta_logs;

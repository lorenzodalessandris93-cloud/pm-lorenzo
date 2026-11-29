-- ===================================================================
-- PM Lorenzo — struttura del database
-- Da lanciare UNA VOLTA in Supabase: menu "SQL Editor" -> "New query",
-- incolla tutto, premi "Run".
-- Si può rilanciare senza danni: non cancella nulla.
-- ===================================================================

-- ---------- 1. Tabelle ----------

create table if not exists public.incarichi (
  id             text primary key,
  user_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  titolo         text not null default '',
  cartella       text not null default 'grownnectia',
  importo        numeric(12,2) not null default 0,
  data_inizio    date,
  data_fine      date,
  ore_settimana  numeric(6,2) not null default 0,
  ore_tracciate  numeric(8,2) not null default 0,
  note           text not null default '',
  incassato      boolean not null default false,
  data_incasso   date,
  esempio        boolean not null default false,
  creato_il      timestamptz not null default now()
);

create table if not exists public.tasks (
  id           text primary key,
  user_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  titolo       text not null default '',
  cartella     text not null default 'grownnectia',
  data         date,
  ore          numeric(6,2) not null default 0,
  priorita     text not null default 'media',
  fatto        boolean not null default false,
  tipo         text not null default 'task',          -- 'task' oppure 'ore'
  incarico_id  text,
  esempio      boolean not null default false,
  creato_il    timestamptz not null default now()
);

create table if not exists public.budget (
  id           text primary key,
  user_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  descrizione  text not null default '',
  tipo         text not null default 'uscita',        -- 'uscita' oppure 'entrata'
  importo      numeric(12,2) not null default 0,
  categoria    text not null default 'Altro',
  ricorrenza   text not null default 'mensile',       -- mensile | trimestrale | semestrale | annuale | una tantum
  data_inizio  date,
  data_fine    date,
  esempio      boolean not null default false,
  creato_il    timestamptz not null default now()
);

create table if not exists public.config (
  id              text primary key,
  user_id         uuid not null default auth.uid() references auth.users(id) on delete cascade,
  saldo_iniziale  numeric(12,2) not null default 0
);

create table if not exists public.fatture (
  id                text primary key,
  user_id           uuid not null default auth.uid() references auth.users(id) on delete cascade,
  tipo              text not null default 'ricavo',     -- 'ricavo' (emessa) oppure 'costo' (ricevuta)
  numero            text not null default '',
  data              date,
  controparte       text not null default '',
  piva_controparte  text not null default '',
  descrizione       text not null default '',
  totale            numeric(12,2) not null default 0,   -- forfettario: è quanto incassi o paghi
  scadenza          date,
  pagata            boolean not null default false,
  data_pagamento    date,
  collegamento      text not null default '',           -- 'inc:<id>' o 'voce:<id>': sostituisce quella previsione
  file_ref          text not null default '',           -- percorso del PDF nello spazio "fatture"
  file_nome         text not null default '',
  esempio           boolean not null default false,
  creato_il         timestamptz not null default now()
);

-- Attività dei progetti (registro in stile Productive): una riga per ogni
-- aggiornamento di un incarico, con la voce scelta dal menu a tendina.
create table if not exists public.attivita (
  id             text primary key,
  user_id        uuid not null default auth.uid() references auth.users(id) on delete cascade,
  incarico_id    text not null default '',            -- l'incarico (progetto) a cui appartiene
  attivita       text not null default '',            -- voce scelta dal menu a tendina
  aggiornamento  text not null default '',
  data_inizio    date,
  creato_il      timestamptz not null default now()
);

create index if not exists incarichi_user_idx on public.incarichi(user_id);
create index if not exists attivita_user_idx  on public.attivita(user_id, incarico_id);
create index if not exists fatture_user_idx   on public.fatture(user_id, data);
create index if not exists tasks_user_idx     on public.tasks(user_id);
create index if not exists tasks_data_idx     on public.tasks(user_id, data);
create index if not exists budget_user_idx    on public.budget(user_id);

-- ---------- 2. Sicurezza: ognuno vede solo i propri dati ----------
-- Senza queste righe il database sarebbe leggibile da chiunque abbia la
-- chiave anon. Con queste, anche chi entrasse con un altro account Google
-- troverebbe un'app vuota: i tuoi dati non sono raggiungibili.

alter table public.incarichi enable row level security;
alter table public.tasks     enable row level security;
alter table public.budget    enable row level security;
alter table public.config    enable row level security;
alter table public.fatture   enable row level security;
alter table public.attivita  enable row level security;

do $$
declare t text;
begin
  foreach t in array array['incarichi','tasks','budget','config','fatture','attivita'] loop
    execute format('drop policy if exists "proprietario_legge" on public.%I', t);
    execute format('drop policy if exists "proprietario_inserisce" on public.%I', t);
    execute format('drop policy if exists "proprietario_modifica" on public.%I', t);
    execute format('drop policy if exists "proprietario_elimina" on public.%I', t);

    execute format('create policy "proprietario_legge" on public.%I for select using (auth.uid() = user_id)', t);
    execute format('create policy "proprietario_inserisce" on public.%I for insert with check (auth.uid() = user_id)', t);
    execute format('create policy "proprietario_modifica" on public.%I for update using (auth.uid() = user_id) with check (auth.uid() = user_id)', t);
    execute format('create policy "proprietario_elimina" on public.%I for delete using (auth.uid() = user_id)', t);
  end loop;
end $$;

-- ---------- 2b. Permessi: l'app può usare le tabelle solo dopo il login ----------
-- Dal 30 ottobre 2026 Supabase non rende più raggiungibili dall'app le
-- tabelle nuove: vanno abilitate una per una, altrimenti l'app mostra
-- "permission denied for table" e resta vuota.
-- Le abilitiamo solo per chi ha fatto login ("authenticated"); a chi non ha
-- fatto login ("anon") togliamo tutto. Le policy qui sopra restano il
-- controllo vero: anche con il login, ognuno vede solo le proprie righe.
-- "service_role" è il ruolo della chiave segreta: l'app non lo usa mai, serve
-- solo a eventuali strumenti di amministrazione.
grant usage on schema public to authenticated;
grant select, insert, update, delete
  on table public.incarichi, public.tasks, public.budget, public.config, public.fatture, public.attivita
  to authenticated, service_role;
revoke all
  on table public.incarichi, public.tasks, public.budget, public.config, public.fatture, public.attivita
  from anon;

-- ---------- 3. Sincronizzazione fra dispositivi ----------
-- Fa comparire su telefono ciò che scrivi dal PC, senza ricaricare.
do $$
begin
  begin execute 'alter publication supabase_realtime add table public.incarichi'; exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table public.tasks';     exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table public.budget';    exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table public.config';    exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table public.fatture';   exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table public.attivita';  exception when duplicate_object then null; end;
end $$;

-- ---------- 4. Archivio dei PDF delle fatture ----------
-- Spazio privato: ogni file sta in una cartella col tuo id utente e si apre
-- solo con un link temporaneo (5 minuti) generato dall'app dopo il login.
insert into storage.buckets (id, name, public)
values ('fatture', 'fatture', false)
on conflict (id) do nothing;

drop policy if exists "fatture_pdf_legge"   on storage.objects;
drop policy if exists "fatture_pdf_carica"  on storage.objects;
drop policy if exists "fatture_pdf_elimina" on storage.objects;

create policy "fatture_pdf_legge" on storage.objects for select to authenticated
  using (bucket_id = 'fatture' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "fatture_pdf_carica" on storage.objects for insert to authenticated
  with check (bucket_id = 'fatture' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "fatture_pdf_elimina" on storage.objects for delete to authenticated
  using (bucket_id = 'fatture' and (storage.foldername(name))[1] = auth.uid()::text);

select 'Struttura creata. Ora fai il primo accesso con Google nell''app, poi lancia 02-dati-iniziali.sql' as fatto;

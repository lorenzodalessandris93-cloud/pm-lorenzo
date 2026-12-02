-- ===================================================================
-- PM Lorenzo — attività dei progetti: consulente, scadenza, completata
-- Da lanciare UNA VOLTA nel SQL Editor di Supabase, dopo 01-schema.sql:
-- menu "SQL Editor" -> "New query", incolla tutto, premi "Run".
-- Si può rilanciare senza danni: aggiunge i campi solo se mancano e non
-- tocca le attività già salvate.
-- ===================================================================

-- A chi è assegnata l'attività (Lorenzo, Sara, Arianna, ...). Vuoto = Lorenzo.
alter table public.attivita add column if not exists consulente text not null default '';

-- Entro quando va fatta: se passa e l'attività non è completata, il cliente diventa rosso.
alter table public.attivita add column if not exists scadenza date;

-- Attività completata.
alter table public.attivita add column if not exists fatta boolean not null default false;

-- Permessi, regole di sicurezza e sincronizzazione della tabella valgono già
-- anche per i campi nuovi: non serve aggiungere altro.
-- Fa vedere subito i campi nuovi all'app.
notify pgrst, 'reload schema';

select 'Attività aggiornate: ora hanno consulente, scadenza e completata' as fatto;

# PM Lorenzo — istruzioni per Claude Code

App personale di Lorenzo D'Alessandris, consulente con P.IVA forfettaria
03314070602: progetti, incarichi, ore, fatture e piano di cassa. Un solo utente.
Lorenzo non è uno sviluppatore: spiegagli le modifiche in italiano semplice,
parlando di quello che vede nell'app, non del codice.

## Com'è fatta

- **PWA statica, nessun passaggio di build.** Tutto sta in `index.html` (CSS e JS
  in linea, ~1550 righe, JavaScript classico senza framework né moduli).
- **Dati:** Supabase (Postgres + login Google + Storage). Il client arriva da CDN
  (`@supabase/supabase-js@2`); `config.js` contiene URL e chiave pubblica
  (Publishable key `sb_publishable_…`; nei progetti vecchi si chiamava `anon`).
- **Pubblicazione:** GitHub → Vercel. Ogni merge su `main` va online da solo;
  ogni branch/PR ha un'anteprima Vercel. Tra le Redirect URLs di Supabase niente
  jolly generici su `vercel.app` (dirotterebbero il login): solo indirizzi esatti.
- `sw.js`: service worker, guscio offline. I dati non passano mai dalla cache.
- `supabase/01-schema.sql`: tabelle (compresa `attivita`), permessi GRANT, policy
  RLS (ogni riga ha `user_id`, visibile solo al proprietario), realtime, bucket
  privato `fatture`. È rilanciabile. `02-attivita-consulenti-scadenze.sql` aggiunge
  ad `attivita` le colonne `consulente`, `scadenza`, `fatta` (già lanciato su Supabase
  solo quando Lorenzo lo conferma).

## Mappa di index.html

- Regole di incasso: `matDate`, `addMesi`, `pagDate` · cartelle: `FOLDERS`
- Progetti Grownnectia: `PERCORSO` (14 macrocategorie dal percorso Grownnectia
  integrato con il Gantt ORBIT3 rev. 30/11; `chi` serve solo a precompilare il
  consulente; da qui `VOCI`, dove ogni macrocategoria è anche una voce `macro:true`,
  `voceInfo`, `notaDi`), `CONSULENTI`; `attDi` (ordinamento), `scaduta`,
  `ritardoDi`, `miaAtt`; `progettoRiga` (elenco) → `viewProgetto` (pagina,
  `ui.inc`) → `gruppiAttivita` (per macrocategoria) → `rigaAttivita`;
  `corpoIncarico` (dati e pulsanti dell'incarico, usato anche da `lavoro` per Bandi/Altri)
- Metriche incarico (ore previste/mancanti, ritmo, stato, data pagamento): `M()`
- Supabase: `COLS` (mappa campi camelCase ↔ colonne snake_case), `toRow`,
  `fromRow`, `refresh`, `put`, `drop`, `watch` (realtime), `boot`, `gate`
- Viste: `viewDashboard`, `viewProgetti`, `viewCartella` (LAVORI + `gantt`),
  `viewTask`, `viewTempo` (calendario), `viewBudget` (+ `cashChart`), `viewPiva`
- Piano di cassa: `occorre` (ricorrenze), `budgetPlan`, `fCassa`, `flussiLavori`
- Fatture: `FILES` (Storage), `parseFatturaPA`/`xmlDaP7m` (lettura XML/P7M), `syncIncarico`
- Modali: `renderModal`, `openModal`, `submitModal` · eventi: un solo listener
  `click` delegato sugli attributi `data-*` · disegno: `render` → `paint`

## Regole di business (non cambiarle senza che Lorenzo lo chieda)

- **Menu laterale:** niente voce "Progetti". **Bandi** e **Grownnectia** sono voci
  a sé, in quest'ordine; **Altri** compare solo se contiene incarichi. La chiave
  `cartella` salvata nei dati è `bandi`, `grownnectia` o `lorenzo` (= Altri: la
  chiave storica resta per non spostare i dati).
- **Progetti Grownnectia (stile Productive):** cliccando un progetto si apre la sua
  pagina con le attività **assegnate a te** (consulente "Lorenzo" o vuoto) e quelle
  **assegnate agli altri consulenti**, più importo, ore e incasso. Ogni attività:
  voce dal `PERCORSO`, consulente (precompilato con quello della fase, modificabile),
  scadenza, data inizio, completata, aggiornamento. Nel menu a tendina le
  macrocategorie sono selezionabili ("tutta la fase") e **non compaiono nomi di
  persone** (né nei titoli né nelle note): i nomi stanno solo nel campo consulente.
  Nella pagina le attività sono divise per macrocategoria nell'ordine del percorso,
  dentro ognuna dalla più vecchia alla più recente (a parità di data, per
  inserimento); le voci non più nel percorso finiscono in "Altre attività".
  Bandi e Altri restano con la riga che si apre.
- **Scadenze:** un'attività è scaduta se non è completata e la scadenza è prima di
  oggi (il giorno stesso non conta). Il cliente diventa rosso nell'elenco e nella sua
  pagina, e accanto a Grownnectia nel menu compare "N in ritardo".
  Eliminando un incarico si eliminano anche le sue attività.
- **Data di incasso di un incarico:** Grownnectia e default = fine mese della
  data fine + 60 giorni (maturazione), poi il primo giorno 20 utile.
  Bandi = data fine + 6 mesi.
- **Piano di cassa mensile** = incarichi (se non coperti da una fattura) +
  voci di budget (ricorrenza da `dataInizio` a `dataFine`) + fatture (mese di
  cassa = data pagamento se pagata, altrimenti scadenza, altrimenti data).
  Una fattura collegata (`collegamento` = `inc:<id>` o `voce:<id>`) sostituisce
  la previsione, mai doppio conteggio.
- **Forfettario:** niente IVA né ritenuta, il totale documento è la cassa.
  Soglia 85.000 € incassati nell'anno (per cassa); oltre 100.000 € uscita immediata.
- **Dashboard:** incassi del mese corrente; da incassare entro il 31/12;
  da incassare da Grownnectia. Stessa logica di `budgetPlan`.

## Come lavorare qui

- Interfaccia e testi **in italiano**, rivolti all'utente. Importi `it-IT` in €.
- Colori solo tramite le variabili CSS su `:root` (c'è anche il tema scuro);
  elementi reali e accessibili (`<button>`, `<label for>`), niente emoji.
- Se modifichi `index.html`, **alza `VERSIONE` in `sw.js`** (`pm-lorenzo-vN`),
  altrimenti i dispositivi continuano a mostrare la versione vecchia.
- Nuovi campi: aggiungili alla tabella con un **nuovo** file
  `supabase/NN-descrizione.sql` (rilanciabile, `add column if not exists`) e alla
  mappa `COLS`. Non modificare `01-schema.sql` già eseguito. Ricorda a Lorenzo di
  lanciarlo nel SQL Editor di Supabase prima del merge.
- **Nuove tabelle:** dal 30/10/2026 Supabase non rende più raggiungibili in
  automatico le tabelle nuove. Oltre a RLS e policy servono i permessi espliciti:
  `grant select, insert, update, delete on public.<tabella> to authenticated, service_role;`
  (mai ad `anon`, mai `on all tables in schema public`), altrimenti l'app riceve
  `permission denied for table` (42501). Aggiungi la tabella anche a `COLS`,
  a `data` e alla pubblicazione `supabase_realtime`.
- Non c'è una suite di test: dopo una modifica verifica la sintassi
  (`node --check` sullo script estratto) e controlla i calcoli a mano su un
  caso concreto, riportando i numeri a Lorenzo.
- **Mai** nel repository: la chiave segreta (`sb_secret_…` / `service_role`), dati personali o finanziari
  reali, PDF di fatture, export o backup JSON.

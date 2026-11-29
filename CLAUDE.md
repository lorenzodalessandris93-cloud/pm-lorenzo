# PM Lorenzo — istruzioni per Claude Code

App personale di Lorenzo D'Alessandris, consulente con P.IVA forfettaria
03314070602: progetti, incarichi, ore, fatture e piano di cassa. Un solo utente.
Lorenzo non è uno sviluppatore: spiegagli le modifiche in italiano semplice,
parlando di quello che vede nell'app, non del codice.

## Com'è fatta

- **PWA statica, nessun passaggio di build.** Tutto sta in `index.html` (CSS e JS
  in linea, ~1450 righe, JavaScript classico senza framework né moduli).
- **Dati:** Supabase (Postgres + login Google + Storage). Il client arriva da CDN
  (`@supabase/supabase-js@2`); `config.js` contiene URL e chiave `anon`.
- **Pubblicazione:** GitHub → Vercel. Ogni merge su `main` va online da solo;
  ogni branch/PR ha un'anteprima Vercel.
- `sw.js`: service worker, guscio offline. I dati non passano mai dalla cache.
- `supabase/01-schema.sql`: tabelle, policy RLS (ogni riga ha `user_id`, visibile
  solo al proprietario), bucket privato `fatture`. È rilanciabile.

## Mappa di index.html

- Regole di incasso: `matDate`, `addMesi`, `pagDate` · cartelle: `FOLDERS`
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

- **Cartelle:** Lorenzo → Grownnectia, Bandi. La chiave `cartella` salvata nei
  dati è `grownnectia`, `bandi` o `lorenzo`.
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
- Non c'è una suite di test: dopo una modifica verifica la sintassi
  (`node --check` sullo script estratto) e controlla i calcoli a mano su un
  caso concreto, riportando i numeri a Lorenzo.
- **Mai** nel repository: la chiave `service_role`, dati personali o finanziari
  reali, PDF di fatture, export o backup JSON.

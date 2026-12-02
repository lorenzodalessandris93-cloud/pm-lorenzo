# PM Lorenzo — da artifact ad app tua

Questa cartella contiene l'applicazione completa, pronta da pubblicare.
Da qui in avanti l'app è tua: gira su un tuo indirizzo, i dati stanno in un
tuo database, l'accesso è con il tuo account Google.

Tempo necessario la prima volta: circa un'ora, quasi tutta di attesa e di
copia-incolla. Dopo, gli aggiornamenti sono questione di minuti.

> **Istruzioni aggiornate a fine novembre 2026.** Supabase ora chiama la
> chiave pubblica **Publishable key** (prima *anon*) e dal 30 ottobre 2026
> chiede permessi espliciti sulle tabelle nuove: sono già inclusi in
> `supabase/01-schema.sql`.

---

## Cosa c'è nella cartella

| File | A cosa serve |
|---|---|
| `index.html` | L'applicazione: tutta l'interfaccia e tutti i calcoli |
| `config.js` | Indirizzo e chiave pubblica del tuo database. È l'unico file che devi modificare a mano |
| `manifest.webmanifest` | Dice al telefono nome, icona e colori dell'app |
| `sw.js` | Fa aprire l'app anche senza rete |
| `icons/` | Le icone per telefono, tablet e scheda del browser |
| `supabase/01-schema.sql` | Crea le tabelle (comprese le attività dei progetti), i permessi, le regole di sicurezza e lo spazio privato per i PDF delle fatture |
| `supabase/02-attivita-consulenti-scadenze.sql` | Aggiunge alle attività consulente, scadenza e "completata" |
| `CLAUDE.md` | Le istruzioni che Claude Code legge a ogni sessione: com'è fatta l'app e le tue regole di calcolo |
| `.gitignore` | Impedisce che dati personali, PDF e backup finiscano per errore su GitHub |

I tuoi dati attuali stanno **in una cartella a parte**, `migrazione-dati`
(script con incarichi, budget, task, fatture e il PDF della fattura n. 1).
Contiene dati personali: **non va caricata su GitHub**, serve una volta sola al
passo 6.

Come funziona, in una riga: la pagina gira sul browser, parla direttamente
con il database Supabase, e il database decide cosa farti vedere in base a
chi ha fatto login. Non c'è nessun server tuo da mantenere.

### L'ordine dei passi

1. **Supabase**: crei il database e lanci lo schema.
2. **config.js**: inserisci indirizzo e chiave pubblica del database.
3. **GitHub**: metti il codice in un repository privato.
4. **Vercel**: pubblichi l'app e ottieni il suo indirizzo.
5. **Google**: abiliti l'accesso con il tuo account.
6. **Primo accesso** e caricamento dei tuoi dati.
7. **Installi l'app** su PC e telefono.
8. **Chiudi le porte**: sicurezza e backup.

---

## Passo 1 — Il database (Supabase)

1. Vai su **supabase.com**, fai **Start your project** ed entra con GitHub o
   con l'email.
2. **New project**:
   - **Project name**: `pm-lorenzo`.
   - **Database password**: premi **Generate a password**, poi copiala e
     **salvala** nel tuo gestore di password (serve di rado, ma perderla è una
     seccatura).
   - **Region**: Europa; se puoi scegliere la città, **Frankfurt
     (eu-central-1)**. È la più vicina e i dati restano in UE.
   - Se compaiono opzioni di sicurezza avanzate (Data API, esposizione
     automatica delle tabelle, RLS automatica), **lascia i valori proposti**.
     La Data API deve restare attiva: è quella che usa l'app.
   - **Create new project**.
3. Aspetta due o tre minuti che il progetto sia pronto.
4. Menu a sinistra → **SQL Editor** → **New query**. Apri
   `supabase/01-schema.sql`, copia tutto, incolla e premi **Run**. Se Supabase
   ti avvisa che la query contiene operazioni "distruttive", conferma: sono i
   `drop policy if exists` che permettono di rilanciare il file senza danni.
   Deve comparire il messaggio "Struttura creata…".
   Poi, con un'altra **New query**, fai lo stesso con
   `supabase/02-attivita-consulenti-scadenze.sql`: deve comparire "Attività
   aggiornate…".
5. Prendi i due valori che servono al passo 2:
   - **Project URL**, del tipo `https://abcdefghijkl.supabase.co`: lo trovi
     premendo **Connect** in alto nella pagina del progetto. In alternativa è
     `https://` + il **Project ID** (Project Settings → General) + `.supabase.co`.
   - **Publishable key**: **Project Settings** (l'ingranaggio) → **API Keys**.
     È una stringa che inizia con `sb_publishable_`. Se il progetto mostra solo
     le chiavi vecchie, la *anon public* funziona allo stesso modo, ma Supabase
     le sta dismettendo: usa la publishable.

> La publishable key è fatta apposta per stare dentro una pagina web: da sola
> non dà accesso a niente, perché il database controlla sempre chi sei. La
> **Secret key** (`sb_secret_…`, nei progetti vecchi `service_role`), che vedi
> nella stessa pagina, non va **mai** messa nell'app, su GitHub o in una chat:
> quella scavalca ogni controllo.

---

## Passo 2 — Il file di configurazione

Apri `config.js` con un editor di testo (Blocco note va benissimo) e sostituisci
i due segnaposto con i valori del passo 1:

```js
window.PM_CONFIG = {
  SUPABASE_URL: "https://abcdefghijkl.supabase.co",
  SUPABASE_ANON_KEY: "sb_publishable_...la-tua-chiave"
};
```

Il nome `SUPABASE_ANON_KEY` resta così anche con la publishable key: è solo il
nome della casella. Salva. È l'unico file che devi toccare a mano.

Se il codice è già su GitHub puoi farlo anche da lì: apri `config.js`, premi la
matita (**Edit this file**), incolla i valori e **Commit changes**. Se lavori
con Claude Code, puoi semplicemente mandargli i due valori: non sono segreti.

---

## Passo 3 — GitHub

1. Vai su **github.com**, crea un account se non ce l'hai.
2. **New repository** (il **+** in alto a destra). Nome: `pm-lorenzo`. Scegli
   **Private**. Non aggiungere README, `.gitignore` né licenza: il repository
   deve nascere vuoto. **Create repository**.
3. Carica i file, in uno di questi due modi:
   - **Con Claude Code (consigliato).** In una sessione di Claude Code
     collegata al tuo GitHub chiedi di caricare questa cartella nel repository
     `pm-lorenzo`. Serve che la **Claude GitHub App** abbia accesso al
     repository (si concede da claude.ai/code, nelle impostazioni GitHub).
   - **A mano.** Nella pagina del repository vuoto clicca **uploading an
     existing file** e trascina dentro **tutto il contenuto** di questa cartella,
     sottocartelle `icons/` e `supabase/` comprese (non la cartella
     `migrazione-dati`). Poi **Commit changes**. Il file `.gitignore` inizia con
     un punto e il computer può nasconderlo: caricalo comunque, ti protegge da
     caricamenti accidentali di dati personali.

Da qui in poi, ogni modifica che arriva su GitHub finisce online da sola.

---

## Passo 4 — Vercel (la pubblicazione)

1. Vai su **vercel.com** e fai **Sign up** scegliendo **Continue with GitHub**.
   Quando chiede a quali repository dare accesso, scegli solo `pm-lorenzo`.
2. **Add New…** → **Project**. Accanto a `pm-lorenzo` premi **Import**.
3. Non toccare niente (framework: *Other*, nessun comando di build: è un sito
   statico) e premi **Deploy**.
4. Dopo un minuto ti dà l'indirizzo, del tipo **`https://pm-lorenzo.vercel.app`**.
   **Segnatelo**: serve nei passi successivi ed è l'indirizzo della tua app.

Vercel pubblica solo i file dell'app: i tuoi dati non passano da Vercel, vanno
direttamente dal browser a Supabase.

Aprendo l'indirizzo adesso vedrai la schermata di accesso con il pulsante
Google, che ancora non funziona. Lo sistemiamo ora.

---

## Passo 5 — L'accesso con Google

Questa è la parte più noiosa, ma si fa una volta sola.

**In Supabase, per cominciare:**

1. Menu → **Authentication** → **Sign In / Providers** → **Google**. Copia il
   **Callback URL** che vedi, del tipo
   `https://abcdefghijkl.supabase.co/auth/v1/callback`. Lascia la pagina aperta.

**In Google Cloud Console** (console.cloud.google.com, con il tuo account Google):

2. In alto, dal selettore dei progetti, **Nuovo progetto** → nome `PM Lorenzo`
   → **Crea**. Poi selezionalo.
3. Menu → **API e servizi** → **Schermata consenso OAuth**: si apre la
   *Google Auth Platform*. Premi **Inizia** (*Get started*):
   - nome app `PM Lorenzo` e la tua email come email di assistenza;
   - pubblico (*Audience*): **Esterno** (*External*);
   - dati di contatto: la tua email. Accetta le norme e premi **Crea**.
4. **Accesso ai dati** (*Data Access*) → **Aggiungi o rimuovi ambiti**: spunta
   solo `.../auth/userinfo.email`, `.../auth/userinfo.profile` e `openid`.
   Aggiorna e **Salva**.
5. **Pubblico** (*Audience*) → **Utenti di test** → aggiungi il tuo indirizzo
   Gmail e salva. Lascia l'app in stato **Test**: così può entrare solo chi è
   in questa lista, cioè tu. Con questi tre ambiti di base Google non chiede
   nessuna verifica.
6. **Client** (*Clients*) → **Crea client**:
   - tipo di applicazione: **Applicazione web**; nome `PM Lorenzo web`;
   - **Origini JavaScript autorizzate**: il tuo indirizzo del passo 4, per
     esempio `https://pm-lorenzo.vercel.app`;
   - **URI di reindirizzamento autorizzati**: **una sola** riga, il Callback
     URL copiato al punto 1. Attenzione: qui va l'indirizzo **Supabase**, non
     quello Vercel. È l'errore più comune.
7. **Crea**. Copia subito **ID client** e **Client secret** (oppure scarica il
   file JSON): Google potrebbe non mostrarti più il secret in seguito.

**Di nuovo in Supabase:**

8. Nella pagina **Google** del punto 1 attiva **Enable Sign in with Google**,
   incolla **Client ID** e **Client Secret** e premi **Save**.
9. Menu → **Authentication** → **URL Configuration**:
   - **Site URL**: `https://pm-lorenzo.vercel.app` (senza `/` finale);
   - **Redirect URLs** → **Add URL**: `https://pm-lorenzo.vercel.app/**`.

---

## Passo 6 — Primo accesso e caricamento dei dati

1. Apri `https://pm-lorenzo.vercel.app` e premi **Entra con Google**. Scegli
   **lo stesso indirizzo Gmail scritto nello script** `02-dati-iniziali.sql`:
   lo script cerca il tuo utente proprio da quell'email. Se Google ti avvisa che
   l'app non è verificata è normale, è un'app tua: **Continua**. Entri
   nell'app, che sarà vuota.
2. Torna in Supabase → **SQL Editor** → **New query**. Apri
   `migrazione-dati/02-dati-iniziali.sql`, copia tutto, incolla, **Run**.
3. In fondo deve comparire una tabellina con `incarichi 10`, `voci_budget 37`,
   `task 6`, `fatture 1`, `config 1`.
4. Ricarica l'app: trovi incarichi, budget, task e fatture come nell'app su
   Claude, con lo stesso piano di cassa. Nel menu a sinistra trovi **Bandi** e
   **Grownnectia** come voci separate (la vecchia cartella Lorenzo si chiama
   **Altri** e compare solo se contiene incarichi).
5. Il PDF della fattura n. 1 (Ls business solutions) non passa da solo: in
   **P.IVA 03314070602** apri la fattura, **Modifica**, trascina
   `migrazione-dati/fatture-pdf/IT03314070602_6FPIP.pdf` e **Salva**.

Lo script è stato preparato il 24 novembre 2026. Se dopo quella data hai
inserito o cambiato qualcosa nella vecchia app su Claude, quei cambiamenti non
ci sono: riportali a mano nella nuova app oppure chiedi a Claude di rigenerare
lo script prima di lanciarlo. Da questo momento usa **solo** la nuova app.

> Se lo script si ferma dicendo "fai prima il primo accesso": hai saltato il
> punto 1, oppure sei entrato con un indirizzo diverso da quello dello script.
> Accedi all'app con l'indirizzo giusto e rilancialo.

---

## Passo 7 — L'app sul PC e sul telefono

**Su Windows** (Chrome o Edge): apri l'app, poi dal menu dei tre puntini in alto
a destra cerca **Installa** (in Edge: *App → Installa questo sito come app*).
Ti compare PM Lorenzo tra i programmi, con la sua icona e una finestra pulita
senza barra degli indirizzi. Si apre dal menu Start.

**Su iPhone** (Safari): apri l'app, tocca **Condividi** e poi **Aggiungi alla
schermata Home**.

**Su Android** (Chrome): menu dei tre puntini → **Installa app** o **Aggiungi a
schermata Home**.

L'accesso Google te lo chiede una volta per dispositivo, poi resta.
Senza rete l'app si apre lo stesso e mostra l'ultima copia scaricata, in sola
lettura: te lo dice con una fascia in alto.

---

## Passo 8 — Chiudere le porte (5 minuti)

1. **Niente nuovi utenti.** Dopo il tuo primo accesso: Supabase →
   **Authentication** → **Sign In / Providers** → sezione **User Signups** →
   disattiva **Allow new users to sign up** → **Save**. Da qui nessun altro
   account può crearsi un utente, nemmeno passando da Google. Tu continui a
   entrare normalmente.
2. **Google in stato Test**, con solo il tuo indirizzo tra gli utenti di test
   (passo 5.5): è un secondo lucchetto.
3. **Repository GitHub privato**, e tra le *Redirect URLs* di Supabase solo il
   tuo indirizzo (per le anteprime vedi "Sviluppare l'app con Claude Code").
4. **Verifica in due passaggi** attiva su Google, GitHub, Supabase e Vercel:
   chi entra in uno di questi account può arrivare ai tuoi dati.
5. **Primo backup**: pulsante **Backup** in fondo alla barra laterale (vedi
   sotto).

---

## La sezione P.IVA 03314070602

Sotto Budget trovi la sezione delle fatture, sia di ricavo sia di costo.

**Dove finiscono i PDF.** In uno spazio privato di Supabase chiamato
`fatture`, creato da `01-schema.sql`. Ogni file sta in una cartella legata al
tuo account e si apre solo dall'app, con un link che scade dopo 5 minuti: il PDF
non è mai raggiungibile con un indirizzo pubblico. Lo vedi anche da Supabase,
menu **Storage → fatture**. Limite per file: 20 MB. Spazio gratuito: 1 GB,
cioè migliaia di fatture.

**Compilazione automatica.** Se insieme al PDF trascini anche l'XML o il `.p7m`
della fattura elettronica (lo scarichi dal cassetto fiscale o dal tuo
programma di fatturazione), l'app legge numero, data, totale, controparte e
scadenza, e capisce da sola se è un ricavo o un costo guardando dove compare la
tua partita IVA. Col solo PDF compili i campi a mano.

**Come entra nel Budget.** Ogni fattura va nel mese di cassa: la data di
incasso o pagamento se l'hai segnata, altrimenti la scadenza. Se la colleghi a
un incarico o a una voce di budget, nel piano di cassa ne prende il posto e non
viene contata due volte; segnando incassata una fattura collegata a un
incarico, anche l'incarico risulta incassato.

**La soglia del forfettario.** La prima casella della sezione misura
l'incassato dell'anno contro gli 85.000 €, che si contano per cassa, e ti
avvisa se le fatture in scadenza ti porterebbero oltre. Resta un promemoria: per
le decisioni fiscali fa fede il tuo commercialista.

---

## Le attività dei progetti Grownnectia

In **Grownnectia** (menu a sinistra) trovi l'elenco dei progetti. Cliccandone
uno si apre la sua pagina, in stile Productive:

- **Assegnate a te**: le tue attività su quel progetto;
- **Assegnate agli altri consulenti**: quelle di Sara, Arianna, Stefania e degli
  altri, con il nome del consulente accanto;
- **Importo, ore e incasso**: i dati dell'incarico con Registra ore, Modifica,
  Segna incassato ed Elimina.

Le attività sono divise per **macrocategoria** (Impostazione & Direzione,
Supporto strategico, Advisory BP e FP, Validazione, Strategia di marketing,
Social, ADV, Audit SEO/GEO, Landing page, Fundraising, Costituzione startup,
Finanza agevolata, Legale, Stress Test e Pitch Day), nell'ordine del percorso;
dentro ogni macrocategoria dalla più vecchia (in alto) alla più recente.

Con **Aggiungi attività** scegli la voce dal percorso Grownnectia (il percorso
integrato con il Gantt ORBIT3) e, affiancati, il **consulente** e la
**scadenza**; poi la data di inizio, l'aggiornamento e la casella
**Completata**. Nel menu a tendina le **macrocategorie** (in grassetto) si
possono scegliere anche loro, "tutta la fase", per quando una fase intera è
affidata a una sola persona; sotto, rientrate, le singole attività. Nel menu
non compaiono nomi di persone: chi segue cosa lo indichi nel campo consulente,
che si compila da solo con il consulente previsto (lo puoi cambiare o scrivere
un nome nuovo). Compaiono anche le note: deliverable, cosa serve dal cliente,
esclusioni.

**Il rosso.** Se un'attività non completata supera la scadenza, il cliente
diventa rosso nell'elenco di Grownnectia e nella sua pagina, e accanto a
Grownnectia nel menu compare "N in ritardo". Il giorno stesso della scadenza
non è ancora ritardo. Spuntando **Completata** il rosso sparisce.

Se elimini un incarico se ne vanno anche le sue attività: l'app te lo dice
prima di confermare. Le voci del percorso e l'elenco dei consulenti stanno in
un punto solo del codice: per cambiarli basta chiederlo a Claude Code. Le
attività già registrate con una voce tolta dal percorso restano dove sono.

---

## Sviluppare l'app con Claude Code

Da qui in avanti le modifiche all'app si fanno con Claude Code, che lavora
direttamente sul repository GitHub. Serve un piano Claude a pagamento (Pro, Max,
Team o Enterprise).

**Dal browser, senza installare nulla (consigliato).**

1. Vai su **claude.ai/code** e accedi.
2. Collega GitHub quando te lo chiede e approva l'autorizzazione.
3. Installa la **Claude GitHub App** sul tuo account e dalle accesso al
   repository `pm-lorenzo` (è privato, quindi serve).
4. Sotto la casella di testo scegli il repository `pm-lorenzo`, branch `main`.
5. Scrivi in italiano cosa vuoi cambiare, come fai qui. Per modifiche grandi
   scegli prima la modalità **Plan**: Claude ti propone il piano e tu approvi.
6. Claude lavora su un suo branch. Quando ha finito vedi le modifiche e premi
   **Create PR**.
7. Su GitHub apri la pull request: Vercel ci aggiunge un link di **anteprima**
   per provare la modifica prima di pubblicarla. Se va bene, **Merge** e in un
   minuto è online.

**Entrare nelle anteprime.** Un'anteprima ha un indirizzo diverso da quello
principale (del tipo `https://pm-lorenzo-git-nome-branch-tuoaccount.vercel.app`)
e Supabase non ci rimanda dopo il login se non è nella lista. Quando ti serve,
aggiungi in *Authentication → URL Configuration → Redirect URLs* l'indirizzo
**esatto** dell'anteprima con `/**` in fondo, e toglilo dopo il merge. Evita un
jolly generico come `https://pm-lorenzo-*.vercel.app/**`: chiunque può
pubblicare su vercel.app un sito con un nome che ci rientra, e con un link
ingannevole il tuo accesso potrebbe essere dirottato lì.

**Dal PC.** Nell'app desktop di Claude, scheda **Code**, puoi lavorare sulla
stessa repository in cloud oppure su una cartella del PC. Per il terminale di
Windows: in PowerShell `irm https://claude.ai/install.ps1 | iex` (oppure
`winget install Anthropic.ClaudeCode`), poi `claude` dentro la cartella del
progetto.

**Il file CLAUDE.md** è la memoria del progetto: Claude Code lo legge a ogni
sessione e sa già com'è fatta l'app, le regole di incasso (60 gg fine mese al 20
per Grownnectia, 6 mesi per i Bandi), il forfettario e le accortezze di
pubblicazione. Quando cambi una regola, chiedi a Claude di aggiornare anche lui.

**Modifiche al database.** Se una modifica aggiunge campi o tabelle, Claude crea
un nuovo file in `supabase/` (02, 03…): va lanciato una volta nel SQL Editor di
Supabase **prima** del merge, altrimenti l'app nuova non trova le colonne.

---

## Backup, sicurezza, costi

**Backup.** In fondo alla barra laterale c'è il pulsante **Backup**: scarica un
file JSON con tutti i dati (non i PDF). Fallo almeno una volta al mese e
conservalo in un posto tuo, per esempio Google Drive, **mai su GitHub**. Sul
piano gratuito non contare sui backup automatici di Supabase: copie giornaliere
ripristinabili dal pannello sono garantite solo dai piani a pagamento. I PDF
delle fatture stanno in *Storage → fatture*: tieni comunque una copia degli
originali.

**Pausa per inattività.** Sul piano gratuito Supabase mette in pausa il
progetto dopo circa una settimana senza utilizzo. I dati restano: lo riattivi
dal pannello di Supabase. Se usi l'app ogni giorno non succede.

**Sicurezza.** Le regole del database (le "policy" dello schema) fanno sì che
ogni riga sia leggibile solo da chi l'ha creata, e chi non ha fatto login non
ha alcun permesso sulle tabelle. Anche se qualcuno trovasse l'indirizzo
dell'app ed entrasse con un suo account Google, vedrebbe un'app vuota: i tuoi
dati non sono raggiungibili. Il passo 8 chiude del tutto la porta.

**Dove stanno i dati.** Database e PDF su Supabase, a Francoforte (UE). Vercel
serve solo i file dell'app, Google gestisce solo il login. Se ti serve per il
registro dei trattamenti, Supabase e Vercel mettono a disposizione il proprio
accordo sul trattamento dei dati (DPA).

**Costi.** Supabase piano gratuito: 500 MB di database, 1 GB di file, fino a 2
progetti attivi — per il tuo uso sei dentro di ordini di grandezza. Vercel piano
Hobby: gratuito per progetti personali. GitHub: gratuito. Il piano a pagamento
di Supabase (circa 25 $/mese) toglie la pausa per inattività e aggiunge i backup
giornalieri.

**Un dominio tuo.** Se vuoi `pm.tuodominio.it` invece di `pm-lorenzo.vercel.app`:
in Vercel → *Settings → Domains* aggiungi il dominio e segui le istruzioni per
i DNS. Poi aggiorna il nuovo indirizzo in Google (origini JavaScript, passo 5.6)
e in Supabase (Site URL e Redirect URLs, passo 5.9), altrimenti il login smette
di funzionare.

---

## Se qualcosa non va

**"Configurazione non completata"** — `config.js` ha ancora i segnaposto, o
l'hai caricato su GitHub prima di modificarlo.

**"Invalid API key"** — in `config.js` la chiave è incompleta o non è quella
giusta: deve essere la Publishable key (`sb_publishable_…`).

**Il login torna indietro senza entrare** — quasi sempre è l'URI di
reindirizzamento del passo 5.6: deve essere il Callback URL di Supabase
(`…supabase.co/auth/v1/callback`), non l'indirizzo Vercel. Controlla anche che
il Site URL in Supabase sia esattamente il tuo indirizzo Vercel, senza `/`
finale.

**Google dice "redirect_uri_mismatch"** — l'URI in Google non è identico al
Callback URL di Supabase: attenzione a `https`, a `/` finali e a spazi.

**Google dice "accesso bloccato" o che l'app non ha completato la verifica** —
il tuo indirizzo non è tra gli **Utenti di test** (passo 5.5).

**"Signups not allowed"** — hai disattivato le nuove registrazioni prima del
tuo primo accesso: riattivale, entra, poi disattivale di nuovo.

**Entro ma l'app è vuota** — non hai ancora lanciato
`migrazione-dati/02-dati-iniziali.sql`, oppure l'hai lanciato prima del primo
accesso.

**"Lettura non riuscita" con il nome `attivita`** — il database è stato creato
con una versione precedente dello schema: rilancia `01-schema.sql`.

**"Salvataggio non riuscito" con `consulente`, `scadenza` o `fatta`** — manca
l'ultimo aggiornamento del database: lancia
`supabase/02-attivita-consulenti-scadenze.sql`.

**"permission denied for table …"** — mancano i permessi che Supabase richiede
dal 30 ottobre 2026: rilancia `01-schema.sql`, si può rilanciare senza danni.

**"Salvataggio non riuscito"** — di solito manca la riga delle policy o dei
permessi: rilancia `01-schema.sql`.

**"Caricamento del PDF non riuscito"** — manca lo spazio `fatture` o le sue
regole: rilancia `01-schema.sql` e controlla in *Storage* che il bucket
`fatture` esista e sia **privato**.

**Vedo una versione vecchia dell'app** — è la copia in cache: alza il numero di
`VERSIONE` in `sw.js` e ricarica.

# PM Lorenzo — da artifact ad app tua

Questa cartella contiene l'applicazione completa, pronta da pubblicare.
Da qui in avanti l'app è tua: gira su un tuo indirizzo, i dati stanno in un
tuo database, l'accesso è con il tuo account Google.

Tempo necessario la prima volta: circa un'ora, quasi tutta di attesa e di
copia-incolla. Dopo, gli aggiornamenti sono questione di minuti.

---

## Cosa c'è nella cartella

| File | A cosa serve |
|---|---|
| `index.html` | L'applicazione: tutta l'interfaccia e tutti i calcoli |
| `config.js` | I due valori del tuo database. È l'unico file che devi modificare a mano |
| `manifest.webmanifest` | Dice al telefono nome, icona e colori dell'app |
| `sw.js` | Fa aprire l'app anche senza rete |
| `icons/` | Le icone per telefono, tablet e scheda del browser |
| `supabase/01-schema.sql` | Crea le tabelle, le regole di sicurezza e lo spazio privato per i PDF delle fatture |
| `CLAUDE.md` | Le istruzioni che Claude Code legge a ogni sessione: com'è fatta l'app e le tue regole di calcolo |
| `.gitignore` | Impedisce che dati personali, PDF e backup finiscano per errore su GitHub |

I tuoi dati attuali stanno **in una cartella a parte**, `migrazione-dati`
(script con incarichi, budget, task, fatture e il PDF della fattura n. 1).
Contiene dati personali: **non va caricata su GitHub**, serve una volta sola al
passo 6.

Come funziona, in una riga: la pagina gira sul browser, parla direttamente
con il database Supabase, e il database decide cosa farti vedere in base a
chi ha fatto login. Non c'è nessun server tuo da mantenere.

---

## Passo 1 — Il database (Supabase)

1. Vai su **supabase.com**, fai **Start your project** ed entra con GitHub o
   con l'email.
2. **New project**. Nome: `pm-lorenzo`. Scegli una password per il database e
   **salvala** (ti servirà solo in casi rari, ma perderla è una seccatura).
   Region: **Frankfurt (eu-central-1)** — è la più vicina, e i dati restano in
   Europa.
3. Aspetta due o tre minuti che il progetto sia pronto.
4. Menu a sinistra → **SQL Editor** → **New query**. Apri `supabase/01-schema.sql`,
   copia tutto, incolla e premi **Run**. Deve comparire il messaggio
   "Struttura creata…".
5. Menu a sinistra → **Project Settings** (l'ingranaggio) → **API**. Qui trovi
   i due valori che ti servono:
   - **Project URL**, del tipo `https://abcdefghijkl.supabase.co`
   - **anon public**, una stringa lunga
   Tienili da parte: sono per il passo 2.

> La chiave `anon` è fatta apposta per stare dentro una pagina web: da sola non
> dà accesso a niente, perché il database controlla sempre chi sei. La chiave
> **`service_role`**, che vedi poco sotto nella stessa pagina, non va **mai**
> messa nell'app né su GitHub: quella scavalca ogni controllo.

---

## Passo 2 — Il file di configurazione

Apri `config.js` con un editor di testo (Blocco note va benissimo) e sostituisci
i due segnaposto con i valori del passo 1:

```js
window.PM_CONFIG = {
  SUPABASE_URL: "https://abcdefghijkl.supabase.co",
  SUPABASE_ANON_KEY: "eyJhbGciOi....la-tua-chiave-anon"
};
```

Salva. È l'unico file che devi toccare a mano.

---

## Passo 3 — GitHub

1. Vai su **github.com**, crea un account se non ce l'hai.
2. **New repository**. Nome: `pm-lorenzo`. Scegli **Private**. Non aggiungere
   README né altro. **Create repository**.
3. Nella pagina che si apre, clicca **uploading an existing file**.
4. Trascina dentro **tutto il contenuto** di questa cartella, sottocartelle
   `icons/` e `supabase/` comprese. Poi **Commit changes**.

Da qui in poi, ogni modifica che carichi su GitHub finisce online da sola.

---

## Passo 4 — Vercel (la pubblicazione)

1. Vai su **vercel.com** e fai **Sign up** scegliendo **Continue with GitHub**.
2. **Add New…** → **Project**. Ti mostra i tuoi repository: accanto a
   `pm-lorenzo` premi **Import**.
3. Non toccare niente (framework: *Other*, nessun comando di build: è un sito
   statico) e premi **Deploy**.
4. Dopo un minuto ti dà l'indirizzo, del tipo **`https://pm-lorenzo.vercel.app`**.
   **Segnatelo**: serve nei due passi successivi ed è l'indirizzo della tua app.

Aprendolo adesso vedrai la schermata di accesso con il pulsante Google, che
ancora non funziona. Lo sistemiamo ora.

---

## Passo 5 — L'accesso con Google

Questa è la parte più noiosa, ma si fa una volta sola.

**In Google Cloud Console** (console.cloud.google.com, entra con il tuo account):

1. In alto crea un nuovo progetto, chiamalo `PM Lorenzo`.
2. Menu → **API e servizi** → **Schermata consenso OAuth** (nella versione nuova
   si chiama **OAuth Overview** / **Branding**). Scegli **Esterno**, metti nome
   app `PM Lorenzo` e la tua email dove richiesto. Salva.
3. Se ti chiede gli **ambiti/scopes**, aggiungi solo questi tre:
   `.../auth/userinfo.email`, `.../auth/userinfo.profile`, `openid`.
4. Se il progetto resta in stato **Test**, aggiungi il tuo indirizzo Gmail tra
   gli **utenti di test**, altrimenti Google ti blocca l'accesso.
5. Menu → **Credenziali** → **Crea credenziali** → **ID client OAuth** →
   tipo **Applicazione web**. Nome: `PM Lorenzo web`.
6. **Origini JavaScript autorizzate** — aggiungi due righe:
   - `https://pm-lorenzo.vercel.app` (il tuo indirizzo del passo 4)
   - `https://abcdefghijkl.supabase.co` (il tuo Project URL del passo 1)
7. **URI di reindirizzamento autorizzati** — aggiungi **una sola** riga, ed è
   quella che fa funzionare tutto. È il tuo Project URL con `/auth/v1/callback`
   in fondo:
   ```
   https://abcdefghijkl.supabase.co/auth/v1/callback
   ```
   Attenzione: qui va l'indirizzo **Supabase**, non quello Vercel. È l'errore
   più comune.
8. **Crea**. Google ti mostra **ID client** e **Client secret**: copiali.

**In Supabase:**

9. Menu → **Authentication** → **Providers** (o *Sign In / Providers*) →
   **Google**. Attiva l'interruttore, incolla **ID client** e **Client secret**,
   **Save**.
10. Menu → **Authentication** → **URL Configuration**:
    - **Site URL**: `https://pm-lorenzo.vercel.app`
    - **Redirect URLs**: aggiungi `https://pm-lorenzo.vercel.app/**`

---

## Passo 6 — Primo accesso e caricamento dei dati

1. Apri `https://pm-lorenzo.vercel.app` e premi **Entra con Google**. Scegli il
   tuo account. Entri nell'app, che sarà vuota: è normale.
2. Torna in Supabase → **SQL Editor** → **New query**. Apri
   `migrazione-dati/02-dati-iniziali.sql`, copia tutto, incolla, **Run**.
3. In fondo deve comparire una tabellina con `incarichi 10`, `voci_budget 37`,
   `task 6`, `fatture 1`, `config 1`.
4. Ricarica l'app: trovi incarichi, budget, task e fatture come nell'app su
   Claude, con lo stesso piano di cassa.
5. Il PDF della fattura n. 1 (Ls business solutions) non passa da solo: in
   **P.IVA 03314070602** apri la fattura, **Modifica**, trascina
   `migrazione-dati/fatture-pdf/IT03314070602_6FPIP.pdf` e **Salva**.

Da questo momento usa **solo** la nuova app: quello che scrivi nell'app su
Claude non arriva più qui. Se nel frattempo hai aggiunto dati là, chiedi a Claude
di rigenerare lo script prima di lanciarlo.

> Se lo script si ferma dicendo "fai prima il primo accesso": hai saltato il
> punto 1. Accedi all'app e rilancialo.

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

Per poter entrare anche nelle anteprime, in Supabase → *Authentication → URL
Configuration* aggiungi tra le Redirect URLs anche
`https://pm-lorenzo-*.vercel.app/**`.

**Dal PC.** Nell'app desktop di Claude, scheda **Code**, puoi lavorare sulla
stessa repository in cloud oppure su una cartella del PC. Per il terminale di
Windows: in PowerShell `irm https://claude.ai/install.ps1 | iex` (oppure
`winget install Anthropic.ClaudeCode`), poi `claude` dentro la cartella del
progetto.

**Il file CLAUDE.md** è la memoria del progetto: Claude Code lo legge a ogni
sessione e sa già com'è fatta l'app, le regole di incasso (60 gg fine mese al 20
per Grownnectia, 6 mesi per i Bandi), il forfettario e le accortezze di
pubblicazione. Quando cambi una regola, chiedi a Claude di aggiornare anche lui.

**Modifiche al database.** Se una modifica aggiunge campi, Claude crea un nuovo
file in `supabase/` (02, 03…): va lanciato una volta nel SQL Editor di Supabase
**prima** del merge, altrimenti l'app nuova non trova le colonne.

---

## Backup, sicurezza, costi

**Backup.** In fondo alla barra laterale c'è il pulsante **Backup**: scarica un
file JSON con tutto. Fallo ogni tanto. Supabase tiene già copie automatiche
giornaliere del database.

**Sicurezza.** Le regole del database (le "policy" dello schema) fanno sì che
ogni riga sia leggibile solo da chi l'ha creata. Anche se qualcuno trovasse
l'indirizzo dell'app e entrasse con un suo account Google, vedrebbe un'app
vuota: i tuoi dati non sono raggiungibili. Se vuoi chiudere del tutto la porta,
in Supabase → *Authentication → Sign In / Providers* puoi disattivare le nuove
registrazioni dopo il tuo primo accesso.

**Costi.** Supabase piano gratuito: 500 MB di database e 50.000 utenti attivi
al mese — per il tuo uso sei dentro di ordini di grandezza. Vercel piano Hobby:
gratuito per progetti personali. GitHub: gratuito. Il piano a pagamento di
Supabase (circa 25 $/mese) serve solo se il progetto resta inattivo a lungo e
vuoi evitare la sospensione automatica, oppure quando i numeri crescono.

**Un dominio tuo.** Se vuoi `pm.tuodominio.it` invece di `pm-lorenzo.vercel.app`:
in Vercel → *Settings → Domains* aggiungi il dominio e segui le istruzioni per
i DNS. Poi ricordati di aggiornare i due indirizzi nei passi 5 e 6 (Google e
Supabase), altrimenti il login smette di funzionare.

---

## Se qualcosa non va

**"Configurazione non completata"** — `config.js` ha ancora i segnaposto, o
l'hai caricato su GitHub prima di modificarlo.

**Il login torna indietro senza entrare** — quasi sempre è l'URI di
reindirizzamento del passo 5.7: deve essere l'indirizzo Supabase con
`/auth/v1/callback`, non quello Vercel. Controlla anche che il Site URL in
Supabase sia esattamente il tuo indirizzo Vercel, senza `/` finale.

**Entro ma l'app è vuota** — non hai ancora lanciato
`migrazione-dati/02-dati-iniziali.sql`, oppure l'hai lanciato prima del primo
accesso.

**"Salvataggio non riuscito"** — di solito manca la riga delle policy: rilancia
`01-schema.sql`, si può rilanciare senza danni.

**"Caricamento del PDF non riuscito"** — manca lo spazio `fatture` o le sue
regole: rilancia `01-schema.sql` e controlla in *Storage* che il bucket
`fatture` esista e sia **privato**.

**Vedo una versione vecchia dell'app** — è la copia in cache: alza il numero di
`VERSIONE` in `sw.js` e ricarica.

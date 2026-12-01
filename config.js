/* ------------------------------------------------------------------
   PM Lorenzo — configurazione

   Incolla qui i due valori che trovi in Supabase:
   - SUPABASE_URL: il "Project URL", del tipo https://abcdefghijkl.supabase.co
     (pulsante "Connect" in alto nella pagina del progetto; oppure
     https:// + il Project ID + .supabase.co)
   - SUPABASE_ANON_KEY: la chiave pubblica, in
     Project Settings -> API Keys -> "Publishable key" (inizia con
     sb_publishable_). Nei progetti vecchi si chiamava "anon public".

   La chiave pubblica è pensata per stare dentro una pagina web: da sola
   non dà accesso a niente, perché è il database a decidere chi vede
   cosa in base al login. La chiave segreta ("Secret key", sb_secret_...,
   nei progetti vecchi "service_role"), invece, non va MAI messa qui né
   condivisa.
------------------------------------------------------------------- */
window.PM_CONFIG = {
  SUPABASE_URL: "https://fmazkyvznxcqopxjzzjd.supabase.co",
  SUPABASE_ANON_KEY: "sb_publishable_9jWvoV65p3AlpTn0jP9eYg_wP7B7Ewr"
};

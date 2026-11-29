/* ------------------------------------------------------------------
   PM Lorenzo — configurazione

   Incolla qui i due valori che trovi in Supabase:
   Project Settings  ->  API  ->  "Project URL" e "anon public"

   La chiave "anon" è pensata per stare dentro una pagina web: da sola
   non dà accesso a niente, perché è il database a decidere chi vede
   cosa in base al login. La chiave "service_role", invece, non va MAI
   messa qui né condivisa.
------------------------------------------------------------------- */
window.PM_CONFIG = {
  SUPABASE_URL: "INCOLLA_QUI_IL_PROJECT_URL",
  SUPABASE_ANON_KEY: "INCOLLA_QUI_LA_CHIAVE_ANON"
};

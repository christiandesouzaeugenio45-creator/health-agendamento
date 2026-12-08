/* ============================================================
   CONFIGURAÇÃO DO HEALTH AGENDAMENTOS
   Cole aqui os dados do seu projeto Supabase (veja o LEIA-ME).
   Enquanto url ou anonKey estiverem vazios, o app funciona em
   "modo de teste", salvando só no aparelho.
   ============================================================ */
window.HEALTH_CONFIG = {
  supabase: {
    // Project Settings → API → Project URL  (ex.: https://abcdefgh.supabase.co)
    url: "https://uibhfapaxnynpeysesdi.supabase.co",
    // Project Settings → API → chave "anon" / "publishable" (NUNCA a service_role / secret)
    anonKey: "sb_publishable_f6lurqN7AnNzCGSFuvwoSw_nWdth3pz"
  },
  // E-mail do usuário único da equipe, criado no Supabase (Authentication → Users).
  // A equipe digita só a senha no app.
  emailEquipe: "equipe@health-agendamentos.app"
};

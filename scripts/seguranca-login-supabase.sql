-- Ponto 2.0 / ControleDePonto (projeto Supabase uizlhtiiwotcdqrrmalk)
-- LOGIN DA CLÍNICA: fecha o banco para a chave pública.
-- São duas partes, rodadas em momentos diferentes. Não rode a PARTE C antes de
-- o tablet estar entrando com o login novo, senão o ponto para.
--
-- Ordem completa:
--   1. PARTE A (abaixo): libera o banco também para quem entrou com login.
--      Não muda nada para o app de hoje. Pode rodar já.
--   2. No Supabase: Authentication > Users > Add user > Create new user,
--      com o e-mail e a senha da clínica e "Auto Confirm User" marcado.
--   3. No Supabase: Authentication > Sign In / Providers, desligar
--      "Allow new users to sign up". Obrigatório: com ele ligado, qualquer
--      pessoa cria uma conta e passa a ler o banco.
--   4. Na Vercel (projeto ponto2-0 > Settings > Environment Variables):
--      criar SUPABASE_SERVICE_ROLE_KEY com a chave "service_role" do Supabase
--      (Project Settings > API Keys). Nunca com NEXT_PUBLIC_ na frente.
--   5. Fazer o merge do PR e esperar a Vercel publicar.
--   6. Abrir o ponto no tablet, entrar com o e-mail e a senha, bater um ponto
--      de teste e abrir o painel.
--   7. PARTE C (abaixo): tira o acesso da chave pública.


-- =====================================================================
-- PARTE A: liberar também para "authenticated" (quem entrou com login)
-- =====================================================================
begin;

alter policy ponto_app_select on public.funcionarios to anon, authenticated;
alter policy ponto_app_insert on public.funcionarios to anon, authenticated;
alter policy ponto_app_update on public.funcionarios to anon, authenticated;
alter policy ponto_app_delete on public.funcionarios to anon, authenticated;

alter policy ponto_app_select on public.registros_ponto to anon, authenticated;
alter policy ponto_app_insert on public.registros_ponto to anon, authenticated;
alter policy ponto_app_update on public.registros_ponto to anon, authenticated;
alter policy ponto_app_delete on public.registros_ponto to anon, authenticated;

alter policy ponto_app_select on public.ajustes_saldo to anon, authenticated;
alter policy ponto_app_insert on public.ajustes_saldo to anon, authenticated;
alter policy ponto_app_update on public.ajustes_saldo to anon, authenticated;

alter policy ponto_app_insert on public.diagnostico_reconhecimento to anon, authenticated;

-- log_tablet, pontos_manuais, pontos_declarados e as fotos das batidas manuais
-- já aceitam "authenticated" (scripts do próprio repo). Nada a fazer aqui.

commit;


-- =====================================================================
-- PARTE C: fechar a chave pública (só depois dos passos 2 a 6)
-- =====================================================================
-- Deixe comentado até a hora. Para rodar, selecione do begin ao commit.
/*
begin;

-- Regras: só quem entrou com login
alter policy ponto_app_select on public.funcionarios to authenticated;
alter policy ponto_app_insert on public.funcionarios to authenticated;
alter policy ponto_app_update on public.funcionarios to authenticated;
alter policy ponto_app_delete on public.funcionarios to authenticated;

alter policy ponto_app_select on public.registros_ponto to authenticated;
alter policy ponto_app_insert on public.registros_ponto to authenticated;
alter policy ponto_app_update on public.registros_ponto to authenticated;
alter policy ponto_app_delete on public.registros_ponto to authenticated;

alter policy ponto_app_select on public.ajustes_saldo to authenticated;
alter policy ponto_app_insert on public.ajustes_saldo to authenticated;
alter policy ponto_app_update on public.ajustes_saldo to authenticated;

alter policy ponto_app_insert on public.diagnostico_reconhecimento to authenticated;

alter policy log_tablet_insert on public.log_tablet to authenticated;
alter policy log_tablet_select on public.log_tablet to authenticated;

alter policy pontos_manuais_insert on public.pontos_manuais to authenticated;
alter policy pontos_manuais_update on public.pontos_manuais to authenticated;
alter policy pontos_manuais_select on public.pontos_manuais to authenticated;

alter policy pontos_declarados_insert on public.pontos_declarados to authenticated;
alter policy pontos_declarados_select on public.pontos_declarados to authenticated;

-- Fotos das batidas manuais (bucket privado fotos-ponto-manual)
alter policy fotos_manuais_insert on storage.objects to authenticated;
alter policy fotos_manuais_delete_vencidas on storage.objects to authenticated;

-- E por garantia, a chave pública sem nenhuma permissão nas tabelas do app
revoke all on public.funcionarios               from anon;
revoke all on public.registros_ponto            from anon;
revoke all on public.ajustes_saldo              from anon;
revoke all on public.diagnostico_reconhecimento from anon;
revoke all on public.log_tablet                 from anon;
revoke all on public.pontos_manuais             from anon;
revoke all on public.pontos_declarados          from anon;
revoke all on public.pontos_manuais_revisar     from anon;

commit;
*/

-- Conferência depois da PARTE C: nenhuma linha deve mostrar "anon"
-- select tablename, policyname, roles from pg_policies
-- where schemaname in ('public','storage') order by 1, 2;

-- Para desfazer a PARTE C em emergência (o ponto parou):
-- rode de novo a PARTE A e depois:
-- grant select, insert, update, delete on public.funcionarios, public.registros_ponto to anon;
-- grant select, insert, update on public.ajustes_saldo to anon;
-- grant insert on public.diagnostico_reconhecimento to anon;
-- grant select, insert on public.log_tablet, public.pontos_declarados to anon;
-- grant select, insert, update on public.pontos_manuais to anon;
-- grant select on public.pontos_manuais_revisar to anon;
-- alter policy log_tablet_insert on public.log_tablet to anon, authenticated;
-- (e idem nas outras regras de log_tablet, pontos_manuais, pontos_declarados e fotos)

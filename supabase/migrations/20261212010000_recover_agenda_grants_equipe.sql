-- A segurança continua nas políticas RLS (só quem está em recover_equipe passa).
-- Aqui só damos ao papel "authenticated" o direito de chegar nas tabelas.
grant select, insert, update, delete on public.recover_horarios to authenticated;
grant select on public.recover_equipe to authenticated;
revoke all on public.recover_horarios from anon;
revoke all on public.recover_equipe from anon;

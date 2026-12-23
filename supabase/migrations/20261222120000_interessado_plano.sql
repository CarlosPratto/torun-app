-- Plano que a pessoa escolheu no formulario. Separado de "plano", que o treinador confirma quando ela vira aluno.
begin;
alter table public.interessados add column if not exists plano_interesse text
  check (plano_interesse is null or plano_interesse in ('Silver','Gold','duvida'));

create or replace function public.interessado_iniciar(p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare v_nome text; w text; v_tok uuid; v_promo boolean;
begin
  if p is null or jsonb_typeof(p) <> 'object' or pg_column_size(p) > 3000 then raise exception 'dados_invalidos'; end if;
  v_nome := btrim(regexp_replace(coalesce(p->>'nome',''), '[[:cntrl:]]', '', 'g'));
  w := regexp_replace(coalesce(p->>'whatsapp',''), '\D', '', 'g');
  v_promo := coalesce(p->>'promo','') = 'true';
  if char_length(v_nome) not between 2 and 80 then raise exception 'nome_invalido'; end if;
  if w !~ '^[0-9]{8,15}$' then raise exception 'whatsapp_invalido'; end if;
  if (select count(*) from public.interessados where token_em > now() - interval '1 hour') >= 80
     or exists (select 1 from public.interessados where whatsapp = w and vezes >= 20) then
    raise exception 'muitas_tentativas';
  end if;
  insert into public.interessados as i (idioma, nome, whatsapp, pais, objetivo, origem, colaborador, promo, promo_em, plano_interesse)
  values (coalesce(p->>'idioma','pt'), v_nome, w, btrim(coalesce(p->>'pais','')), p->>'objetivo', p->>'origem',
          nullif(left(regexp_replace(lower(coalesce(p->>'colaborador','')), '[^a-z0-9_-]', '', 'g'), 40), ''),
          v_promo, case when v_promo then now() end, nullif(p->>'plano',''))
  on conflict (whatsapp) do update set
    idioma = excluded.idioma, nome = excluded.nome, pais = excluded.pais, objetivo = excluded.objetivo,
    colaborador = coalesce(i.colaborador, excluded.colaborador),
    promo = excluded.promo, promo_em = excluded.promo_em,
    plano_interesse = coalesce(excluded.plano_interesse, i.plano_interesse),
    token = gen_random_uuid(), token_em = now(), atualizado_em = now(), vezes = i.vezes + 1
  returning i.token into v_tok;
  return v_tok;
exception when check_violation or not_null_violation then raise exception 'dados_invalidos';
end $$;

commit;

-- Testes de interessados. NUNCA rodar em producao. Tudo dentro de BEGIN/ROLLBACK.
\set ON_ERROR_STOP 1
begin;
insert into auth.users(id,email) values ('00000000-0000-0000-0000-0000000000a1','a@t.t'),('00000000-0000-0000-0000-0000000000c1','t@t.t');
insert into public.perfis(id,nome,papel) values ('00000000-0000-0000-0000-0000000000a1','Aluno','aluno') on conflict (id) do nothing;
insert into public.perfis(id,nome,papel) values ('00000000-0000-0000-0000-0000000000c1','Treinador','treinador') on conflict (id) do update set papel='treinador';
create temp table tk(t uuid); grant all on tk to anon, authenticated;
set local role anon;
insert into tk select public.interessado_iniciar('{"nome":"Ana Teste","whatsapp":"+55 (47) 90000-0001","pais":"Brasil","objetivo":"meia","origem":"instagram","idioma":"pt","promo":true,"status":"aluno"}');
do $$ begin
  begin perform 1 from public.interessados; raise exception 'FALHA anon leu'; exception when insufficient_privilege then null; end;
  begin insert into public.interessados(nome,whatsapp,pais,objetivo,origem) values('x y','5547900000009','Brasil','meia','google'); raise exception 'FALHA anon gravou'; exception when insufficient_privilege then null; end;
  begin perform public.interessado_iniciar('{"nome":"B","whatsapp":"1"}'); raise exception 'FALHA nome'; exception when raise_exception then if sqlerrm like 'FALHA%' then raise; end if; end;
  begin perform public.interessado_iniciar('{"nome":"Bia","whatsapp":"5547900000002","pais":"Brasil","objetivo":"hack","origem":"google"}'); raise exception 'FALHA objetivo'; exception when raise_exception then if sqlerrm like 'FALHA%' then raise; end if; end;
  begin perform public.interessado_completar((select t from tk),'{"dias":[1]}',false); raise exception 'FALHA sem autorizar'; exception when raise_exception then if sqlerrm like 'FALHA%' then raise; end if; end;
  if public.interessado_completar(gen_random_uuid(),'{}',true) then raise exception 'FALHA token falso'; end if;
  if not public.interessado_completar((select t from tk),'{"dias":[1,3]}',true) then raise exception 'FALHA completar'; end if;
end $$;
set local role authenticated;
select set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-0000000000a1"}',true), set_config('request.jwt.claim.sub','00000000-0000-0000-0000-0000000000a1',true) \g /dev/null
do $$ declare n int; begin select count(*) into n from public.interessados; if n<>0 then raise exception 'FALHA aluno viu %',n; end if; end $$;
select set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-0000000000c1"}',true), set_config('request.jwt.claim.sub','00000000-0000-0000-0000-0000000000c1',true) \g /dev/null
do $$ declare r public.interessados; begin
  select * into r from public.interessados; if r.status<>'novo' or r.etapa<>2 or r.whatsapp<>'5547900000001' or r.promo_em is null then raise exception 'FALHA dados %',r; end if;
  update public.interessados set status='aluno',plano='Gold',virou_em=current_date; 
  begin update public.interessados set nome='x y'; raise exception 'FALHA nome editavel'; exception when insufficient_privilege then null; end;
end $$;
set local role anon;
select public.interessado_iniciar('{"nome":"Ana Teste","whatsapp":"5547900000001","pais":"Brasil","objetivo":"maratona","origem":"google","promo":false}') \g /dev/null
do $$ begin if public.interessado_completar((select t from tk),'{}',true) then raise exception 'FALHA token antigo'; end if; end $$;
reset role;
do $$ declare r public.interessados; begin select * into r from public.interessados;
  if r.status<>'aluno' or r.promo or r.promo_em is not null or r.vezes<>2 or r.origem<>'instagram' then raise exception 'FALHA repeticao %',r; end if; end $$;
\echo TODOS OS TESTES DE INTERESSADOS OK
rollback;

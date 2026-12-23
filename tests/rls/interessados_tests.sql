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
create temp table cv(c uuid); grant all on cv to anon, authenticated;
insert into cv select public.interessado_convidar(id) from public.interessados;
select set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-0000000000a1"}',true), set_config('request.jwt.claim.sub','00000000-0000-0000-0000-0000000000a1',true) \g /dev/null
do $$ begin begin perform public.interessado_convidar(gen_random_uuid()); raise exception 'FALHA aluno convidou'; exception when raise_exception then if sqlerrm like 'FALHA%' then raise; end if; end; end $$;
set local role anon;
do $$ declare j jsonb; begin j:=public.interessado_convite((select c from cv));
  if j->>'nome'<>'Ana Teste' or j->'dias'<>'[1, 3]'::jsonb or j ? 'whatsapp' or j ? 'lesao' then raise exception 'FALHA convite %',j; end if;
  if public.interessado_convite(gen_random_uuid()) is not null then raise exception 'FALHA convite falso'; end if;
  begin perform public.interessado_convidar(gen_random_uuid()); raise exception 'FALHA anon convidou'; exception when insufficient_privilege then null; end; end $$;
select public.interessado_iniciar('{"nome":"Ana Teste","whatsapp":"5547900000001","pais":"Brasil","objetivo":"maratona","origem":"google","promo":false}') \g /dev/null
do $$ begin if public.interessado_completar((select t from tk),'{}',true) then raise exception 'FALHA token antigo'; end if; end $$;
reset role;
do $$ declare r public.interessados; begin select * into r from public.interessados;
  if r.status<>'aluno' or r.promo or r.promo_em is not null or r.vezes<>2 or r.origem<>'instagram' then raise exception 'FALHA repeticao %',r; end if; end $$;
set local role anon;
do $$ begin
  perform public.interessado_iniciar('{"nome":"Caio","whatsapp":"5547900000003","pais":"Brasil","objetivo":"meia","origem":"google","plano":"Gold"}');
  perform public.interessado_iniciar('{"nome":"Caio","whatsapp":"5547900000003","pais":"Brasil","objetivo":"meia","origem":"google"}');
  begin perform public.interessado_iniciar('{"nome":"Caio","whatsapp":"5547900000004","pais":"Brasil","objetivo":"meia","origem":"google","plano":"Ouro"}'); raise exception 'FALHA plano'; exception when raise_exception then if sqlerrm like 'FALHA%' then raise; end if; end;
end $$;
reset role;
do $$ begin if (select plano_interesse from public.interessados where whatsapp='5547900000003') is distinct from 'Gold' or (select plano_interesse from public.interessados where whatsapp='5547900000001') is not null then raise exception 'FALHA plano gravado'; end if; end $$;
\echo TODOS OS TESTES DE INTERESSADOS OK
rollback;

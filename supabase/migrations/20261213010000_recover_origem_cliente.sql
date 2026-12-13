-- Origem do cliente, para comissão: 'colaborador' (o atendente trouxe o cliente) ou 'clinica' (veio à clínica, marcado pela gestão ou pelo site).
alter table public.recover_horarios add column if not exists origem text not null default 'clinica' check (origem in ('colaborador','clinica'));
alter table public.recover_horarios drop constraint if exists recover_origem_colab_tem_atendente;
alter table public.recover_horarios add constraint recover_origem_colab_tem_atendente check (origem <> 'colaborador' or atendente_id is not null);

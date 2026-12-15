-- Validador Fiscal – estrutura inicial do banco (PostgreSQL padrão; roda no Supabase ou em qualquer PostgreSQL com o esquema auth)
-- Como aplicar: Supabase → SQL Editor → colar este arquivo inteiro → Run.

-- =========================================================================
-- 1. Usuários com acesso (o login em si fica em auth.users, do Supabase)
-- =========================================================================
create table if not exists public.perfis (
  id          uuid primary key references auth.users(id) on delete cascade,
  nome        text,
  email       text,
  papel       text not null default 'usuario' check (papel in ('admin','usuario')),
  ativo       boolean not null default true,
  criado_em   timestamptz not null default now()
);

-- Cria o perfil sozinho quando um usuário é cadastrado no Supabase (Authentication → Users → Add user).
-- O primeiro usuário cadastrado vira administrador.
create or replace function public.criar_perfil() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.perfis (id, email, nome, papel)
  values (new.id, new.email, split_part(new.email, '@', 1),
          case when (select count(*) from public.perfis) = 0 then 'admin' else 'usuario' end)
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario after insert on auth.users for each row execute function public.criar_perfil();

-- Funções de permissão usadas pelas regras de segurança (RLS)
create or replace function public.usuario_ativo() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.perfis where id = auth.uid() and ativo)
$$;
create or replace function public.usuario_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.perfis where id = auth.uid() and ativo and papel = 'admin')
$$;

-- =========================================================================
-- 2. Importações (quem importou, quando, quanto mudou)
-- =========================================================================
create table if not exists public.importacoes (
  id           bigint generated always as identity primary key,
  tipo         text not null check (tipo in ('produtos','barras')),
  arquivo      text,
  usuario_id   uuid references auth.users(id) default auth.uid(),
  criado_em    timestamptz not null default now(),
  linhas       integer default 0,
  novos        integer default 0,
  alterados    integer default 0,
  inalterados  integer default 0
);

-- =========================================================================
-- 3. Cadastro de produtos (planilha "Produtos com dados fiscais")
-- =========================================================================
create table if not exists public.produtos (
  codigo          text primary key,            -- "Código" do Alpha7
  descricao       text,
  ncm             text,
  cest            text,
  classificacao   text,
  perfil_icms     text,
  perfil_pis      text,
  lista_pis       text,
  registro_ms     text,
  totalizador     text,
  revisao_fiscal  text,
  principio_ativo text,
  status          text,
  dados           jsonb not null default '{}', -- todas as colunas da planilha, como vieram
  importacao_id   bigint references public.importacoes(id),
  atualizado_em   timestamptz not null default now()
);
create index if not exists produtos_ncm_idx on public.produtos (ncm);

-- Histórico: cada campo que mudou entre uma importação e outra
create table if not exists public.produtos_historico (
  id             bigint generated always as identity primary key,
  codigo         text not null,
  campo          text not null,
  valor_antigo   text,
  valor_novo     text,
  importacao_id  bigint references public.importacoes(id),
  alterado_em    timestamptz not null default now()
);
create index if not exists produtos_historico_codigo_idx on public.produtos_historico (codigo, alterado_em desc);

-- =========================================================================
-- 4. Códigos de barras e etiquetas (planilha "Produtos_CodBarras")
-- =========================================================================
create table if not exists public.codigos_barras (
  id              text primary key,            -- "Codigo" da linha na planilha
  codigo_produto  text not null,               -- liga com produtos.codigo
  etiqueta        text,                        -- código que vai na nota (cProd do XML)
  barra           text,                        -- código de barras (EAN)
  descricao       text,
  status          text,
  importacao_id   bigint references public.importacoes(id),
  atualizado_em   timestamptz not null default now()
);
create index if not exists codigos_barras_produto_idx on public.codigos_barras (codigo_produto);
create index if not exists codigos_barras_etiqueta_idx on public.codigos_barras (etiqueta);
create index if not exists codigos_barras_barra_idx on public.codigos_barras (barra);

-- =========================================================================
-- 5. Resultados das vendas (só o resultado; os XMLs não são guardados)
-- =========================================================================
create table if not exists public.resultados_vendas (
  id            bigint generated always as identity primary key,
  loja_cnpj     text not null,
  mes           text not null,                 -- AAAA-MM
  notas         integer,
  vendas        numeric(14,2),
  icms_cobrado  numeric(14,2),
  icms_devido   numeric(14,2),
  pago_mais     numeric(14,2),
  pago_menos    numeric(14,2),
  verificar     numeric(14,2),
  pis_mais      numeric(14,2),
  sem_regra     numeric(14,2),
  gerado_em     timestamptz not null default now(),
  usuario_id    uuid references auth.users(id) default auth.uid(),
  unique (loja_cnpj, mes)                      -- reprocessar um mês substitui o anterior
);
create table if not exists public.resultados_itens (
  id              bigint generated always as identity primary key,
  resultado_id    bigint not null references public.resultados_vendas(id) on delete cascade,
  situacao        text not null,               -- Pago a mais / Pago a menos / Verificar / Sem regra de ICMS
  motivo_resumo   text,
  ean             text,
  codigo          text,
  descricao       text,
  ncm             text,
  cest            text,
  quantidade      numeric(14,3),
  valor           numeric(14,2),
  cst_nota        text,
  aliquota_nota   numeric(6,2),
  regra           text,
  icms_cobrado    numeric(14,2),
  icms_devido     numeric(14,2),
  diferenca       numeric(14,2),
  motivo          text,
  base_legal      text
);
create index if not exists resultados_itens_resultado_idx on public.resultados_itens (resultado_id);

-- =========================================================================
-- 6. Importação incremental: grava só o que mudou e acrescenta o que é novo
--    Recebe um lote (até alguns milhares de linhas) em JSON.
-- =========================================================================
create or replace function public.importar_produtos(p_importacao bigint, p_linhas jsonb)
returns jsonb language plpgsql security invoker set search_path = public as $$
declare
  r jsonb; atual public.produtos; campos text[] := array['descricao','ncm','cest','classificacao','perfil_icms','perfil_pis','lista_pis','registro_ms','totalizador','revisao_fiscal','principio_ativo','status'];
  c text; v_novos int := 0; v_alterados int := 0; v_iguais int := 0; mudou boolean;
begin
  if not public.usuario_ativo() then raise exception 'sem permissão'; end if;
  for r in select * from jsonb_array_elements(p_linhas) loop
    select * into atual from public.produtos where codigo = r->>'codigo';
    if not found then
      insert into public.produtos (codigo, descricao, ncm, cest, classificacao, perfil_icms, perfil_pis, lista_pis, registro_ms, totalizador, revisao_fiscal, principio_ativo, status, dados, importacao_id)
      values (r->>'codigo', r->>'descricao', r->>'ncm', r->>'cest', r->>'classificacao', r->>'perfil_icms', r->>'perfil_pis', r->>'lista_pis', r->>'registro_ms', r->>'totalizador', r->>'revisao_fiscal', r->>'principio_ativo', r->>'status', coalesce(r->'dados','{}'), p_importacao);
      v_novos := v_novos + 1;
    else
      mudou := false;
      foreach c in array campos loop
        if coalesce(to_jsonb(atual)->>c,'') is distinct from coalesce(r->>c,'') then
          insert into public.produtos_historico (codigo, campo, valor_antigo, valor_novo, importacao_id)
          values (atual.codigo, c, to_jsonb(atual)->>c, r->>c, p_importacao);
          mudou := true;
        end if;
      end loop;
      if mudou or atual.dados is distinct from coalesce(r->'dados','{}') then
        update public.produtos set descricao=r->>'descricao', ncm=r->>'ncm', cest=r->>'cest', classificacao=r->>'classificacao', perfil_icms=r->>'perfil_icms', perfil_pis=r->>'perfil_pis', lista_pis=r->>'lista_pis', registro_ms=r->>'registro_ms', totalizador=r->>'totalizador', revisao_fiscal=r->>'revisao_fiscal', principio_ativo=r->>'principio_ativo', status=r->>'status', dados=coalesce(r->'dados','{}'), importacao_id=p_importacao, atualizado_em=now()
        where codigo = atual.codigo;
        if mudou then v_alterados := v_alterados + 1; else v_iguais := v_iguais + 1; end if;
      else
        v_iguais := v_iguais + 1;
      end if;
    end if;
  end loop;
  update public.importacoes i set linhas = i.linhas + jsonb_array_length(p_linhas), novos = i.novos + v_novos, alterados = i.alterados + v_alterados, inalterados = i.inalterados + v_iguais where i.id = p_importacao;
  return jsonb_build_object('novos', v_novos, 'alterados', v_alterados, 'inalterados', v_iguais);
end $$;

create or replace function public.importar_barras(p_importacao bigint, p_linhas jsonb)
returns jsonb language plpgsql security invoker set search_path = public as $$
declare n_novos int; n_alt int; total int := jsonb_array_length(p_linhas);
begin
  if not public.usuario_ativo() then raise exception 'sem permissão'; end if;
  with dados as (
    select x->>'id' id, x->>'codigo_produto' codigo_produto, x->>'etiqueta' etiqueta, x->>'barra' barra, x->>'descricao' descricao, x->>'status' status
    from jsonb_array_elements(p_linhas) x
  ), novos as (
    insert into public.codigos_barras (id, codigo_produto, etiqueta, barra, descricao, status, importacao_id)
    select d.id, d.codigo_produto, d.etiqueta, d.barra, d.descricao, d.status, p_importacao from dados d
    where not exists (select 1 from public.codigos_barras c where c.id = d.id)
    returning 1
  ), alt as (
    update public.codigos_barras c set codigo_produto=d.codigo_produto, etiqueta=d.etiqueta, barra=d.barra, descricao=d.descricao, status=d.status, importacao_id=p_importacao, atualizado_em=now()
    from dados d where c.id = d.id and (c.codigo_produto, c.etiqueta, c.barra, c.descricao, c.status) is distinct from (d.codigo_produto, d.etiqueta, d.barra, d.descricao, d.status)
    returning 1
  ) select (select count(*) from novos), (select count(*) from alt) into n_novos, n_alt;
  update public.importacoes i set linhas = i.linhas + total, novos = i.novos + n_novos, alterados = i.alterados + n_alt, inalterados = i.inalterados + (total - n_novos - n_alt) where i.id = p_importacao;
  return jsonb_build_object('novos', n_novos, 'alterados', n_alt, 'inalterados', total - n_novos - n_alt);
end $$;

-- =========================================================================
-- 7. Segurança (RLS): só usuários cadastrados e ativos acessam; só admin gerencia usuários
-- =========================================================================
alter table public.perfis             enable row level security;
alter table public.importacoes        enable row level security;
alter table public.produtos           enable row level security;
alter table public.produtos_historico enable row level security;
alter table public.codigos_barras     enable row level security;
alter table public.resultados_vendas  enable row level security;
alter table public.resultados_itens   enable row level security;

drop policy if exists perfis_ler on public.perfis;
create policy perfis_ler on public.perfis for select to authenticated using (id = auth.uid() or public.usuario_admin());
drop policy if exists perfis_admin on public.perfis;
create policy perfis_admin on public.perfis for update to authenticated using (public.usuario_admin()) with check (public.usuario_admin());

do $$ declare t text; begin
  foreach t in array array['importacoes','produtos','produtos_historico','codigos_barras','resultados_vendas','resultados_itens'] loop
    execute format('drop policy if exists %1$s_acesso on public.%1$s', t);
    execute format('create policy %1$s_acesso on public.%1$s for all to authenticated using (public.usuario_ativo()) with check (public.usuario_ativo())', t);
  end loop;
end $$;

-- Permissões da API (o projeto foi criado sem liberar tabelas novas automaticamente)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.importacoes, public.produtos, public.produtos_historico, public.codigos_barras, public.resultados_vendas, public.resultados_itens to authenticated;
grant select, update on public.perfis to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant execute on function public.importar_produtos(bigint, jsonb), public.importar_barras(bigint, jsonb), public.usuario_ativo(), public.usuario_admin() to authenticated;
revoke all on all tables in schema public from anon;

-- Usuários que já existiam antes deste script ganham perfil (o mais antigo vira administrador)
insert into public.perfis (id, email, nome, papel)
select u.id, u.email, split_part(u.email,'@',1), case when row_number() over (order by u.created_at) = 1 and not exists (select 1 from public.perfis) then 'admin' else 'usuario' end
from auth.users u on conflict (id) do nothing;

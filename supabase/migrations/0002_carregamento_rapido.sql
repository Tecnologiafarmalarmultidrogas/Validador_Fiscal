-- Validador Fiscal – carregamento rápido do cadastro
-- Como aplicar: Supabase → SQL Editor → New query → colar este arquivo inteiro → Run. Pode rodar mais de uma vez.

-- 1. Regras de segurança: a permissão do usuário é conferida UMA vez por consulta (antes era linha por linha)
do $$
declare t text;
begin
  foreach t in array array['importacoes','produtos','produtos_historico','codigos_barras','resultados_vendas','resultados_itens'] loop
    execute format('drop policy if exists %1$s_acesso on public.%1$s', t);
    execute format('create policy %1$s_acesso on public.%1$s for all to authenticated using ((select public.usuario_ativo())) with check ((select public.usuario_ativo()))', t);
  end loop;
end $$;

-- 2. Índices para buscar só o que mudou desde a última abertura
create index if not exists produtos_atualizado_em on public.produtos (atualizado_em);
create index if not exists codigos_barras_atualizado_em on public.codigos_barras (atualizado_em);
create index if not exists resultados_itens_resultado on public.resultados_itens (resultado_id);

-- 3. Entrega o cadastro inteiro (ou só o que mudou desde p_desde) em um único pedido
create or replace function public.baixar_cadastro(p_desde timestamptz default null)
returns jsonb language plpgsql stable security invoker set search_path = public as $$
begin
  if not public.usuario_ativo() then raise exception 'sem permissão'; end if;
  return jsonb_build_object(
    'agora', now(),
    'barras', coalesce((select jsonb_agg(jsonb_build_array(b.id, b.codigo_produto, b.etiqueta, b.barra, b.descricao, b.status))
                        from public.codigos_barras b where p_desde is null or b.atualizado_em > p_desde), '[]'::jsonb),
    'produtos', coalesce((select jsonb_agg(jsonb_build_array(p.codigo, p.descricao, p.ncm, p.cest, p.classificacao, p.perfil_icms, p.perfil_pis, p.lista_pis, p.registro_ms, p.totalizador, p.revisao_fiscal, p.principio_ativo, p.status, p.dados))
                          from public.produtos p where p_desde is null or p.atualizado_em > p_desde), '[]'::jsonb));
end $$;
revoke all on function public.baixar_cadastro(timestamptz) from public, anon;
grant execute on function public.baixar_cadastro(timestamptz) to authenticated;

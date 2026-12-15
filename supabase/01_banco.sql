-- =====================================================================
-- Dança na Palma da Mão: estrutura do banco de dados (versão mínima)
--
-- Como usar: no Supabase, abra o SQL Editor, cole este arquivo inteiro
-- e clique em Run. Pode rodar de novo sem medo: o script não apaga dados.
--
-- O que ele cria:
--   1. Lista oficial de habilidades da BNCC ligadas à dança
--   2. Perfis dos professores (criados sozinhos no cadastro)
--   3. Moderadores (quem aprova as aulas antes de irem ao feed)
--   4. Aulas (as intervenções pedagógicas com vídeo)
--   5. Aulas salvas, com anotação pessoal, e a contagem de salvamentos
--   6. Regras de segurança: quem pode ver, criar, editar e apagar o quê
--   7. Espaços de arquivos para vídeos e capas, também protegidos
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Habilidades da BNCC (texto oficial)
-- ---------------------------------------------------------------------
create table if not exists public.bncc_habilidades (
  cod   text primary key,
  etapa text not null check (etapa in ('ei', 'ef1', 'ef2', 'em')),
  ano   text not null,
  texto text not null
);

insert into public.bncc_habilidades (cod, etapa, ano, texto) values
  ('EI02CG01', 'ei', 'Crianças bem pequenas', 'Apropriar-se de gestos e movimentos de sua cultura no cuidado de si e nos jogos e brincadeiras.'),
  ('EI02CG03', 'ei', 'Crianças bem pequenas', 'Explorar formas de deslocamento no espaço (pular, saltar, dançar), combinando movimentos e seguindo orientações.'),
  ('EI03CG01', 'ei', 'Crianças pequenas', 'Criar com o corpo formas diversificadas de expressão de sentimentos, sensações e emoções, tanto nas situações do cotidiano quanto em brincadeiras, dança, teatro, música.'),
  ('EI03CG03', 'ei', 'Crianças pequenas', 'Criar movimentos, gestos, olhares e mímicas em brincadeiras, jogos e atividades artísticas como dança, teatro e música.'),
  ('EF12EF11', 'ef1', '1º e 2º ano', 'Experimentar e fruir diferentes danças do contexto comunitário e regional (rodas cantadas, brincadeiras rítmicas e expressivas), e recriá-las, respeitando as diferenças individuais e de desempenho corporal.'),
  ('EF12EF12', 'ef1', '1º e 2º ano', 'Identificar os elementos constitutivos (ritmo, espaço, gestos) das danças do contexto comunitário e regional, valorizando e respeitando as manifestações de diferentes culturas.'),
  ('EF35EF09', 'ef1', '3º ao 5º ano', 'Experimentar, recriar e fruir danças populares do Brasil e do mundo e danças de matriz indígena e africana, valorizando e respeitando os diferentes sentidos e significados dessas danças em suas culturas de origem.'),
  ('EF35EF10', 'ef1', '3º ao 5º ano', 'Comparar e identificar os elementos constitutivos comuns e diferentes (ritmo, espaço, gestos) em danças populares do Brasil e do mundo e danças de matriz indígena e africana.'),
  ('EF35EF11', 'ef1', '3º ao 5º ano', 'Formular e utilizar estratégias para a execução de elementos constitutivos das danças populares do Brasil e do mundo, e das danças de matriz indígena e africana.'),
  ('EF35EF12', 'ef1', '3º ao 5º ano', 'Identificar situações de injustiça e preconceito geradas e/ou presentes no contexto das danças e demais práticas corporais e discutir alternativas para superá-las.'),
  ('EF67EF11', 'ef2', '6º e 7º ano', 'Experimentar, fruir e recriar danças urbanas, identificando seus elementos constitutivos (ritmo, espaço, gestos).'),
  ('EF67EF12', 'ef2', '6º e 7º ano', 'Planejar e utilizar estratégias para aprender elementos constitutivos das danças urbanas.'),
  ('EF67EF13', 'ef2', '6º e 7º ano', 'Diferenciar as danças urbanas das demais manifestações da dança, valorizando e respeitando os sentidos e significados atribuídos a eles por diferentes grupos sociais.'),
  ('EF89EF12', 'ef2', '8º e 9º ano', 'Experimentar, fruir e recriar danças de salão, valorizando a diversidade cultural e respeitando a tradição dessas culturas.'),
  ('EF89EF13', 'ef2', '8º e 9º ano', 'Planejar e utilizar estratégias para se apropriar dos elementos constitutivos (ritmo, espaço, gestos) das danças de salão.'),
  ('EF89EF14', 'ef2', '8º e 9º ano', 'Discutir estereótipos e preconceitos relativos às danças de salão e demais práticas corporais e propor alternativas para sua superação.'),
  ('EF89EF15', 'ef2', '8º e 9º ano', 'Analisar as características (ritmos, gestos, coreografias e músicas) das danças de salão, bem como suas transformações históricas e os grupos de origem.'),
  ('EM13LGG501', 'em', 'Linguagens', 'Selecionar e utilizar movimentos corporais de forma consciente e intencional para interagir socialmente em práticas corporais, de modo a estabelecer relações construtivas, empáticas, éticas e de respeito às diferenças.'),
  ('EM13LGG502', 'em', 'Linguagens', 'Analisar criticamente preconceitos, estereótipos e relações de poder presentes nas práticas corporais, adotando posicionamento contrário a qualquer manifestação de injustiça e desrespeito a direitos humanos e valores democráticos.'),
  ('EM13LGG503', 'em', 'Linguagens', 'Vivenciar práticas corporais e significá-las em seu projeto de vida, como forma de autoconhecimento, autocuidado com o corpo e com a saúde, socialização e entretenimento.')
on conflict (cod) do update
  set etapa = excluded.etapa, ano = excluded.ano, texto = excluded.texto;


-- ---------------------------------------------------------------------
-- 2. Perfis dos professores
-- ---------------------------------------------------------------------
create table if not exists public.perfis (
  id           uuid primary key references auth.users (id) on delete cascade,
  nome         text not null check (char_length(nome) between 2 and 80),
  usuario      text unique check (usuario ~ '^[a-z0-9._]{3,30}$'),
  formacao     text check (char_length(formacao) <= 80),
  apresentacao text check (char_length(apresentacao) <= 300),
  foto_path    text,
  criado_em    timestamptz not null default now()
);


-- ---------------------------------------------------------------------
-- 3. Moderadores: só entram por aqui, pelo SQL Editor (nunca pelo app)
-- ---------------------------------------------------------------------
create table if not exists public.moderadores (
  usuario_id uuid primary key references auth.users (id) on delete cascade,
  criado_em  timestamptz not null default now()
);


-- ---------------------------------------------------------------------
-- 4. Aulas (intervenções pedagógicas)
-- ---------------------------------------------------------------------
create table if not exists public.aulas (
  id                 uuid primary key default gen_random_uuid(),
  autor_id           uuid not null default auth.uid() references public.perfis (id) on delete cascade,
  titulo             text not null check (char_length(titulo) between 3 and 80),
  descricao          text not null check (char_length(descricao) between 3 and 160),
  objetivo           text not null check (char_length(objetivo) between 3 and 400),
  passos             text[] not null check (cardinality(passos) between 1 and 30),
  etapa              text not null check (etapa in ('ei', 'ef1', 'ef2', 'em')),
  tema               text not null check (tema in ('popular', 'urbanas', 'contemporanea', 'cirandas', 'salao', 'ritmicos')),
  abordagens         text[] not null check (
                       cardinality(abordagens) >= 1
                       and abordagens <@ array['exploracao', 'improvisacao', 'criacao', 'composicao',
                                               'expressao', 'contexto', 'tecnica', 'coreografia']::text[]),
  bncc               text[] not null default '{}',
  publico            text check (char_length(publico) <= 80),
  materiais          text check (char_length(materiais) <= 400),
  avaliacao          text check (char_length(avaliacao) <= 400),
  referencias        text check (char_length(referencias) <= 600),
  palavras           text[] not null default '{}' check (cardinality(palavras) <= 8),
  video_path         text not null,   -- arquivo no espaço "videos": <id do autor>/<nome>.mp4
  capa_path          text,            -- arquivo no espaço "capas":  <id do autor>/<nome>.jpg
  duracao_seg        smallint not null check (duracao_seg between 1 and 60),
  autorizacao_imagem boolean not null check (autorizacao_imagem),   -- declaração obrigatória
  autorizacao_em     timestamptz not null default now(),            -- quando foi declarada
  status             text not null default 'pendente' check (status in ('pendente', 'aprovado', 'recusado')),
  motivo_recusa      text check (char_length(motivo_recusa) <= 300),
  criado_em          timestamptz not null default now(),
  atualizado_em      timestamptz not null default now()
);

create index if not exists aulas_feed_idx  on public.aulas (status, criado_em desc);
create index if not exists aulas_autor_idx on public.aulas (autor_id);


-- ---------------------------------------------------------------------
-- 5. Aulas salvas (com anotação pessoal) e contagem de salvamentos
-- ---------------------------------------------------------------------
create table if not exists public.salvos (
  usuario_id uuid not null default auth.uid() references public.perfis (id) on delete cascade,
  aula_id    uuid not null references public.aulas (id) on delete cascade,
  nota       text check (char_length(nota) <= 280),
  criado_em  timestamptz not null default now(),
  primary key (usuario_id, aula_id)
);

-- A contagem fica numa tabela separada: assim todos veem quantos salvaram,
-- mas ninguém vê QUEM salvou.
create table if not exists public.contagens (
  aula_id     uuid primary key references public.aulas (id) on delete cascade,
  salvamentos integer not null default 0 check (salvamentos >= 0)
);


-- ---------------------------------------------------------------------
-- Funções e gatilhos (regras que o banco aplica sozinho)
-- ---------------------------------------------------------------------

-- Quem está usando o app é moderador?
create or replace function public.eh_moderador()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.moderadores m where m.usuario_id = auth.uid());
$$;

-- Ao criar uma conta, cria o perfil com o nome informado no cadastro.
create or replace function public.criar_perfil()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_nome text := coalesce(nullif(trim(new.raw_user_meta_data ->> 'nome'), ''), split_part(new.email, '@', 1));
begin
  if v_nome is null or char_length(v_nome) < 2 then
    v_nome := 'Professor(a)';
  end if;
  insert into public.perfis (id, nome, formacao)
  values (new.id, left(v_nome, 80), left(nullif(trim(new.raw_user_meta_data ->> 'formacao'), ''), 80))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario
  after insert on auth.users
  for each row execute function public.criar_perfil();

-- Antes de gravar uma aula: autoria, moderação e conferência dos dados.
create or replace function public.validar_aula()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_uid      uuid := auth.uid();
  v_invalida text;
begin
  if tg_op = 'INSERT' then
    -- quem publica pelo app é sempre o próprio autor
    if v_uid is not null then
      new.autor_id := v_uid;
    end if;
    new.criado_em := now();
    new.autorizacao_em := now();
  else
    -- autoria e data de criação nunca mudam
    new.autor_id := old.autor_id;
    new.criado_em := old.criado_em;
    if new.video_path is distinct from old.video_path then
      new.autorizacao_em := now();
    else
      new.autorizacao_em := old.autorizacao_em;
    end if;
  end if;

  -- O status só muda pela moderação (moderador no app ou painel do Supabase).
  -- Qualquer aula nova ou editada pelo autor volta para "pendente".
  if v_uid is not null and not public.eh_moderador() then
    new.status := 'pendente';
    new.motivo_recusa := null;
  end if;

  -- vídeo e capa precisam estar na pasta do próprio autor
  if split_part(new.video_path, '/', 1) <> new.autor_id::text
     or (new.capa_path is not null and split_part(new.capa_path, '/', 1) <> new.autor_id::text) then
    raise exception 'O vídeo e a capa precisam estar na pasta do próprio autor.';
  end if;

  -- habilidades da BNCC precisam existir e ser da etapa escolhida
  select string_agg(c, ', ') into v_invalida
  from unnest(new.bncc) as c
  where not exists (
    select 1 from public.bncc_habilidades h where h.cod = c and h.etapa = new.etapa
  );
  if v_invalida is not null then
    raise exception 'Habilidade da BNCC que não pertence a esta etapa: %', v_invalida;
  end if;

  if exists (select 1 from unnest(new.passos) p where char_length(trim(p)) = 0 or char_length(p) > 400) then
    raise exception 'Cada passo precisa ter entre 1 e 400 caracteres.';
  end if;
  if exists (select 1 from unnest(new.palavras) p where char_length(trim(p)) = 0 or char_length(p) > 40) then
    raise exception 'Cada palavra-chave precisa ter entre 1 e 40 caracteres.';
  end if;

  new.atualizado_em := now();
  return new;
end;
$$;

drop trigger if exists antes_de_gravar_aula on public.aulas;
create trigger antes_de_gravar_aula
  before insert or update on public.aulas
  for each row execute function public.validar_aula();

-- Mantém a contagem de salvamentos em dia.
create or replace function public.contar_salvos()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.contagens (aula_id, salvamentos)
    values (new.aula_id, 1)
    on conflict (aula_id) do update set salvamentos = public.contagens.salvamentos + 1;
  elsif tg_op = 'DELETE' then
    update public.contagens
       set salvamentos = greatest(salvamentos - 1, 0)
     where aula_id = old.aula_id;
  end if;
  return null;
end;
$$;

drop trigger if exists depois_de_salvar on public.salvos;
create trigger depois_de_salvar
  after insert or delete on public.salvos
  for each row execute function public.contar_salvos();


-- ---------------------------------------------------------------------
-- 6. Regras de segurança (Row Level Security)
--    Visitantes sem login não veem nada além da lista da BNCC.
-- ---------------------------------------------------------------------
alter table public.bncc_habilidades enable row level security;
alter table public.perfis           enable row level security;
alter table public.moderadores      enable row level security;
alter table public.aulas            enable row level security;
alter table public.salvos           enable row level security;
alter table public.contagens        enable row level security;

drop policy if exists "bncc: todos leem" on public.bncc_habilidades;
create policy "bncc: todos leem" on public.bncc_habilidades
  for select to anon, authenticated using (true);

drop policy if exists "perfis: professores leem" on public.perfis;
create policy "perfis: professores leem" on public.perfis
  for select to authenticated using (true);

drop policy if exists "perfis: cada um edita o seu" on public.perfis;
create policy "perfis: cada um edita o seu" on public.perfis
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- moderadores: nenhuma regra = ninguém lê nem altera pelo app

drop policy if exists "aulas: ver publicadas e as próprias" on public.aulas;
create policy "aulas: ver publicadas e as próprias" on public.aulas
  for select to authenticated
  using (status = 'aprovado' or autor_id = (select auth.uid()) or (select public.eh_moderador()));

drop policy if exists "aulas: publicar em nome próprio" on public.aulas;
create policy "aulas: publicar em nome próprio" on public.aulas
  for insert to authenticated
  with check (autor_id = (select auth.uid()));

drop policy if exists "aulas: autor ou moderador edita" on public.aulas;
create policy "aulas: autor ou moderador edita" on public.aulas
  for update to authenticated
  using (autor_id = (select auth.uid()) or (select public.eh_moderador()))
  with check (autor_id = (select auth.uid()) or (select public.eh_moderador()));

drop policy if exists "aulas: autor ou moderador apaga" on public.aulas;
create policy "aulas: autor ou moderador apaga" on public.aulas
  for delete to authenticated
  using (autor_id = (select auth.uid()) or (select public.eh_moderador()));

drop policy if exists "salvos: cada um vê os seus" on public.salvos;
create policy "salvos: cada um vê os seus" on public.salvos
  for select to authenticated using (usuario_id = (select auth.uid()));

drop policy if exists "salvos: salvar aulas visíveis" on public.salvos;
create policy "salvos: salvar aulas visíveis" on public.salvos
  for insert to authenticated
  with check (
    usuario_id = (select auth.uid())
    and exists (select 1 from public.aulas a where a.id = aula_id)
  );

drop policy if exists "salvos: editar a própria anotação" on public.salvos;
create policy "salvos: editar a própria anotação" on public.salvos
  for update to authenticated
  using (usuario_id = (select auth.uid()))
  with check (usuario_id = (select auth.uid()));

drop policy if exists "salvos: remover os seus" on public.salvos;
create policy "salvos: remover os seus" on public.salvos
  for delete to authenticated using (usuario_id = (select auth.uid()));

drop policy if exists "contagens: professores leem" on public.contagens;
create policy "contagens: professores leem" on public.contagens
  for select to authenticated using (true);


-- ---------------------------------------------------------------------
-- Permissões de acesso pelo app
-- (projetos novos do Supabase não liberam tabelas sozinhos)
-- ---------------------------------------------------------------------
revoke all on public.bncc_habilidades, public.perfis, public.moderadores,
              public.aulas, public.salvos, public.contagens
  from anon, authenticated;

grant usage on schema public to anon, authenticated;
grant select on public.bncc_habilidades to anon, authenticated;
grant select on public.perfis to authenticated;
grant update (nome, usuario, formacao, apresentacao, foto_path) on public.perfis to authenticated;
grant select, insert, update, delete on public.aulas to authenticated;
grant select, insert, delete on public.salvos to authenticated;
grant update (nota) on public.salvos to authenticated;
grant select on public.contagens to authenticated;

revoke all on function public.eh_moderador()  from public, anon;
revoke all on function public.criar_perfil()  from public, anon, authenticated;
revoke all on function public.validar_aula()  from public, anon, authenticated;
revoke all on function public.contar_salvos() from public, anon, authenticated;
grant execute on function public.eh_moderador() to authenticated;


-- ---------------------------------------------------------------------
-- 7. Espaços de arquivos: vídeos (até 50 MB) e capas (até 2 MB)
--    Os dois são privados: o app pede um link temporário para tocar.
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('videos', 'videos', false, 52428800, array['video/mp4', 'video/quicktime', 'video/webm']),
  ('capas',  'capas',  false, 2097152,  array['image/jpeg', 'image/webp', 'image/png'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "mídia: enviar na própria pasta" on storage.objects;
create policy "mídia: enviar na própria pasta" on storage.objects
  for insert to authenticated
  with check (
    bucket_id in ('videos', 'capas')
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "mídia: ver publicadas e as próprias" on storage.objects;
create policy "mídia: ver publicadas e as próprias" on storage.objects
  for select to authenticated
  using (
    bucket_id in ('videos', 'capas')
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or (select public.eh_moderador())
      or exists (
        select 1 from public.aulas a
        where a.status = 'aprovado' and (a.video_path = name or a.capa_path = name)
      )
    )
  );

drop policy if exists "mídia: trocar na própria pasta" on storage.objects;
create policy "mídia: trocar na própria pasta" on storage.objects
  for update to authenticated
  using (bucket_id in ('videos', 'capas') and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id in ('videos', 'capas') and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "mídia: apagar na própria pasta" on storage.objects;
create policy "mídia: apagar na própria pasta" on storage.objects
  for delete to authenticated
  using (bucket_id in ('videos', 'capas') and (storage.foldername(name))[1] = (select auth.uid())::text);

-- Fim. Depois de criar a sua conta no app, rode o arquivo 02_moderadora.sql.

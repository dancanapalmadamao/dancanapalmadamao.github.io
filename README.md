# Dança na Palma da Mão

**Saberes em movimento.** Plataforma colaborativa em que professores de Educação Física compartilham intervenções pedagógicas para o ensino da dança, em vídeos verticais de até 60 segundos acompanhados de uma ficha pedagógica.

Produto do Trabalho de Conclusão de Curso de Licenciatura em Educação Física da Universidade Estadual de Londrina (UEL).

## Como o app funciona

O app é um **aplicativo web progressivo (PWA)**: abre no navegador do celular e pode ser instalado na tela inicial, sem passar por loja de aplicativos.

| Parte | O que faz | Onde fica |
|---|---|---|
| Telas | Feed vertical, ficha da aula, busca, salvos, perfil, publicação e moderação | `index.html` |
| Banco de dados e login | Contas dos professores, aulas, salvos e regras de segurança | Supabase (servidores em São Paulo) |
| Vídeos e capas | Arquivos privados, entregues por links temporários | Supabase Storage |
| Hospedagem | Publica as telas num endereço da internet | GitHub Pages |

## Arquivos

```
index.html                 telas, estilos e lógica do app
vendor/supabase-2.119.2.js biblioteca oficial do Supabase (versão fixa)
manifest.webmanifest       nome, cores e ícones para instalar na tela inicial
icones/                    ícones do app
supabase/01_banco.sql      cria tabelas, regras de segurança e espaços de arquivos
supabase/02_moderadora.sql torna uma conta moderadora
```

## Como os dados estão organizados

- **perfis**: nome, formação e apresentação de cada professor (criado sozinho no cadastro).
- **aulas**: a intervenção pedagógica: vídeo, etapa escolar, tema, abordagens pedagógicas, habilidades da BNCC, objetivo, como realizar, público, materiais, avaliação, referências e palavras-chave.
- **salvos**: aulas que cada professor guardou, com anotação pessoal.
- **contagens**: quantas pessoas salvaram cada aula (sem revelar quem).
- **moderadores**: quem aprova as aulas.
- **bncc_habilidades**: lista oficial das habilidades da BNCC ligadas à dança.

## Regras de segurança (resumo)

As regras ficam no próprio banco (Row Level Security), então valem mesmo que alguém tente usar o banco sem o app:

- Só professores com login veem aulas, perfis e vídeos.
- Toda aula nova ou editada fica **pendente** e só aparece no feed depois de aprovada por uma moderadora. Ninguém aprova a própria aula.
- Cada professor só edita e apaga o que é seu; anotações e salvos são privados.
- Os vídeos ficam em pastas separadas por autor e só abrem por links temporários.
- O banco recusa códigos da BNCC que não existem ou que não pertencem à etapa escolhida.
- Ao publicar, o professor declara ter autorização de uso de imagem de todas as pessoas do vídeo (e dos responsáveis, no caso de crianças e adolescentes); o banco registra a data dessa declaração.

## Limites atuais

- Vídeos de até **60 segundos** e **50 MB** (limite por arquivo do plano gratuito do Supabase).
- Formatos aceitos: MP4, MOV e WebM.

## Publicar no GitHub Pages

1. Coloque todos estes arquivos na raiz de um repositório do GitHub.
2. No repositório, abra **Settings → Pages**.
3. Em **Build and deployment**, escolha **Deploy from a branch**, a branch **main** e a pasta **/ (root)**. Salve.
4. Em alguns minutos o app fica disponível em `https://<seu-usuario>.github.io/<nome-do-repositorio>/`.

## Moderação

1. Crie a sua conta pelo próprio app.
2. No Supabase, abra o SQL Editor e rode `supabase/02_moderadora.sql` com o seu e-mail.
3. No app, a área **Moderação** aparece no seu Perfil.

## Testar no computador

Na pasta do projeto, rode um servidor simples (por exemplo, `python3 -m http.server 8000`) e abra `http://localhost:8000` no navegador.

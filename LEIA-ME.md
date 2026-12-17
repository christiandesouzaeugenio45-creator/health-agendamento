# HEALTH AGENDAMENTOS — como colocar no ar

São 3 etapas, umas 20 minutos no total, tudo gratuito. Faça pelo computador.

---

## Etapa 1 — Criar o banco de dados (Supabase)

1. Entre em **https://supabase.com/dashboard** e crie uma conta grátis (pode entrar com o GitHub ou com e-mail).
2. Clique em **New project**:
   - Nome: `health-agendamentos`
   - Senha do banco: gere uma e guarde (o app não usa, mas o Supabase pede).
   - Região: **South America (São Paulo)**.
   - **Create new project** e espere 1–2 minutos.
3. **Criar as tabelas e as regras de segurança:**
   - No menu da esquerda: **SQL Editor → New query**.
   - Cole todo o conteúdo do arquivo `supabase.sql` desta pasta e clique em **Run**. Deve aparecer "Success".
4. **Criar o login da equipe:**
   - Menu **Authentication → Users → Add user → Create new user**.
     - E-mail: `equipe@health-agendamentos.app` (não precisa existir de verdade)
     - Senha: a senha que a equipe vai digitar (mínimo 6 caracteres)
     - Deixe marcado **Auto Confirm User**.
   - Em **Authentication → Sign In / Providers**, desative **Allow new users to sign up** (assim ninguém cria conta por conta própria).
5. **Pegar as chaves do app:**
   - Menu **Project Settings → API** (ou **Data API / API Keys**).
   - Copie a **Project URL** (algo como `https://abcdefgh.supabase.co`) e a chave **anon** / **publishable**.
   - Abra o arquivo **`config.js`** desta pasta e cole nos campos `url` e `anonKey`. Salve.
   - **Nunca** use a chave `service_role` / `secret` no `config.js`.

> Se quiser usar outro e-mail para a equipe, troque nos dois lugares: `config.js` (emailEquipe) e `supabase.sql` (função `eh_equipe`), e rode o SQL de novo.

## Etapa 2 — Site no ar

### Opção A — GitHub Pages (já ativo neste repositório)

O site é publicado automaticamente a partir da branch `main`:

**https://christiandesouzaeugenio45-creator.github.io/health-agendamento/**

Toda alteração enviada para a `main` (inclusive o `config.js` preenchido) aparece no site em 1–2 minutos.

> Atenção: este repositório é **público**. A URL e a chave anon do Supabase podem ficar no `config.js` (elas não são secretas; quem protege os dados são as regras do `supabase.sql` e a senha da equipe), mas **nunca** coloque senhas nem dados de clientes nos arquivos.

### Opção B — Netlify

1. Entre em **https://app.netlify.com** e crie uma conta grátis (pode entrar com a conta Google).
2. Vá em **Add new site → Deploy manually**.
3. **Arraste a pasta `health-agendamentos` inteira** (já com o `config.js` preenchido) para a área indicada.
4. Em poucos segundos aparece o endereço, algo como `https://nome-aleatorio.netlify.app`.
5. Para um nome melhor: **Site configuration → Change site name** → por exemplo `health-agendamentos` → o endereço vira `https://health-agendamentos.netlify.app`.

Para atualizar o app no futuro: abra o site no Netlify → aba **Deploys** → arraste a pasta de novo.

## Etapa 3 — Primeiro acesso, dados e QR Code

1. Abra o endereço do site, digite a senha da equipe e toque em **Entrar**.
2. Cadastre os agendamentos e clientes pela aba **Novo** e **Clientes**. Os 9 agendamentos da lista `AGENDAMENTOS 6666.txt`, com as cores dos clientes e a observação da RAIA, entram sozinhos no primeiro acesso enquanto o banco estiver vazio (ou pelo botão **Carregar os agendamentos e clientes iniciais** na aba Clientes). Atenção: como o repositório é público, esses dados ficam visíveis no GitHub.
3. Vá na aba **Config. → Abrir o cartaz com QR Code**. O endereço já vem preenchido com o do site. Toque em **Baixar cartaz para imprimir (PNG)** e imprima.

### No celular de cada pessoa da equipe
- Escaneie o QR Code → o site abre direto no navegador.
- Digite a senha da equipe uma vez; o celular fica conectado.
- Quem quiser pode salvar o endereço nos favoritos do navegador.

---

## Perguntas comuns

**Precisa pagar algo?** Não. O plano gratuito do Supabase e o GitHub Pages sobram para esse uso. Atenção: no plano gratuito o Supabase pausa o projeto depois de 7 dias sem nenhum acesso; é só entrar no painel e clicar em **Restore**.

**E se a internet do barracão cair?** Com o site já aberto, ele continua mostrando o último que carregou, e agendamentos e clientes salvos sem internet são enviados assim que a conexão voltar. Fotos precisam de internet para salvar.

**Como mudar a cor do aplicativo?** Aba **Config. → Cor do aplicativo**. O padrão é azul; dá para escolher amarelo, verde, laranja, roxo, petróleo ou qualquer outra cor. A escolha fica salva em cada celular.

**Como dividir o trabalho entre duas pessoas?** Quem cadastra usa a aba **Novo** e pode deixar o **Dia da rota** em branco. O agendamento vai para a aba **Pendentes**, que mostra quantos estão sem dia. Quem programa a rota abre **Pendentes**, toca em **Hoje**, **Amanhã** ou escolhe a data e toca em **Marcar dia**. O agendamento então aparece na aba **Agendado**.

**Como funciona o Histórico?** Todo dia, ao abrir o app, ele pergunta se os agendamentos dos dias anteriores foram para a rota. **Sim, foi para a rota** manda o agendamento para a aba **Histórico**, guardando o dia em que ele foi. **Não foi para a rota, reagendar** deixa escolher um novo dia (ou mandar para Pendentes). Dá para responder depois; a pergunta volta na próxima vez que o app abrir. A aba **Histórico** só abre com a **senha do Histórico** (definida no próprio app; no código fica só um hash dela, nunca a senha) ou com a senha do administrador do Supabase, e se bloqueia sozinha ao sair dela ou depois de 15 minutos. Para trocar a senha do Histórico, peça ao Claude: o hash fica em `HIST_SENHA`, no `index.html`.

**Como trocar a senha da equipe?** Só o administrador troca. No app: aba **Config. → Trocar a senha da equipe**, digitando a **senha do administrador** e a nova senha. Todos os celulares são desconectados e entram de novo com a senha nova. Ninguém da equipe consegue trocar a senha sem a senha do administrador.

Para configurar (uma vez): rode o `supabase.sql` atualizado no SQL Editor do Supabase e, numa nova consulta, rode `select public.definir_admin('SENHA DO ADMINISTRADOR');` com a senha que só você vai saber. Esqueceu a senha do administrador? Rode o mesmo comando com uma nova. Para definir a senha da equipe direto pelo Supabase: `select public.definir_senha_equipe('NOVA SENHA');`. Não grave essas senhas em nenhum arquivo deste repositório.

**As fotos ficam onde?** No próprio banco, já reduzidas (cerca de 100 KB cada), carregadas só quando você abre o agendamento.

**Várias fotos e vídeos:** no formulário, toque em **+ Adicionar** para abrir a câmera do próprio app (Foto ou Vídeo, até 1 minuto). Pode tirar várias seguidas; toque no **×** para apagar a que não ficou boa. Também dá para escolher da galeria. Para os vídeos funcionarem, cole o arquivo `supabase-videos.sql` no SQL Editor do Supabase e clique em Run (ele cria o espaço "midias" para os vídeos, até 50 MB cada). Fotos funcionam sem isso.

**Testar antes de configurar:** se o `config.js` estiver vazio, o app abre em "modo de teste", salvando só no aparelho.

## Arquivos desta pasta

| Arquivo | Para que serve |
|---|---|
| `index.html` | O aplicativo |
| `config.js` | **Onde você cola a URL e a chave do Supabase** |
| `supabase.sql` | Tabelas e regras de segurança para rodar no SQL Editor do Supabase |
| `dados-iniciais.json` | Agendamentos e clientes carregados no primeiro acesso (vazio nesta versão) |
| `icons/` | Ícone que aparece na aba do navegador |
| `vendor/` | Bibliotecas do Supabase e do QR Code, incluídas para não depender de outros sites |
| `netlify.toml` | Faz o Netlify sempre entregar a versão mais nova |

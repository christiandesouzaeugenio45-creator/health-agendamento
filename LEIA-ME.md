# HEALTH AGENDAMENTOS — como colocar no ar

São 3 etapas, umas 20 minutos no total, tudo gratuito. Faça pelo computador.

---

## Etapa 1 — Criar o banco de dados (Firebase)

1. Entre em **https://console.firebase.google.com** com uma conta Google (pode ser a da empresa).
2. Clique em **Criar um projeto** → nome: `health-agendamentos` → pode desativar o Google Analytics → **Criar projeto**.
3. **Criar o banco:**
   - No menu da esquerda: **Criação → Firestore Database → Criar banco de dados**.
   - Local: **southamerica-east1 (São Paulo)**.
   - Escolha **Iniciar no modo de produção** → **Criar**.
4. **Colocar as regras de segurança:**
   - Ainda no Firestore, abra a aba **Regras**.
   - Apague o que estiver lá e cole todo o conteúdo do arquivo `firestore.rules` desta pasta.
   - Clique em **Publicar**.
5. **Criar o login da equipe:**
   - Menu **Criação → Authentication → Vamos começar**.
   - Em **Método de login**, escolha **E-mail/senha** → ative a primeira opção → **Salvar**.
   - Aba **Usuários → Adicionar usuário**:
     - E-mail: `equipe@health-agendamentos.app` (não precisa existir de verdade)
     - Senha: a senha que a equipe vai digitar (mínimo 6 caracteres)
6. **Pegar as chaves do app:**
   - Clique na engrenagem ⚙ ao lado de "Visão geral do projeto" → **Configurações do projeto**.
   - Lá embaixo, em "Seus apps", clique no ícone **</>** (Web) → apelido `health` → **Registrar app**.
   - Vai aparecer um bloco `const firebaseConfig = { apiKey: "...", ... }`.
   - Abra o arquivo **`config.js`** desta pasta no Bloco de Notas e copie cada valor para o campo com o mesmo nome. Salve o arquivo.

> Se quiser usar outro e-mail para a equipe, troque nos dois lugares: `config.js` (emailEquipe) e `firestore.rules`.

## Etapa 2 — Site no ar

### Opção A — GitHub Pages (já ativo neste repositório)

O site é publicado automaticamente a partir da branch `main`:

**https://christiandesouzaeugenio45-creator.github.io/health-agendamento/**

Toda alteração enviada para a `main` (inclusive o `config.js` preenchido) aparece no site em 1–2 minutos.

> Atenção: este repositório é **público**. As chaves do Firebase podem ficar no `config.js` (elas não são secretas; quem protege os dados são as regras do `firestore.rules` e a senha da equipe), mas **nunca** coloque senhas nem dados de clientes nos arquivos.

### Opção B — Netlify

1. Entre em **https://app.netlify.com** e crie uma conta grátis (pode entrar com a conta Google).
2. Vá em **Add new site → Deploy manually**.
3. **Arraste a pasta `health-agendamentos` inteira** (já com o `config.js` preenchido) para a área indicada.
4. Em poucos segundos aparece o endereço, algo como `https://nome-aleatorio.netlify.app`.
5. Para um nome melhor: **Site configuration → Change site name** → por exemplo `health-agendamentos` → o endereço vira `https://health-agendamentos.netlify.app`.

Para atualizar o app no futuro: abra o site no Netlify → aba **Deploys** → arraste a pasta de novo.

## Etapa 3 — Primeiro acesso, dados e QR Code

1. Abra o endereço do site, digite a senha da equipe e toque em **Entrar**.
2. Cadastre os agendamentos e clientes pela aba **Novo** e **Clientes**. (Nesta versão pública, `dados-iniciais.json` vem vazio para não expor dados de clientes.)
3. Vá na aba **QR Code**. O endereço já vem preenchido com o do site. Toque em **Baixar cartaz para imprimir (PNG)** e imprima.

### No celular de cada pessoa da equipe
- Escaneie o QR Code → o site abre direto no navegador.
- Digite a senha da equipe uma vez; o celular fica conectado.
- Quem quiser pode salvar o endereço nos favoritos do navegador.

---

## Perguntas comuns

**Precisa pagar algo?** Não. O plano gratuito do Firebase (Spark) e do Netlify sobram para esse uso.

**E se a internet do barracão cair?** Com o site já aberto, ele continua mostrando o último que carregou, e o que for salvo sem internet é enviado assim que a conexão voltar.

**Como trocar a senha da equipe?** Firebase → Authentication → Usuários → menu ⋮ do usuário → *Redefinir senha* (ou apagar e criar de novo com a nova senha). Depois, toque em **Sair deste aparelho** na aba QR Code dos celulares e entre de novo.

**As fotos ficam onde?** No próprio banco, já reduzidas (cerca de 100 KB cada), carregadas só quando você abre o agendamento.

**Testar antes de configurar:** se o `config.js` estiver vazio, o app abre em "modo de teste", salvando só no aparelho.

## Arquivos desta pasta

| Arquivo | Para que serve |
|---|---|
| `index.html` | O aplicativo |
| `config.js` | **Onde você cola as chaves do Firebase** |
| `firestore.rules` | Regras de segurança para colar no Firebase |
| `dados-iniciais.json` | Agendamentos e clientes carregados no primeiro acesso (vazio nesta versão) |
| `icons/` | Ícone que aparece na aba do navegador |
| `vendor/` | Bibliotecas do Firebase e do QR Code, incluídas para não depender de outros sites |
| `netlify.toml` | Faz o Netlify sempre entregar a versão mais nova |

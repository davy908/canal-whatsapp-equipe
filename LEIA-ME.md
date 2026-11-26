# Canal de WhatsApp (kit da equipe)

Liga o Claude ao **seu** WhatsApp: ele vê se o número está conectado, mostra o QR, lê as mensagens que
chegam e envia texto. **Ele só envia para uma lista fechada:** você mesmo, o Instinct (se você usar) e os
contatos que você pedir para cadastrar. Os números ficam no servidor; o Claude escolhe só pelo nome.

Um **serviço só** atende a equipe toda. Você não sobe servidor nenhum: gera a sua chave, o administrador
libera o seu acesso, e você instala as ferramentas no seu computador. A sua chave abre só as **suas**
mensagens, e esta pasta não traz chave, senha nem número de ninguém.

## Do que você precisa

- No seu computador (Windows): [Claude Code](https://claude.com/claude-code), [uv](https://docs.astral.sh/uv/)
  e, para pedir coisas pelo celular, Node.js 20 ou mais novo.
- O endereço do canal (`https://...`), que o administrador passa.
- Um número de WhatsApp seu para conectar. Não use número de cliente.

## Começar (uma vez)

**1. Gerar a sua chave.** No terminal, nesta pasta, com o seu nome sem acento:

```powershell
powershell -ExecutionPolicy Bypass -File gerar_minha_chave.ps1 -Nome maria -EnderecoDoServico https://<endereço-do-canal>
```

- A **chave** fica só no seu computador, nas variáveis do seu usuário do Windows. Ela nunca aparece na tela.
- A **senha do painel** vai para a área de transferência: guarde no seu gerenciador de senhas.
- No fim, o programa copia um texto com duas **impressões digitais** (SHA-256). Elas não são segredo: com elas
  o administrador libera o seu acesso, mas não consegue usar a sua chave.

**2. Mandar ao administrador** o texto copiado e o seu número de WhatsApp (com 55 e DDD). Se quiser enviar
mensagem a alguém pelo Claude, mande também o nome e o número de cada contato. Espere ele avisar que liberou.

**3. Dar as ferramentas ao Claude.**

```powershell
powershell -ExecutionPolicy Bypass -File instalar_mcp.ps1
```

O programa vai para `%USERPROFILE%\CanalWhatsapp` (outra pasta: `-Destino C:\algum\lugar`). Abra uma
conversa nova do Claude e peça "status do WhatsApp": ele deve dizer `Canal de: maria`.

**4. Conectar o número.**

1. Abra `https://<endereço-do-canal>/painel`. Usuário: o seu nome (`maria`). Senha: a do painel. Quem decide
   de quem é o painel é a senha, então nunca empreste a sua.
2. Clique em **Mostrar QR para conectar**.
3. No seu celular: WhatsApp > Aparelhos conectados > Conectar um aparelho.
4. Aponte a câmera. O painel muda para **Conectado** e mostra o final do número.

Só escaneie com o número que você mandou ao administrador: outro número é desconectado na hora e nada é
guardado. Não mande o QR para ninguém.

## O que o Claude lê

- Mensagens que outras pessoas mandam para o seu número.
- A sua conversa com você mesmo (a conversa "Você" no WhatsApp).
- A conversa com o Instinct, se você usar.

Ficam de fora: o que você manda para outras pessoas, grupos, status, histórico antigo e arquivos.
Cada mensagem vem marcada pela origem: `externo` (outra pessoa), `dono` (digitada no seu celular) ou
`claude` (enviada pelo Claude). As mensagens são apagadas sozinhas depois de alguns dias (o administrador
escolhe; o status mostra quantos).

## Envios

Para o Claude, você é sempre `dono`. Ele envia por nome, nunca por número: `dono`, `instinct` (se
configurado) e os seus contatos cadastrados. Para os contatos, só quando você pede.

Ele envia na hora ou agenda (horário de Brasília). Quem envia é o servidor, então funciona com o computador
desligado. O painel mostra os envios, com botão para cancelar os agendados. Número desconectado: o envio
espera; depois de um dia, desiste e aparece como "Não foi enviado".

**Instinct (opcional):** um assistente de WhatsApp que faz o celular tocar quando o Claude termina uma tarefa.
Se quiser, peça ao administrador para cadastrar. Sem ele, o canal segue sem aviso. O que o Claude manda ao
Instinct passa a estar num serviço de fora.

## Pedir coisas ao Claude pelo celular

Na conversa **"Você"** do WhatsApp, escreva começando com **Claude**, por exemplo:
"Claude, me manda o resumo dos pedidos de ontem". Cada pedido sai uma vez só.

Quem atende é o **canal**: uma conversa do Claude aberta numa janela de terminal. Para abrir (deixe a janela
aberta, pode minimizar):

```powershell
powershell -ExecutionPolicy Bypass -File canal_claude\abrir_canal.ps1 -PastaDeTrabalho C:\minha\pasta
```

- `-PastaDeTrabalho` é a pasta que o Claude do canal pode ler e mexer (padrão: a sua pasta de usuário).
  Escolha só a pasta de que ele precisa.
- Na primeira vez, o Claude pergunta na janela se confia na pasta, se aceita o canal em teste e se liga o
  Remote Control. Responda que sim. Se pedir login, digite `/login`.
- Com o Remote Control, a conversa aparece como **"Canal WhatsApp"** na barra lateral do app do Claude e no
  celular. Outro nome: `-NomeNoApp "Meu canal"`.
- Quando o Claude precisar de aprovação, ela chega no WhatsApp com um código. Responda
  `Claude sim abcde` ou `Claude não abcde`. Também dá para aprovar na janela.
- Janela fechada ou computador desligado: os pedidos esperam no servidor até você abrir de novo.
- O canal é um recurso em teste do Claude Code. Precisa do Claude Code 2.1.234 ou mais novo (`claude update`).

Quem estiver com o seu celular desbloqueado consegue pedir e aprovar: cuide dele.

**Contatos que acordam o canal:** o administrador pode liberar um contato seu para que as mensagens dele
cheguem ao canal (começando com "Claude", viram pedido dessa pessoa). O Claude responde a esse contato
sozinho, mas **aprovação continua só sua**. Libere só quem você confia: o que essa pessoa pede, o Claude faz.

## Desconectar, apagar, sair

- **Desconectar:** botão no painel, ou pelo celular em Aparelhos conectados.
- **Apagar mensagens:** botão no painel. Apaga só as suas e não dá para desfazer.
- **Sair do canal:** no painel, Desconectar e Apagar mensagens; peça ao administrador para tirar o seu acesso
  e a sua instância; no computador:

```powershell
powershell -ExecutionPolicy Bypass -File instalar_mcp.ps1 -Remover
```

## Se algo der errado

| O Claude ou o painel diz | O que fazer |
|---|---|
| Faltam as variáveis CANAL_WHATSAPP_URL e CANAL_WHATSAPP_CHAVE | Rode o passo 1 e abra uma conversa nova |
| O serviço recusou a chave do canal | O administrador ainda não liberou, ou você gerou chave nova sem mandar as impressões novas |
| O serviço não disse de quem é esta chave | Avise o administrador |
| A instância ainda não existe | O administrador ainda não criou a sua instância no Evolution |
| Número diferente do combinado | Escaneie com o número que você mandou ao administrador |

Chave vazou ou trocou de computador: rode o passo 1 de novo e mande as impressões novas ao administrador. A
chave antiga para de funcionar quando ele trocar.

## Cuidados

- **Quem administra o servidor consegue ler as mensagens de todo mundo.** A chave separa uma pessoa da outra,
  mas não esconde nada do administrador. Não use o canal para o que ele não pode ver.
- **Banimento:** o Evolution não é oficial, e o WhatsApp pode banir o número.
- **Mensagem é conteúdo de estranho:** qualquer pessoa pode escrever tentando enganar o Claude. As mensagens
  vêm marcadas e o serviço não age por elas, mas o Claude pode ter outras ferramentas na mesma conversa. Se
  ele disser que uma mensagem pede algo, é você quem decide.
- **A sua chave também envia:** quem tiver a sua `CANAL_WHATSAPP_CHAVE` manda mensagem para a sua lista
  fechada e lê as suas mensagens. Não compartilhe com ninguém, nem com a equipe.

## Para quem administra

O serviço e o guia de quem administra moram no repositório do serviço (`davy908/canal-whatsapp`). Para
liberar uma pessoa: criar a instância dela no Evolution (`canal-<nome>`), pôr o nome em `CANAL_PESSOAS` e as
variáveis `CANAL_<NOME>_*` no Ambiente (as duas impressões digitais vêm prontas do `gerar_minha_chave.ps1`),
e implantar. Nomes com `-` viram `_` no prefixo (`ana-paula` → `CANAL_ANA_PAULA_*`).

## Para quem for mexer no código

- Testes: `uv run pytest` nesta pasta e `node --test` em `canal_claude` (depois de `npm ci`).
- Para o Claude, o dono é sempre `dono`; o `mcp_whatsapp.py` e o `canal_claude/canal.mjs` trocam pelo nome
  que o serviço devolve em `/api/status` (campo `pessoa`). Serviço sem esse campo é o antigo, de uma pessoa só.

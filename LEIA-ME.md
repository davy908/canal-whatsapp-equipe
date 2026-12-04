# Canal de WhatsApp (kit da equipe)

Liga o Claude ao **seu** WhatsApp: ele vê se o número está conectado, lê as mensagens que chegam e envia
texto **para você, para os seus contatos cadastrados ou para qualquer número**, sempre que você mandar. Para
contatos cadastrados, o Claude escolhe só pelo nome.

Um **serviço só** atende a equipe toda. Você não sobe servidor nenhum e não mexe em chave nem senha: quem
administra manda um **convite**, e o instalador faz o resto. A sua chave abre só as **suas** mensagens, e
esta pasta não traz chave, senha nem número de ninguém.

## Instalar (uma vez)

Você precisa de um computador com **Windows**, do **Claude Code** com login feito e de um **número de
WhatsApp seu** (nunca número de cliente). Sem o Claude Code: aperte a tecla Windows, escreva `PowerShell`,
aperte Enter, cole `winget install Anthropic.ClaudeCode`, aperte Enter, depois escreva `claude` e faça o login.

1. Mande ao administrador o seu primeiro nome e o número do seu WhatsApp (com 55 e DDD).
2. Ele responde com uma mensagem pronta, com um **convite**. Abra o Claude Code e cole a mensagem inteira.
   O Claude roda o instalador. (Se preferir, cole só a linha que começa com `&` no PowerShell.)
3. O instalador põe o que faltar (uv e Node.js), dá ao Claude as ferramentas do canal e guarda a sua chave
   neste computador. Você não vê a chave em momento nenhum.
4. No fim, abre um **QR** no navegador. No celular: WhatsApp > Aparelhos conectados > Conectar um aparelho,
   e aponte a câmera. A página muda para **Conectado**.
5. Abra uma conversa **nova** do Claude e peça "status do WhatsApp": ele deve dizer `Canal de: <seu nome>`.

Sobre o convite:

- Vale **uma vez só** e por 48 horas. Não repasse para ninguém.
- Se aparecer "Este convite já foi usado" e não foi você, avise o administrador **na hora**: alguém pegou o
  seu convite antes. Ele cancela a chave e manda outro.
- Rodar de novo o mesmo convite **no mesmo computador** não estraga nada: serve para reinstalar ou ver um QR
  novo se o tempo acabou.
- Só escaneie com o número que você passou ao administrador: outro número é desconectado na hora e nada é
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

Para o Claude, você é sempre `dono`. Ele envia por nome (`dono`, `instinct` se configurado, e os seus
contatos cadastrados) ou para **qualquer número**, com 55 e DDD. Para os outros, só quando você pede nesta
conversa, com o texto que você aprovou.

Ele envia na hora ou agenda (horário de Brasília). Quem envia é o servidor, então funciona com o computador
desligado. Para ver ou cancelar os agendados, peça ao Claude. Número desconectado: o envio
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
powershell -ExecutionPolicy Bypass -File $HOME\CanalWhatsapp\kit\canal_claude\abrir_canal.ps1 -PastaDeTrabalho C:\minha\pasta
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

## Desconectar, sair

- **Desconectar:** pelo celular, em Aparelhos conectados.
- **Apagar as mensagens guardadas:** peça ao administrador.
- **Sair do canal:** desconecte pelo celular, peça ao administrador para revogar a sua chave e, no computador:

```powershell
powershell -ExecutionPolicy Bypass -File $HOME\CanalWhatsapp\kit\instalar_mcp.ps1 -Remover
```

## Se algo der errado

| Aparece | O que fazer |
|---|---|
| Falta o Claude Code neste computador | `winget install Anthropic.ClaudeCode`, abra o Claude uma vez e faça login, depois rode o convite de novo |
| Instalei o uv (ou o Node.js), mas o Windows ainda não o enxerga | Feche o PowerShell (ou o Claude), abra de novo e rode o mesmo convite |
| `winget` "não é reconhecido" | Abra a Microsoft Store, procure "Instalador de Aplicativo" e atualize. Ou peça ajuda ao administrador |
| Este convite já foi usado | Se não foi você neste computador, avise o administrador agora |
| Este convite venceu / o canal não reconheceu este convite | Peça um convite novo (ou confira se copiou o link inteiro) |
| A chave guardada neste computador não vale mais | O administrador revogou a chave: peça um convite novo |
| O seu canal ainda não está pronto do lado do servidor | O administrador ainda não criou a sua instância. Avise e rode o convite de novo depois |
| O WhatsApp não conectou a tempo | Rode o mesmo convite de novo e escaneie logo |
| O Claude não mostra as ferramentas do WhatsApp | Abra uma conversa **nova** (conversa aberta antes não enxerga) |
| O serviço não disse de quem é esta chave | Avise o administrador |

Trocou de computador ou acha que a chave vazou: peça um convite novo. A chave antiga para de valer quando
você usar o convite novo.

## Cuidados

- **Quem administra o servidor consegue ler as mensagens de todo mundo.** A chave separa uma pessoa da outra,
  mas não esconde nada do administrador. Não use o canal para o que ele não pode ver.
- **Banimento:** o Evolution não é oficial, e o WhatsApp pode banir o número.
- **Mensagem é conteúdo de estranho:** qualquer pessoa pode escrever tentando enganar o Claude. As mensagens
  vêm marcadas e o serviço não age por elas, mas o Claude pode ter outras ferramentas na mesma conversa. Se
  ele disser que uma mensagem pede algo, é você quem decide.
- **A sua chave também envia:** quem tiver a sua `CANAL_WHATSAPP_CHAVE` manda mensagem para qualquer
  número, em seu nome, e lê as suas mensagens. Não compartilhe com ninguém, nem com a equipe.

## Para quem administra

O serviço e o guia de quem administra moram em `davy908/canal-whatsapp`. Para liberar uma pessoa:

1. Criar a instância dela no Evolution (`canal-<nome>`), pôr o nome em `CANAL_PESSOAS` e, no Ambiente,
   `CANAL_<NOME>_EVOLUTION_TOKEN` e `CANAL_<NOME>_NUMERO`. Implantar. Nomes com `-` viram `_` no prefixo
   (`ana-paula` → `CANAL_ANA_PAULA_*`).
2. Criar o convite e mandar a mensagem copiada só para a pessoa:

   ```powershell
   powershell -ExecutionPolicy Bypass -File convidar.ps1 -Pessoa maria
   ```

Na primeira vez, prepare o seu computador. A chave de administrador fica só nas suas variáveis do Windows; a
linha `CANAL_ADMIN_CHAVE_HASH=...` que ele copia vai para o Ambiente do serviço:

```powershell
powershell -ExecutionPolicy Bypass -File convidar.ps1 -Preparar -EnderecoDoServico https://<endereço-do-canal>
```

## Para quem for mexer no código

- Testes: `uv run pytest` nesta pasta e `node --test` em `canal_claude` (depois de `npm ci`).
- Instalador: `node tests/servidor_de_convite_falso.mjs 8765` sobe um serviço falso e imprime um convite;
  rode o `instalar.ps1` com `-Teste -Kit . -SemNavegador` (não instala programa, não mexe no Claude e não
  grava variável do usuário). O `instalar.ps1` fica **sem BOM**: o PowerShell o baixa pelo `irm`, e o BOM
  esconderia o `param()`.
- Para o Claude, o dono é sempre `dono`; o `mcp_whatsapp.py` e o `canal_claude/canal.mjs` trocam pelo nome
  que o serviço devolve em `/api/status` (campo `pessoa`). Serviço sem esse campo é o antigo, de uma pessoa só.

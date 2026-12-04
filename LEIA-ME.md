# Canal de WhatsApp (kit da equipe)

Liga o Claude ao **seu** WhatsApp: ele vê se o número está conectado, mostra o QR, lê as mensagens que
chegam e envia texto **para você, para os seus contatos cadastrados ou para qualquer número**, sempre que
você mandar. Para contatos cadastrados, o Claude escolhe só pelo nome.

Um **serviço só** atende a equipe toda. Você não sobe servidor nenhum: gera a sua chave, o administrador
libera o seu acesso, e você instala as ferramentas no seu computador. A sua chave abre só as **suas**
mensagens, e esta pasta não traz chave, senha nem número de ninguém.

## Antes de começar

Você precisa de:

- Um computador com **Windows**.
- O **endereço do canal** (começa com `https://`). Quem administra (o Davy) passa para você.
- Um **número de WhatsApp seu** para conectar. Não use número de cliente.

**Terminal** é a janela preta (ou azul) onde você cola comandos. Para abrir: aperte a tecla **Windows**,
escreva `PowerShell` e aperte Enter. Para colar um comando: clique com o botão direito na janela e aperte
Enter. Nada acontece até você apertar Enter.

### Instalar os programas (só uma vez)

Cole um comando por vez e espere voltar o cursor antes do próximo. Se o computador já tem o programa,
aparece um aviso de "já instalado": pode seguir.

1. **Claude Code:**

   ```powershell
   winget install Anthropic.ClaudeCode
   ```

2. **uv** (faz as ferramentas do Claude rodarem):

   ```powershell
   winget install --id astral-sh.uv
   ```

3. **Node.js** (só para pedir coisas pelo celular; pode pular se não for usar):

   ```powershell
   winget install OpenJS.NodeJS.LTS
   ```

4. **Feche o PowerShell e abra de novo.** Sem isso, o Windows não enxerga o que acabou de instalar.
5. Confira, colando um por vez. Cada um deve mostrar um número de versão:

   ```powershell
   claude --version
   uv --version
   node --version
   ```

   Se algum disser "não é reconhecido", veja a tabela "Se algo der errado", no fim.
6. Abra o Claude uma vez e entre na sua conta: escreva `claude`, aperte Enter e siga o login. Para sair,
   escreva `/exit`.

### Pegar esta pasta

Se você recebeu o kit como arquivo `.zip`: clique com o botão direito, **Extrair tudo**, e guarde em um lugar
fixo (por exemplo `C:\CanalWhatsapp-kit`). Não rode de dentro do zip.

Depois, abra o terminal **dentro da pasta**: abra a pasta no Explorador, clique com o botão direito num
espaço vazio e escolha **Abrir no Terminal**. (Ou, no PowerShell: `cd C:\CanalWhatsapp-kit`.) Os comandos
abaixo só funcionam com o terminal aberto nesta pasta.

## Começar (uma vez)

**1. Gerar a sua chave.** Troque `maria` pelo seu primeiro nome, em minúsculas e sem acento, e o endereço
pelo que o administrador passou:

```powershell
powershell -ExecutionPolicy Bypass -File gerar_minha_chave.ps1 -Nome maria -EnderecoDoServico https://<endereço-do-canal>
```

O que aparece na tela, em ordem:

1. "A senha do seu painel está copiada." Abra o seu gerenciador de senhas (ou um bloco de notas seguro), cole
   e salve. Volte ao terminal e aperte **Enter** em "Guardou?".
2. "O texto para o administrador está copiado", seguido de três linhas (`Canal WhatsApp: liberar maria`
   e duas que começam com `CANAL_`). Cole tudo numa mensagem para o administrador (passo 2).

- A **chave** fica só no seu computador, nas variáveis do seu usuário do Windows. Ela nunca aparece na tela.
- A **senha do painel** só aparece uma vez: se perder, rode este passo de novo e mande as impressões novas.
- As duas **impressões digitais** (SHA-256) não são segredo: com elas o administrador libera o seu acesso, mas
  não consegue usar a sua chave.

**2. Mandar ao administrador** o texto copiado e o seu número de WhatsApp (com 55 e DDD). Se quiser enviar
mensagem a alguém pelo Claude, mande também o nome e o número de cada contato. **Espere ele avisar que
liberou**: os próximos passos só funcionam depois disso.

**3. Dar as ferramentas ao Claude.**

```powershell
powershell -ExecutionPolicy Bypass -File instalar_mcp.ps1
```

Deve terminar com "Pronto. Abra uma conversa nova para o Claude ver as ferramentas." O programa vai para
`%USERPROFILE%\CanalWhatsapp` (outra pasta: `-Destino C:\algum\lugar`). Abra uma conversa **nova** do Claude
e peça "status do WhatsApp": ele deve dizer `Canal de: maria`.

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

Para o Claude, você é sempre `dono`. Ele envia por nome (`dono`, `instinct` se configurado, e os seus
contatos cadastrados) ou para **qualquer número**, com 55 e DDD. Para os outros, só quando você pede nesta
conversa, com o texto que você aprovou.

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
| `claude`, `uv` ou `node` "não é reconhecido" | Feche o PowerShell e abra de novo. Se continuar, rode de novo o `winget install` daquele programa |
| `winget` "não é reconhecido" | Abra a Microsoft Store, procure "Instalador de Aplicativo" e atualize. Ou peça ajuda ao administrador |
| "não é possível carregar o arquivo" / "o arquivo não foi encontrado" | O terminal não está na pasta do kit. Veja "Pegar esta pasta" |
| "O nome precisa começar com letra..." | Use só letras minúsculas sem acento, sem espaço (`maria`, não `Maria Silva`) |
| Faltam as variáveis CANAL_WHATSAPP_URL e CANAL_WHATSAPP_CHAVE | Rode o passo 1 e abra uma conversa **nova** do Claude |
| O Claude não mostra as ferramentas do WhatsApp | Rode o passo 3 e abra uma conversa nova (conversa aberta antes não enxerga) |
| O QR não aparece, ou vence | Clique de novo em "Mostrar QR para conectar" e escaneie logo |
| `npm` "não é reconhecido" ao abrir o canal | Instale o Node.js (passo 3 de "Instalar os programas") e abra um terminal novo |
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
- **A sua chave também envia:** quem tiver a sua `CANAL_WHATSAPP_CHAVE` manda mensagem para qualquer
  número, em seu nome, e lê as suas mensagens. Não compartilhe com ninguém, nem com a equipe.

## Para quem administra

O serviço e o guia de quem administra moram no repositório do serviço (`davy908/canal-whatsapp`). Para
liberar uma pessoa: criar a instância dela no Evolution (`canal-<nome>`), pôr o nome em `CANAL_PESSOAS` e as
variáveis `CANAL_<NOME>_*` no Ambiente (as duas impressões digitais vêm prontas do `gerar_minha_chave.ps1`),
e implantar. Nomes com `-` viram `_` no prefixo (`ana-paula` → `CANAL_ANA_PAULA_*`).

## Para quem for mexer no código

- Testes: `uv run pytest` nesta pasta e `node --test` em `canal_claude` (depois de `npm ci`).
- Para o Claude, o dono é sempre `dono`; o `mcp_whatsapp.py` e o `canal_claude/canal.mjs` trocam pelo nome
  que o serviço devolve em `/api/status` (campo `pessoa`). Serviço sem esse campo é o antigo, de uma pessoa só.

# Canal de WhatsApp (versão para a equipe)

Liga o Claude ao **seu** WhatsApp: ele vê se o número está conectado, mostra o QR, lê as mensagens que
chegam e envia texto. **Ele só envia para uma lista fechada:** você mesmo (`dono`), o Instinct (opcional) e
os contatos que você cadastrar. Os números ficam no servidor; o Claude escolhe só pelo nome.

Esta pasta não traz chave, senha nem número de ninguém. Cada pessoa sobe o **próprio** serviço, com a
**própria** instância no Evolution e as **próprias** chaves. Nada é compartilhado entre pessoas.

## Do que você precisa

- Acesso ao EasyPanel e ao Manager do Evolution que a equipe usa (peça a quem administra).
- No seu computador (Windows): [Claude Code](https://claude.com/claude-code), [uv](https://docs.astral.sh/uv/)
  e, para pedir coisas pelo celular, Node.js 20 ou mais novo.
- Um número de WhatsApp seu para conectar. Não use número de cliente.

## Colocar no ar (uma vez por pessoa)

Nos exemplos, troque `seunome` pelo seu nome sem acento (ex.: `maria`).

**1. Criar a sua instância no Evolution.** Abra o Manager do Evolution
(`https://<endereço-do-evolution>/manager`), crie uma instância com o nome `canal-seunome` e o canal
Baileys, e copie a chave dessa instância (campo Token). Use essa, **nunca a chave geral**: com a geral o
serviço recusa e avisa no painel.

**2. Criar o seu serviço no EasyPanel.** No projeto onde está o Evolution, crie um serviço App chamado
`canal-whatsapp-seunome`:

- **Fonte:** Upload, com o pacote desta pasta (ou o repositório do GitHub, se a equipe tiver um).
- **Domínios:** porta 8000. Anote o endereço `https://...` que o EasyPanel der.
- **Armazenamento:** Volume montado em `/data`.
- **Ambiente:** veja o passo 3.

**3. Gerar as chaves.** No seu terminal, nesta pasta:

```powershell
powershell -ExecutionPolicy Bypass -File preparar_chaves.ps1 -EnderecoDoServico https://<endereço-do-seu-serviço>
```

O programa copia cada chave para você colar no EasyPanel, sem mostrar na tela, e guarda a de leitura nas
variáveis do seu usuário do Windows. O Ambiente fica assim (modelo completo em `.env.example`):

```text
CANAL_INSTANCIA=canal-seunome
EVOLUTION_TOKEN_INSTANCIA=(a chave copiada da sua instância)
CANAL_CHAVE_LEITURA=(copiada pelo programa)
CANAL_SENHA_PAINEL=(copiada pelo programa; guarde no seu gerenciador de senhas)
CANAL_NUMERO_ESPERADO=(o seu número, com 55 e DDD)
CANAL_DIAS_GUARDA=7
EVOLUTION_URL=http://<projeto>_evolution-api:8080
CANAL_URL_WEBHOOK=http://<projeto>_canal-whatsapp-seunome:8000/webhook/evolution
```

**Atenção ao `CANAL_URL_WEBHOOK`:** ele tem de apontar para o **seu** serviço. Se apontar para o de outra
pessoa, as suas mensagens vão para ela. Por isso o serviço não tem valor padrão e não sobe sem ele.

Depois, clique em **Implantar**.

**4. Dar as ferramentas ao Claude.**

```powershell
powershell -ExecutionPolicy Bypass -File instalar_mcp.ps1
```

O programa vai para `%USERPROFILE%\CanalWhatsapp` (outra pasta: `-Destino C:\algum\lugar`). Abra uma
conversa nova do Claude para ele ver as ferramentas.

## Conectar o número

1. Abra `https://<endereço-do-seu-serviço>/painel`. Em usuário, escreva qualquer coisa. Em senha, use a senha do painel.
2. Clique em **Mostrar QR para conectar**.
3. No seu celular: WhatsApp > Aparelhos conectados > Conectar um aparelho.
4. Aponte a câmera. O painel muda para **Conectado** e mostra o final do número.

Só escaneie com o número que está em `CANAL_NUMERO_ESPERADO`: outro número é desconectado na hora e nada é
guardado. Não mande o QR para ninguém.

## O que o Claude lê

- Mensagens que outras pessoas mandam para o seu número.
- A sua conversa com você mesmo (a conversa "Você" no WhatsApp).
- A conversa com o Instinct, se você configurou.

Ficam de fora: o que você manda para outras pessoas, grupos, status, histórico antigo e arquivos.
Cada mensagem vem marcada pela origem: `externo` (outra pessoa), `dono` (digitada no seu celular) ou
`claude` (enviada pelo Claude). As mensagens são apagadas sozinhas depois de `CANAL_DIAS_GUARDA` dias
(no máximo 5.000 guardadas).

## Envios

O Claude envia por nome, nunca por número: `dono`, `instinct` (se configurado) e os contatos de
`CANAL_CONTATOS` (`maria:5511999990000;pedro:5524999990000`, no Ambiente). Para os contatos, só quando você pede.

Ele envia na hora ou agenda (horário de Brasília). Quem envia é o servidor, então funciona com o computador
desligado. O painel mostra os envios, com botão para cancelar os agendados. Número desconectado: o envio
espera; depois de um dia, desiste e aparece como "Não foi enviado".

### Instinct (opcional)

O Instinct é um assistente de WhatsApp que faz o celular tocar quando o Claude termina uma tarefa. Para usar,
ponha o número dele em `CANAL_NUMERO_INSTINCT` (com DDI). Sem essa variável, não existe o destino `instinct`
e o canal segue sem aviso. Tudo o que o Claude manda para o Instinct passa a estar num serviço de fora.

## Pedir coisas ao Claude pelo celular

Na conversa **"Você"** do WhatsApp, escreva começando com **Claude**, por exemplo:
"Claude, me manda o resumo dos pedidos de ontem". Cada pedido sai uma vez só.

Quem atende é o **canal**: uma conversa do Claude aberta numa janela de terminal. Para abrir (deixe a janela
aberta, pode minimizar):

```powershell
powershell -ExecutionPolicy Bypass -File canal_claude\abrir_canal.ps1
```

- `-PastaDeTrabalho C:\minha\pasta` escolhe a pasta que o Claude do canal pode ler e mexer (padrão: a sua
  pasta de usuário). Escolha só a pasta de que ele precisa.
- Na primeira vez, o Claude pergunta na janela se confia na pasta, se aceita o canal em teste e se liga o
  Remote Control. Responda que sim. Se pedir login, digite `/login`.
- Com o Remote Control, a conversa aparece como **"Canal WhatsApp"** na barra lateral do app do Claude e no
  celular. Outro nome: `-NomeNoApp "Meu canal"`.
- Quando o Claude precisar de aprovação, ela chega no WhatsApp com um código. Responda
  `Claude sim abcde` ou `Claude não abcde`. Também dá para aprovar na janela.
- Janela fechada ou computador desligado: os pedidos esperam no servidor até você abrir de novo.
- O canal é um recurso em teste do Claude Code. Precisa do Claude Code 2.1.234 ou mais novo (`claude update`).

Quem estiver com o seu celular desbloqueado consegue pedir e aprovar: cuide dele.

### Contatos que acordam o canal

Por padrão, mensagem de outra pessoa só fica guardada para leitura: nunca acorda o canal. Para liberar
alguém, ponha o nome em `CANAL_CONTATOS_WEBHOOK` (o nome precisa existir em `CANAL_CONTATOS`).

- **Toda** mensagem desse contato chega ao canal, marcada com o nome dele.
- Começando com **Claude**, chega como **pedido**: o Claude trata como pedido dessa pessoa, com a confiança
  que você deu. Sem "Claude", chega como **mensagem**: informação para seguir o plano.
- O Claude responde a esse contato sozinho. O servidor recusa qualquer nome fora da lista.
- **Aprovação continua só sua.** "Claude sim abcde" vindo do contato vira só mensagem.
- Libere só quem você confia: o que essa pessoa pede, o Claude faz.

## Desconectar, apagar, desligar

- **Desconectar:** botão no painel, ou pelo celular em Aparelhos conectados.
- **Apagar mensagens:** botão no painel. Não dá para desfazer. O Evolution pode guardar mensagens no banco
  dele; isso só some quando a sua instância é apagada no Manager.
- **Desligar tudo**, nesta ordem: no painel, Desconectar e Apagar mensagens; no EasyPanel, apague o **seu**
  serviço (o volume vai junto); no Manager, apague a **sua** instância (**só a sua**: as outras são de outras
  pessoas e dos clientes); no computador:

```powershell
powershell -ExecutionPolicy Bypass -File instalar_mcp.ps1 -Remover
```

## Se algo der errado

| O painel diz | O que fazer |
|---|---|
| A instância ainda não existe | Crie no Manager com o nome exato de `CANAL_INSTANCIA` |
| A chave colocada é a geral | Troque `EVOLUTION_TOKEN_INSTANCIA` pela chave da sua instância e implante de novo |
| O Evolution não respondeu, ou a chave está errada | Veja se o Evolution está no ar, confira `EVOLUTION_URL` e a chave |
| Número diferente do combinado | Escaneie com o número certo, ou corrija `CANAL_NUMERO_ESPERADO` |
| O serviço não sobe | Veja o log no EasyPanel: ele diz qual variável falta, sem mostrar valor |

Se a chave do canal vazar, rode `preparar_chaves.ps1` de novo, cole as novas no EasyPanel e implante.

## Cuidados

- **Banimento:** o Evolution não é oficial, e o WhatsApp pode banir o número.
- **Mensagem é conteúdo de estranho:** qualquer pessoa pode escrever tentando enganar o Claude. As mensagens
  vêm marcadas e o serviço não age por elas, mas o Claude pode ter outras ferramentas na mesma conversa. Se
  ele disser que uma mensagem pede algo, é você quem decide.
- **A chave do canal também envia:** quem tiver `CANAL_WHATSAPP_CHAVE` pode mandar mensagem para a sua lista
  fechada. Não compartilhe a sua com ninguém, nem com a equipe.

## Para quem for mexer no código

- Testes: `uv run pytest` nesta pasta (usam um dublê do Evolution 2.3.7) e `node --test` em `canal_claude`
  (depois de `npm ci`).
- Depois de mudar dependência: `uv lock` e `uv export --no-dev --format requirements-txt --no-emit-project -o requirements.txt`.
- Antes de atualizar o Evolution para a 2.4, confira a licença dessa versão.

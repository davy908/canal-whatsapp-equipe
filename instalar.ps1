# Instala o canal do WhatsApp neste computador com o convite que o administrador mandou.
#
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/davy908/canal-whatsapp-equipe/main/instalar.ps1))) -Convite https://<endereço-do-canal>/convite/<código>
#
# O que ele faz, sem pedir nada além do QR no fim:
#   1. instala o uv e o Node.js, se faltarem;
#   2. baixa este kit e dá ao Claude as ferramentas do canal;
#   3. troca o convite pela sua chave. A chave vai direto para as variáveis do seu usuário do Windows e
#      nunca aparece na tela. O convite vale uma vez só: depois de usado, não serve para mais ninguém;
#   4. abre o QR no navegador para você escanear com o celular e espera conectar.
#
# Sem BOM de propósito: baixado pelo irm, o BOM vira o primeiro caractere e o PowerShell deixa de ver o
# param() lá embaixo.
#
# Rodar de novo com o mesmo convite já usado não estraga nada: se a chave deste computador ainda vale,
# ele só reinstala as ferramentas.

param(
    [Parameter(Mandatory = $true)][string]$Convite,
    [string]$Destino = (Join-Path $HOME 'CanalWhatsapp'),
    # De onde vem o kit: o zip do GitHub ou, para testar, uma pasta local com o kit.
    [string]$Kit = 'https://codeload.github.com/davy908/canal-whatsapp-equipe/zip/refs/heads/main',
    [int]$MinutosParaEscanear = 5,
    [switch]$SemNavegador,
    # Para testar contra um serviço falso: não instala programa, não mexe no Claude e guarda a chave só
    # nesta janela, sem tocar nas variáveis do usuário.
    [switch]$Teste
)

$ErrorActionPreference = 'Stop'
$escopo = if ($Teste) { 'Process' } else { 'User' }
$ProgressPreference = 'SilentlyContinue' # a barra de progresso deixa o download do PowerShell 5 lento
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# --- o convite ---------------------------------------------------------------------------------------

# https sempre; http só no próprio computador, para testar.
$formato = '^(?<base>https://[a-z0-9.-]+(:\d+)?|http://(127\.0\.0\.1|localhost)(:\d+)?)/convite/(?<codigo>[A-Za-z0-9_-]{20,128})/?$'
$achou = [regex]::Match($Convite.Trim(), $formato, 'IgnoreCase')
if (-not $achou.Success) {
    throw 'Este não parece um convite do canal. Ele tem o formato https://<endereço>/convite/<código>. Peça um novo a quem administra.'
}
$base = $achou.Groups['base'].Value.ToLower()
$codigo = $achou.Groups['codigo'].Value

function Pedir-Ao-Canal([string]$Metodo, [string]$Caminho, $Corpo = $null, [string]$Chave = $null) {
    # Devolve @{ status; dados }, com erro HTTP incluído: quem chama decide o que cada um quer dizer.
    $opcoes = @{ Method = $Metodo; Uri = $base + $Caminho; TimeoutSec = 30; MaximumRedirection = 0; UseBasicParsing = $true; Headers = @{} }
    if ($Chave) { $opcoes.Headers['Authorization'] = "Bearer $Chave" }
    if ($null -ne $Corpo) {
        $opcoes.ContentType = 'application/json; charset=utf-8'
        $opcoes.Body = [Text.Encoding]::UTF8.GetBytes(($Corpo | ConvertTo-Json -Compress))
    }
    try {
        $resposta = Invoke-WebRequest @opcoes
        $texto = [Text.Encoding]::UTF8.GetString($resposta.RawContentStream.ToArray())
        return @{ status = [int]$resposta.StatusCode; dados = ($texto | ConvertFrom-Json) }
    } catch {
        $http = $_.Exception.Response # erro de HTTP (4xx/5xx) traz a resposta; falha de rede, não
        if ($null -eq $http) { throw "Não consegui falar com o canal em $base. Confira a internet e tente de novo." }
        $texto = if ($_.ErrorDetails) { $_.ErrorDetails.Message } else { '' }
        if (-not $texto -and $http -is [System.Net.HttpWebResponse]) {
            # PowerShell 5: o corpo do erro fica só no fluxo da resposta.
            try { $texto = (New-Object IO.StreamReader($http.GetResponseStream(), [Text.Encoding]::UTF8)).ReadToEnd() } catch { }
        }
        $dados = $null
        try { $dados = $texto | ConvertFrom-Json } catch { }
        return @{ status = [int]$http.StatusCode; dados = $dados }
    }
}

# --- programas ------------------------------------------------------------------------------------

function Atualizar-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}

function Garantir-Programa([string]$Comando, [string]$IdWinget, [string]$Nome) {
    if (Get-Command $Comando -ErrorAction SilentlyContinue) { return }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw "Falta o $Nome e este Windows não tem o winget para instalar. Peça ajuda a quem administra."
    }
    Write-Host "Instalando o $Nome..."
    winget install --id $IdWinget -e --silent --accept-source-agreements --accept-package-agreements | Out-Null
    Atualizar-Path
    if (-not (Get-Command $Comando -ErrorAction SilentlyContinue)) {
        throw "Instalei o $Nome, mas o Windows ainda não o enxerga. Feche esta janela, abra outra e rode o mesmo comando de novo."
    }
}

if ($Teste) {
    Write-Host '[teste] sem instalar programas'
} elseif (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    throw 'Falta o Claude Code neste computador. Instale com: winget install Anthropic.ClaudeCode   (depois abra o Claude uma vez e faça login).'
} else {
    Garantir-Programa 'uv' 'astral-sh.uv' 'uv'
    Garantir-Programa 'node' 'OpenJS.NodeJS.LTS' 'Node.js'
}

# --- o kit -----------------------------------------------------------------------------------------

$temporaria = Join-Path ([IO.Path]::GetTempPath()) ('canal-whatsapp-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $temporaria | Out-Null
$paginaDoQr = Join-Path $temporaria 'qr.html'
try {
    if (Test-Path -LiteralPath $Kit -PathType Container) {
        $pastaDoKit = (Resolve-Path -LiteralPath $Kit).Path
    } else {
        Write-Host 'Baixando o kit do canal...'
        $zip = Join-Path $temporaria 'kit.zip'
        Invoke-WebRequest -Uri $Kit -OutFile $zip -UseBasicParsing -TimeoutSec 120
        Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $temporaria 'kit') -Force
        $pastaDoKit = (Get-ChildItem (Join-Path $temporaria 'kit') -Recurse -Filter 'instalar_mcp.ps1' | Select-Object -First 1).DirectoryName
        if (-not $pastaDoKit) { throw 'O kit baixado veio incompleto. Tente de novo daqui a pouco.' }
    }

    # Uma cópia do kit fica na pasta do canal, para abrir o canal do celular depois sem baixar de novo.
    $kitLocal = Join-Path $Destino 'kit'
    if ((Test-Path $kitLocal) -and ((Resolve-Path $kitLocal).Path -ne $pastaDoKit)) { Remove-Item -Recurse -Force $kitLocal }
    if (-not (Test-Path $kitLocal)) {
        New-Item -ItemType Directory -Force $kitLocal | Out-Null
        Copy-Item (Join-Path $pastaDoKit '*') $kitLocal -Recurse -Force -Exclude 'node_modules', '.git', '.venv'
    }

    if ($Teste) {
        Write-Host '[teste] sem registrar as ferramentas no Claude'
    } else {
        Write-Host 'Dando ao Claude as ferramentas do canal...'
        & (Join-Path $kitLocal 'instalar_mcp.ps1') -Destino $Destino | Out-Null
    }

    # --- a chave ---------------------------------------------------------------------------------------

    $resgate = Pedir-Ao-Canal 'POST' '/api/convites/resgatar' @{ convite = $codigo }
    $erro = if ($resgate.dados) { $resgate.dados.erro } else { $null }
    if ($resgate.status -eq 200) {
        $chave = [string]$resgate.dados.chave
        if ($chave -cnotmatch '^[0-9a-f]{64}$') { throw 'O canal respondeu algo inesperado ao convite. Avise quem administra.' }
        [Environment]::SetEnvironmentVariable('CANAL_WHATSAPP_URL', $base, $escopo)
        [Environment]::SetEnvironmentVariable('CANAL_WHATSAPP_CHAVE', $chave, $escopo)
        Write-Host 'Convite aceito. A sua chave ficou guardada neste computador.'
    } elseif ($resgate.status -eq 410 -and $erro -eq 'convite_usado' -and [Environment]::GetEnvironmentVariable('CANAL_WHATSAPP_CHAVE', $escopo) -and [Environment]::GetEnvironmentVariable('CANAL_WHATSAPP_URL', $escopo) -eq $base) {
        $chave = [Environment]::GetEnvironmentVariable('CANAL_WHATSAPP_CHAVE', $escopo)
        Write-Host 'Este convite já foi usado neste computador. Conferindo a chave guardada...'
    } elseif ($resgate.status -eq 410 -and $erro -eq 'convite_usado') {
        throw 'Este convite já foi usado. Se não foi você, avise quem administra agora: ele cancela e manda outro.'
    } elseif ($resgate.status -eq 410) {
        throw 'Este convite venceu. Peça um novo a quem administra.'
    } elseif ($resgate.status -eq 404) {
        throw 'O canal não reconheceu este convite. Confira se copiou o link inteiro ou peça um novo.'
    } else {
        throw "O canal recusou o convite (HTTP $($resgate.status)). Tente de novo daqui a pouco ou avise quem administra."
    }
    $resgate = $null

    $situacao = Pedir-Ao-Canal 'GET' '/api/status' $null $chave
    if ($situacao.status -eq 401) {
        throw 'A chave guardada neste computador não vale mais. Peça um convite novo a quem administra.'
    }
    if ($situacao.status -ne 200) { throw "O canal não respondeu direito (HTTP $($situacao.status)). Tente de novo daqui a pouco." }
    $pessoa = $situacao.dados.pessoa

    # --- o QR ------------------------------------------------------------------------------------------

    function Escrever-Pagina([string]$Corpo, [bool]$Recarregar) {
        $recarga = if ($Recarregar) { '<meta http-equiv="refresh" content="5">' } else { '' }
        $html = "<!DOCTYPE html><html lang=`"pt-BR`"><head><meta charset=`"utf-8`">$recarga<title>Canal WhatsApp</title>" +
            '<style>body{font-family:Segoe UI,sans-serif;text-align:center;margin-top:40px;color:#222}img{width:300px;height:300px}</style>' +
            "</head><body>$Corpo</body></html>"
        [IO.File]::WriteAllText($paginaDoQr, $html, (New-Object Text.UTF8Encoding $false))
    }

    $estado = $situacao.dados.estado
    if ($estado -ne 'conectado') {
        Write-Host ''
        Write-Host 'Falta conectar o seu WhatsApp. Vou abrir o QR no navegador.'
        Write-Host 'No celular: WhatsApp > Configurações (ou os três pontinhos) > Aparelhos conectados > Conectar um aparelho.'
        $abriu = $false
        $limite = (Get-Date).AddMinutes($MinutosParaEscanear)
        while ((Get-Date) -lt $limite) {
            $situacao = Pedir-Ao-Canal 'GET' '/api/status' $null $chave
            $estado = if ($situacao.status -eq 200) { $situacao.dados.estado } else { 'sem_resposta' }
            if ($estado -eq 'conectado') { break }
            if ($estado -eq 'numero_errado_desconectado') {
                Write-Host 'Esse não é o número combinado com quem administra, e o canal o desconectou. Escaneie com o celular do seu número.'
            }
            if ($estado -in 'instancia_nao_criada', 'chave_geral_recusada', 'evolution_indisponivel_ou_chave_errada') {
                throw "O seu canal ainda não está pronto do lado do servidor ($estado). Avise quem administra."
            }
            $qr = Pedir-Ao-Canal 'GET' '/api/qr' $null $chave
            $imagem = if ($qr.status -eq 200) { [string]$qr.dados.qr } else { '' }
            if ($imagem -match '^data:image/(png|jpeg);base64,[A-Za-z0-9+/=]+$') {
                Escrever-Pagina ("<h2>Escaneie com o WhatsApp do seu celular</h2><img alt=`"QR`" src=`"$imagem`">" +
                    '<p>Aparelhos conectados &gt; Conectar um aparelho. O código se renova sozinho.</p>') $true
            } else {
                Escrever-Pagina '<h2>Gerando o QR...</h2><p>Espere alguns segundos.</p>' $true
            }
            if (-not $abriu -and -not $SemNavegador) { Start-Process $paginaDoQr; $abriu = $true }
            Start-Sleep -Seconds 5
        }
        if ($estado -ne 'conectado') {
            Escrever-Pagina '<h2>O tempo acabou</h2><p>Rode o mesmo comando de novo para ver um QR novo.</p>' $false
            throw 'O WhatsApp não conectou a tempo. Rode o mesmo comando de novo: o convite usado neste computador continua servindo.'
        }
        Escrever-Pagina '<h2>Conectado!</h2><p>Pode fechar esta página.</p>' $false
        Start-Sleep -Seconds 6 # dá tempo de o navegador mostrar o aviso antes de a página sumir
    }
    $chave = $null

    Write-Host ''
    Write-Host "Pronto! O canal de $pessoa está ligado a este computador."
    Write-Host 'Abra uma conversa NOVA no Claude e peça, por exemplo: "lê as minhas últimas mensagens do WhatsApp".'
} finally {
    Remove-Item -Recurse -Force $temporaria -ErrorAction SilentlyContinue
}

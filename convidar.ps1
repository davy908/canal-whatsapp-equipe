# Para quem administra o canal: cria o convite de uso único com que alguém da equipe instala o canal.
#
#   Primeira vez, para preparar este computador:
#     powershell -ExecutionPolicy Bypass -File convidar.ps1 -Preparar -EnderecoDoServico https://<endereço-do-canal>
#   Depois, para cada pessoa (o nome precisa estar em CANAL_PESSOAS no serviço):
#     powershell -ExecutionPolicy Bypass -File convidar.ps1 -Pessoa danilo
#
# A chave de administrador fica só nas variáveis do seu usuário do Windows e nunca aparece na tela. Ela
# cria convites e revoga chaves; não lê a caixa de ninguém. O serviço guarda só a impressão digital dela.

param(
    [string]$Pessoa,
    [switch]$Preparar,
    [string]$EnderecoDoServico
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

function Impressao-Digital([string]$texto) {
    $hash = [System.Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($texto))
    return [BitConverter]::ToString($hash).Replace('-', '').ToLower()
}

if ($Preparar) {
    if ($EnderecoDoServico -notmatch '^https://[^/\s]+/?$') { throw 'Passe -EnderecoDoServico https://<endereço-do-canal> (só o endereço, sem caminho).' }
    $bytes = New-Object byte[] 32
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $chave = [BitConverter]::ToString($bytes).Replace('-', '').ToLower()
    [Environment]::SetEnvironmentVariable('CANAL_WHATSAPP_ADMIN_URL', $EnderecoDoServico.TrimEnd('/').ToLower(), 'User')
    [Environment]::SetEnvironmentVariable('CANAL_WHATSAPP_ADMIN_CHAVE', $chave, 'User')
    $linha = "CANAL_ADMIN_CHAVE_HASH=$(Impressao-Digital $chave)"
    $chave = $null
    Set-Clipboard -Value $linha
    Write-Host 'Chave de administrador guardada neste computador.'
    Write-Host 'Copiei para a área de transferência a linha abaixo. Cole no Ambiente do serviço no Easypanel e implante:'
    Write-Host ''
    Write-Host $linha
    Write-Host ''
    Write-Host 'Ela não é segredo: é só a impressão digital. Rodar -Preparar de novo troca a chave.'
    return
}

if ($Pessoa -cnotmatch '^[a-z][a-z0-9_-]{0,29}$') {
    throw 'Passe -Pessoa com o nome dela em minúsculas, igual ao CANAL_PESSOAS do serviço (ex.: -Pessoa danilo).'
}
# Primeiro o que esta janela já tem (terminal aberto depois do -Preparar), depois as variáveis do usuário.
$base = if ($env:CANAL_WHATSAPP_ADMIN_URL) { $env:CANAL_WHATSAPP_ADMIN_URL } else { [Environment]::GetEnvironmentVariable('CANAL_WHATSAPP_ADMIN_URL', 'User') }
$chave = if ($env:CANAL_WHATSAPP_ADMIN_CHAVE) { $env:CANAL_WHATSAPP_ADMIN_CHAVE } else { [Environment]::GetEnvironmentVariable('CANAL_WHATSAPP_ADMIN_CHAVE', 'User') }
if (-not $base -or -not $chave) { throw 'Este computador ainda não foi preparado. Rode antes: convidar.ps1 -Preparar -EnderecoDoServico https://<endereço-do-canal>' }

try {
    $resposta = Invoke-RestMethod -Method Post -Uri "$base/api/convites" -TimeoutSec 30 -MaximumRedirection 0 `
        -Headers @{ Authorization = "Bearer $chave" } -ContentType 'application/json; charset=utf-8' `
        -Body ([Text.Encoding]::UTF8.GetBytes((@{ pessoa = $Pessoa } | ConvertTo-Json -Compress)))
} catch {
    $status = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
    switch ($status) {
        401 { throw 'O serviço não aceitou a chave de administrador. Confira o CANAL_ADMIN_CHAVE_HASH no Easypanel.' }
        404 { throw 'O serviço não tem convites ligados, ou não conhece essa pessoa. Confira CANAL_ADMIN_CHAVE_HASH e CANAL_PESSOAS.' }
        0 { throw "Não consegui falar com o serviço em $base." }
        default { throw "O serviço recusou o convite (HTTP $status)." }
    }
} finally {
    $chave = $null
}

$link = [string]$resposta.link
if ($link -notmatch '^https://[^/\s]+/convite/[A-Za-z0-9_-]+$') { throw 'O serviço respondeu um link inesperado. Não mande nada e confira o serviço.' }

$comando = "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/davy908/canal-whatsapp-equipe/main/instalar.ps1))) -Convite $link"
$mensagem = @"
Oi! Para ligar o canal do WhatsApp no seu computador, abra o Claude Code e mande para ele as duas linhas abaixo:

Instala o canal do WhatsApp rodando este comando no PowerShell:
$comando

No fim vai abrir um QR: escaneie com o WhatsApp do seu celular (Aparelhos conectados > Conectar um aparelho).
O convite vale até $($resposta.expira_em) (UTC) e funciona uma vez só. Não repasse para ninguém.
"@
Set-Clipboard -Value $mensagem
Write-Host "Convite criado para $Pessoa. A mensagem abaixo está copiada: mande só para essa pessoa."
Write-Host ''
Write-Host $mensagem

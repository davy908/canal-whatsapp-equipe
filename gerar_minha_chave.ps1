# Gera a SUA chave do canal e a senha do seu painel. Rode no seu terminal, nesta pasta:
#
#   powershell -ExecutionPolicy Bypass -File gerar_minha_chave.ps1 -Nome maria -EnderecoDoServico https://<endereço-do-canal>
#
# - A chave fica só neste computador, nas variáveis do seu usuário do Windows. Nunca aparece na tela.
# - A senha do painel vai para a área de transferência, para você guardar no gerenciador de senhas.
# - Para o administrador vão só as impressões digitais (SHA-256): com elas ele libera o seu acesso, mas
#   não consegue usar a sua chave nem abrir o seu painel.
#
# Rodar de novo troca a chave e a senha: mande as impressões novas ao administrador.

param(
    [Parameter(Mandatory = $true)][string]$Nome,
    [Parameter(Mandatory = $true)][string]$EnderecoDoServico
)

$ErrorActionPreference = 'Stop'

if ($Nome -cnotmatch '^[a-z][a-z0-9_-]{0,29}$') {
    throw 'O nome precisa começar com letra e ter só letras minúsculas sem acento, números, - e _ (ex.: maria).'
}
if (-not $EnderecoDoServico.StartsWith('https://')) {
    throw 'O endereço do serviço precisa começar com https://'
}

function Nova-Chave {
    $bytes = New-Object byte[] 32
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    return [System.BitConverter]::ToString($bytes).Replace('-', '').ToLower()
}

# SHA-256 do texto em UTF-8, em hexadecimal minúsculo: o formato que o serviço compara.
function Impressao-Digital([string]$texto) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $hash = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($texto))
    return [System.BitConverter]::ToString($hash).Replace('-', '').ToLower()
}

$chave = Nova-Chave
$senha = Nova-Chave

[Environment]::SetEnvironmentVariable('CANAL_WHATSAPP_URL', $EnderecoDoServico.TrimEnd('/'), 'User')
[Environment]::SetEnvironmentVariable('CANAL_WHATSAPP_CHAVE', $chave, 'User')

Set-Clipboard -Value $senha
Write-Host '1) A senha do seu painel está copiada. Guarde no seu gerenciador de senhas.'
Write-Host "   É ela que abre https://<endereço-do-canal>/painel (usuário: $Nome)."
[void](Read-Host 'Guardou? Aperte Enter')
Set-Clipboard -Value ' '

$nomeMaiusculo = $Nome.ToUpper().Replace('-', '_')
$paraOAdministrador = @"
Canal WhatsApp: liberar $Nome
CANAL_${nomeMaiusculo}_CHAVE_HASH=$(Impressao-Digital $chave)
CANAL_${nomeMaiusculo}_SENHA_PAINEL_HASH=$(Impressao-Digital $senha)
"@
$chave = $null
$senha = $null

Set-Clipboard -Value $paraOAdministrador
Write-Host ''
Write-Host '2) O texto para o administrador está copiado. Mande a ele, junto com o seu número de WhatsApp:'
Write-Host ''
Write-Host $paraOAdministrador
Write-Host ''
Write-Host 'Isso não é segredo: são só impressões digitais. A chave e a senha ficaram com você.'
Write-Host 'Depois que ele avisar que liberou, rode o instalar_mcp.ps1.'

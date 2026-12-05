# Envia texto escrito no PC para o campo selecionado no Mi TV Stick.
# Uso:  .\enviar-texto.ps1            (texto visível, ex.: email)
#       .\enviar-texto.ps1 -Escondido (texto escondido, ex.: password)
param(
    [switch]$Escondido,
    [string]$Dispositivo = "192.168.1.100:5555"
)

adb connect $Dispositivo | Out-Null

if ($Escondido) {
    $seguro = Read-Host "Escreve o texto (fica escondido)" -AsSecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($seguro)
    try { $texto = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
} else {
    $texto = Read-Host "Escreve o texto"
}

if ([string]::IsNullOrEmpty($texto)) { Write-Host "Nada para enviar."; exit 1 }

# O "input text" do Android só escreve caracteres ASCII (sem acentos nem ç).
if ($texto -match '[^\x20-\x7E]') {
    Write-Host "O texto tem acentos ou caracteres especiais não suportados (ex.: ã, ç, é). Escreve-os no comando da TV." -ForegroundColor Yellow
    exit 1
}

# Os espaços têm de ir como %s; o base64 evita que o shell do stick interprete & ; $ " ' etc.
$b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($texto.Replace(' ', '%s')))
$texto = $null

adb -s $Dispositivo shell "input text `"`$(echo $b64 | base64 -d)`""
if ($LASTEXITCODE -eq 0) { Write-Host "Enviado." -ForegroundColor Green } else { Write-Host "Falhou o envio." -ForegroundColor Red }

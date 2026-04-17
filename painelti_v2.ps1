# ================================
# PAINEL DE CONFIGURAÇÃO - TI v1.0
# ================================

# --------- EXECUTAR COMO ADMIN ---------
If (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(`
[Security.Principal.WindowsBuiltInRole] "Administrator")) {

    Write-Host "Executando como administrador..."
    Start-Process powershell "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    Exit
}

# --------- LOG ---------
$logDir = "C:\Temp"
$logPath = "$logDir\painel_ti_log.txt"

If (!(Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir | Out-Null
}

New-Item -ItemType File -Path $logPath -Force | Out-Null

Function Log {
    param([string]$msg)
    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$data - $msg" | Out-File -Append -FilePath $logPath
}

Log "Iniciando configuracao..."

# ================================
# 1. PLANO DE ENERGIA
# ================================
Log "Configurando plano de energia para nao suspender..."
Write-Host "Configurando plano de energia para nao suspender." -ForegroundColor Yellow

powercfg -change -standby-timeout-ac 0
powercfg -change -monitor-timeout-ac 0

# ================================
# 2. DESATIVAR NOTIFICAÇÕES
# ================================
Log "Desativando notificacoes da central..."
Write-Host "Desativando notificacoes da central." -ForegroundColor Yellow

New-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications" `
-Name "ToastEnabled" -Value 0 -PropertyType DWord -Force | Out-Null

# ================================
# 3. DESATIVAR BUSCA DE IMPRESSORAS
# ================================
Log "Desativando descoberta de impressoras..."

try {
    $regPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\NcdAutoSetup\Private"

    If (!(Test-Path $regPath)) {
        New-Item -Path $regPath -Force | Out-Null
    }

    # Cria ou atualiza corretamente
    New-ItemProperty -Path $regPath -Name "AutoSetup" -Value 0 -PropertyType DWord -Force | Out-Null
    Set-ItemProperty -Path $regPath -Name "AutoSetup" -Value 0

    Log "Descoberta automatica de impressoras desativada com sucesso."
    Write-Host "Desativando descoberta de impressoras." -ForegroundColor Yellow

} catch {
    Log "Erro ao configurar impressoras: $_"
    Write-Host "Erro ao configurar impressoras." -ForegroundColor Red
}

# ================================
# 4. WINDOWS UPDATE (INTERATIVO)
# ================================

# Mostrar status atual
$servico = Get-Service wuauserv -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "==============================="
Write-Host "   WINDOWS UPDATE"
Write-Host "==============================="
Write-Host "Status atual: $($servico.Status)"
Write-Host ""
Write-Host "1 - Desativar Windows Update"
Write-Host "2 - Ativar Windows Update"
Write-Host "0 - Pular"
Write-Host ""

# Validação de entrada
do {
    $opcao = Read-Host "Escolha uma opcao (1/2/0)"
} while ($opcao -notin @("1","2","0"))

switch ($opcao) {

    "1" {
        Write-Host ""
        $confirm = Read-Host "Tem certeza que deseja DESATIVAR o Windows Update? (S/N)"

        if ($confirm -match "^[sS]$") {

            Log "Desativando Windows Update..."

            # Política (mais forte)
            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" `
            -Name "NoAutoUpdate" -Value 1

            # Serviço
            Stop-Service wuauserv -Force -ErrorAction SilentlyContinue
            Set-Service wuauserv -StartupType Disabled

            Write-Host "Windows Update DESATIVADO." -ForegroundColor Red
            Log "Windows Update desativado com sucesso."

        } else {
            Write-Host "Operacao cancelada."
            Log "Cancelou desativacao do Windows Update."
        }
    }

    "2" {
        Log "Ativando Windows Update..."

        # Política
        New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" `
        -Name "NoAutoUpdate" -Value 0

        # Serviço
        Set-Service wuauserv -StartupType Manual
        Start-Service wuauserv -ErrorAction SilentlyContinue

        Write-Host "Windows Update ATIVADO." -ForegroundColor Green
        Log "Windows Update ativado com sucesso."
    }

    "0" {
        Write-Host "Pulando configuracao de Windows Update."
        Log "Usuário pulou configuracao de Windows Update."
    }
}

# ================================
# FINAL
# ================================
Log "Configuracao finalizada."

Write-Host ""
Write-Host "Concluido! Log em: $logPath" -ForegroundColor Cyan
Pause
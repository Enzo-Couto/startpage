# Tabux: instala ou atualiza o Tabux no Windows e, se você quiser, configura o Firefox.
#
# Uso (PowerShell):
#   irm https://raw.githubusercontent.com/Enzo-Couto/tabux/main/install.ps1 | iex
#
# Rodar de novo atualiza para a versão mais nova. Suas configurações ficam no navegador e não são tocadas.
# Opções (baixando o arquivo antes):  .\install.ps1 -Dir "D:\tabux" -NoFirefox -Yes
#   -Dir         pasta de instalação (padrão: Documentos\tabux)
#   -NoFirefox   não mexe no Firefox
#   -FirefoxDir  pasta do Firefox, se não for detectada sozinha
#   -Yes         responde "sim" a todas as perguntas

function Install-Tabux {
  param(
    [string]$Dir = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'tabux'),
    [switch]$NoFirefox,
    [string]$FirefoxDir,
    [switch]$Yes,
    [switch]$NoElevate   # testes: grava a pasta do Firefox sem pedir administrador
  )
  $ErrorActionPreference = 'Stop'
  $Repo = 'Enzo-Couto/tabux'
  $Zip = "https://github.com/$Repo/archive/refs/heads/main.zip"

  function Say($t, $c = 'Gray') { Write-Host $t -ForegroundColor $c }
  function Ask($q) {
    if ($Yes) { return $true }
    $a = Read-Host "$q [S/n]"
    return ($a -eq '' -or $a -match '^(s|sim|y|yes)$')
  }

  Say "`n== Tabux ==" Cyan
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

  # 1) baixar e extrair
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ("tabux-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
  New-Item -ItemType Directory -Path $tmp | Out-Null
  try {
    Say "Baixando a versão mais nova..."
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -UseBasicParsing -Uri $Zip -OutFile (Join-Path $tmp 'tabux.zip')
    Expand-Archive -Path (Join-Path $tmp 'tabux.zip') -DestinationPath $tmp -Force
    $src = Get-ChildItem -Path $tmp -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'index.html') } | Select-Object -First 1
    if (-not $src) { throw "o ZIP baixado não tem o index.html" }

    # 2) copiar para a pasta (atualiza por cima; arquivos seus, como imagens próprias, ficam)
    $update = Test-Path (Join-Path $Dir 'index.html')
    New-Item -ItemType Directory -Path $Dir -Force | Out-Null
    Copy-Item -Path (Join-Path $src.FullName '*') -Destination $Dir -Recurse -Force
    $ver = try { (Get-Content (Join-Path $Dir 'version.json') -Raw | ConvertFrom-Json).version } catch { '?' }
    if ($update) { Say "Atualizado para a v$ver em $Dir" Green } else { Say "Instalado (v$ver) em $Dir" Green }
  } finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
  }

  $url = ([Uri](Join-Path $Dir 'index.html')).AbsoluteUri

  # 3) Firefox: página inicial e nova aba (autoconfig)
  if (-not $NoFirefox) {
    if (-not $FirefoxDir) {
      $cands = @()
      foreach ($root in 'HKLM:\SOFTWARE\Mozilla\Mozilla Firefox', 'HKCU:\SOFTWARE\Mozilla\Mozilla Firefox', 'HKLM:\SOFTWARE\WOW6432Node\Mozilla\Mozilla Firefox') {
        try {
          $cv = (Get-ItemProperty $root -ErrorAction Stop).CurrentVersion
          $cands += (Get-ItemProperty "$root\$cv\Main" -ErrorAction Stop).'Install Directory'
        } catch {}
      }
      $cands += "$env:ProgramFiles\Mozilla Firefox", "${env:ProgramFiles(x86)}\Mozilla Firefox", "$env:LOCALAPPDATA\Mozilla Firefox"
      $FirefoxDir = $cands | Where-Object { $_ -and (Test-Path (Join-Path $_ 'firefox.exe')) } | Select-Object -First 1
    }
    if (-not $FirefoxDir) {
      Say "`nFirefox não encontrado. Para usar em outro navegador, veja o endereço abaixo." Yellow
    } elseif ($FirefoxDir -like '*\WindowsApps\*') {
      Say "`nEste Firefox é o da Microsoft Store, que não permite configurar a nova aba." Yellow
      Say "Defina só a página inicial: Configurações > Início > Endereços personalizados > cole o endereço abaixo." Yellow
    } else {
      $cfgPath = Join-Path $FirefoxDir 'autoconfig.cfg'
      $already = (Test-Path $cfgPath) -and ((Get-Content $cfgPath -Raw) -match [regex]::Escape("`"$url`""))
      if ($already) {
        Say "`nO Firefox já está configurado para abrir o Tabux." Green
      } elseif (Ask "`nConfigurar o Firefox para abrir o Tabux na página inicial e em toda nova aba?") {
        $cfg = @"
// autoconfig - Tabux (a primeira linha deste arquivo precisa ser um comentario)
// Criado pelo instalador do Tabux. Para desfazer, apague este arquivo e defaults\pref\autoconfig.js
const STARTPAGE = "$url";
pref("browser.startup.homepage", STARTPAGE);
try {
  const { AboutNewTab } = ChromeUtils.importESModule("resource:///modules/AboutNewTab.sys.mjs");
  AboutNewTab.newTabURL = STARTPAGE;
} catch (e) {
  Components.utils.reportError(e);
}
"@
        $js = @"
pref("general.config.filename", "autoconfig.cfg");
pref("general.config.obscure_value", 0);
pref("general.config.sandbox_enabled", false);
"@
        # escreve os dois arquivos; guarda cópia de um autoconfig que não seja do Tabux
        $writer = {
          param($ffDir, $cfgText, $jsText)
          $cfgFile = Join-Path $ffDir 'autoconfig.cfg'
          $jsFile = Join-Path $ffDir 'defaults\pref\autoconfig.js'
          foreach ($f in $cfgFile, $jsFile) {
            if ((Test-Path $f) -and -not ((Get-Content $f -Raw) -match 'Tabux|autoconfig\.cfg')) { Copy-Item $f "$f.bak" -Force }
          }
          New-Item -ItemType Directory -Path (Split-Path $jsFile) -Force | Out-Null
          $utf8 = New-Object System.Text.UTF8Encoding($false)
          [IO.File]::WriteAllText($cfgFile, $cfgText, $utf8)
          [IO.File]::WriteAllText($jsFile, $jsText, $utf8)
        }
        $canWrite = if ($NoElevate -eq $true -and $env:TABUX_TEST_ELEVATED) { $false } else { try { $t = Join-Path $FirefoxDir ".tabux-test"; [IO.File]::WriteAllText($t, ''); Remove-Item $t; $true } catch { $false } }
        try {
          if ($canWrite) {
            & $writer $FirefoxDir $cfg $js
          } else {
            Say "O Windows vai pedir permissão de administrador para gravar na pasta do Firefox."
            $tmpScript = Join-Path ([IO.Path]::GetTempPath()) "tabux-ff-$([guid]::NewGuid().ToString('N').Substring(0,8)).ps1"
            $b64 = { param($s) [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($s)) }
            $body = "`$w = {$writer}`n& `$w '" + ($FirefoxDir -replace "'", "''") + "' " +
              "([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('$(& $b64 $cfg)'))) " +
              "([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('$(& $b64 $js)')))"
            [IO.File]::WriteAllText($tmpScript, $body, (New-Object System.Text.UTF8Encoding($true)))
            $sp = @{ FilePath = 'powershell'; Wait = $true; PassThru = $true; WindowStyle = 'Hidden'; ArgumentList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$tmpScript`"") }
            if (-not $NoElevate) { $sp.Verb = 'RunAs' }
            $p = Start-Process @sp
            Remove-Item $tmpScript -Force -ErrorAction SilentlyContinue
            if ($p.ExitCode -ne 0) { throw "código $($p.ExitCode)" }
          }
          if ((Test-Path $cfgPath) -and ((Get-Content $cfgPath -Raw) -match [regex]::Escape("`"$url`""))) {
            Say "Firefox configurado. Feche o Firefox por completo e abra de novo." Green
          } else { throw "os arquivos não foram gravados" }
        } catch {
          Say "Não deu para configurar o Firefox ($($_.Exception.Message)). Você pode fazer isso depois rodando o instalador de novo." Yellow
        }
      }
    }
  }

  # 4) resumo
  try { Set-Clipboard -Value $url } catch {}
  Say "`nEndereço do Tabux (já copiado para a área de transferência):" Cyan
  Say "  $url"
  Say "Use como página inicial em qualquer navegador. Para atualizar no futuro, rode o mesmo comando de novo.`n"
}

Install-Tabux @args

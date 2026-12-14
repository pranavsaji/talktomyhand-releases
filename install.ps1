# Installs (or updates) Talk to My Hand for Windows. In PowerShell:
#
#   irm https://raw.githubusercontent.com/pranavsaji/talktomyhand-releases/main/install.ps1 | iex
#
# Downloads the newest Windows release for this PC (x64 or ARM64), checks it against the release's SHA256SUMS.txt,
# and runs it; the app installs itself for this user (no admin) and starts. Works in Windows PowerShell 5.1 and 7.
# The source of this file is windows/install.ps1 in the app repo; the copy in talktomyhand-releases is what people run.

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # the progress bar makes downloads many times slower in PowerShell 5.1
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

        if ([Environment]::OSVersion.Version.Major -lt 10) { throw 'Talk to My Hand needs Windows 10 or 11.' }
        $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
        $cpu = if ($arch -eq 'ARM64') { 'arm64' } else { 'x64' }

        Write-Host 'Finding the latest Talk to My Hand for Windows...'
        $headers = @{ 'User-Agent' = 'Talktomyhand-Installer'; 'Accept' = 'application/vnd.github+json' }
        $releases = Invoke-RestMethod -Headers $headers -Uri 'https://api.github.com/repos/pranavsaji/talktomyhand-releases/releases?per_page=30'
        $release = $releases |
            Where-Object { -not $_.draft -and $_.tag_name -match '^windows-v\d+(\.\d+){1,3}$' } |
            Sort-Object { [version]($_.tag_name -replace '^windows-v', '') } -Descending |
            Select-Object -First 1
        if (-not $release) { throw 'No Windows release found.' }

        $name = "Talktomyhand-Windows-$cpu.exe"
        $exeAsset = $release.assets | Where-Object { $_.name -eq $name } | Select-Object -First 1
        $sumsAsset = $release.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
        if (-not $exeAsset -or -not $sumsAsset) { throw "The $($release.tag_name) release has no $name." }

        $version = $release.tag_name -replace '^windows-v', ''
        $dir = Join-Path $env:TEMP ('Talktomyhand-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $dir | Out-Null
        $exe = Join-Path $dir $name
        $sums = Join-Path $dir 'SHA256SUMS.txt'

        Write-Host "Downloading Talk to My Hand $version ($cpu, $([math]::Round($exeAsset.size / 1MB)) MB)..."
        Invoke-WebRequest -UseBasicParsing -Headers $headers -Uri $exeAsset.browser_download_url -OutFile $exe
        Invoke-WebRequest -UseBasicParsing -Headers $headers -Uri $sumsAsset.browser_download_url -OutFile $sums

        $expected = Get-Content $sums | ForEach-Object {
            $parts = $_ -split '\s+', 2
            if ($parts.Count -eq 2 -and $parts[1].Trim().TrimStart('*') -eq $name) { $parts[0].Trim().ToLowerInvariant() }
        } | Select-Object -First 1
        $actual = (Get-FileHash -Algorithm SHA256 -Path $exe).Hash.ToLowerInvariant()
        if (-not $expected -or $expected -ne $actual) { throw 'The download is damaged or was changed (SHA-256 mismatch). Nothing was installed.' }

        Write-Host 'Installing...'
        # The exe copies itself to %LOCALAPPDATA%\Programs\Talktomyhand, closes a running older copy, starts the new one
        # and exits. Wait for that process only: the app it starts keeps running.
        $setup = Start-Process -FilePath $exe -PassThru
        if (-not $setup.WaitForExit(120000)) { throw 'The installer did not finish within 2 minutes.' }

        $installed = Join-Path $env:LOCALAPPDATA 'Programs\Talktomyhand\Talktomyhand.exe'
        if (-not (Test-Path $installed)) { throw "Installation failed. See $env:APPDATA\Talktomyhand\talktomyhand.log" }
        Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue

        Write-Host ''
        Write-Host "Talk to My Hand $version is installed and running (icon in the bottom-right of the taskbar)." -ForegroundColor Green
        Write-Host 'Sign in to Talk to My Hand in the Settings window, then hold Right Ctrl, speak, and let go.'
        Write-Host 'Uninstall any time from Settings > Apps.'
    }
    catch {
        Write-Host ''
        Write-Host "Talk to My Hand was not installed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

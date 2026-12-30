function Invoke-GwtPostCreate {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RepoRoot
    )

    # Option 1: Script file (.gwt/post-create.sh) takes precedence
    $scriptPath = Join-Path $RepoRoot '.gwt/post-create.sh'
    if (Test-Path $scriptPath) {
        $command, $arguments = $scriptPath, @()
        if ($script:IsWindows) {
            # Windows can't run a .sh file, so the bash that ships with Git runs it. A bare `bash` can be WSL.
            $bash = Join-Path "$(git --exec-path)" '../../../bin/bash.exe'
            if (-not (Test-Path $bash)) {
                Write-GwtMessage -Message "post-create hook skipped: Git Bash not found at $bash" -Color 'Yellow' -Symbol '!'
                return
            }
            $command, $arguments = $bash, @($scriptPath)
        }
        else {
            # Only Unix has an executable bit to check
            $isExecutable = & test -x $scriptPath 2>$null
            if ($LASTEXITCODE -ne 0) {
                Write-GwtMessage -Message "post-create hook found but not executable: .gwt/post-create.sh" -Color 'Yellow' -Symbol '!'
                return
            }
        }

        Write-GwtMessage -Message "Running post-create hook: .gwt/post-create.sh" -Color 'Cyan' -Symbol '>'
        & $command @arguments 2>&1 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -ne 0) {
            Write-GwtMessage -Message "post-create hook exited with code $LASTEXITCODE" -Color 'Yellow' -Symbol '!'
        }
        return
    }

    # Option 2: Environment variable / config command
    $postCreateCmd = Get-GwtConfig -Key 'GWT_POST_CREATE_CMD' -Default ''
    if ([string]::IsNullOrEmpty($postCreateCmd)) {
        return
    }

    Write-GwtMessage -Message "Running post-create hook: $postCreateCmd" -Color 'Cyan' -Symbol '>'
    $psExe = (Get-Process -Id $PID).Path
    $output = & $psExe -NoProfile -Command $postCreateCmd 2>&1
    $output | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) {
        Write-GwtMessage -Message "post-create hook exited with code $LASTEXITCODE" -Color 'Yellow' -Symbol '!'
    }
}

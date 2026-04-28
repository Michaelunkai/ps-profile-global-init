$__extractedFunctionName = 'Global:init'
$__extractedCommandName = 'init'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function Global:init {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]] $Packages
    )

    $packageList = $Packages -join " "
    $ESC         = [char]27

    Write-Banner -Icon "??" -Label "INSTALLING:" -Subject $packageList

    $managers = @(
        @{ N = 'npm';   C = '38;5;91'; S = "npm install $packageList --global --force" },
        @{ N = 'pnpm';  C = '38;5;92'; S = "pnpm add $packageList --global" },
        @{ N = 'yarn';  C = '38;5;93'; S = "yarn global add $packageList" },
        @{ N = 'bun';   C = '38;5;94'; S = "bun add $packageList --global" },
        @{ N = 'choco'; C = '38;5;96'; S = "choco install $packageList -y" },
        @{ N = 'scoop'; C = '38;5;36'; S = "scoop install $packageList" },
        @{ N = 'pip';   C = '38;5;31'; S = "python -m pip install $packageList" },
        @{ N = 'gem';   C = '38;5;33'; S = "gem install $packageList" },
        @{ N = 'cargo'; C = '38;5;32'; S = "cargo install $packageList" }
    )

    foreach ($mgr in $managers) {

        Write-ManagerHeader -Name $mgr.N -AnsiColorCode $mgr.C

        $isInstalled = [bool](Get-Command $mgr.N -ErrorAction SilentlyContinue)

        if (-not $isInstalled) {
            Write-Host "  $ESC[91m? $($mgr.N) is not available   skipping$ESC[0m"
            continue
        }

        Write-Host "  $ESC[90m? Running: $($mgr.S)$ESC[0m"

        try {
            Invoke-Expression $mgr.S
        } catch {
            Write-Host "  $ESC[91m??  Install failed for $($mgr.N): $_$ESC[0m"
        }
    }

    Write-Host ""
    Write-Host "$ESC[1;38;5;201m? Done. '$packageList' installed across all available managers.$ESC[0m"
}

& $__extractedCommandName @__extractedArgs
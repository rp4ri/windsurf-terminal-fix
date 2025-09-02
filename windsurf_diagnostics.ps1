#!/usr/bin/env pwsh
#
# Windsurf Terminal Diagnostics Script
# Diagnostica problemas comunes de la terminal de Windsurf en Windows
#
# Uso: .\windsurf_diagnostics.ps1
# Autor: @rp4ri
# Repositorio: https://github.com/rp4ri/windsurf-terminal-fix
#

param(
    [switch]$Detailed = $false,
    [switch]$Export = $false
)

# Colors for better visibility
$ColorSuccess = "Green"
$ColorError = "Red"
$ColorWarning = "Yellow" 
$ColorInfo = "Cyan"
$ColorSecondary = "Magenta"

Write-Host "=== WINDSURF ENVIRONMENT DIAGNOSIS ===" -ForegroundColor $ColorInfo
Write-Host "Version: 1.0.0 | Author: @rp4ri" -ForegroundColor $ColorSecondary
Write-Host "Repository: https://github.com/rp4ri/windsurf-terminal-fix" -ForegroundColor $ColorSecondary
Write-Host ""

# System Information
Write-Host "=== SYSTEM INFORMATION ===" -ForegroundColor $ColorInfo
Write-Host "PowerShell Version: $($PSVersionTable.PSVersion)" -ForegroundColor $ColorSuccess
Write-Host "PowerShell Edition: $($PSVersionTable.PSEdition)" -ForegroundColor $ColorSuccess
Write-Host "OS: $([System.Environment]::OSVersion.VersionString)" -ForegroundColor $ColorSuccess
Write-Host "Working Directory: $(Get-Location)" -ForegroundColor $ColorSuccess
Write-Host "User: $env:USERNAME" -ForegroundColor $ColorSuccess
Write-Host "Computer: $env:COMPUTERNAME" -ForegroundColor $ColorSuccess
Write-Host ""

# PATH Analysis
Write-Host "=== PATH ANALYSIS ===" -ForegroundColor $ColorInfo
$pathEntries = $env:PATH -split ';'
Write-Host "PATH entries count: $($pathEntries.Count)" -ForegroundColor $ColorWarning

if ($Detailed) {
    Write-Host "All PATH entries:" -ForegroundColor $ColorWarning
    $pathEntries | ForEach-Object -Begin { $i = 1 } -Process { 
        Write-Host "  $i. $_" -ForegroundColor Gray
        $i++
    }
} else {
    Write-Host "First 10 PATH entries:" -ForegroundColor $ColorWarning
    $pathEntries | Select-Object -First 10 | ForEach-Object -Begin { $i = 1 } -Process { 
        Write-Host "  $i. $_" -ForegroundColor Gray
        $i++
    }
    if ($pathEntries.Count -gt 10) {
        Write-Host "  ... and $($pathEntries.Count - 10) more entries" -ForegroundColor Gray
    }
}
Write-Host ""

# Critical Tools Availability
Write-Host "=== CRITICAL TOOLS AVAILABILITY ===" -ForegroundColor $ColorInfo
$tools = @(
    @{Name="git"; Description="Git Version Control"},
    @{Name="node"; Description="Node.js Runtime"},
    @{Name="npm"; Description="Node Package Manager"},
    @{Name="pnpm"; Description="Performant NPM (preferred)"},
    @{Name="python"; Description="Python Interpreter"},
    @{Name="pip"; Description="Python Package Installer"},
    @{Name="uv"; Description="Ultra-fast Python Package Manager"},
    @{Name="terraform"; Description="Terraform IaC Tool"},
    @{Name="tofu"; Description="OpenTofu (Terraform alternative)"},
    @{Name="docker"; Description="Docker Containerization"},
    @{Name="kubectl"; Description="Kubernetes CLI"}
)

$availableTools = @()
$missingTools = @()

foreach ($tool in $tools) {
    try {
        $cmd = Get-Command $tool.Name -ErrorAction Stop
        Write-Host "[OK] $($tool.Name.PadRight(12)) : $($cmd.Source)" -ForegroundColor $ColorSuccess
        if ($Detailed) {
            Write-Host "    Description: $($tool.Description)" -ForegroundColor Gray
        }
        $availableTools += $tool.Name
    } catch {
        Write-Host "[MISSING] $($tool.Name.PadRight(12)) : NOT FOUND" -ForegroundColor $ColorError
        if ($Detailed) {
            Write-Host "    Description: $($tool.Description)" -ForegroundColor Gray
        }
        $missingTools += $tool.Name
    }
}

Write-Host ""
Write-Host "Summary: $($availableTools.Count) available, $($missingTools.Count) missing" -ForegroundColor $ColorWarning
Write-Host ""

# Node.js Environment Analysis
Write-Host "=== NODE.JS ENVIRONMENT ===" -ForegroundColor $ColorInfo
try {
    $nodeVersion = node --version 2>$null
    $npmVersion = npm --version 2>$null
    
    Write-Host "[OK] Node.js version: $nodeVersion" -ForegroundColor $ColorSuccess
    Write-Host "[OK] npm version: $npmVersion" -ForegroundColor $ColorSuccess
    
    if (Get-Command pnpm -ErrorAction SilentlyContinue) {
        $pnpmVersion = pnpm --version 2>$null
        Write-Host "[OK] pnpm version: $pnpmVersion (RECOMMENDED)" -ForegroundColor $ColorSuccess
    } else {
        Write-Host "[WARNING] pnpm: Not installed (recommended for better performance)" -ForegroundColor $ColorWarning
    }
    
    if ($Detailed) {
        try {
            Write-Host "Global packages directory:" -ForegroundColor $ColorInfo
            $npmRoot = npm root -g 2>$null
            Write-Host "    $npmRoot" -ForegroundColor Gray
        } catch {
            Write-Host "    Unable to determine global packages directory" -ForegroundColor $ColorError
        }
    }
    
} catch {
    Write-Host "[ERROR] Node.js environment not available" -ForegroundColor $ColorError
    Write-Host "   Install from: https://nodejs.org" -ForegroundColor Gray
}
Write-Host ""

# Python Environment Analysis
Write-Host "=== PYTHON ENVIRONMENT ===" -ForegroundColor $ColorInfo
try {
    $pythonVersion = python --version 2>$null
    Write-Host "[OK] Python version: $pythonVersion" -ForegroundColor $ColorSuccess
    
    if (Get-Command pip -ErrorAction SilentlyContinue) {
        $pipVersion = pip --version 2>$null
        Write-Host "[OK] pip version: $($pipVersion -split ' ' | Select-Object -First 2 -Join ' ')" -ForegroundColor $ColorSuccess
    }
    
    if (Get-Command uv -ErrorAction SilentlyContinue) {
        $uvVersion = uv --version 2>$null
        Write-Host "[OK] uv version: $uvVersion (RECOMMENDED)" -ForegroundColor $ColorSuccess
    } else {
        Write-Host "[WARNING] uv: Not installed (recommended for faster package management)" -ForegroundColor $ColorWarning
    }
    
    if ($Detailed) {
        try {
            $pythonPath = python -c "import sys; print(sys.executable)" 2>$null
            Write-Host "Python executable: $pythonPath" -ForegroundColor $ColorInfo
        } catch {
            Write-Host "    Unable to determine Python executable path" -ForegroundColor $ColorError
        }
    }
    
} catch {
    Write-Host "[ERROR] Python environment not available" -ForegroundColor $ColorError
    Write-Host "   Install from: https://python.org" -ForegroundColor Gray
}
Write-Host ""

# Windsurf Configuration Analysis
Write-Host "=== WINDSURF CONFIGURATION ANALYSIS ===" -ForegroundColor $ColorInfo
$windsurfConfigPath = "$env:APPDATA\Windsurf\User\settings.json"
$windsurfCachePath = "$env:APPDATA\Windsurf\Cache"

if (Test-Path $windsurfConfigPath) {
    Write-Host "[OK] Windsurf settings found: $windsurfConfigPath" -ForegroundColor $ColorSuccess
    
    try {
        $settings = Get-Content $windsurfConfigPath | ConvertFrom-Json
        
        # Check terminal configuration
        if ($null -ne $settings.'terminal.integrated.shellIntegration.enabled') {
            $shellIntegration = $settings.'terminal.integrated.shellIntegration.enabled'
            Write-Host "Shell Integration: $shellIntegration" -ForegroundColor $ColorWarning
        } else {
            Write-Host "[WARNING] Shell Integration: Not configured" -ForegroundColor $ColorWarning
        }
        
        if ($settings.'terminal.integrated.defaultProfile.windows') {
            $defaultProfile = $settings.'terminal.integrated.defaultProfile.windows'
            Write-Host "Default Profile: $defaultProfile" -ForegroundColor $ColorSuccess
        }
        
        if ($settings.'terminal.integrated.env.windows'.PATH) {
            Write-Host "[OK] Custom PATH configured: YES" -ForegroundColor $ColorSuccess
            if ($Detailed) {
                Write-Host "    PATH: $($settings.'terminal.integrated.env.windows'.PATH)" -ForegroundColor Gray
            }
        } else {
            Write-Host "[ERROR] Custom PATH: Not configured (this might be the problem!)" -ForegroundColor $ColorError
        }
        
    } catch {
        Write-Host "[WARNING] Unable to parse settings.json - might be corrupted" -ForegroundColor $ColorWarning
    }
} else {
    Write-Host "[ERROR] Windsurf settings not found: $windsurfConfigPath" -ForegroundColor $ColorError
}

if (Test-Path $windsurfCachePath) {
    $cacheSize = (Get-ChildItem $windsurfCachePath -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "Cache directory: $windsurfCachePath ($([math]::Round($cacheSize, 1)) MB)" -ForegroundColor $ColorInfo
} else {
    Write-Host "[ERROR] Cache directory not found: $windsurfCachePath" -ForegroundColor $ColorError
}
Write-Host ""

# Recommendations
Write-Host "=== RECOMMENDATIONS ===" -ForegroundColor $ColorInfo

if ($missingTools.Count -gt 0) {
    Write-Host "Missing tools detected:" -ForegroundColor $ColorWarning
    $missingTools | ForEach-Object {
        Write-Host "   - Install $_" -ForegroundColor Gray
    }
}

if (-not (Test-Path $windsurfConfigPath)) {
    Write-Host "Create Windsurf settings.json configuration" -ForegroundColor $ColorWarning
}

$settings = $null
if (Test-Path $windsurfConfigPath) {
    try {
        $settings = Get-Content $windsurfConfigPath | ConvertFrom-Json
    } catch {}
}

if (-not $settings.'terminal.integrated.env.windows'.PATH) {
    Write-Host "Add explicit PATH configuration to Windsurf settings" -ForegroundColor $ColorWarning
    Write-Host "   See: https://github.com/rp4ri/windsurf-terminal-fix" -ForegroundColor Gray
}

Write-Host ""

# Export results if requested
if ($Export) {
    $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $exportFile = "windsurf-diagnostics_$timestamp.txt"
    
    # Re-run the script and capture output
    $output = & $MyInvocation.MyCommand.Path -Detailed 2>&1
    $output | Out-File -FilePath $exportFile -Encoding UTF8
    
    Write-Host "Diagnostics exported to: $exportFile" -ForegroundColor $ColorSuccess
}

Write-Host "=== DIAGNOSIS COMPLETE ===" -ForegroundColor $ColorSuccess
Write-Host ""
Write-Host "For solutions visit: https://github.com/rp4ri/windsurf-terminal-fix" -ForegroundColor $ColorSecondary
Write-Host "Found issues? Open an issue on GitHub!" -ForegroundColor $ColorSecondary
Write-Host ""
Write-Host "Usage examples:" -ForegroundColor $ColorInfo
Write-Host "  .\windsurf_diagnostics.ps1           # Quick diagnosis" -ForegroundColor Gray
Write-Host "  .\windsurf_diagnostics.ps1 -Detailed # Detailed analysis" -ForegroundColor Gray
Write-Host "  .\windsurf_diagnostics.ps1 -Export   # Export results to file" -ForegroundColor Gray

# Redirect PSModulePath to local AppData when Documents is on a network share (UNC path)
# to avoid slowdowns and permission errors when loading modules.
if (($env:PSModulePath -split ';') | Where-Object { $_ -like '\\*' }) {
  $psModulePath = @("$env:LOCALAPPDATA\PowerShell\Modules")
  $psModulePath += $env:PSModulePath -split ';' | Where-Object { $_ -notlike '\\*' -and $_ -ne '' }
  $env:PSModulePath = ($psModulePath | Select-Object -Unique) -join ';'
}

# Git tab completion (install via: Install-Module posh-git -Scope CurrentUser)
Import-Module posh-git -ErrorAction SilentlyContinue

# Fast Node Manager (fnm) shell integration with auto-switching on cd
if (Get-Command fnm -ErrorAction SilentlyContinue) {
  fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression
}

# Exit shortcut (Unix-style Ctrl+D)
Set-PSReadLineKeyHandler -Chord Ctrl+d -Function DeleteCharOrExit

$RED = "`e[91m"
$GREEN = "`e[92m"
$CYAN = "`e[96m"
$CLEAR = "`e[0m"

$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$global:isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# Custom prompt with last-command execution time, admin indicator, and Windows Terminal CWD reporting
function prompt {
  # Show execution time of the last command
  $lastCommand = Get-History -Count 1
  if ($lastCommand -and $lastCommand.Id -ne $global:LastPromptId) {
    $elapsed = $lastCommand.EndExecutionTime - $lastCommand.StartExecutionTime
    $timeStr = "[$($elapsed.TotalSeconds.ToString('N3'))s] "
    Write-Host -NoNewline $timeStr -ForegroundColor Gray
    $global:LastPromptId = $lastCommand.Id
  }

  # Emit OSC 9;9 so Windows Terminal tracks the current directory (e.g. for duplicate pane)
  Write-Host -NoNewline "`e]9;9;$($pwd.ProviderPath)`e\"

  # Prompt appearance (red username when elevated, green otherwise)
  $userColor = if ($global:isAdmin) { $RED } else { $GREEN }
  $dirName = if ($pwd.ToString() -eq $HOME) { "~" } else { Split-Path -Path $pwd -Leaf }
  Write-Host -NoNewline "$userColor$env:USERNAME$CYAN@$env:COMPUTERNAME $GREEN$dirName$CLEAR$('>' * ($nestedPromptLevel + 1))"
  return " "
}

# Register ssh/scp/sftp host autocomplete from ~/.ssh/config
Register-ArgumentCompleter -Native -CommandName ssh, scp, sftp -ScriptBlock {
  param($wordToComplete, $commandAst, $cursorPosition)
  $sshConfig = Join-Path $env:USERPROFILE '.ssh\config'
  if (-not (Test-Path $sshConfig)) { return }

  Select-String -Path $sshConfig -Pattern '(?<=^Host ).*' -AllMatches |
    ForEach-Object { $_.Matches.Value -split '\s+' } |
    Where-Object { $_ -and $_ -notmatch '[*?]' -and $_ -like "${wordToComplete}*" } |
    Sort-Object -Unique |
    ForEach-Object {
      [System.Management.Automation.CompletionResult]::new(
        $_, $_, [System.Management.Automation.CompletionResultType]::ParameterValue, $_
      )
    }
}

# Create a symbolic link
function New-Link ($target, $link) {
  New-Item -Path $link -ItemType SymbolicLink -Value $target
}

# Copy working directory to clipboard
function Copy-Path {
  $path = Get-Location
  $path | Set-Clipboard
  Write-Host "Copied $GREEN$path$CLEAR to clipboard"
}
Set-Alias -Name cwd -Value Copy-Path -Description "Copy working directory to clipboard"

# Recursive force delete (Unix-style rm -rf)
function Remove-Force {
  param(
    [Parameter(ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
    [string]$path
  )
  if (Test-Path $path) {
    Remove-Item @PSBoundParameters -Recurse -Force
  }
}
Set-Alias -Name rmrf -Value Remove-Force

# Interactively prune local git branches whose remote tracking branch is gone
function Prune-LocalBranches {
  $isGitRepo = git rev-parse --is-inside-work-tree 2>&1
  if ($isGitRepo -ne 'true') {
    Write-Error "Not inside a git repository."
    return
  }

  $pruneJob = Start-Job -ScriptBlock { git fetch --prune origin }

  Write-Host "Fetching & pruning remote branches...  " -NoNewline
  $spinner = @('|', '/', '-', '\')
  $i = 0
  while ($pruneJob.State -eq 'Running') {
    Write-Host -NoNewline -ForegroundColor Yellow ("`b" + $spinner[$i % $spinner.Length])
    Start-Sleep -Milliseconds 200
    $i++
  }
  Write-Host "`b$GREEN✔$CLEAR`n"

  Receive-Job -Job $pruneJob | Out-Null
  Remove-Job -Job $pruneJob

  $goneBranches = git branch -vv |
    Select-String ': gone]' |
    ForEach-Object { $_.ToString().Trim().TrimStart('*').Trim().Split(' ')[0] }

  $mergedBranches = git branch --merged |
    ForEach-Object { $_.Trim().TrimStart('*').Trim() }

  foreach ($branch in $goneBranches) {
    $isMerged = $mergedBranches -contains $branch
    $statusMessage = if ($isMerged) { "$($GREEN)merged$CLEAR" } else { "$($RED)not merged$CLEAR" }

    $confirmation = Read-Host "Delete local branch '$branch'? ($statusMessage) (y/n)"
    if ($confirmation -eq 'y') {
      if ($isMerged) {
        git branch -d $branch
      } else {
        git branch -D $branch
      }
    } else {
      Write-Output "Skipped branch '$branch'"
    }
  }
}
Set-Alias -Name prune -Value Prune-LocalBranches -Description "Prune and delete local branches that have been removed from remote"

# Push the most recent Windows screenshot to a connected Android device via ADB
function Move-ScreenshotToPhone {
  $connectedDevices = adb devices | Where-Object { $_ -match '\bdevice$' }
  if (-not $connectedDevices) {
    throw "No ADB device found. Please connect your phone, ensure USB debugging is enabled, and authorize the PC."
  }

  $picturesPath = [Environment]::GetFolderPath('MyPictures')
  $screenshotsPath = Join-Path $picturesPath "Screenshots"
  if (-not (Test-Path $screenshotsPath)) {
    throw "Could not find Screenshots directory in the Pictures library."
  }

  $file = Get-ChildItem -Path $screenshotsPath -File | Sort-Object -Property CreationTimeUtc -Descending | Select-Object -First 1
  if (-not $file) {
    throw "No screenshots found."
  }

  $niceName = $file.Name.Replace('-', '').Replace(' ', '_')
  adb push "$($file.FullName)" /sdcard/Pictures/Screenshots/$niceName
  adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/Screenshots/$niceName

  Write-Host "Successfully pushed $($file.Name) to phone as $niceName" -ForegroundColor Green
}

# Expose Git for Windows' bundled nano.exe in PowerShell
if ($gitCmd = Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1) {
  $gitDir = Split-Path -Path $gitCmd.Source -Parent
  $nanoPath = @(
    Join-Path $gitDir '..\usr\bin\nano.exe'
    Join-Path $gitDir '..\..\usr\bin\nano.exe'
  ) | Where-Object { Test-Path $_ } | Select-Object -First 1

  if (-not $nanoPath) {
    $execPath = git --exec-path 2>$null
    if ($execPath) {
      $candidate = Join-Path $execPath '..\..\..\usr\bin\nano.exe'
      if (Test-Path $candidate) { $nanoPath = $candidate }
    }
  }

  if ($nanoPath) {
    $resolvedNano = (Resolve-Path $nanoPath).Path
    Set-Item -Path Function:nano -Value ([scriptblock]::Create("& '$($resolvedNano -replace "'", "''")' @args"))
  }
}

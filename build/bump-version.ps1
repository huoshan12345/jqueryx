$ErrorActionPreference = 'Stop'

try {
  $packageJsonPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'package.json'
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  $content = [System.IO.File]::ReadAllText($packageJsonPath, $utf8NoBom)

  $pattern = '(?m)^(\s*"version"\s*:\s*")(\d+)\.(\d+)\.(\d+)(")'
  $match = [regex]::Match($content, $pattern)
  if (-not $match.Success) {
    throw "Failed to find a semver `"version`" field in $packageJsonPath."
  }

  $major = [int]$match.Groups[2].Value
  $minor = [int]$match.Groups[3].Value
  $patch = [int]$match.Groups[4].Value
  $prev = "$major.$minor.$patch"
  $next = "$major.$minor.$($patch + 1)"

  $updated = [regex]::Replace($content, $pattern, "`${1}$next`${5}", 1)
  [System.IO.File]::WriteAllText($packageJsonPath, $updated, $utf8NoBom)

  Write-Output "Updated version $prev -> $next"
} catch {
  Write-Error $_
} finally {
  Read-Host 'Press Enter to exit' | Out-Null
}

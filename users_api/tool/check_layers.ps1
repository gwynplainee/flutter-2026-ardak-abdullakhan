# Layer rules. Prints nothing when they hold; prints the offending files otherwise.
Set-Location (Join-Path $PSScriptRoot '..')
$root = (Get-Location).Path
$violations = @()

foreach ($f in Get-ChildItem lib -Recurse -Filter *.dart) {
  $path = $f.FullName.Substring($root.Length + 1) -replace '\\', '/'
  $text = Get-Content $f.FullName -Raw

  # 1. package:http only under core/api and in *_repository.dart
  if ($text -match 'package:http' -and $path -notmatch 'core/api|_repository\.dart') {
    $violations += $path
  }
  # 2. package:flutter/material never in a model, a repository or core/api
  if ($text -match 'package:flutter/material' -and $path -match '_model\.dart|_repository\.dart|core/api') {
    $violations += $path
  }
  # 3. only main.dart builds the real repository
  if ($text -match 'HttpUserRepository\(' -and $path -notmatch 'main\.dart|http_user_repository\.dart') {
    $violations += $path
  }
}

if ($violations) {
  $violations | Sort-Object -Unique
  exit 1
}
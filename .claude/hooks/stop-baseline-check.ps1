param()

# Stop hook: warns about unresolved markers in changed files. The bash version is stop-baseline-check.sh.
# Plain output from a Stop hook is not shown, so the warning goes in systemMessage.

$changedFiles = & git diff --name-only --relative HEAD 2>$null
$warnings = @()

foreach ($file in $changedFiles) {
    if (-not (Test-Path -LiteralPath $file)) { continue }
    $content = Get-Content -LiteralPath $file -Raw -ErrorAction SilentlyContinue
    if ($content -cmatch "TODO|FIXME|HACK") {
        $warnings += $file
    }
}

if ($warnings.Count -gt 0) {
    @{ systemMessage = "Unresolved TODO, FIXME, or HACK in: $($warnings -join ', ')" } | ConvertTo-Json -Compress
}

exit 0

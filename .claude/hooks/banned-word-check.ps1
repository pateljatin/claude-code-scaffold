param()

# PreToolUse hook for Write and Edit. The bash version is banned-word-check.sh.

$stdin = New-Object System.IO.StreamReader([Console]::OpenStandardInput(), [System.Text.Encoding]::UTF8)
$inputData = $stdin.ReadToEnd() | ConvertFrom-Json -ErrorAction SilentlyContinue

$emDash = [string][char]0x2014
$banned = @(
    $emDash,
    "AI-powered",
    "leverage",
    "seamless",
    "robust",
    "revolutionary",
    "transformative",
    "ecosystem"
)

# Only the new text counts, so an edit can still remove a banned word.
$text = "$($inputData.tool_input.content)$($inputData.tool_input.new_string)"

foreach ($word in $banned) {
    if ($text.Contains($word)) {
        $label = if ($word -eq $emDash) { "em-dash" } else { $word }
        @{
            hookSpecificOutput = @{
                hookEventName            = "PreToolUse"
                permissionDecision       = "deny"
                permissionDecisionReason = "Banned word or pattern: $label. Rephrase before writing."
            }
        } | ConvertTo-Json -Compress
        exit 0
    }
}

exit 0

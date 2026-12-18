<#
.SYNOPSIS
PowerShell runner for standalone skill repository dat-dbt-dimensional-star-schema.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/dat-dbt-dimensional-star-schema'
)

$ErrorActionPreference = 'Stop'
$SkillId = '209'
$SkillSlug = 'dat-dbt-dimensional-star-schema'
$RepoUrl = 'https://github.com/vbc-official/dat-dbt-dimensional-star-schema.git'

$RequiredInputs = @(
    @{ Field = 'Raw Source Tables'; Detail = 'Source schemas, primary keys, update frequency, and soft-delete/CDC behavior.' },
    @{ Field = 'Target Warehouse'; Detail = 'Snowflake, BigQuery, Postgres, DuckDB, or Databricks.' },
    @{ Field = 'Core Business Entities'; Detail = 'Facts (orders, events, payments) and dimensions (customers, products, dates).' },
    @{ Field = 'SLA & Volume'; Detail = 'Data volume and freshness requirements to decide view vs table vs incremental.' }
)
$Checklist = @(
    'Layered dbt model architecture diagram/list (stg_, int_, dim_, fct_).',
    'SQL model definitions with explicit grain comments and incremental config where needed.',
    'Complete schema.yml with unique, not_null, relationships, and accepted_values tests.',
    'Verification checklist confirming all primary/foreign keys and business invariants are tested.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Dimensional Fact and Dimension Modeling with dbt Tests'
            Category = 'Data Analytics & Spreadsheets'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}

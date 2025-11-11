# Script to detect .NET Framework (Windows-only) projects
$projectRoot = "C:\WorkSpace\SkienSuiteV2"
$outputFile = "C:\OutputsDotNetFramework"

# Windows-only .NET Framework versions
$netFrameworkVersions = @(
    "v4.0","v4.5","v4.5.1","v4.5.2",
    "v4.6","v4.6.1","v4.6.2",
    "v4.7","v4.7.1","v4.7.2",
    "v4.8"
)

# Initialize output
"Projects Targeting .NET Framework (Windows-only) in SkienSuiteV2" | Out-File -FilePath $outputFile
"Generated on: $(Get-Date)" | Out-File -FilePath $outputFile -Append
"----------------------------------------" | Out-File -FilePath $outputFile -Append

# Find all .csproj files recursively
$csprojFiles = Get-ChildItem -Path $projectRoot -Filter "*.csproj" -Recurse

foreach ($csproj in $csprojFiles) {
    try {
        # Read the .csproj file as XML
        [xml]$csprojContent = Get-Content $csproj.FullName

        # Initialize frameworks array
        $frameworkList = @()

        # Check SDK-style elements (TargetFramework / TargetFrameworks)
        $targetFramework = $csprojContent.Project.PropertyGroup.TargetFramework
        $targetFrameworks = $csprojContent.Project.PropertyGroup.TargetFrameworks
        if ($targetFramework) { $frameworkList += $targetFramework }
        if ($targetFrameworks) { $frameworkList += ($targetFrameworks -split ';') }

        # Check classic .NET Framework element (TargetFrameworkVersion)
        $targetFrameworkVersion = $csprojContent.Project.PropertyGroup.TargetFrameworkVersion
        if ($targetFrameworkVersion) { $frameworkList += $targetFrameworkVersion }

        # Filter Windows-only frameworks
        $windowsOnly = $frameworkList | Where-Object { $netFrameworkVersions -contains $_ }

        if ($windowsOnly) {
            $result = "Project: $($csproj.FullName) | Target Framework(s): $($frameworkList -join ', ')"
            Write-Output $result
            $result | Out-File -FilePath $outputFile -Append
        }
    }
    catch {
        $errorMsg = "Project: $($csproj.FullName) | Error: $($_.Exception.Message)"
        Write-Output $errorMsg
        $errorMsg | Out-File -FilePath $outputFile -Append
    }
}

Write-Output "Report saved to: $outputFile"

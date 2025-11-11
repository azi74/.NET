# Script to check for .NET 7 TargetFramework in all .csproj files
$projectRoot = "C:\WorkSpace\SkienSuiteV2"
$outputFile = "C:\Outputs7"

# Initialize output
"Projects Targeting .NET 7 in SkienSuiteV2" | Out-File -FilePath $outputFile
"Generated on: $(Get-Date)" | Out-File -FilePath $outputFile -Append
"----------------------------------------" | Out-File -FilePath $outputFile -Append

# Find all .csproj files recursively
$csprojFiles = Get-ChildItem -Path $projectRoot -Filter "*.csproj" -Recurse

foreach ($csproj in $csprojFiles) {
    try {
        # Read the .csproj file as XML
        [xml]$csprojContent = Get-Content $csproj.FullName

        # Extract TargetFramework or TargetFrameworks
        $targetFramework = $csprojContent.Project.PropertyGroup.TargetFramework
        $targetFrameworks = $csprojContent.Project.PropertyGroup.TargetFrameworks

        # Combine multiple frameworks if TargetFrameworks exists
        $frameworkList = @()
        if ($targetFramework) { $frameworkList += $targetFramework }
        if ($targetFrameworks) { $frameworkList += ($targetFrameworks -split ';') }

        # Check if .NET 7 is included
        if ($frameworkList -contains "net7.0") {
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

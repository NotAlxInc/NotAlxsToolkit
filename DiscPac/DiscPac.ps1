# DiscPac.ps1 - File Splitting Utility
# Version: 0.1
# Developer: NotAlxInc
# Part of: NotAlx's Toolkit
# A script to split large file collections into disc-sized chunks and create a merge script

# Function to display a folder browser dialog
function Get-FolderPath {
    [CmdletBinding()]
    param (
        [string]$Description = "Select a folder"
    )
    
    Add-Type -AssemblyName System.Windows.Forms
    $folderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderBrowser.Description = $Description
    $folderBrowser.ShowNewFolderButton = $true
    
    if ($folderBrowser.ShowDialog() -eq "OK") {
        return $folderBrowser.SelectedPath
    } else {
        Write-Host "No folder selected. Exiting script."
        exit
    }
}

# Function to convert size units to bytes
function Convert-ToBytes {
    param (
        [double]$Size,
        [string]$Unit
    )
    
    switch ($Unit.ToLower()) {
        "mb" { return $Size * 1MB }
        "gb" { return $Size * 1GB }
        "cd" { return 700MB }  # Standard CD size
        "dvd" { return 4.7GB }  # Standard DVD size
        "dvd-dl" { return 8.5GB }  # Dual-layer DVD
        "bd" { return 25GB }  # Single-layer Blu-ray
        "bd-dl" { return 50GB }  # Dual-layer Blu-ray
        default { return $Size }
    }
}

# Function to prompt user for media type and capacity
function Get-MediaInfo {
    Clear-Host
    Write-Host "=== DiscPac Media Selection ===" -ForegroundColor Cyan
    Write-Host "1. CD (700 MB)"
    Write-Host "2. DVD (4.7 GB)"
    Write-Host "3. DVD-DL (8.5 GB)"
    Write-Host "4. Blu-ray (25 GB)"
    Write-Host "5. Blu-ray DL (50 GB)"
    Write-Host "6. Custom size"
    
    $choice = Read-Host "Enter your choice (1-6)"
    
    switch ($choice) {
        "1" { return Convert-ToBytes -Unit "cd" -Size 700 }
        "2" { return Convert-ToBytes -Unit "dvd" -Size 4.7 }
        "3" { return Convert-ToBytes -Unit "dvd-dl" -Size 8.5 }
        "4" { return Convert-ToBytes -Unit "bd" -Size 25 }
        "5" { return Convert-ToBytes -Unit "bd-dl" -Size 50 }
        "6" {
            $size = Read-Host "Enter the size (numeric value)"
            $unit = Read-Host "Enter the unit (MB or GB)"
            return Convert-ToBytes -Size $size -Unit $unit
        }
        default { 
            Write-Host "Invalid choice. Defaulting to DVD (4.7 GB)" -ForegroundColor Yellow
            return Convert-ToBytes -Unit "dvd" -Size 4.7
        }
    }
}

# Main script execution
Clear-Host
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                        DiscPac v0.1                          ║" -ForegroundColor Cyan
Write-Host "║                    File Splitting Utility                    ║" -ForegroundColor Cyan
Write-Host "║                                                              ║" -ForegroundColor Cyan
Write-Host "║                      Not by NotAlxInc                        ║" -ForegroundColor Yellow
Write-Host "║                                                              ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "This script will split large file collections into disc-sized chunks and create a merge script." -ForegroundColor White
Write-Host ""

# Get source folder
Write-Host "Please select the source folder containing files to be split:" -ForegroundColor Cyan
$sourceFolder = Get-FolderPath -Description "Select source folder containing files to split"

if (-not (Test-Path $sourceFolder)) {
    Write-Host "Source folder does not exist. Exiting."
    exit
}

# Get destination folder for the split packages
Write-Host "`nPlease select the destination folder where disc packages will be created:" -ForegroundColor Cyan
$destFolder = Get-FolderPath -Description "Select destination for disc packages"

# Get media size in bytes
$discSizeBytes = Get-MediaInfo

# Create timestamp for unique folder names
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$basePackDir = Join-Path $destFolder "DiscPack_$timestamp"
New-Item -ItemType Directory -Path $basePackDir -Force | Out-Null

# Create output folder structure
$packagesDir = Join-Path $basePackDir "Packages"
$scriptsDir = Join-Path $basePackDir "Scripts"

New-Item -ItemType Directory -Path $packagesDir -Force | Out-Null
New-Item -ItemType Directory -Path $scriptsDir -Force | Out-Null

# Get all files from the source folder recursively
Write-Host "`nScanning files in source folder..." -ForegroundColor Yellow
$allFiles = Get-ChildItem -Path $sourceFolder -Recurse -File
$totalFiles = $allFiles.Count
$totalSize = ($allFiles | Measure-Object -Property Length -Sum).Sum

# Calculate how many discs needed
$discCount = [Math]::Ceiling($totalSize / $discSizeBytes)
$discSizeFormatted = "{0:N2}" -f ($discSizeBytes / 1GB)

Write-Host "`nFound $totalFiles files, total size: $('{0:N2}' -f ($totalSize / 1GB)) GB"
Write-Host "Disc capacity: $discSizeFormatted GB"
Write-Host "Estimated number of discs needed: $discCount"

# Create merge script content (initialization)
$mergeScriptContent = @"
# Merge Script for DiscPac - Created $(Get-Date)
# Run this script on the destination system to merge all packages

# Function to display a folder browser dialog
function Get-FolderPath {
    [CmdletBinding()]
    param (
        [string]`$Description = "Select a folder"
    )
    
    Add-Type -AssemblyName System.Windows.Forms
    `$folderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
    `$folderBrowser.Description = `$Description
    `$folderBrowser.ShowNewFolderButton = `$true
    
    if (`$folderBrowser.ShowDialog() -eq "OK") {
        return `$folderBrowser.SelectedPath
    } else {
        Write-Host "No folder selected. Exiting script."
        exit
    }
}

# Prompt the user to select the destination folder
Write-Host "Please select the destination folder where files will be restored:" -ForegroundColor Cyan
`$targetDir = Get-FolderPath -Description "Select destination folder for restored files"

# Create original folder structure
Write-Host "Creating folder structure..." -ForegroundColor Cyan

"@

# Create folder structure script content
$folderStructureContent = ""
$processedFolders = New-Object System.Collections.Generic.HashSet[string]

foreach ($file in $allFiles) {
    $relativePath = $file.FullName.Substring($sourceFolder.Length + 1)
    $directory = [System.IO.Path]::GetDirectoryName($relativePath)
    
    if ($directory -and $processedFolders.Add($directory)) {
        $folderStructureContent += "New-Item -ItemType Directory -Force -Path (Join-Path `$targetDir `"$directory`")`n"
    }
}

# Save folder structure script
$folderScriptPath = Join-Path $scriptsDir "00_CreateFolders.ps1"
$folderStructureContent | Out-File -FilePath $folderScriptPath -Encoding utf8 -Force

# Add folder creation to merge script
$mergeScriptContent += @"
# Create all needed directories
. .\Scripts\00_CreateFolders.ps1

"@

# Initialize variables for packing
$currentSize = 0
$currentPack = 1
$currentPackFiles = @()
$currentPackFilesContent = ""

Write-Host "`nCreating disc packages..." -ForegroundColor Yellow
$processedFiles = 0

# Loop through files and create packages
foreach ($file in $allFiles) {
    $fileSize = $file.Length
    $relativePath = $file.FullName.Substring($sourceFolder.Length + 1)
    
    # Check if adding this file would exceed disc size
    if ($currentSize + $fileSize -gt $discSizeBytes -and $currentPackFiles.Count -gt 0) {
        # Save current package file list
        $packScript = Join-Path $scriptsDir ("Pack_" + $currentPack.ToString("D2") + ".ps1")
        $currentPackFilesContent | Out-File -FilePath $packScript -Encoding utf8 -Force
        
        # Add to merge script
        $mergeScriptContent += @"
# Process Pack $($currentPack.ToString("D2"))
Write-Host "Processing disc package $($currentPack.ToString("D2"))..." -ForegroundColor Cyan
. .\Scripts\Pack_$($currentPack.ToString("D2")).ps1

"@
        
        # Create next package
        $currentPack++
        $currentPackFiles = @()
        $currentPackFilesContent = ""
        $currentSize = 0
    }
    
    # Add file to current package
    $sourcePath = ".\Packages\Pack_$($currentPack.ToString("D2"))\$relativePath"
    $destPath = Join-Path "`$targetDir" $relativePath
    
    $currentPackFilesContent += "Copy-Item -Path `"$sourcePath`" -Destination `"$destPath`" -Force`n"
    
    $currentPackFiles += $relativePath
    $currentSize += $fileSize
    
    # Create package directory if it doesn't exist
    $packDir = Join-Path $packagesDir ("Pack_" + $currentPack.ToString("D2"))
    if (-not (Test-Path $packDir)) {
        New-Item -ItemType Directory -Path $packDir -Force | Out-Null
    }
    
    # Create directory structure in package
    $targetFileDir = [System.IO.Path]::GetDirectoryName($(Join-Path $packDir $relativePath))
    if ($targetFileDir -and -not (Test-Path $targetFileDir)) {
        New-Item -ItemType Directory -Path $targetFileDir -Force | Out-Null
    }
    
    # Copy file to package
    Copy-Item -Path $file.FullName -Destination (Join-Path $packDir $relativePath) -Force
    
    $processedFiles++
    $progressPercent = [math]::Round(($processedFiles / $totalFiles) * 100, 0)
    Write-Progress -Activity "Creating disc packages" -Status "$processedFiles of $totalFiles files processed" -PercentComplete $progressPercent
}

# Save the last package if there are files in it
if ($currentPackFiles.Count -gt 0) {
    $packScript = Join-Path $scriptsDir ("Pack_" + $currentPack.ToString("D2") + ".ps1")
    $currentPackFilesContent | Out-File -FilePath $packScript -Encoding utf8 -Force
    
    # Add to merge script
    $mergeScriptContent += @"
# Process Pack $($currentPack.ToString("D2"))
Write-Host "Processing disc package $($currentPack.ToString("D2"))..." -ForegroundColor Cyan
. .\Scripts\Pack_$($currentPack.ToString("D2")).ps1

"@
}

# Finish merge script content
$mergeScriptContent += @"

Write-Host "`nAll packages have been merged successfully!" -ForegroundColor Green
Write-Host "Files have been restored to: `$targetDir"
"@

# Save the merge script
$mergeScriptPath = Join-Path $basePackDir "Merge.ps1"
$mergeScriptContent | Out-File -FilePath $mergeScriptPath -Encoding utf8 -Force

# Create a README file
$readmePath = Join-Path $basePackDir "README.txt"
@"
=== DiscPac Instructions ===

This folder contains files split into disc-sized packages for transfer to another system.

Structure:
- Packages: Contains all files split into disc-sized packages
- Scripts: Contains individual scripts for each package
- Merge.ps1: Main script to run on the destination system

Instructions for destination system:
1. Copy the entire DiscPack_$timestamp folder to the destination system
2. Run the Merge.ps1 script in PowerShell
3. When prompted, select the destination folder where you want to restore the files
4. The script will automatically restore all files to the selected location

Notes:
- Original source: $sourceFolder
- Created on: $(Get-Date)
- Total files: $totalFiles
- Total size: $('{0:N2}' -f ($totalSize / 1GB)) GB
- Disc capacity: $discSizeFormatted GB
- Number of packages: $currentPack

"@ | Out-File -FilePath $readmePath -Encoding utf8 -Force

Write-Host "`nDone!" -ForegroundColor Green
Write-Host "Files have been split into $currentPack disc packages."
Write-Host "Disc packages created at: $basePackDir"
Write-Host "Merge script created at: $mergeScriptPath"
Write-Host "`nTransfer the 'Packages' folder contents to separate discs."
Write-Host "Copy the entire 'DiscPack_$timestamp' folder to the destination system."
Write-Host "On the destination, run Merge.ps1 and select your target directory when prompted."

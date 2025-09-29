# DiscPac - File Splitting Utility

**Version:** 0.1  
**Developer:** NotAlxInc  
**Part of:** NotAlx's Toolkit

## Overview

DiscPac is a PowerShell utility designed to split large file collections into disc-sized chunks for easy transfer and storage across multiple physical media or storage devices. It intelligently organizes files into packages that fit within specified capacity limits and generates scripts to seamlessly reassemble the files on the destination system.

## Features

- **Multiple Media Support**: Pre-configured for CD (700MB), DVD (4.7GB), DVD-DL (8.5GB), Blu-ray (25GB), and Blu-ray DL (50GB)
- **Custom Size Support**: Define your own capacity limits for any storage medium
- **Intelligent File Distribution**: Optimally distributes files across packages to minimize wasted space
- **Automated Merge Scripts**: Generates PowerShell scripts to reconstruct the original file structure
- **Folder Structure Preservation**: Maintains original directory hierarchy during splitting and merging
- **Progress Tracking**: Real-time progress indicators during the splitting process
- **User-Friendly Interface**: Interactive GUI for folder selection and media type choice

## System Requirements

- **Operating System**: Windows 10/11 or Windows Server 2016+
- **PowerShell**: Version 5.1 or higher
- **.NET Framework**: 4.5 or higher (for Windows Forms components)
- **Permissions**: Read access to source files, write access to destination folder

## Installation

1. Download the `DiscPac.ps1` script
2. Place it in a convenient location on your system
3. Ensure PowerShell execution policy allows script execution:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

## Usage

### Basic Usage

1. **Run the Script**:
   ```powershell
   .\DiscPac.ps1
   ```

2. **Select Source Folder**: Choose the folder containing files you want to split

3. **Select Destination Folder**: Choose where the disc packages will be created

4. **Choose Media Type**: Select from the available options:
   - CD (700 MB)
   - DVD (4.7 GB)
   - DVD-DL (8.5 GB)
   - Blu-ray (25 GB)
   - Blu-ray DL (50 GB)
   - Custom size

5. **Wait for Processing**: The script will analyze files and create packages

### Example Scenarios

#### Scenario 1: Backing up Photos to DVDs
```
Source: C:\Users\John\Pictures (15 GB of photos)
Destination: D:\Backups
Media: DVD (4.7 GB)
Result: 4 DVD packages created
```

#### Scenario 2: Archiving Documents to Custom USB Drive
```
Source: C:\Work\Projects (32 GB of documents)
Destination: E:\Archive
Media: Custom (16 GB USB drive)
Result: 2 packages created for 16GB drives
```

## Output Structure

After running DiscPac, you'll find the following structure in your destination folder:

```
DiscPack_YYYYMMDD_HHMMSS/
├── Packages/
│   ├── Pack_01/
│   │   └── [Files for first disc]
│   ├── Pack_02/
│   │   └── [Files for second disc]
│   └── Pack_XX/
│       └── [Files for last disc]
├── Scripts/
│   ├── 00_CreateFolders.ps1
│   ├── Pack_01.ps1
│   ├── Pack_02.ps1
│   └── Pack_XX.ps1
├── Merge.ps1
└── README.txt
```

### File Descriptions

- **Packages/**: Contains subdirectories for each disc package
- **Scripts/**: Individual PowerShell scripts for each package
- **Merge.ps1**: Main script to run on destination system
- **README.txt**: Instructions and metadata about the split operation

## Restoring Files on Destination System

1. **Transfer Files**: Copy the entire `DiscPack_YYYYMMDD_HHMMSS` folder to the destination system
2. **Run Merge Script**: Execute `Merge.ps1` in PowerShell
3. **Select Destination**: Choose where to restore the original file structure
4. **Wait for Completion**: The script will recreate the original folder structure and copy all files

### Merge Script Example
```powershell
# Navigate to the DiscPack folder
cd "C:\Restored\DiscPack_20241201_143022"

# Run the merge script
.\Merge.ps1
```

## Advanced Features

### Custom Media Sizes
When selecting "Custom size", you can specify:
- **Size**: Numeric value (e.g., 32, 128, 500)
- **Unit**: MB or GB

### Large File Handling
- Files larger than the disc capacity will be flagged
- The script provides warnings for oversized files
- Consider using file compression for large individual files

### Network Transfer Optimization
- Each package is self-contained
- Packages can be transferred independently
- Merge script handles missing packages gracefully

## Troubleshooting

### Common Issues

**Issue**: "Execution of scripts is disabled on this system"
**Solution**: Run `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`

**Issue**: "Access denied" errors during file copying
**Solution**: Ensure you have read permissions on source files and write permissions on destination

**Issue**: "Path too long" errors
**Solution**: Use shorter destination paths or enable long path support in Windows

**Issue**: Merge script fails to find packages
**Solution**: Ensure all package folders are present and the merge script is in the correct location

### Performance Tips

- **SSD Storage**: Use SSD drives for faster processing of large file collections
- **Network Drives**: Avoid network drives for temporary processing; use local storage
- **Antivirus**: Temporarily disable real-time scanning for faster file operations
- **Memory**: Ensure sufficient RAM when processing thousands of files

## Technical Details

### File Size Calculations
- Uses binary calculations (1 GB = 1,073,741,824 bytes)
- Accounts for file system overhead
- Provides accurate capacity estimates

### Supported File Types
- All file types are supported
- Preserves file attributes and timestamps
- Maintains NTFS permissions where applicable

### Error Handling
- Graceful handling of locked files
- Automatic retry for temporary access issues
- Detailed error logging and reporting

## Version History

### Version 0.1
- Initial release
- Basic file splitting functionality
- Support for standard disc formats
- Automated merge script generation
- GUI folder selection
- Progress tracking

## License and Attribution

**Developer:** NotAlxInc  
**Toolkit:** NotAlx's Toolkit  
**Version:** 0.1

This utility is part of NotAlx's Toolkit, a collection of system administration and file management tools developed by NotAlxInc.

## Support and Feedback

For issues, suggestions, or contributions related to DiscPac or other tools in NotAlx's Toolkit, please contact NotAlxInc.

---

*DiscPac - Making large file transfers manageable, one disc at a time.*

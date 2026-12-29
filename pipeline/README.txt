Destiny2D Background Remover

1. Extract both scripts into C:\Projects\Destiny2D\pipeline\
2. PowerShell 7: python -m pip install Pillow
3. Preview: cd C:\Projects\Destiny2D; .\pipeline\Remove-SourceSheetBackgrounds.ps1
4. Apply: .\pipeline\Remove-SourceSheetBackgrounds.ps1 -Apply
5. Adjust sensitivity if necessary: -Threshold 235 (more aggressive), -Threshold 250 (less aggressive)

All PNGs under assets\source_sheets are scanned recursively. Only white/near-white pixels connected to the image's outside edges are removed. This is NOT AI matting and may miss enclosed white spaces or erase bright edge details. Inspect images after applying.
Originals are backed up outside source_sheets, under assets\source_sheets_backup_TIMESTAMP\, before each changed image is overwritten.
The default run only previews counts; -Apply modifies original PNGs. A CSV report is written under assets\.

param (
    [Parameter(Mandatory = $true)]
    [string[]]$Files
)

$ErrorActionPreference = "Stop"

$FilesEmbedded = @()
foreach ($File in $Files) {
    # Get the file item
    $File = Get-Item $File
    # Compress the file
    Compress-Archive -Path $File -DestinationPath "Temp.zip" -Force
    # Read the compressed file as bytes
    $Bytes = [System.IO.File]::ReadAllBytes("Temp.zip")
    # Convert the bytes to a Base64 string
    $Base64String = [Convert]::ToBase64String($Bytes)
    # Add the Base64 string to the array
    $FilesEmbedded += @{"Name" = $File.Name; "Data" = $Base64String }
}
# Remove the temporary zip file
Remove-Item "Temp.zip" -ErrorAction SilentlyContinue

$Output = '# Embedded Files' + [Environment]::NewLine
$Output += '$EmbeddedFiles = @(' + [Environment]::NewLine
foreach ($File in $FilesEmbedded) {
    $Output += '    @{ Name = "' + $File.Name + '"; Data = "' + $File.Data + '" },' + [Environment]::NewLine
}
# Remove the last comma and add the closing parenthesis
$Output = $Output.TrimEnd([Environment]::NewLine).TrimEnd(',') + [Environment]::NewLine + ')' + [Environment]::NewLine

$Output += @'

# Extract the embedded files
$EmbeddedFiles | ForEach-Object {
    $Bytes = [Convert]::FromBase64String($_.Data)
    [System.IO.File]::WriteAllBytes("Temp.zip", $Bytes)
    Expand-Archive -Path "Temp.zip" -DestinationPath "." -Force
    Remove-Item "Temp.zip"
    Write-Host "Extracted file: $($_.Name)"
}
'@

# Write the output to the clipboard
$Output | Set-Clipboard
Write-Host "The embedded files and extraction script have been copied to the clipboard."

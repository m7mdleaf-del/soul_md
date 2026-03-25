# Robust Model Fix Script (Backup-aware)
# Uses FileStream to strip the first 4 bytes from qwen2.bin.bak and save as qwen2.bin

$source = "c:\Users\User\garden_soul\assets\models\qwen2.bin.bak"
$dest = "c:\Users\User\garden_soul\assets\models\qwen2.bin"

if (!(Test-Path $source)) {
    # If .bak doesn't exist, try the original (maybe it was never renamed)
    $source = "c:\Users\User\garden_soul\assets\models\qwen2.bin"
}

try {
    Write-Host "Opening $source..."
    $in = [System.IO.File]::OpenRead($source)
    if ($in.Length -gt 4) {
        Write-Host "Creating $dest..."
        $tmpDest = "$dest.new"
        $out = [System.IO.File]::Create($tmpDest)
        $in.Seek(4, [System.IO.SeekOrigin]::Begin) > $null
        Write-Host "Copying data (stripping first 4 bytes)..."
        $in.CopyTo($out)
        $in.Close()
        $out.Close()
        
        Write-Host "Finalizing file..."
        Move-Item $tmpDest $dest -Force
        Write-Host "SUCCESS: Model header corrected. Updated $dest."
    } else {
        Write-Error "File too small."
        $in.Close()
    }
} catch {
    Write-Error "An error occurred: $_"
    if ($in) { $in.Close() }
    if ($out) { $out.Close() }
}

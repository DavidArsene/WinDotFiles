winget install `
  --scope machine `
  --exact `
  --interactive `
  --accept-package-agreements `
  --accept-source-agreements `
  "AntibodySoftware.WizTree" `
  "Notepad++.Notepad++" `
  "RedHat.VirtIO" `
  "SergeyFilippov.RegistryFinder" `
  "SoftwareFreedomConservancy.QEMUGuestAgent" `
  "Spice.VDAgent" `
  "voidtools.Everything.Beta" `
  "WinFsp.WinFsp"

WSReset.exe -i

pnputil /add-driver .\attestation-virtio-win-prewhql-0.1-*\Win11\amd64\*.inf /install /subdirs

secedit /import /cfg secpol.ini

$extensions = @(
    '*.exe', '*.dll', '*.sys', '*.efi', '*.cpl',
    '*.ocx', '*.drv', '*.scr', '*.bin'
)

$files = Get-ChildItem -LiteralPath $env:WINDIR -File -Recurse -Include $extensions -ErrorAction Ignore

$i = 0
foreach ($file in $files) {
    $i++
    Write-Progress -Activity 'Scanning Windows binaries' `
        -Status $file.FullName `
        -PercentComplete (($i / $files.Count) * 100)

    # Scan both ordinary ASCII and UTF-16LE strings.
    foreach ($mode in @('ascii', 'unicode')) {
        & $strings -n 4 -$mode -nobanner -- $file.FullName 2>$null |
            ForEach-Object {
                $text = $_.Trim()

                if ($text.Length -ge 4) {
                    "{0}`t{1}`t{2}" -f $file.FullName, $mode, $text |
                        Add-Content -LiteralPath $out -Encoding utf8
                }
            }
    }
}

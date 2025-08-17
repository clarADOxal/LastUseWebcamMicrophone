# ─── LABEL CREATION ────────────────────────────────────────────────
cls
$Name="PS_LastUseWebcam"
$version="0.1"
$Creation_Date = "21:46 17/08/2025"

#Delete unused method
#--------------------
$Creation_How = "Full ChatGPT"

#Logo Exemple
#------------
$Logo =" (\_/)`n (OvO)`n//uuu\\`nV\UUU/V`n ^^ ^^"

#Todo
#----
$Todo="A identifier"
$Todo+=""

# Label
#-------
if (($Name.Length) -gt ($version.Length)){
	$fior1=$Name.Length+10;
	$fior2=($name.length)-($name.length)
    $fior3=($name.length)-($version.length)
} else {
    $fior1=$version.length+10;
    $fior2=($version.length)-($name.length)
    $fior3=(($version.length)-($version.length))
}

$fior1result="";for ($j=1; $j -le $fior1; $j++) { $fior1result+="#" }
$fior2result="";for ($j=1; $j -le $fior2; $j++) { $fior2result+=" " }
$fior3result="";for ($j=1; $j -le $fior3; $j++) { $fior3result+=" " }

write-host $fior1result
write-host "####"$Name$fior2result" ####"
write-host "####"$version$fior3result" ####"
write-host $fior1result
get-date -displayHint Time
write-host $Logo

Start-Sleep 1


# ─── CONFIGURATION ────────────────────────────────────────────────

# OUT FOLDER CREATION
$outDir = ".\OUT"
if (-not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir | Out-Null
}


# ─── JOB ────────────────────────────────────────────────

function Convert-FileTime {
    param([long]$filetime)
    if ($filetime -eq 0) { return $null }
    $epoch = [datetime]"1601-01-01 00:00:00Z"
    return $epoch.AddTicks($filetime)
}

function Get-CapabilityUsage {
    param(
        [string]$capability,   # webcam ou microphone
        [string]$label         # Nom affiché
    )

    $keys = @(
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\$capability",
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\$capability\NonPackaged"
    )

    $results = @()

    foreach ($key in $keys) {
        if (Test-Path $key) {
            Get-ChildItem $key | ForEach-Object {
                $app = $_.PSChildName
                $values = Get-ItemProperty $_.PSPath
                $lastStart = Convert-FileTime $values.LastUsedTimeStart
                $lastStop  = Convert-FileTime $values.LastUsedTimeStop

                $duration = $null
                if ($lastStart -and $lastStop) {
                    $duration = ($lastStop - $lastStart).TotalMinutes
                }

                $results += [PSCustomObject]@{
                    Peripherique     = $label
                    Application      = $app
                    Autorisation     = $values.Value
                    DernierDemarrage = $lastStart
                    DernierArret     = $lastStop
                    "Durée (minutes)" = if ($duration) { "{0:N2}" -f $duration } else { "-" }
                }
            }
        }
    }
    return $results
}

# Récupération webcam + micro
$allResults = @()
$allResults += Get-CapabilityUsage -capability "webcam" -label "Webcam"
$allResults += Get-CapabilityUsage -capability "microphone" -label "Microphone"


# Nom de fichier CSV avec horodatage
$timestamp = Get-Date -Format "yyyy.MM.dd_HH.mm.ss"
$outFile = "$outDir\$timestamp`_Last_use_devices.csv"

# Export CSV
$allResults | Export-Csv -Path $outFile -NoTypeInformation -Encoding UTF8

# Affichage interactif
$allResults | Out-GridView -Title "Historique d'utilisation Webcam & Microphone"


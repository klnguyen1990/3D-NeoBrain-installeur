<# : Telecharger_3D-NeoBrain.cmd
@echo off
rem ======================================================================
rem  Telecharge la DERNIERE version de l'installeur 3D-NeoBrain depuis le
rem  depot public https://github.com/klnguyen1990/3D-NeoBrain-installeur
rem  dans un dossier 3D-NeoBrain_vX.YY a cote de ce fichier.
rem  Double-cliquer pour lancer. Aucun compte GitHub n'est necessaire.
rem  Le telechargement termine, l'installation demarre d'elle-meme. La
rem  fenetre ne reste ouverte qu'en cas d'erreur, pour lire le message.
rem
rem  Fichier hybride : cmd execute ces lignes, puis PowerShell relit tout
rem  le fichier, pour qui ces lignes sont un bloc de commentaire.
rem  Ne jamais ecrire la fin de ce bloc avant la ligne prevue pour : la
rem  suite serait lue comme du PowerShell.
rem ======================================================================
set "NB_SCRIPT=%~f0"
powershell -NoProfile -Command "iex ([IO.File]::ReadAllText($env:NB_SCRIPT, [Text.Encoding]::UTF8))"
if errorlevel 1 (
    echo.
    pause
)
exit /b
#>

$Depot = 'klnguyen1990/3D-NeoBrain-installeur'
$PageVersions = "https://github.com/$Depot/releases/latest"
$Host.UI.RawUI.WindowTitle = "Téléchargement de l'installeur 3D-NeoBrain"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Ecrire-Titre($texte) { Write-Host ""; Write-Host $texte -ForegroundColor Cyan }
function Arreter($texte) { Write-Host ""; Write-Host $texte -ForegroundColor Red; exit 1 }
function Taille($octets) {
    if ($octets -ge 1GB) { '{0:N1} Go' -f ($octets / 1GB) } else { '{0:N0} Mo' -f ($octets / 1MB) }
}
function Taille-En-Cours($chemin) {
    # Taille lue par un descripteur : celle du répertoire n'est mise à jour
    # qu'à la fermeture du fichier par curl.
    try {
        $fs = [IO.File]::Open($chemin, 'Open', 'Read', 'ReadWrite, Delete')
        try { $fs.Length } finally { $fs.Close() }
    } catch { 0 }
}

Write-Host "=============================================="
Write-Host "  Téléchargement de l'installeur 3D-NeoBrain"
Write-Host "=============================================="

$curl = Join-Path $env:SystemRoot 'System32\curl.exe'
if (-not (Test-Path $curl)) {
    Arreter ("curl.exe est introuvable (Windows trop ancien).`n" +
             "Téléchargez les fichiers à la main depuis $PageVersions")
}

# --- 1) Dernière version publiée ----------------------------------------
try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Depot/releases/latest" `
                                 -Headers @{ 'User-Agent' = '3D-NeoBrain-telechargement' }
} catch {
    Arreter ("Impossible de joindre GitHub : $($_.Exception.Message)`n" +
             "Vérifiez la connexion Internet, ou téléchargez les fichiers depuis $PageVersions")
}
$version = $release.tag_name
# Seuls les fichiers de l'installeur : la release contient aussi ce script
$fichiers = @($release.assets | Where-Object { $_.name -like '3D-NeoBrain_Setup_*' })
if ($fichiers.Count -eq 0) {
    Arreter "Aucun fichier d'installeur dans la version $version. Voir $PageVersions"
}
$total = ($fichiers | Measure-Object -Property size -Sum).Sum
$dest = Join-Path (Split-Path -Parent $env:NB_SCRIPT) "3D-NeoBrain_$version"

Ecrire-Titre "Version $version : $($fichiers.Count) fichiers, $(Taille $total)"
Write-Host "Dossier : $dest"
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$reste = 0
foreach ($f in $fichiers) {
    $cible = Join-Path $dest $f.name
    $deja = if (Test-Path -LiteralPath $cible) { (Get-Item -LiteralPath $cible).Length } else { 0 }
    if ($deja -le $f.size) { $reste += $f.size - $deja }
}
try {
    $libre = ([IO.DriveInfo]::new([IO.Path]::GetPathRoot($dest))).AvailableFreeSpace
    if ($reste -gt 0 -and $libre -lt $reste + 200MB) {
        Arreter "Espace disque insuffisant : $(Taille $reste) nécessaires, $(Taille $libre) libres."
    }
} catch { }    # lecteur réseau : pas de vérification

# --- 2) Téléchargement, fichier par fichier, avec progression -----------
$i = 0
foreach ($f in $fichiers) {
    $i++
    $cible = Join-Path $dest $f.name
    $entete = "[$i/$($fichiers.Count)] $($f.name) ($(Taille $f.size))"
    $deja = if (Test-Path -LiteralPath $cible) { (Get-Item -LiteralPath $cible).Length } else { 0 }
    if ($deja -eq $f.size) { Write-Host "$entete : déjà téléchargé"; continue }
    if ($deja -gt $f.size) { Remove-Item -LiteralPath $cible -Force }   # fichier étranger : on repart de zéro

    # -C - : reprend un téléchargement interrompu là où il s'était arrêté
    $dl = Start-Process $curl -NoNewWindow -PassThru -ArgumentList @(
        '-L', '--fail', '-s', '-S', '--retry', '3', '-C', '-', '-o', "`"$cible`"", "`"$($f.browser_download_url)`"")
    $null = $dl.Handle            # sans cela, ExitCode reste vide à la fin
    while (-not $dl.HasExited) {
        Start-Sleep -Milliseconds 500
        $pct = [math]::Min(100, [math]::Floor(100 * (Taille-En-Cours $cible) / [math]::Max(1, $f.size)))
        Write-Host -NoNewline ("`r$entete : $pct %   ")
    }
    $dl.WaitForExit()
    $recu = if (Test-Path -LiteralPath $cible) { (Get-Item -LiteralPath $cible).Length } else { 0 }
    if ($dl.ExitCode -ne 0 -or $recu -ne $f.size) {
        Write-Host ""
        Arreter ("Échec du téléchargement de $($f.name) ($(Taille $recu) reçus sur $(Taille $f.size)).`n" +
                 "Relancez ce fichier : le téléchargement reprendra là où il s'est arrêté.")
    }
    Write-Host ("`r$entete : terminé   ")
}

# --- 3) Fin ---------------------------------------------------------------
$setup = $fichiers | Where-Object { $_.name -like '*.exe' } | Select-Object -First 1
Ecrire-Titre "Téléchargement terminé."
Write-Host "Les fichiers sont dans : $dest"
Write-Host "Gardez-les ensemble dans ce dossier : le setup a besoin des fichiers .bin."
if (-not $setup) { Invoke-Item -LiteralPath $dest; exit 0 }

# Installation lancée sans question ; Windows peut demander l'autorisation
# administrateur (UAC), puis l'assistant d'installation s'ouvre.
Ecrire-Titre "Lancement de l'installation..."
try {
    Start-Process -FilePath (Join-Path $dest $setup.name) -WorkingDirectory $dest -ErrorAction Stop
} catch {
    Invoke-Item -LiteralPath $dest
    Arreter ("Impossible de lancer l'installation : $($_.Exception.Message)`n" +
             "Lancez $($setup.name) à la main depuis le dossier qui vient de s'ouvrir.")
}
Start-Sleep -Seconds 2        # le temps de lire le message avant fermeture
exit 0

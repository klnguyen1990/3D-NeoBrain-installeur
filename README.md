# 3D-NeoBrain — installeur Windows

Ce dépôt ne contient que **les fichiers d'installation** de 3D-NeoBrain (CREATIS, Lyon) : ni code source, ni données.

## Télécharger

**Option 1 — en un double-clic (recommandé)**

1. Cliquez sur **https://github.com/klnguyen1990/3D-NeoBrain-installeur/releases/latest/download/Telecharger_3D-NeoBrain.cmd** : le fichier se télécharge directement. Déplacez-le dans le dossier de votre choix.
   Si le navigateur avertit que « ce type de fichier peut endommager l'ordinateur », choisissez **Conserver**.
2. Double-cliquez dessus. Il télécharge la dernière version dans un dossier `3D-NeoBrain_vX.YY` à côté de lui, avec la progression, puis lance l'installation sans rien demander (Windows peut demander l'autorisation administrateur).

Aucun compte GitHub n'est nécessaire. Si le téléchargement est interrompu, relancez le fichier : il reprend là où il s'était arrêté.
Si Windows affiche « Windows a protégé votre ordinateur », cliquez sur **Informations complémentaires** puis **Exécuter quand même**.

**Option 2 — à la main**

Sur la page de la [dernière version](https://github.com/klnguyen1990/3D-NeoBrain-installeur/releases/latest), téléchargez **les 3 fichiers dans le même dossier**, puis lancez le `.exe` :

- `3D-NeoBrain_Setup_vX.YY.exe`
- `3D-NeoBrain_Setup_vX.YY-1.bin`
- `3D-NeoBrain_Setup_vX.YY-2.bin`

L'installeur est découpé en trois fichiers parce que GitHub limite chaque fichier à 2 Go.

## Configuration

- Windows 10 ou 11, 64 bits
- Environ 8 Go d'espace disque libre (2,5 Go de téléchargement, 5,5 Go une fois installé)
- Une carte graphique NVIDIA accélère la segmentation des thalami (2 à 5 min) ; sans elle, la segmentation tourne sur le processeur (20 à 60 min).

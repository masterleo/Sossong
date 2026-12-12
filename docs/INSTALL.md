# Installer Sossong

## Prérequis

| | Minimum | Conseillé |
|---|---|---|
| macOS | 12 Monterey | 13 Ventura → 15.3 Sequoia (voir [compatibilité](COMPATIBILITY.md)) |
| Mac | Intel ou Apple Silicon | MacBook Pro **avec Touch Bar** (sans Touch Bar : seule la voix fonctionne) |
| Pour compiler | Outils en ligne de commande Xcode (Swift 5.8+) | Xcode complet |

## Option 1 : télécharger l'app compilée

1. Téléchargez `Sossong.zip` depuis la page [Releases](../../../releases/latest) et décompressez-le.
2. Glissez **Sossong.app** dans **Applications**.
3. L'app est signée « ad hoc » (pas de certificat Apple Developer). Au premier lancement, macOS la bloque :
   - **macOS 12 à 14** : clic droit sur Sossong.app → **Ouvrir** → **Ouvrir** ;
   - **macOS 15 et plus** : double-cliquez une fois, puis **Réglages Système → Confidentialité et sécurité** → **Ouvrir quand même** ;
   - ou, dans le Terminal :
     ```bash
     xattr -dr com.apple.quarantine /Applications/Sossong.app
     ```

## Option 2 : compiler depuis les sources (conseillé)

Une app compilée sur votre propre Mac n'est pas mise en quarantaine par Gatekeeper.

```bash
xcode-select --install                 # si les outils ne sont pas déjà là
git clone https://github.com/masterleo/sossong.git
cd sossong
./build.sh                             # → build/Sossong.app (universel Intel + Apple Silicon)
./build.sh --install                   # idem, puis copie dans /Applications et lance
```

`build.sh` compile `Sources/*.swift` pour `x86_64` et `arm64`, assemble les deux avec `lipo`, copie `Resources/` dans le bundle et signe l'app en ad hoc.

Équivalent manuel (une seule architecture) :

```bash
swiftc -O -o Sossong Sources/*.swift \
  -framework Cocoa -framework AVFoundation -framework NaturalLanguage \
  -framework IOKit -framework EventKit -framework ServiceManagement
```

## Premier lancement : autorisations

L'icône 🎧 apparaît dans la barre des menus. macOS demande ensuite :

| Demande | Pourquoi | Si vous avez refusé |
|---|---|---|
| « Sossong veut contrôler Spotify » | Baisser le son pendant l'annonce, lire l'id du morceau | Réglages Système → Confidentialité et sécurité → **Automatisation** → Sossong → cocher Spotify |
| « Sossong veut contrôler Safari / Chrome… » | Savoir si l'onglet qui joue est YouTube Music ou une vidéo | Même endroit, cocher le navigateur |
| Accès au **Calendrier** | Rendez-vous affichés à chaque heure pile | Confidentialité et sécurité → **Calendriers** |

Firefox ne demande rien : Sossong lit sa sauvegarde de session.

## Lancer au démarrage

Menu 🎧 → **Ouvrir à la connexion**, ou Réglages Système → Général → **Ouverture** → ajouter Sossong.

## Meilleures voix

Sossong prend la meilleure voix installée pour chaque langue. Pour une voix plus naturelle :
Réglages Système → **Accessibilité → Contenu énoncé → Voix du système → Gérer les voix**, puis téléchargez les voix « Améliorée » ou « Premium » des langues que vous écoutez.

## Mettre à jour

```bash
cd sossong && git pull && ./build.sh --install
```

## Désinstaller

```bash
pkill -x Sossong; rm -rf /Applications/Sossong.app
defaults delete fr.local.sossong 2>/dev/null
tccutil reset All fr.local.sossong       # oublie les autorisations
```

## Dépannage

| Symptôme | Cause probable | Solution |
|---|---|---|
| Rien n'est annoncé, sauf Spotify | macOS 15.4 ou plus : Apple bloque « À l'écoute » pour les apps tierces | Voir [compatibilité](COMPATIBILITY.md#macos-154-et-plus--à-lécoute-bloqué). Spotify continue de marcher |
| Rien dans la Touch Bar | Mac sans Touch Bar, ou réglage « Touch Bar affiche : Fn étendu » | Réglages Système → Clavier → Réglages de la Touch Bar → « Commandes d'app » |
| Une vidéo YouTube est annoncée / pas annoncée | Autorisation Automatisation du navigateur refusée | Voir le tableau des autorisations |
| Aucun titre liké (♥ 0) | Spotify jamais ouvert sur ce Mac, ou nouveau format de cache Spotify | Ouvrez Spotify, puis 🎧 → **Actualiser mes likes**. Testez avec `--likes` |
| « Sossong est endommagé » | Quarantaine Gatekeeper | `xattr -dr com.apple.quarantine /Applications/Sossong.app` |
| Voix robotique | Seule la voix compacte est installée | Voir « Meilleures voix » |

Diagnostic : `/Applications/Sossong.app/Contents/MacOS/Sossong --now` affiche ce que Sossong voit en ce moment.

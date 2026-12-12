# Compatibilité

Sossong s'appuie sur trois briques que d'autres projets open source utilisent aussi. Ce tableau reprend
**leur retour d'expérience** (issues GitHub, README, forums) en plus de nos propres tests.

| Brique | Utilisée aussi par | Ce qui compte pour la compatibilité |
|---|---|---|
| Framework privé `MediaRemote` (« À l'écoute ») | [nowplaying-cli](https://github.com/kirtan-shah/nowplaying-cli), [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter), [LyricsX](https://github.com/ddddxxx/LyricsX), BetterTouchTool, Keyboard Maestro | Bloqué pour les apps tierces depuis **macOS 15.4** |
| Touch Bar « system modal » (API privée `NSTouchBar`) | [MTMR](https://github.com/Toxblh/MTMR), [Pock](https://github.com/pock/pock), les jeux Touch Bar | Fonctionne sur tous les Mac à Touch Bar, toutes versions de macOS qui les prennent en charge |
| Cache local de l'app Spotify (LevelDB) | outils d'export de likes hors-ligne | Format non documenté : peut changer à une mise à jour de Spotify |

Légende : ✅ fonctionne · 🟡 partiel · ❌ ne fonctionne pas · ❔ non testé

## Versions de macOS

| macOS | Voix + annonces | Touch Bar | Notes |
|---|---|---|---|
| 11 Big Sur et avant | ❌ | ❌ | Non pris en charge (`LSMinimumSystemVersion` = 12.0) |
| 12 Monterey | ✅ | ✅ | « Ouvrir à la connexion » indisponible (API macOS 13) : passer par Réglages Système |
| 13 Ventura | ✅ | ✅ | **Version de développement et de test** (13.3.1) |
| 14 Sonoma | ✅ ❔ | ✅ ❔ | Même comportement attendu que Ventura (MediaRemote encore ouvert) |
| 15.0 → 15.3 Sequoia | ✅ ❔ | ✅ ❔ | Gatekeeper : « Ouvrir quand même » dans Réglages Système (le clic droit → Ouvrir ne suffit plus) |
| 15.4 et plus, 26 Tahoe | 🟡 | ✅ ❔ | Seul **Spotify** est annoncé, voir ci-dessous |

### macOS 15.4 et plus : « À l'écoute » bloqué

Avec macOS 15.4, Apple a ajouté une vérification d'entitlement dans le démon `mediaremoted` : une app tierce
qui appelle `MRMediaRemoteGetNowPlayingInfo` ne reçoit plus rien. Les mêmes symptômes ont été signalés par
[nowplaying-cli](https://github.com/kirtan-shah/nowplaying-cli/issues/28), BetterTouchTool et
[Keyboard Maestro](https://forum.keyboardmaestro.com/t/beware-upgrading-to-macos-15-4-if-you-need-now-playing-data/40285).

Conséquences pour Sossong :

- ✅ **Spotify (app)** continue de marcher : Sossong écoute la notification `com.spotify.client.PlaybackStateChanged`
  que Spotify diffuse lui-même, et l'interroge par AppleScript au démarrage ;
- ❌ Apple Music, YouTube Music, SoundCloud, Deezer, TIDAL et les sites web ne sont plus détectés.

Contournement connu, pas encore intégré : [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter)
passe par `/usr/bin/perl`, binaire système qui a encore l'entitlement. Son README prévient qu'une future mise à jour
de macOS peut le casser à nouveau. Les contributions sont bienvenues.

## Mac

| Mac | Voix | Touch Bar | Notes |
|---|---|---|---|
| MacBook Pro 13"/15" 2016 → 2019 (Intel, Touch Bar) | ✅ | ✅ | |
| MacBook Pro 13"/16" 2019 → 2020 (Intel, Touch Bar) | ✅ | ✅ | Développé sur un MacBook Pro Intel |
| MacBook Pro 13" M1 (2020) / M2 (2022) | ✅ | ✅ ❔ | Binaire universel, natif `arm64` |
| MacBook Air, MacBook Pro 14"/16" (2021+), iMac, Mac mini, Mac Studio | ✅ | ❌ | Pas de Touch Bar : seule la voix |
| Mac sans Touch Bar + « Touch Bar virtuelle » (ex. Touché, Sidecar) | ✅ | ❔ | Non testé |

Le réglage **Clavier → Touch Bar affiche : Fn étendu** cache les barres « system modal » : choisissez « Commandes d'app ».

## Lecteurs de musique (applications)

| Lecteur | Annonce (≤ 15.3) | Annonce (≥ 15.4) | Baisse du volume | Scènes des likes |
|---|---|---|---|---|
| Spotify | ✅ | ✅ | ✅ | ✅ |
| Apple Music / iTunes | ✅ | ❌ | ❌ | ❌ |
| Deezer | ✅ | ❌ | ❌ | ❌ |
| TIDAL | ✅ ❔ | ❌ | ❌ | ❌ |
| SoundCloud (app) | ✅ ❔ | ❌ | ❌ | ❌ |
| [YouTube Music Desktop (th-ch)](https://github.com/th-ch/youtube-music) | ✅ ❔ | ❌ | ❌ | ❌ |
| Autres apps qui publient « À l'écoute » (VLC, IINA…) | 🟡 | ❌ | ❌ | ❌ |

Pour les autres apps, Sossong n'annonce que si le contenu ressemble à de la musique (album renseigné ou pochette carrée).

## Navigateurs (musique sur le web)

Sossong distingue YouTube Music d'une vidéo YouTube en regardant les onglets ouverts.

| Navigateur | Lecture des onglets | Autorisation |
|---|---|---|
| Safari | ✅ AppleScript | Automatisation → Safari |
| Google Chrome | ✅ AppleScript | Automatisation → Chrome |
| Brave, Microsoft Edge, Vivaldi, Opera | ✅ AppleScript (même dictionnaire que Chrome) | Automatisation |
| Arc | ✅ ❔ AppleScript | Automatisation |
| Firefox | ✅ fichier de session (`recovery.jsonlz4`, mis à jour toutes les ~15 s) | Aucune |
| Autres (Orion, Zen, Chromium…) | 🟡 annonce seulement si pochette carrée ou album | — |

Sites reconnus comme musique : `music.youtube.com`, `soundcloud.com`, `open.spotify.com`, `deezer.com`, `music.apple.com`, `tidal.com`.

## Titres likés Spotify

| Point | État |
|---|---|
| Source | Cache LevelDB de l'app Spotify : `~/Library/Application Support/Spotify/PersistentCache/Users/<compte>/primary.ldb` |
| Compte développeur / connexion | Inutile |
| Spotify web player seulement | ❌ il faut l'app Spotify installée et ouverte au moins une fois |
| Plusieurs comptes Spotify sur le Mac | 🟡 seul le profil utilisé le plus récemment est lu |
| Mises à jour de Spotify | 🟡 format interne non documenté, peut casser ; tester avec `Sossong --likes` |
| Histoires dédiées | Les titres sans histoire écrite dans `Resources/plots.json` reçoivent une scène construite automatiquement à partir du titre et de l’artiste |

## Langues et voix

La langue du titre est détectée avec `NaturalLanguage`, puis Sossong prend la meilleure voix installée
(Premium > Améliorée > compacte). Toutes les langues dont macOS a une voix fonctionnent ; l'interface de l'app est en français.

## Signaler un problème

Ouvrez une [issue](../../../issues) en indiquant : modèle de Mac, version de macOS (`sw_vers`), lecteur utilisé,
et la sortie de `/Applications/Sossong.app/Contents/MacOS/Sossong --now`.

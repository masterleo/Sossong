<div align="center">

<img src="docs/images/icone.png" width="140" alt="Sossong icon">

# Sossong

**Your Mac announces every song, like the iPod shuffle's VoiceOver, and turns your Touch Bar into a tiny pixel-art stage.**

*Ton Mac annonce chaque morceau à voix haute et transforme la Touch Bar en petite scène pixel art.*

[![Download](https://img.shields.io/badge/Download-Sossong.zip-2ea44f?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/masterleo/sossong/releases/latest/download/Sossong.zip)

[![Latest release](https://img.shields.io/github/v/release/masterleo/sossong?style=flat-square&label=release)](https://github.com/masterleo/sossong/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/masterleo/sossong/total?style=flat-square&color=blue)](https://github.com/masterleo/sossong/releases)
![macOS 12+](https://img.shields.io/badge/macOS-12%2B-black?style=flat-square&logo=apple)
![Universal](https://img.shields.io/badge/Intel%20%2B%20Apple%20Silicon-universal-blueviolet?style=flat-square)
![Swift](https://img.shields.io/badge/Swift-5.8%2B-F05138?style=flat-square&logo=swift&logoColor=white)
![No dependencies](https://img.shields.io/badge/dependencies-0-success?style=flat-square)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-green?style=flat-square)](LICENSE)

[Features](#-features) •
[Install](#-install) •
[Compatibility](docs/COMPATIBILITY.md) •
[How it works](#-how-it-works) •
[FAQ](#-faq) •
[Français](#-en-français)

<br>

<img src="docs/images/defilement.png" alt="Song title scrolling over a pixel-art scene in the Touch Bar" width="100%">

<sub>Real Touch Bar render: the title scrolls in rainbow colours over an animated scene.</sub>

</div>

---

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### 🗣️ Speaks every song
Title and artist are read aloud as soon as a track starts, **in the right language**, with the best voice installed on your Mac. Spotify is turned down while Sossong speaks.

</td>
<td width="50%" valign="top">

### 🎮 Touch Bar pixel-art scenes
236 hand-written scenes, retro platform worlds and rainbow scrolling titles, drawn live at 60 fps on the Touch Bar.

</td>
</tr>
<tr>
<td valign="top">

### ♥ A story for every liked song
Each Spotify like gets **its own 4-act story**, written from its title, artist and lyrics, with a golden snake running around the bar and a light show of its own.

</td>
<td valign="top">

### 🎵 Music only, never videos
YouTube Music is announced, a regular YouTube video is not. Sossong checks your browser tabs and the artwork shape to tell them apart.

</td>
</tr>
<tr>
<td valign="top">

### 🕐 Hourly clock + calendar
On the hour, the time scrolls by with your next 3 appointments from the macOS Calendar (Google and iCloud calendars included).

</td>
<td valign="top">

### 🔒 100 % local
No account, no API key, no network. Spotify likes are read from the Spotify app's own cache on your Mac.

</td>
</tr>
</table>

<div align="center">
<img src="docs/images/histoire.png" alt="The 4 acts of a liked song's story" width="100%">
<sub>The 4 acts of a liked song's story: the world, the characters and the effects all come from the song.</sub>
<br><br>
<img src="docs/images/scenes.png" alt="Scenes of three different liked songs" width="100%">
<sub>Act 1 of three different liked songs.</sub>
</div>

## 📦 Install

### Download

1. Download **[Sossong.zip](https://github.com/masterleo/sossong/releases/latest/download/Sossong.zip)**, unzip it, and drag **Sossong.app** to **Applications**.
2. Sossong is not notarized, so the first time you open it:
   - **macOS 12–14**: right-click → **Open** → **Open**
   - **macOS 15+**: open it once, then **System Settings → Privacy & Security → Open Anyway**
3. Allow Sossong to control **Spotify** and your **browser**, and to read your **Calendar**.

🎧 appears in the menu bar. There is no Dock icon.

### Build from source

```bash
git clone https://github.com/masterleo/sossong.git
cd sossong
./build.sh --install    # universal build → /Applications → launch
```

Requirements: Xcode Command Line Tools (`xcode-select --install`). Full guide, permissions and troubleshooting: **[docs/INSTALL.md](docs/INSTALL.md)**.

## ✅ Compatibility at a glance

| | Status |
|---|---|
| **macOS 12 → 15.3** | ✅ Full support |
| **macOS 15.4+ / 26** | 🟡 Spotify only (Apple locked down the *Now Playing* API, [details](docs/COMPATIBILITY.md#macos-154-et-plus--à-lécoute-bloqué)) |
| **MacBook Pro with Touch Bar** (2016–2022, Intel & M1/M2) | ✅ Voice + Touch Bar |
| **Macs without Touch Bar** | 🟡 Voice only |
| **Spotify** | ✅ Announcements, volume ducking, liked-song stories |
| **Apple Music, Deezer, TIDAL, SoundCloud, YouTube Music** | ✅ Announcements (macOS ≤ 15.3) |
| **Safari, Chrome, Brave, Edge, Arc, Vivaldi, Opera, Firefox** | ✅ Music sites detected |

➡️ Full matrix, with notes from similar open-source projects: **[docs/COMPATIBILITY.md](docs/COMPATIBILITY.md)**

## 🎛️ The 🎧 menu

| Item | Shortcut | What it does |
|---|:---:|---|
| Current song | | Title — artist, ♥ if liked |
| Répéter le morceau | `⌘R` | Replays the announcement and the scene |
| Annonces activées | | Mute / unmute announcements (icon becomes 🎧💤) |
| Volume de la voix | | 25 / 50 / 75 / 100 % |
| Afficher l'heure et mes RDV | `⌘H` | Shows the hourly clock now |
| Galerie des scènes de mes likes | `⌘G` | Big window with every liked song's scene |
| Actualiser / Exporter mes likes | | Reloads Spotify likes / exports them as CSV to the Desktop |
| Ouvrir à la connexion | | Launch at login (macOS 13+) |

## ⚙️ How it works

```
  Now Playing (MediaRemote) ─┐
  Spotify notifications ─────┼─▶ Is it music? ─▶ Language ─▶ Voice  ──▶ 🔊
  Browser tabs / Firefox ────┘   (tabs, artwork)  detection    + Touch Bar scene ──▶ 🎮
  Spotify likes cache ─────────▶ Story + light show for liked songs ──────────────▶ ♥
```

A single Swift/AppKit app, **no third-party dependencies**, about 5,500 lines.

| Source | Role |
|---|---|
| [`main.swift`](Sources/main.swift) | Menu bar, song detection, voice, Touch Bar |
| [`scene.swift`](Sources/scene.swift) · [`world.swift`](Sources/world.swift) · [`elements.swift`](Sources/elements.swift) · [`effects.swift`](Sources/effects.swift) | Pixel-art scenes and worlds |
| [`story.swift`](Sources/story.swift) · [`plots.json`](Resources/plots.json) | Liked-song stories |
| [`lights.swift`](Sources/lights.swift) | Light shows |
| [`spotify.swift`](Sources/spotify.swift) | Reads Spotify likes (LevelDB + Snappy, written from scratch) |
| [`agenda.swift`](Sources/agenda.swift) · [`gallery.swift`](Sources/gallery.swift) | Calendar, gallery window |

<details>
<summary><b>Debug commands</b></summary>

```bash
S=/Applications/Sossong.app/Contents/MacOS/Sossong
$S --now                      # what Sossong sees playing right now
$S --dry "Title" "Artist"     # language + voice it would pick, silently
$S --show "Hello"             # scroll any text in the Touch Bar
$S --likes                    # Spotify likes found on this Mac
$S --lights                   # light show for each like
$S --tabs                     # browser tabs it can see
```
</details>

## ❓ FAQ

<details>
<summary><b>Nothing is announced except Spotify.</b></summary>

You are on macOS 15.4 or later. Apple now restricts the private *Now Playing* API to entitled apps, which broke the same feature in BetterTouchTool, Keyboard Maestro and nowplaying-cli. Spotify keeps working because Sossong listens to Spotify's own notifications. See [Compatibility](docs/COMPATIBILITY.md#macos-154-et-plus--à-lécoute-bloqué).
</details>

<details>
<summary><b>Nothing shows up in the Touch Bar.</b></summary>

Check **System Settings → Keyboard → Touch Bar Settings → Touch Bar shows: App Controls**. With "Expanded Control Strip" or "F1, F2, etc. Keys", the bar Sossong draws on is hidden.
</details>

<details>
<summary><b>The voice sounds robotic.</b></summary>

Download Enhanced or Premium voices: **System Settings → Accessibility → Spoken Content → System Voice → Manage Voices**.
</details>

<details>
<summary><b>Does it send my listening data anywhere?</b></summary>

No. Sossong makes no network connections at all.
</details>

<details>
<summary><b>"Sossong is damaged and can't be opened."</b></summary>

That is Gatekeeper's quarantine flag on unsigned downloads: `xattr -dr com.apple.quarantine /Applications/Sossong.app`
</details>

## 🤝 Similar projects

| Project | What it does | Relation to Sossong |
|---|---|---|
| [MTMR](https://github.com/Toxblh/MTMR) · [Pock](https://github.com/pock/pock) | Touch Bar customisation | Same system-modal Touch Bar technique |
| [nowplaying-cli](https://github.com/kirtan-shah/nowplaying-cli) · [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter) | Read *Now Playing* from the terminal | Same MediaRemote API; the adapter is the known workaround for macOS 15.4+ |
| [LyricsX](https://github.com/ddddxxx/LyricsX) | Synced lyrics for the current song | Same idea of following what plays |

## 🛣️ Roadmap

- [ ] *Now Playing* on macOS 15.4+ through a mediaremote-adapter-style helper
- [ ] English menu (the UI is French for now)
- [ ] Apple Music likes (♥ Loved songs)
- [ ] Notarized builds

Contributions are welcome. Please open an [issue](https://github.com/masterleo/sossong/issues) with your Mac model, `sw_vers` output and `Sossong --now` output.

## 🇫🇷 En français

Sossong annonce à voix haute chaque morceau joué sur le Mac (Spotify, Apple Music, YouTube Music, SoundCloud, Deezer, aussi dans le navigateur), dans la bonne langue, et le fait défiler dans la Touch Bar au milieu d'une scène en pixel art. Chaque titre liké sur Spotify a sa propre histoire en 4 actes et son propre jeu de lumières. Tout reste sur le Mac, sans compte ni connexion.

- 📦 [Guide d'installation](docs/INSTALL.md)
- ✅ [Compatibilité](docs/COMPATIBILITY.md)

## 📄 License

[GPL-3.0](LICENSE) © 2020–2026 masterleo

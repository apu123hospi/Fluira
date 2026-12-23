![Fluira: your Windows, your way](imagenes/portada.en.png)

# Fluira

[Español](README.md) · **English**

A customizer for Windows 10 and 11 that lives next to the clock: your games, performance, memory, volume, cursors and much more, all in one
place and just the way you like it.

### [⬇ Download Fluira](https://github.com/apu123hospi/Fluira/raw/main/Fluira.zip)

Free, with nothing to install: unzip it and open `Fluira.exe`. It starts out in the language of your Windows, and you can change it at the top of
**Appearance**.

## What's new

### 3.6.1, the latest

- The Steampunk theme works now: choosing it made Fluira show an error and close.
- If you are coming from 3.5: Fluira’s window has six themes, under “Appearance”, and the music widget hides when you click it anywhere.

### 3.6.0

![The six themes of the window on the Performance page, and the music widget with a transparent background](imagenes/novedades.en.jpg)

- Six themes for Fluira’s window: Steampunk, Clay, Collage, Blueprint, Notebook and Cut paper. Pick one in “Appearance”, where each has its thumbnail, and it changes right away.
- Each theme dresses every section: the menu, buttons, charts, lists and even the speedometer of the network test. What shows on your desktop stays the way you have it.
- The music widget no longer lets the mouse through to what is behind it: even with a transparent background, clicking it anywhere hides it.

<details>
<summary>Earlier versions</summary>

### 3.5.0

- The taskbar arrow, rebuilt: eight presets, four layouts and five animations, in any colors you like and always readable.
- Take the icons you want in sight out of the arrow: drag them onto the taskbar, or select them with the pin or in Fluira.
- Live window previews when you rest the mouse on an app, set up your way.
- Start and Search come alive when you open them, with the Windows key too, and the app you are using is underlined.
- Fluira’s buttons on the taskbar now carry its logo, in white, and you can tell its settings at a glance.
- The music widget hides for a few seconds when you click it anywhere.
- From this version on, when a new one comes out the previous one can no longer be used: Fluira tells you and updates with one button, without touching your settings.

### 3.4.0

- Fluira now speaks English: choose the language at the top of “Appearance”. It starts out in the language of your Windows.
- On the taskbar you choose the pinned apps one by one, and games no longer slip in among them.
- The music widget has a button to hide it for a few seconds: it comes back by itself. And when you change its preset, it settles in the right place straight away.

</details>

## Languages

**Available now:** Spanish and English.

**Coming soon:** Arabic, Brazilian Portuguese, Catalan, Croatian, Czech, Dutch, Finnish, French, German, Hebrew, Hindi, Hungarian, Indonesian,
Italian, Japanese, Korean, Polish, Russian, Simplified Chinese, Sinhala, Slovak, Tamil, Thai, Traditional Chinese, Turkish, Ukrainian and
Vietnamese.

## What it does

![The taskbar, music, crosshair and Discord pages, with sample data](imagenes/pantallas.en.png)

- **Games and apps.** A launcher that finds your Steam, Epic and Riot games. Each one can have its own resolution and color: they're applied when
  you open it and undone when you close it.
- **Performance and overlay.** Live charts of your PC, plus FPS, temperatures and ping on top of the game.
- **Memory.** Frees up RAM by hand, when it fills up or at the times you say.
- **Taskbar.** One of its own in place of the Windows one, with 23 models. You choose what goes on it: any app, widgets, music, shortcuts and
  other programs' icons, inside the arrow or in sight. Rest the mouse on an app to see its window.
- **Discord.** A button or a shortcut to mute yourself, and an overlay your way on top of the game.
- **Crosshair.** One in the center of the screen, different for each game if you like.
- **Cursor and trail.** Design the Windows pointers, with animations, and what the mouse leaves behind as it moves.
- **Volume.** Each program's volume separately, with mixes that change them all at once.
- **Music and lyrics.** A widget with whatever is playing, which hides for a few seconds if it gets in the way, Spotify's volume and the lyrics in time with the song.
- **Network.** A test that tells you whether the problem is yours or your provider's.
- **Tips.** What you can improve on your PC. It doesn't change anything on its own.
- **Appearance.** Seven themes for the window: the original one, light, dark or glass, and six handmade ones, as if it were made of brass, clay or
  paper.

Almost everything comes with presets that you can change and save under your own name.

## How it works

1. **Download it.** Unzip it and open `Fluira.exe`. There's no installer: it's a single file, and you can keep it wherever you want.
2. **Choose what you want to use.** The settings window opens first. The taskbar, overlay, crosshair, cursors and the rest are turned on separately.
3. **It stays next to the clock.** It keeps running when you close the window. Left-click the icon for your connection and your games. Right-click
   it for the menu, with **Start with Windows** and **Exit**. If you can't see the icon, click the `^` arrow and drag it onto the taskbar.
4. **It updates from here.** Fluira looks for new versions in this repository. In **Updates** you choose whether it tells you, installs them on its
   own or says nothing. When a new one comes out, the previous one can no longer be used (from 3.5.0 on): Fluira tells you and updates with one
   button, never in the middle of a game. Before changing anything it checks that the download is complete and that the new version starts on
   your PC. Your settings are kept.

## Security

### Why Windows warns you when you open it

Because it isn't signed and few people have downloaded it yet. The warning means Windows doesn't know it, not that it has found a virus. To open it,
click **More info → Run anyway**.

If your antivirus gives you the name of a threat, don't open it and tell us in [Issues](https://github.com/apu123hospi/Fluira/issues).

### Check your download

Open PowerShell in the folder where you unzipped it and type:

```powershell
Get-FileHash .\Fluira.exe
```

The result has to match the `sha256` in [version.json](version.json), ignoring upper and lower case.

### What it doesn't do

- It doesn't touch games or other programs: it neither reads nor changes their memory. The overlay and the crosshair are transparent windows on top.
  Even so, check your game's rules before using the crosshair in competitive matches.
- It doesn't record what you type.
- It has no ads or usage statistics, and it doesn't ask you for an account.
- It doesn't change Windows files or Explorer. If you turn off its taskbar or close Fluira, the Windows one comes back.

### What it stores and what it changes

- Your settings, games and history stay on your PC, in `%LOCALAPPDATA%\Fluira`.
- If you connect Discord, which is optional, its permission is stored there, encrypted by Windows.
- In Windows it only changes what you ask it to, such as starting with Windows, the cursors, the resolution, the color or the volume.

### What it connects to

| When | Who | What it sends |
|---|---|---|
| Looking for updates | GitHub, this repository | Nothing of yours |
| Measuring ping | Cloudflare (`1.1.1.1`) | Nothing of yours |
| Running a network test | Cloudflare or LibreSpeed servers | Filler data, to measure the speed |
| If you turn on lyrics | [LRCLIB](https://lrclib.net) | The song's title, artist, album and length |
| If you connect Discord | Discord | The permission you give it |

As with any connection, those services see your IP address.

### Administrator rights

It doesn't need them to work. It only asks for them if you want to see FPS, each program's network usage or clear the Windows cache, and you can
say no.

### Removing it

Turn off **Start with Windows** and the cursors if you use them, click **Exit** in the icon's menu, and delete `Fluira.exe` and the
`%LOCALAPPDATA%\Fluira` folder.

## Versions

Only the latest one is here: earlier ones are no longer offered. This repository only holds the compiled program.

The fonts inside the themes are free, under the [SIL Open Font License 1.1](https://openfontlicense.org): Archivo, Kalam, Vollkorn and one based on
Share Tech Mono.

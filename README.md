# XP Atelier

A modern experience bar for World of Warcraft that you design yourself, by clicking pictures instead of reading long option lists. From the developer of [GifStrike](https://github.com/juckthaltnicht/GifStrike) and [LootLaw](https://github.com/juckthaltnicht/LootLaw).

![Five experience bars in different looks gain experience](docs/bars.gif)

**[Download the latest version](https://github.com/juckthaltnicht/XPAtelier/releases/latest)** · [Deutsche Kurzfassung](#deutsch)

## What it shows

- Level, experience, percent, and percent including completed quests
- Rested experience and completed quests as their own sections of the bar
- XP per hour and time to the next level
- Time this session, time this level and total time played

You choose what goes where, and you can switch every piece of information on or off.

## What you can change

![All 32 themes](docs/looks.png)

- **32 themes** to start from, each with a live preview and undo
- **5 shapes and 25 materials**, from glass and metal to lava and dragon scales
- **Colors**, border, shadow and glow, or simply your class color
- **Figures** at the ends or running along with your progress: 50 drawn ones, 3D creatures from the game, your target or your own character
- **Your own pictures and GIFs** as a figure or as the filling of the bar. Your own 3D models (GLB) become a rotating picture.
- **Animations**: flowing materials, 15 kinds of particles, a light running around the edge, flickering glow, rainbow, and fireworks at a new level
- **The standard experience bar of WoW** is hidden, and one switch brings it back
- **Guide lines** that help you to line up the bar with the screen and the rest of your interface
- **Share codes** to give your design to friends
- **10 languages**: English, German, French, Spanish, Italian, Portuguese, Russian, Korean, Simplified Chinese and Traditional Chinese

| | |
| --- | --- |
| ![The studio with all themes](docs/studio.png) | ![Materials](docs/materials.png) |
| ![Your own pictures](docs/own.png) | ![Switches for all texts](docs/texts.png) |

The pictures on this page are rendered previews, not in-game screenshots.

## Install

XP Atelier is made for **WoW Forever**.

1. Download `XPAtelier-<version>.zip` from the **Releases** page.
2. Unpack it into `World of Warcraft\_forever_\Interface\AddOns`.
3. Start the game. The studio opens by itself the first time, later with `/xpa`.

The green **Code > Download ZIP** button gives you the source code. It does not contain the converter page, which is created by the build.

| Command | What it does |
| --- | --- |
| `/xpa` | Opens or closes the studio |
| `/xpa lock` | Locks or unlocks the bar |
| `/xpa reset` | Starts a new session |

## Add your own pictures and GIFs

The game cannot open GIF files. The converter page turns them into textures:

1. Open `XPAtelier\Converter\XPAtelier-Converter.html` in Chrome or Edge.
2. Drop pictures, GIFs or GLB models on the page, then click **Save to WoW**.
3. Type `/reload` in the game. Your pictures are on the page "Your pictures".

The page runs on your computer and uploads nothing. It only downloads the links you paste. GIFs you already converted for GifStrike show up as well.

## Build it yourself

You need [Node.js](https://nodejs.org) 22.2 or newer. There is nothing else to install.

```
npm run build
npm test
```

`npm run build` creates the converter page and writes the finished package to `dist/XPAtelier-<version>.zip`.

| Path | Content |
| --- | --- |
| `XPAtelier/` | The add-on: Lua code, translations and textures |
| `dev/art.js` | Draws all textures, figures, icons and the logo (`npm run art`) |
| `dev/converter*` | Source of the converter page |
| `dev/pictures.js` | Draws the pictures of this page (`npm run pictures`, needs Microsoft Edge) |
| `dev/build.js` | Builds the package |
| `dev/release.js`, `.github/workflows/` | Release every new version |
| `dev/test/` | Tests in a stand-in for the game client |

**New version:** raise it in `XPAtelier/XPAtelier.toc`, in the first line of `XPAtelier/README.txt`, at the top of `XPAtelier/CHANGELOG.txt` and in `XPAtelier/Core/News.lua`. The build and the tests stop if they differ.

## License

[PolyForm Noncommercial 1.0.0](LICENSE). In short: you may use, change and share XP Atelier for noncommercial purposes, and you pass on the license and its "Required Notice" line. The license text is what counts, not this summary.

XP Atelier is a fan project. It is not affiliated with or endorsed by Blizzard Entertainment. World of Warcraft is a trademark of Blizzard Entertainment, Inc.

## Deutsch

XP Atelier ist eine moderne EP-Leiste für WoW Forever, die du selbst gestaltest: Du klickst einfach auf Bilder.

- **Installieren:** Lade die ZIP-Datei unter **Releases** herunter und entpacke sie nach `World of Warcraft\_forever_\Interface\AddOns`. Beim ersten Start öffnet sich das Studio von selbst, danach mit `/xpa`.
- **Gestalten:** Wähl ein Design und ändere, was du willst: Form, Material, Farben, Leuchten, Figuren, Animationen und Texte.
- **Verschieben:** Zieh die Leiste bei offenem Studio an ihren Platz. Hilfslinien zeigen dir die Mitte und die Ränder.
- **Standardleiste:** Die EP-Leiste von WoW ist ausgeblendet. In den Einstellungen holst du sie zurück.
- **Eigene Bilder, GIFs und 3D-Modelle:** Öffne `XPAtelier\Converter\XPAtelier-Converter.html` in Chrome oder Edge, füge Dateien hinzu, speichere und gib im Spiel `/reload` ein.
- **Lizenz:** Du darfst XP Atelier verändern, weitergeben und hochladen, solange es nicht kommerziell ist.

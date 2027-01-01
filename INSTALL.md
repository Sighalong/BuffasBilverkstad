# Install guide: play Mulle Meck bygger bilar on a modern computer

This guide is for people who just want to play. Pick your computer: [**Mac**](#mac), [**Windows**](#windows) or
[**Linux**](#linux). It takes about 10 minutes.

The game has been played on Macs with Apple Silicon. The downloads for Intel Mac, Windows and Linux start fine on test
machines, but nobody has played the whole game on them yet. Please [tell us](#something-went-wrong) how it goes.

## What everyone needs

- **Your own copy of the game** *Mulle Meck bygger bilar* (Swedish, 1997), as the original CD or as a disc image
  file (`.iso`). The game itself is **not** included in any download here.
- About 500 MB of free disk space.

---

## Mac

You need **macOS 11 (Big Sur) or newer**. Click the Apple menu → *About This Mac* to see your version, and whether you
have *Chip: Apple M…* (Apple Silicon) or an *Intel* processor.

### Mac step 1: Download Buffas Bilverkstad

1. Open the [Releases page](https://github.com/Sighalong/BuffasBilverkstad/releases/latest).
2. Under **Assets**, click the file that ends in **`-macOS-arm64.zip`** (Apple Silicon) or
   **`-macOS-x86_64.zip`** (Intel).
   (You don't need the `.sha256` file or the "Source code" files.)
3. Open your **Downloads** folder. If you see a `.zip` file, double-click it to unpack it.
   You now have a folder called `BuffasBilverkstad-…-macOS-…`.
4. Drag that folder to somewhere you'll find it again, for example your **Documents** folder.

Inside the folder is **Buffas Bilverkstad.app**. That's the program that runs the game.

### Mac step 2: Copy the game from the disc image

The game files only need to be copied once. After that, you can delete the `.iso` or put the CD away.

**Don't double-click the `.iso`.** The disc is a Mac/PC hybrid from 1997, and its Mac side uses a format
(classic HFS) that macOS no longer opens, so nothing useful appears. The helper below reads the PC side instead.

1. Put your **`.iso` file** in the `BuffasBilverkstad-…` folder, next to *Buffas Bilverkstad.app*.
   (If it's somewhere else, the helper asks you to pick it.)
2. Double-click **`Copy game from ISO.command`** in the same folder. A Terminal window opens and copies the game
   to a new folder **`Mulle game`** in your **Documents** folder. This takes about a minute.
   It ends with *Done. Your game folder is: …*. Then you can close the Terminal window.
3. If macOS says the helper *can't be opened* or *can't be verified*, click **Done**, open
   **Apple menu → System Settings → Privacy & Security**, click **Open Anyway** next to *Copy game from ISO.command*,
   and confirm. (The same thing happens with the app in step 3.)

<details>
<summary>Prefer Terminal, or have the original CD?</summary>

Open **Terminal** (Applications → Utilities) and run these three lines one at a time. In the middle one, replace
`PATH-TO.iso` by dragging your `.iso` file into the Terminal window.

```bash
mkdir -p ~/Documents/Mulle\ game
```
```bash
tar -xf PATH-TO.iso -C ~/Documents/Mulle\ game DATA MOVIES XTRAS
```
```bash
chmod -R u+w ~/Documents/Mulle\ game && cp ~/Documents/Mulle\ game/DATA/FILEIO.X32 ~/Documents/Mulle\ game/XTRAS/
```

With the original CD: if the disc opens in the Finder, drag **DATA**, **MOVIES** and **XTRAS** into a new folder
`Mulle game` in Documents and copy `DATA/FILEIO.X32` into `XTRAS`. If it doesn't open, make an `.iso` of the CD on a
Windows or Linux computer and use the helper with that.
</details>

Your `Mulle game` folder should now look like [this](#the-game-folder).

### Mac step 3: Open the app the first time

The app is free and open source, but it isn't registered with Apple, so macOS is careful the first time you open it.

1. Double-click **Buffas Bilverkstad.app**. macOS will most likely say it *can't be opened* or *can't be verified*.
   Click **Done** or **OK** (not *Move to Bin*).
2. Open the **Apple menu → System Settings → Privacy & Security**.
3. Scroll down. You'll see a line about *Buffas Bilverkstad* being blocked. Click **Open Anyway**,
   and confirm with your password or Touch ID if asked.
4. The app opens. You only need to do this once.

(On some older macOS versions you can instead right-click the app → *Open* → *Open*.)

If macOS says the app **"is damaged and can't be opened"**: open **Terminal** (Applications → Utilities), type
`xattr -dr com.apple.quarantine ` (with a space at the end), drag **Buffas Bilverkstad.app** into the Terminal
window, press **Return**, then open the app again.

Then continue with [Add the game and play](#add-the-game-and-play).

---

## Windows

You need **64-bit Windows 10 or newer**.

### Windows step 1: Download Buffas Bilverkstad

1. Open the [Releases page](https://github.com/Sighalong/BuffasBilverkstad/releases/latest).
2. Under **Assets**, click the file that ends in **`-Windows-x86_64.zip`**.
3. Open your **Downloads** folder, right-click the file → **Extract All…**, and choose a place you'll find again, for
   example your **Documents** folder.

### Windows step 2: Copy the game from the CD

1. **Insert the CD**, or right-click the `.iso` file → **Mount**. It shows up in File Explorer as a new drive
   (for example `D:`).
2. Make a new folder called **`Mulle game`** in your **Documents** folder.
3. From the disc, copy the folders **DATA**, **MOVIES** and **XTRAS** into `Mulle game`.
4. Open `Mulle game\DATA`, copy the file **`FILEIO.X32`** (right-click → *Copy*), open `Mulle game\XTRAS`
   and paste it there too.
5. Eject the disc (right-click the drive → *Eject*).

Your game folder should now look like [this](#the-game-folder).

### Windows step 3: Start it

1. Open the folder you extracted, then the folder **`Buffas Bilverkstad`** in it.
2. Double-click **`Buffas Bilverkstad.exe`**.
3. Windows may say *Windows protected your PC*, because the program isn't registered with Microsoft. Click
   **More info**, then **Run anyway**. You only need to do this once.

Then continue with [Add the game and play](#add-the-game-and-play).

---

## Linux

You need a **64-bit** system from 2022 or newer (for example Ubuntu 22.04, Debian 12, Fedora 36, or SteamOS).

### Linux step 1: Download Buffas Bilverkstad

1. Open the [Releases page](https://github.com/Sighalong/BuffasBilverkstad/releases/latest), click the file that
   ends in **`-Linux-x86_64.tar.gz`** and unpack it (right-click → *Extract*).
2. It needs the **SDL2** library. Most systems have it. If the program doesn't start, install it:

| Your system | Command |
|---|---|
| Ubuntu, Debian, Linux Mint, Pop!_OS | `sudo apt install libsdl2-2.0-0` |
| Fedora | `sudo dnf install SDL2` |
| Arch, Manjaro | `sudo pacman -S sdl2` |

### Linux step 2: Copy the game from the CD

1. **Insert the CD**, or open the `.iso` file with your file manager (on most desktops, double-clicking an `.iso`
   or right-clicking → *Open With Disk Image Mounter* shows its contents).
2. Make a new folder called **`Mulle game`** in your home folder.
3. From the disc, copy the folders **DATA**, **MOVIES** and **XTRAS** into `Mulle game`.
   (On some systems their names show in lower case, like `data`. That's fine.)
4. Open `DATA` in `Mulle game`, copy the file **`FILEIO.X32`**, and paste it into `XTRAS` too.
5. Eject the disc.

Your game folder should now look like [this](#the-game-folder).

### Linux step 3: Start it

Open the unpacked folder and start **`buffas-bilverkstad`** (double-click → *Run*, or run `./buffas-bilverkstad` in a
terminal there). Then continue with [Add the game and play](#add-the-game-and-play).

---

## Add the game and play

### Add the game (first time only)

The program shows a window with an empty game list.

1. Click **Add Game…**.
2. Select your game folder, `Mulle game`, the one with DATA, MOVIES and XTRAS inside, and confirm (**Choose** or
   **OK**).
3. The program recognises *Mulle Meck bygger bilar*. If it shows a message that the game isn't fully supported,
   continue anyway. Then click **OK** on the settings window that appears. You don't need to change anything.

The game is now in the list. You only do this once.

### Playing

Select the game in the list and click **Start**. Have fun building cars with Mulle!

Next time, just open the program, pick the game, and click **Start**.

- The screen can be **white for a few seconds** before the game starts. That's normal.
- **To quit**, close the game window. Mulle remembers your cars and your progress.
  If a scene is playing, the game may ask whether you really want to quit. Answer yes.
- **Settings** (sound volume, full screen and more): select the game in the list and click **Game Options…**.

## The game folder

On every computer, your game folder should look like this:

```
game folder
├── DATA      (lots of files, including FILEIO.X32)
├── MOVIES
└── XTRAS     (also contains a copy of FILEIO.X32)
```

## Something went wrong?

| Problem | What to do |
|---|---|
| **Add Game…** says *no game found* | You probably selected the wrong folder. Select the game folder itself, not DATA or a folder above it. Check that DATA, MOVIES and XTRAS are all inside. |
| Mac: **double-clicking the `.iso` shows nothing** or an error | That's expected on modern macOS. Use `Copy game from ISO.command` ([Mac step 2](#mac-step-2-copy-the-game-from-the-disc-image)). |
| The game starts but **gets stuck at the beginning**, or names aren't remembered | Check that `FILEIO.X32` is in the XTRAS folder too (step 1 or 2, point 4). |
| Linux: **nothing happens** when you start it | Run `./buffas-bilverkstad` in a terminal to see why. If it says `libSDL2` is missing, see [Linux step 1](#linux-step-1-download-buffas-bilverkstad). |
| Mac: the app **"is damaged"** or **can't be opened** | See [Mac step 3](#mac-step-3-open-the-app-the-first-time). |
| Some **conversations end too early**, or a high-score name doesn't show | These are known issues. See [Status and known issues](README.md#status-and-known-issues). |
| **Printing the diploma** does nothing | Printing isn't supported yet. |

Found another problem? Report it on the [Issues page](https://github.com/Sighalong/BuffasBilverkstad/issues).
Please say which computer you use and what you did just before it happened.

## Removing it

- **Mac:** drag the `BuffasBilverkstad-…` folder and your `Mulle game` folder to the Bin. Settings are stored in
  your home folder under **Library → Preferences → Buffas Bilverkstad Preferences**; you can delete that file too.
- **Windows:** delete the `BuffasBilverkstad-…` folder and your `Mulle game` folder. Settings and saved games are in
  `%APPDATA%\ScummVM` (paste that in File Explorer's address bar).
- **Linux:** delete the `BuffasBilverkstad-…` folder and your `Mulle game` folder. Settings and saved games are in
  `~/.config/scummvm` and `~/.local/share/scummvm`. If you also use the regular ScummVM, it shares these folders.

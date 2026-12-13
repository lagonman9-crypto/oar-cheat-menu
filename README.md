# One-armed robber cheat menu

A menu for [One-armed robber](https://store.steampowered.com/app/2551020/) with god mode, see through walls, an item spawner, bodyguards and more. It looks like the game's own menus.

## Install

1. Close the game.
2. Download **OAR-Cheat-Menu-Setup.exe** from the [latest release](../../releases/latest) and run it.
3. Press **Install**, start the game and press **Insert**.

Windows may say it doesn't know the setup. That's because it isn't signed. Click *More info*, then *Run anyway*, or build it yourself from the code here.

To get rid of it, run the setup again and press **Remove**.

## Good to know

- Most cheats only work when you play alone or host the lobby. The host's game decides what happens.
- Money and XP you share are saved for good, for everyone in the lobby. Only play with people who are fine with that.
- It can't give you Heist Coins. Those are on Steam's servers.

## Updates

When the game starts, a small program without a window (`Updater.exe`) looks for a newer version here. If there is one, you have it the next time you start the game. Switch it off in the menu under **Settings**, *Update by itself*.

## For the curious

| | |
|---|---|
| `menu/menu.lua` | the menu and all the cheats |
| `menu/main.lua` | starts the menu and the updater |
| `installer/` | the setup and the updater (C#) |
| `tests/` | run the menu against a pretend game, and the setup on pretend folders |
| `build.py`, `publish.py` | make the setup, put out a new version |

To build, unpack `UE4SS_v4.0.0.zip` from [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) into a folder called `vendor`, then run `python build.py`.

The menu runs on [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) (MIT license), which comes with the setup. This is a fan project and has nothing to do with the makers of the game.

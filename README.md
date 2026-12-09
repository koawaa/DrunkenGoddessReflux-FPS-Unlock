# FPS Unlock - Drunken Goddess Reflux

Simple one-click FPS limit for **Drunken Goddess Reflux** (PUKEY GODDESS SHOT TRICK) on Steam.

## Usage

1. **Close the game** completely.
2. Double-click **`FPS_Unlock_DrunkenGoddess.bat`**.
3. Enter the maximum FPS you want (`0` = unlimited).
4. Optionally lock the config files as read-only (recommended if the game keeps resetting).
5. The script applies the settings and waits for you to press Enter.

## What it fixes

- Removes any leftover `t.MaxFPS=0` (or other old FPS lines) that could override your limit.
- Writes a clean single value in both `Engine.ini` and `GameUserSettings.ini`.
- Finds the game correctly via Steam manifest (AppID 4150720).
- Refuses to run while the game is open (the game rewrites configs on exit).

## If the limit is still ignored

Run again and answer **y** when asked to lock the files as read-only.

You can also launch with:
```bat
FPS_Unlock_DrunkenGoddess.bat -ReadOnly
```

## Verification

Enable the Steam FPS counter and walk around in the bar.

## Undo

A timestamped backup is created in the config folder. Copy the `.ini` files back from the `backup_fps_...` folder.

---

Enjoy the smoother bar.

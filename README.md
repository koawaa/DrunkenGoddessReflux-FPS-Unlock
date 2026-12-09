# FPS Unlock - Drunken Goddess Reflux

Simple one-click FPS unlock for **Drunken Goddess Reflux** (PUKEY GODDESS SHOT TRICK) on Steam.

## Usage

1. Launch the game once, then close it (to create config files).
2. Double-click **`FPS_Unlock_DrunkenGoddess.bat`**.
3. Enter the maximum FPS you want (or `0` for unlimited).
4. The window closes automatically after applying the settings.

The script will:
- Find Steam and the game automatically
- Create a backup of your configs
- Set the FPS limit and disable VSync
- Apply Unreal Engine settings

## If the game resets the FPS limit

Run the script again with the read-only option:

```bat
FPS_Unlock_DrunkenGoddess.bat -ReadOnly
```

## Verification

- Enable the Steam FPS counter (Settings → In-Game → In-game FPS counter)
- Move around in the bar to check

## Undo

Backups are stored in the game's config folder (`%LOCALAPPDATA%\ProjectName\Saved\Config\Windows\backup_fps_...`). Copy the `.ini` files back from the backup.

## Notes

- Works with Unreal Engine 5.
- Changes are stored in your user config files (AppData), so they persist across restarts.
- After a major Steam update, just run the script again if needed.
- If something runs too fast, set a reasonable cap (e.g. 120 or 144).

---

Made to make the bar movement smoother. Enjoy the game!

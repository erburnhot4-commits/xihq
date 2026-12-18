# XI:HQ on XI on Anything (Android)

Fork of NaturalGhast/xihq 0.9.5.7 for the XI on Anything addon host
(Android first). Upstream is Windows Ashita; there the recompiled game
runs over a guest copy of the x86 image, so:

- Guest data reads/writes and pattern scans work.
- Patched code bytes do nothing unless the host was built with a
  translated variant of that exact patch. Code-patch features
  (facing hold, camera collision/reach, jump probe, scene DLL) are
  off on this host, quietly (`lib/platform.lua`, `lib/safemode.lua`).
- Native menus hide by guest data instead of the draw hook: a menu's
  draw layer (+0x60) goes to 0xFF, which the game does not draw
  (`lib/nativehide.lua`). The event arrow and compass have no data
  way yet and stay as the game draws them.
- Windows cursor APIs (ShowCursor etc.) are stubbed; the host's own
  pointer stays visible under XIHQ's drawn cursor.
- The GitHub updater is a Windows program and is disabled here;
  install newer zips by hand.
- Window draw errors repeat every few seconds instead of once per
  load, and `/xihq` prints one diagnostic line, so a settings window
  that does not appear says why.

Install: put the `xihq` folder in Ashita's addons as usual, or install
the release zip from the launcher's Addons tab.

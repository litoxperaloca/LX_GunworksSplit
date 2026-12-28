# Changelog

## v1.0.0

First version.

- Grenades and 40 mm go where the controller aims: The original always launched toward the mouse cursor. With a controller, hand grenades now fly where the character faces, to the weapon's range (the base game's rule), and 40 mm rounds land where the stick puts the reticle, or on the target locked by LX Split Aim. Keyboard and mouse are unchanged.
- Radial submenus take the controller: Fire mode, magazine and ammunition submenus opened without focus and left RB stuck. Now they work like the game's emote submenus: press and release RB again to choose, B to close.
- One grip pose per player: The pose was stored under a network id that is the same for everyone in split-screen, so two players with the same grip did not both get it, and one could stay stuck.
- Lighter shots: Animated guns were taken out of the hands and put back several times per shot. The model is now refreshed without re-equipping, and belt parts are only created when missing. Switching weapons right after a shot no longer brings the old one back.

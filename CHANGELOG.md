# Changelog

## v1.1.0

### Added

- Ammo loader panel with a gamepad, from the weapon radial or from a magazine in the inventory. One panel per player, on their half: opening one no longer closes the other.
- Bipod with a gamepad: automatic or manual mode, and resting it, in the weapon radial.
- Hand grenades with a gamepad: the stick sets how far they go, and a mark on the ground shows where they will land. With LX Split Aim, a locked target sets the distance.
- A notice on screen when an update of Gunworks changed something this mod patches.

### Fixed

- 40 mm rounds with a gamepad: the landing point now takes into account that the game measures the reticle from the character's chest (42.23). With LX Split Aim 1.1.0 it is read from the game itself.
- T, U, G, Y and O act on whoever is on the keyboard, not always on player 1. The bipod keys acted on the last player to join.
- The ammo loader panel no longer drops a magazine that is inside a bag.

## v1.0.0

First version.

- Grenades and 40 mm go where the controller aims: The original always launched toward the mouse cursor. With a controller, hand grenades now fly where the character faces, to the weapon's range (the base game's rule), and 40 mm rounds land where the stick puts the reticle, or on the target locked by LX Split Aim. Keyboard and mouse are unchanged.
- Radial submenus take the controller: Fire mode, magazine and ammunition submenus opened without focus and left RB stuck. Now they work like the game's emote submenus: press and release RB again to choose, B to close.
- One grip pose per player: The pose was stored under a network id that is the same for everyone in split-screen, so two players with the same grip did not both get it, and one could stay stuck.
- Lighter shots: Animated guns were taken out of the hands and put back several times per shot. The model is now refreshed without re-equipping, and belt parts are only created when missing. Switching weapons right after a shot no longer brings the old one back.

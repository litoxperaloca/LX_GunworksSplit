# LX Gunworks Split-Screen + Gamepad [B42]

`Project Zomboid B42.21+` · `v1.0.0` · `CC0`

## English

Split-screen and gamepad fixes for [Gunworks (SWMG)](https://steamcommunity.com/sharedfiles/filedetails/?id=3722064198), two players with a controller each.

- **Grenades and 40 mm go where the controller aims** — The original always launched toward the mouse cursor. With a controller, hand grenades now fly where the character faces, to the weapon's range (the base game's rule), and 40 mm rounds land where the stick puts the reticle, or on the target locked by LX Split Aim. Keyboard and mouse are unchanged.
- **Radial submenus take the controller** — Fire mode, magazine and ammunition submenus opened without focus and left RB stuck. Now they work like the game's emote submenus: press and release RB again to choose, B to close.
- **One grip pose per player** — The pose was stored under a network id that is the same for everyone in split-screen, so two players with the same grip did not both get it, and one could stay stuck.
- **Lighter shots** — Animated guns were taken out of the hands and put back several times per shot. The model is now refreshed without re-equipping, and belt parts are only created when missing. Switching weapons right after a shot no longer brings the old one back.

Nothing of Gunworks (SWMG) is redistributed: its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped with a note in console.txt. Must load AFTER it.

**Known limits.** The ammo loader panel (O key) and the T, U, G and Y shortcuts still belong to player 1's keyboard; fire mode, magazines, ammunition and underbarrel are in the radial. Bipod mode has no controller path. Not play-tested yet: verified offline with the game's Lua engine.

## Español

Arreglos de pantalla dividida y mando para [Gunworks (SWMG)](https://steamcommunity.com/sharedfiles/filedetails/?id=3722064198), dos jugadores con un mando cada uno.

- **Granadas y 40 mm hacia donde apunta el mando** — El original siempre lanzaba hacia el cursor del mouse. Con mando, las granadas van hacia donde mira el personaje, al alcance del arma (la regla del juego base), y los 40 mm caen donde el stick pone la retícula, o sobre el blanco fijado por LX Split Aim. Con teclado y mouse no cambia nada.
- **Los submenús del radial reciben el mando** — Modo de fuego, cargador y munición se abrían sin foco y dejaban RB trabado. Ahora funcionan como los submenús de gestos del juego: se elige apretando y soltando RB otra vez, y B cierra.
- **Una pose de agarre por jugador** — La pose se guardaba con un id de red que en pantalla dividida es igual para todos: con el mismo agarre no la recibían los dos, y a uno le podía quedar pegada.
- **Disparos más livianos** — Las armas animadas se sacaban de la mano y se volvían a poner varias veces por tiro. Ahora se refresca el modelo sin reequipar y las piezas de la cinta solo se crean si faltan. Cambiar de arma justo después de un tiro ya no devuelve la anterior.

No se redistribuye nada de Gunworks (SWMG): sus archivos se leen de tu copia instalada y se parchean en memoria. Si una actualización cambia un fragmento, ese parche se omite y se avisa en console.txt. Debe cargar DESPUÉS.

**Límites conocidos.** El panel de carga de munición (tecla O) y los atajos T, U, G e Y siguen siendo del teclado del jugador 1; modo de fuego, cargadores, munición y lanzagranadas están en el radial. El modo del bípode no tiene vía con mando. Todavía sin probar en partida: verificado fuera del juego con su motor de Lua.

## Desarrollo

Los archivos de `42/media/lua` que coinciden con los del original los genera `_claude_work/scripts/gen_gunworks_rasbody_split.py`; no se editan a mano. Las pruebas corren con `_claude_work/scripts/test_gunworks_split.sh`, que también verifica que el original sin parches falle donde corresponde.

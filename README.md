# LX Gunworks Split-Screen + Gamepad [B42]

`Project Zomboid B42.21+` · `v1.1.0` · `CC0`

## English

Split-screen and gamepad fixes for [Gunworks (SWMG)](https://steamcommunity.com/sharedfiles/filedetails/?id=3722064198), two players with a controller each.

- **Grenades and 40 mm go where the controller aims.** The original always launched toward the mouse cursor. With a controller, hand grenades fly where the character faces: the further you push the stick, the further they go, up to the weapon's range, and a mark on the ground shows where they will land. 40 mm rounds land where the stick puts the reticle. With a target locked by LX Split Aim, both land on it. Keyboard and mouse are unchanged.
- **Ammo loader panel with a gamepad.** It was player 1's O key and the mouse only. Now it opens from the weapon radial or from a magazine in the inventory, one panel per player, on their half. LB/RB change the weapon or magazine, up/down the ammunition, left/right the amount, X takes all that fits, A loads and B closes.
- **Bipod with a gamepad.** Automatic or manual mode and resting it are in the weapon radial. Resting it is asked for before aiming: it is done as soon as you aim at a window, a table or a low wall.
- **Radial submenus take the controller.** Fire mode, magazine and ammunition submenus opened without focus and left RB stuck. Now they work like the game's emote submenus: press and release RB again to choose, B to close.
- **Keyboard shortcuts for whoever is on the keyboard.** T, U, G, Y and O always acted on player 1. With two controllers they still do.
- **One grip pose per player.** The pose was stored under a network id that is the same for everyone in split-screen, so two players with the same grip did not both get it, and one could stay stuck.
- **Lighter shots.** Animated guns were taken out of the hands and put back several times per shot. The model is now refreshed without re-equipping, and belt parts are only created when missing. Switching weapons right after a shot no longer brings the old one back.

Nothing of Gunworks (SWMG) is redistributed: its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped and you are told on screen when the game starts. Must load AFTER it.

**Known limits.** The landing mark is seen on both halves of the screen. Not play-tested yet: verified offline with the game's Lua engine.

## Español

Arreglos de pantalla dividida y mando para [Gunworks (SWMG)](https://steamcommunity.com/sharedfiles/filedetails/?id=3722064198), dos jugadores con un mando cada uno.

- **Granadas y 40 mm hacia donde apunta el mando.** El original siempre lanzaba hacia el cursor del mouse. Con mando, las granadas van hacia donde mira el personaje: cuanto más se inclina el stick, más lejos, hasta el alcance del arma, y una marca en el piso muestra dónde van a caer. Los 40 mm caen donde el stick pone la retícula. Con un blanco fijado por LX Split Aim, las dos caen sobre él. Con teclado y mouse no cambia nada.
- **Panel de carga de munición con mando.** Era solo la tecla O del jugador 1 y el mouse. Ahora se abre desde el radial del arma o desde un cargador del inventario, un panel por jugador y en su mitad. LB/RB cambian el arma o el cargador, arriba/abajo la munición, izquierda/derecha la cantidad, X pone todo lo que entra, A carga y B cierra.
- **Bípode con mando.** El modo automático o manual y apoyarlo están en el radial del arma. Apoyarlo se pide antes de apuntar: se hace apenas apuntás hacia una ventana, una mesa o un muro bajo.
- **Los submenús del radial reciben el mando.** Modo de fuego, cargador y munición se abrían sin foco y dejaban RB trabado. Ahora funcionan como los submenús de gestos del juego: se elige apretando y soltando RB otra vez, y B cierra.
- **Los atajos de teclado son de quien usa el teclado.** T, U, G, Y y O actuaban siempre sobre el jugador 1. Con dos mandos sigue siendo así.
- **Una pose de agarre por jugador.** La pose se guardaba con un id de red que en pantalla dividida es igual para todos: con el mismo agarre no la recibían los dos, y a uno le podía quedar pegada.
- **Disparos más livianos.** Las armas animadas se sacaban de la mano y se volvían a poner varias veces por tiro. Ahora se refresca el modelo sin reequipar y las piezas de la cinta solo se crean si faltan. Cambiar de arma justo después de un tiro ya no devuelve la anterior.

No se redistribuye nada de Gunworks (SWMG): sus archivos se leen de tu copia instalada y se parchean en memoria. Si una actualización cambia un fragmento, ese parche se omite y se avisa en pantalla al empezar la partida. Debe cargar DESPUÉS.

**Límites conocidos.** La marca de caída se ve en las dos mitades de la pantalla. Todavía sin probar en partida: verificado fuera del juego con su motor de Lua.

## Desarrollo

Los archivos de `42/media/lua` que coinciden con los del original los genera `_claude_work/scripts/gen_gunworks_split.py`; `LXGW_Patch.lua`, `LXGW_Notice.lua`, `LXGW_Target.lua` y `Translate/` también son generados (los textos salen de `textos.json`). No se editan a mano. Las pruebas corren con `_claude_work/scripts/test_gunworks_split.sh`, que también verifica que el original sin parches falle donde corresponde.

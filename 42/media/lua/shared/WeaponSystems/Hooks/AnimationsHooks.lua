-- LX_GunworksSplit: lee el ORIGINAL de Gunworks (SWMG) instalado
-- (media/lua/shared/WeaponSystems/Hooks/AnimationsHooks.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en console.txt con el prefijo [LXGW].
-- Generado por gen_gunworks_rasbody_split.py: no editar a mano.
require "LXGW_Core"

return LXGW.LoadPatched("media/lua/shared/WeaponSystems/Hooks/AnimationsHooks.lua", {
    {
        id = "cinta_sin_reequipar",
        count = 1,
        find = [=[
        Animations.CheckStates(weapon)
        Animations.CallSyncHandWeaponFields(player, weapon)
]=],
        repl = [=[
        Animations.CheckStates(weapon)
        if not LXGW.lightRefresh(player, weapon) then
            Animations.CallSyncHandWeaponFields(player, weapon)
        end
]=],
    },
})

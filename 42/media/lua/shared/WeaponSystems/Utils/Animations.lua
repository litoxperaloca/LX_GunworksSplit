-- LX_GunworksSplit: lee el ORIGINAL de Gunworks (SWMG) instalado
-- (media/lua/shared/WeaponSystems/Utils/Animations.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en console.txt con el prefijo [LXGW].
-- Generado por gen_gunworks_rasbody_split.py: no editar a mano.
require "LXGW_Core"

return LXGW.LoadPatched("media/lua/shared/WeaponSystems/Utils/Animations.lua", {
    {
        id = "disparo_sin_reequipar",
        count = 1,
        find = [=[
    Animations.CallSyncHandWeaponFields(player, weapon)
    firingRefresh = false
]=],
        repl = [=[
    -- keepBoltState solo viene en el ciclo de disparo. Al cerrar, la bala ya se desconto:
    -- ahi se acorta la cinta (el original lo hacia desde el evento de reequipar).
    if keepBoltState and LXGW.lightRefresh(player, weapon) then
        Animations.CheckStates(weapon)
    else
        Animations.CallSyncHandWeaponFields(player, weapon)
    end
    firingRefresh = false
]=],
    },
    {
        id = "piezas_solo_si_faltan",
        count = 1,
        find = [=[
            weapon:attachWeaponPart(instanceItem(stage.part), true)
]=],
        repl = [=[
            if LXGW.needsPart(weapon, stage) then
                weapon:attachWeaponPart(instanceItem(stage.part), true)
            end
]=],
    },
})

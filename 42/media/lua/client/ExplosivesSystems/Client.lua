-- LX_GunworksSplit: lee el ORIGINAL de Gunworks (SWMG) instalado
-- (media/lua/client/ExplosivesSystems/Client.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_gunworks_split.py: no editar a mano.
require "LXGW_Core"

return LXGW.LoadPatched("media/lua/client/ExplosivesSystems/Client.lua", {
    {
        id = "caida_donde_apunta_el_mando",
        count = 1,
        find = [=[
    local destZ       = pz
]=],
        repl = [=[
    local destZ       = pz
    local padX, padY  = LXGW.padTarget(player, weapon, params, isAmmoLaunch)
    if padX then mouseX, mouseY = padX, padY end
]=],
    },
    {
        id = "alcance_al_apretar_el_gatillo",
        count = 1,
        find = [=[
    if suppressRegisteredThrowable(weapon) then return end
]=],
        repl = [=[
    if suppressRegisteredThrowable(weapon) then
        LXGW.throwStarted(player, weapon, OrdnanceFactory)
        return
    end
]=],
    },
    {
        id = "marca_de_caida",
        count = 1,
        find = [=[
    suppressRegisteredThrowable(player:getSecondaryHandItem())
]=],
        repl = [=[
    suppressRegisteredThrowable(player:getSecondaryHandItem())
    LXGW.showLanding(player, OrdnanceFactory)
]=],
    },
})

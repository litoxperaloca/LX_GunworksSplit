-- LX_GunworksSplit: lee el ORIGINAL de Gunworks (SWMG) instalado
-- (media/lua/client/WeaponSystems/BipodSystem.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_gunworks_split.py: no editar a mano.
require "LXGW_Core"

return LXGW.LoadPatched("media/lua/client/WeaponSystems/BipodSystem.lua", {
    {
        id = "teclas_del_bipode",
        count = 1,
        find = [=[
    local player = getPlayer()
    if not player or player:isDead() then return end
]=],
        repl = [=[
    local player = LXGW.keyboardPlayer()
    if not player or player:isDead() then return end
]=],
    },
    {
        id = "bipode_a_pedido",
        group = "pedido",
        count = 1,
        find = [=[
    if BipodSystemClient.GetMode(player) ~= BipodSystemClient.Mode.Automatic then return end
]=],
        repl = [=[
    if BipodSystemClient.GetMode(player) ~= BipodSystemClient.Mode.Automatic and not LXGW.bipodRequested(player) then return end
]=],
    },
    {
        id = "bipode_apoyado",
        group = "pedido",
        count = 1,
        find = [=[
function BipodSystemClient.EnterStance(player, mount, mountType)
]=],
        repl = [=[
function BipodSystemClient.EnterStance(player, mount, mountType)
    LXGW.bipodPlaced(player)
]=],
    },
})

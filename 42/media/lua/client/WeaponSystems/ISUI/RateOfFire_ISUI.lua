-- LX_GunworksSplit: lee el ORIGINAL de Gunworks (SWMG) instalado
-- (media/lua/client/WeaponSystems/ISUI/RateOfFire_ISUI.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_gunworks_split.py: no editar a mano.
require "LXGW_Core"

return LXGW.LoadPatched("media/lua/client/WeaponSystems/ISUI/RateOfFire_ISUI.lua", {
    {
        id = "tecla_del_modo_de_fuego",
        count = 1,
        find = [=[
    local playerObj = getSpecificPlayer(0)
]=],
        repl = [=[
    local playerObj = LXGW.keyboardPlayer()
]=],
    },
})

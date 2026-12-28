-- LX_GunworksSplit: lee el ORIGINAL de Gunworks (SWMG) instalado
-- (media/lua/client/WeaponSystems/ISUI/Gunworks_RadialMenu_ISUI.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en console.txt con el prefijo [LXGW].
-- Generado por gen_gunworks_rasbody_split.py: no editar a mano.
require "LXGW_Core"

return LXGW.LoadPatched("media/lua/client/WeaponSystems/ISUI/Gunworks_RadialMenu_ISUI.lua", {
    {
        id = "submenu_con_foco_de_mando",
        count = 1,
        find = [=[
    menu:addToUIManager()
end
]=],
        repl = [=[
    menu:addToUIManager()
    LXGW.focusRadial(playerNum, menu)
end
]=],
    },
})

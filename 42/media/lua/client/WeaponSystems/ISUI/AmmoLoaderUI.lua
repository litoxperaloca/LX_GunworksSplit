-- LX_GunworksSplit: lee el ORIGINAL de Gunworks (SWMG) instalado
-- (media/lua/client/WeaponSystems/ISUI/AmmoLoaderUI.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_gunworks_split.py: no editar a mano.
require "LXGW_Core"
require "LXGW_Loader"

return LXGW.LoadPatched("media/lua/client/WeaponSystems/ISUI/AmmoLoaderUI.lua", {
    {
        id = "lista_de_paneles",
        group = "panel_por_jugador",
        count = 1,
        find = [=[
AmmoLoaderUI.instance = nil

------]=],
        repl = [=[
AmmoLoaderUI.instances = {} -- (LX) por numero de jugador

------]=],
    },
    {
        id = "abrir_en_su_mitad",
        group = "panel_por_jugador",
        count = 1,
        find = [=[
    if AmmoLoaderUI.instance then
        AmmoLoaderUI.instance:close()
    end

    local screenW = getCore():getScreenWidth()
    local screenH = getCore():getScreenHeight()
]=],
        repl = [=[
    local lxNum = player:getPlayerNum()
    if AmmoLoaderUI.instances[lxNum] then
        AmmoLoaderUI.instances[lxNum]:close()
    end

    local screenW = getPlayerScreenWidth(lxNum)
    local screenH = getPlayerScreenHeight(lxNum)
]=],
    },
    {
        id = "centrar_en_su_mitad",
        group = "panel_por_jugador",
        count = 1,
        find = [=[
    local x = (screenW - width) / 2
    local y = (screenH - height) / 2
]=],
        repl = [=[
    local x = getPlayerScreenLeft(lxNum) + (screenW - width) / 2
    local y = getPlayerScreenTop(lxNum) + (screenH - height) / 2
]=],
    },
    {
        id = "anotar_su_panel",
        group = "panel_por_jugador",
        count = 1,
        find = [=[
    AmmoLoaderUI.instance = ui
]=],
        repl = [=[
    AmmoLoaderUI.instances[lxNum] = ui
]=],
    },
    {
        id = "alternar_su_panel",
        group = "panel_por_jugador",
        count = 1,
        find = [=[
    if AmmoLoaderUI.instance then
        AmmoLoaderUI.instance:close()
    else
]=],
        repl = [=[
    local lxOpen = player and AmmoLoaderUI.instances[player:getPlayerNum()]
    if lxOpen then
        lxOpen:close()
    else
]=],
    },
    {
        id = "cerrar_su_panel",
        group = "panel_por_jugador",
        count = 1,
        find = [=[
    AmmoLoaderUI.instance = nil

    local playerNum = self.player:getPlayerNum()
]=],
        repl = [=[
    local playerNum = self.player:getPlayerNum()
    AmmoLoaderUI.instances[playerNum] = nil
]=],
    },
    {
        id = "cargadores_de_la_mochila",
        count = 1,
        find = [=[
    if targetItem and not self.player:getInventory():containsID(targetItem:getID()) then
]=],
        repl = [=[
    if targetItem and not targetItem:isInPlayerInventory() then
]=],
    },
    {
        id = "panel_con_mando",
        group = "panel_por_jugador",
        count = 1,
        find = [=[
local KEYBIND_OPEN_LOADER_UI = "Gunworks_OpenLoaderUI"
]=],
        repl = [=[
LXGW.loaderPad(AmmoLoaderUI, isAcceptedItem)

local KEYBIND_OPEN_LOADER_UI = "Gunworks_OpenLoaderUI"
]=],
    },
    {
        id = "tecla_del_panel",
        count = 1,
        find = [=[
    local player = getSpecificPlayer(0)
]=],
        repl = [=[
    local player = LXGW.keyboardPlayer()
]=],
    },
})

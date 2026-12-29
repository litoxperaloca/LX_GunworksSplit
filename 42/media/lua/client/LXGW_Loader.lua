--[[
    LX_GunworksSplit - panel de carga de municion de Gunworks, uno por jugador y con mando.

    El original se abre solo con la tecla O, para el jugador 1, en el centro de la ventana, y el arma o
    el cargador hay que arrastrarlo con el mouse. Aca se elige con los botones.
      LB / RB              arma o cargador anterior / siguiente
      cruceta arriba/abajo tipo de municion
      cruceta izq./der.    una bala menos / mas
      X todo   A cargar   B cerrar
]]

require "LXGW_Core"

local accepts -- la regla del original: armas sin cargador y cargadores, encima del jugador

-- Lo que se puede cargar: primero lo que tiene en la mano, despues los cargadores de esa arma y el resto.
function LXGW.loaderItems(player)
    local found = {}
    if not accepts then return found end
    local all = player:getInventory():getAllEvalRecurse(accepts, ArrayList.new())
    local hand = player:getPrimaryHandItem()
    local magazine = hand and instanceof(hand, "HandWeapon") and hand:getMagazineType() or nil
    for rank = 1, 3 do
        for i = 0, all:size() - 1 do
            local item = all:get(i)
            local own = item == hand and 1 or (magazine and item:getFullType() == magazine and 2 or 3)
            if own == rank then found[#found + 1] = item end
        end
    end
    return found
end

local function selectAmmo(ui, row)
    local list = ui.ammoList
    if row < 1 or row > #list.items then return end
    list.selected = row
    list:ensureVisible(row)
    ui.selectedAmmoType = list.items[row].item.ammoTypeKey
    ui:updateMaxAmount()
    ui:onAmountButton(ui.btnMax) -- con mando se arranca con todo lo que entra; la cruceta baja de a una
end

local function put(ui, item)
    ui.dropPanel:onItemAdd({ item })
    local row = 1
    for i, listed in ipairs(ui.ammoList.items) do
        if listed.item.count > 0 then row = i; break end
    end
    selectAmmo(ui, row)
end

local function cycle(ui, step)
    local items = LXGW.loaderItems(ui.player)
    if #items == 0 then return end
    local current, at = ui.dropPanel:getItem(), 0
    for i, item in ipairs(items) do if item == current then at = i end end
    at = at + step
    if at < 1 then at = #items elseif at > #items then at = 1 end
    put(ui, items[at])
end

function LXGW.openLoader(player, item)
    AmmoLoaderUI.OpenPanel(player)
    local ui = AmmoLoaderUI.instances[player:getPlayerNum()]
    if ui and item then put(ui, item) end
end

-- La llama el archivo del original cuando ya definio el panel.
function LXGW.loaderPad(UI, isAccepted)
    accepts = isAccepted
    local gain = UI.onGainJoypadFocus

    function UI:onGainJoypadFocus(joypadData)
        gain(self, joypadData)
        self:setISButtonForX(self.btnMax)
        if not self.dropPanel:getItem() then cycle(self, 1) end
    end

    function UI:onJoypadDown(button, joypadData)
        if button == Joypad.LBumper then return cycle(self, -1) end
        if button == Joypad.RBumper then return cycle(self, 1) end
        ISPanelJoypad.onJoypadDown(self, button, joypadData)
    end

    -- El original atendia la cruceta en onJoypadDown, adonde el juego no la manda.
    function UI:onJoypadDirUp() selectAmmo(self, self.ammoList.selected - 1) end
    function UI:onJoypadDirDown() selectAmmo(self, self.ammoList.selected + 1) end
    function UI:onJoypadDirLeft() self:onAmountButton(self.btnMinus) end
    function UI:onJoypadDirRight() self:onAmountButton(self.btnPlus) end

    -- LB y RB a los costados del casillero del arma
    local render = UI.render
    function UI:render()
        render(self)
        if not self.joyfocus then return end
        local box, size = self.dropPanel.itemDropBox, 24
        local y = self.dropPanel:getY() + box:getY() + (box:getHeight() - size) / 2
        self:drawTextureScaledAspect(Joypad.Texture.LBumper, self.dropPanel:getX() + box:getX() - size - 6, y, size, size, 1, 1, 1, 1)
        self:drawTextureScaledAspect(Joypad.Texture.RBumper, self.dropPanel:getX() + box:getRight() + 6, y, size, size, 1, 1, 1, 1)
    end
end

-- Sin el arma en la mano no hay radial: desde el inventario se llega igual.
Events.OnFillInventoryObjectContextMenu.Add(function(playerNum, context, items)
    local player = getSpecificPlayer(playerNum)
    if not accepts or not player or player:getJoypadBind() == -1 then return end
    local item = items[1]
    if item and not instanceof(item, "InventoryItem") then item = item.items and item.items[1] end
    if item and accepts(item) then
        context:addOption(getText("UI_LXGW_loader"), player, LXGW.openLoader, item)
    end
end)

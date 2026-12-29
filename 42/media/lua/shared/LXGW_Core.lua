--[[
    LX_GunworksSplit - nucleo (global LXGW)

    Los archivos de este mod que viven en la MISMA ruta que uno de Gunworks (SWMG) leen el ORIGINAL
    instalado, le aplican reemplazos literales verificados y lo ejecutan en memoria (LXGW_Patch).
    Nada del autor se redistribuye ni se pisa en disco. Aca estan las ayudas de pantalla dividida y
    de mando que usan esos parches.
]]

LXGW = LXGW or {}

require("LXGW_Patch").install(LXGW, require("LXGW_Target"), "LoadPatched")

-- Los atajos de teclado son de quien no tiene mando. Si todos juegan con mando siguen siendo del jugador 1.
function LXGW.keyboardPlayer()
    for num = 0, 3 do
        local player = getSpecificPlayer(num)
        if player and player:getJoypadBind() == -1 then return player end
    end
    return getSpecificPlayer(0)
end

-- =====================================================================
-- Granadas y proyectiles: punto de caida con mando
-- =====================================================================

local MIN_LAUNCH = 3        -- casillas: que un toque de stick no tire la carga a los pies
local MIN_THROW = 2
local FULL_TILT = 0.95      -- muchos sticks no llegan a 1

-- AimingReticle (Java) no esta expuesto a Lua. Con LX_SplitAim el punto sale del juego mismo; sin el se
-- hace la misma cuenta con estas constantes, que la prueba compara con las del juego instalado.
LXGW.RETICLE = { AIMING_AXIS_MIN = 0.2, AIMING_AXIS_MAX = 0.99, AIMING_VALUE_MIN = 0.01, AIMING_VALUE_MAX = 0.98 }
local R = LXGW.RETICLE

local function reticleAxis(axis, zoom)
    local sign = axis < 0 and -1 or 1
    local t = math.max(0, math.min(1, (axis * sign - R.AIMING_AXIS_MIN) / (R.AIMING_AXIS_MAX - R.AIMING_AXIS_MIN)))
    local near = R.AIMING_VALUE_MIN / zoom
    return (near + (R.AIMING_VALUE_MAX - near) * (1 - (1 - t) * (1 - t))) * sign
end

local function stick(player)
    local pad = player:getJoypadBind()
    local ax, ay = getJoypadAimingAxisX(pad), getJoypadAimingAxisY(pad)
    if math.abs(ax) <= R.AIMING_AXIS_MIN and math.abs(ay) <= R.AIMING_AXIS_MIN then return nil end
    return ax, ay
end

-- NaN es distinto de si mismo
local function valid(x, y) return x == x and y == y end

-- Punto de la mitad de pantalla del jugador: el blanco fijado por LX_SplitAim o adonde lleva el stick.
local function lockPoint(num)
    if not lxsa_isLocked or not lxsa_isLocked(num) then return nil end
    local x, y = lxsa_getLockScreenX(num), lxsa_getLockScreenY(num)
    if valid(x, y) then return x, y end
end

local function stickPoint(player, num)
    local ax, ay = stick(player)
    if not ax then return nil end
    if lxsa_getStickScreenX then
        local x, y = lxsa_getStickScreenX(num), lxsa_getStickScreenY(num)
        if valid(x, y) then return x, y end
    end
    local zoom = getCore():getZoom(num)
    return getPlayerScreenWidth(num) / 2 * (1 + reticleAxis(ax, zoom)),
        (getPlayerScreenHeight(num) / 2 - player:getScreenChestHeight()) * (1 + reticleAxis(ay, zoom))
end

-- Casillas entre el jugador y ese punto, a la altura del pecho, que es donde lo mide el juego.
local function distanceTo(player, num, x, y)
    if not x then return nil end
    x, y = x + getPlayerScreenLeft(num), y + getPlayerScreenTop(num)
    local z = player:getAimOriginPosZ()
    local dx = screenToIsoX(num, x, y, z) - player:getX()
    local dy = screenToIsoY(num, x, y, z) - player:getY()
    return math.sqrt(dx * dx + dy * dy)
end

-- Cuanto se inclina el stick, de 0 a 1. nil si esta suelto.
local function tilt(player)
    local ax, ay = stick(player)
    if not ax then return nil end
    local amount = (math.sqrt(ax * ax + ay * ay) - R.AIMING_AXIS_MIN) / (FULL_TILT - R.AIMING_AXIS_MIN)
    return math.max(0, math.min(1, amount))
end

-- Alcance de una granada: cuanto mas se inclina el stick, mas lejos, hasta el alcance del arma. Con el stick
-- suelto, el alcance entero, que es la regla del juego base. Con un blanco fijado, la distancia al blanco.
local throwing = {}
local function throwReach(player, weapon, params)
    local num = player:getPlayerNum()
    local most = math.min(weapon:getMaxRange(), params.maxThrowDist or 20)
    local locked = distanceTo(player, num, lockPoint(num))
    if locked then return math.max(math.min(MIN_THROW, most), math.min(locked, most)) end
    local amount = tilt(player)
    if not amount or most <= MIN_THROW then return most end
    return MIN_THROW + (most - MIN_THROW) * amount
end

-- El brazo tarda en soltarla: vale el alcance que habia al apretar el gatillo, no el de cuando sale.
function LXGW.throwStarted(player, weapon, factory)
    if not player:isLocalPlayer() or player:getJoypadBind() == -1 then return end
    local params = factory.GetParams(weapon:getFullType())
    if params then
        throwing[player:getPlayerNum()] = { weapon = weapon, reach = throwReach(player, weapon, params), untilMs = getTimestampMs() + 3000 }
    end
end

local function currentReach(player, weapon, params)
    local started = throwing[player:getPlayerNum()]
    if started and started.weapon == weapon and getTimestampMs() < started.untilMs then return started.reach end
    return throwReach(player, weapon, params)
end

-- Punto de caida para quien juega con mando, o nil para usar el cursor del mouse. La direccion es la del
-- personaje, que mientras apunta sigue al stick. Los proyectiles de lanzagranadas van adonde queda la reticula.
function LXGW.padTarget(player, weapon, params, isAmmoLaunch)
    if player:getJoypadBind() == -1 then return nil end
    local num, reach = player:getPlayerNum(), nil
    if isAmmoLaunch then
        reach = math.min(weapon:getMaxRange(), params.maxThrowDist or 20)
        local x, y = lockPoint(num)
        if not x then x, y = stickPoint(player, num) end
        local aimed = distanceTo(player, num, x, y)
        if aimed then reach = math.max(MIN_LAUNCH, math.min(aimed, params.maxThrowDist or 20)) end
    else
        reach = currentReach(player, weapon, params)
        throwing[num] = nil
    end
    return player:getX() + player:getForwardDirectionX() * reach,
        player:getY() + player:getForwardDirectionY() * reach
end

-- Marca en el piso donde va a caer la granada mientras se apunta con mando: sin eso el alcance es a ciegas.
local landing = {}
local function hideLanding(num)
    if not landing[num] then return end
    landing[num].marker:remove()
    landing[num] = nil
end

function LXGW.showLanding(player, factory)
    if not player:isLocalPlayer() then return end
    local num, square = player:getPlayerNum(), nil
    local weapon = player:getPrimaryHandItem()
    if weapon and player:isAiming() and player:getJoypadBind() ~= -1 and not player:isDead() then
        local params = factory.GetParams(weapon:getFullType())
        if params then
            local reach = currentReach(player, weapon, params)
            square = getCell():getGridSquare(math.floor(player:getX() + player:getForwardDirectionX() * reach),
                math.floor(player:getY() + player:getForwardDirectionY() * reach), math.floor(player:getZ()))
        end
    end
    if not square then return hideLanding(num) end
    local shown = landing[num]
    if not shown then
        landing[num] = { square = square, marker = getWorldMarkers():addGridSquareMarker(square, 0.95, 0.75, 0.2, true, 1) }
    elseif shown.square ~= square then
        shown.square = square
        shown.marker:setPos(square:getX(), square:getY(), square:getZ())
    end
end

Events.OnPlayerDeath.Add(function(player)
    if player:isLocalPlayer() then
        hideLanding(player:getPlayerNum())
        throwing[player:getPlayerNum()] = nil
    end
end)

-- =====================================================================
-- Submenus del radial con mando
-- =====================================================================

-- Igual que los submenus de gestos del juego: el submenu toma el foco y se elige apretando
-- y soltando RB otra vez; B lo cierra.
function LXGW.focusRadial(playerNum, menu)
    if not JoypadState.players[playerNum + 1] then return end
    menu:setHideWhenButtonReleased(Joypad.RBumper)
    setJoypadFocus(playerNum, menu)
    local player = getSpecificPlayer(playerNum)
    if player then player:setJoypadIgnoreAimUntilCentered(true) end
end

-- =====================================================================
-- Bipode con mando
-- =====================================================================

-- Para apoyarlo hay que estar apuntando, y el radial solo se abre sin apuntar: el pedido queda anotado unos
-- segundos y se cumple apenas el jugador apunta hacia algo donde se pueda apoyar.
LXGW.BIPOD_WAIT_MS = 8000
local bipods = {}

function LXGW.requestBipod(player)
    bipods[player:getPlayerNum()] = getTimestampMs() + LXGW.BIPOD_WAIT_MS
    player:Say(getText("UI_LXGW_bipod_aim"), 0.55, 0.55, 0.55, UIFont.Dialogue, 0, "default")
end

function LXGW.bipodRequested(player)
    local untilMs = bipods[player:getPlayerNum()]
    return untilMs ~= nil and getTimestampMs() < untilMs
end

function LXGW.bipodPlaced(player) bipods[player:getPlayerNum()] = nil end

-- =====================================================================
-- Lo que con teclado son atajos, en el radial del arma
-- =====================================================================

-- T (modo de fuego) y U (lanzagranadas) ya estan en el radial de Gunworks. Faltaban G, Y y O.
-- Stance: WeaponSystems/BipodSystem del cliente. Parts: WeaponSystems/Utils/BipodSystem.
function LXGW.radialSlices(frm, Stance, Parts)
    local player = frm.character
    if player:getJoypadBind() == -1 then return end
    local weapon = player:getPrimaryHandItem()
    if not weapon or not instanceof(weapon, "HandWeapon") or not weapon:isRanged() then return end
    local menu = getPlayerRadialMenu(frm.playerNum)
    if Parts.IsRegisterBipodDeployed(weapon) then
        local manual = Stance.GetMode(player) == Stance.Mode.Toggle
        if manual then
            menu:addSlice(getText("UI_LXGW_bipod_place"), getTexture("media/ui/GunworksRadial_DeployBipod.png"), LXGW.requestBipod, player)
        end
        menu:addSlice(getText(manual and "UI_LXGW_bipod_to_auto" or "UI_LXGW_bipod_to_manual"),
            getTexture("media/ui/GunworksRadial_UnfoldBipod.png"), Stance.SwitchMode, player)
    end
    if LXGW.openLoader and #LXGW.loaderItems(player) > 0 then
        menu:addSlice(getText("UI_LXGW_loader"), getTexture("media/ui/GunworksRadial_SelectAmmunition.png"), LXGW.openLoader, player)
    end
end

-- =====================================================================
-- Pose de agarre por jugador
-- =====================================================================

-- En un jugador y en pantalla dividida getOnlineID() vale 1 para todos. Los locales van por
-- numero de jugador (en negativo, para no chocar con los ids de red). Guardar tambien el
-- personaje hace que uno nuevo, tras morir, reciba la pose aunque use la misma arma.
local lastGrip = {}
function LXGW.gripChanged(player, desired)
    local key = player:isLocalPlayer() and (-1 - player:getPlayerNum()) or player:getOnlineID()
    local last = lastGrip[key]
    if not last then
        last = {}
        lastGrip[key] = last
    end
    if last.player == player and last.grip == desired then return false end
    last.player, last.grip = player, desired
    return true
end

-- =====================================================================
-- Armas animadas: refresco por disparo
-- =====================================================================

-- El original saca y vuelve a poner el arma en la mano para que se vea la pieza movida, y cada
-- equipada relanza OnEquipPrimary/Secondary. Alcanza con pedir el modelo de las manos de nuevo.
-- Si ya cambio de arma no se toca nada: el original se la volvia a poner en la mano.
-- Devuelve false en red, donde el reequipado tambien sincroniza.
function LXGW.lightRefresh(player, weapon)
    if isClient() or isServer() then return false end
    if player:getPrimaryHandItem() == weapon then player:resetEquippedHandsModels() end
    return true
end

-- Las piezas que dependen de la municion (cinta de la M60) solo se crean si faltan.
function LXGW.needsPart(weapon, stage)
    local part = weapon:getWeaponPart(stage.slot)
    return part == nil or part:getFullType() ~= stage.part
end

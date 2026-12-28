--[[
    LX_GunworksSplit - nucleo (global LXGW)

    1) Cargador de parches: cada archivo de este mod que vive en la MISMA ruta que uno
       de Gunworks (SWMG) lee el ORIGINAL instalado, aplica reemplazos literales
       verificados y ejecuta el resultado en memoria. Nada del autor se redistribuye ni
       se pisa en disco. Si el original cambia y un parche no encaja, ese parche se omite,
       se avisa en console.txt y el resto sigue andando. Si no esta activo, no hace nada.
    2) Ayudas de pantalla dividida que usan esos parches.
]]

LXGW = LXGW or {}
LXGW.TARGET_MOD = "SWMG"
LXGW.VERSION = "1.0.0"
LXGW.report = LXGW.report or {}

local function log(text)
    print("[LXGW] " .. tostring(text))
end
LXGW.log = log

-- =====================================================================
-- Cargador de parches de texto
-- =====================================================================

-- El original instalado pero apagado tambien se puede leer: hay que mirar la lista de activos.
function LXGW.isTargetActive()
    local mods = getActivatedMods()
    return mods ~= nil and (mods:contains(LXGW.TARGET_MOD) or mods:contains("\\" .. LXGW.TARGET_MOD))
end

local function readModFile(modId, rel)
    local ok, reader = pcall(getModFileReader, modId, rel, false)
    if not ok or not reader then return nil end
    local lines = {}
    local line = reader:readLine()
    while line ~= nil do
        lines[#lines + 1] = line
        line = reader:readLine()
    end
    reader:close()
    return table.concat(lines, "\n") .. "\n"
end

local function escapePattern(s)
    return (string.gsub(s, "[%^%$%(%)%%%.%[%]%*%+%-%?]", function(c) return "%" .. c end))
end

-- Reemplazo literal (sin patrones). Devuelve texto nuevo y cantidad de reemplazos.
local function plainReplace(src, find, repl)
    local pat = escapePattern(find)
    local parts, pos, count = {}, 1, 0
    while true do
        local s, e = string.find(src, pat, pos)
        if not s then break end
        parts[#parts + 1] = string.sub(src, pos, s - 1)
        parts[#parts + 1] = repl
        pos = e + 1
        count = count + 1
    end
    parts[#parts + 1] = string.sub(src, pos)
    return table.concat(parts), count
end

-- Los parches con el mismo `group` dependen entre si: entran todos o ninguno.
local function applyPatches(src, patches)
    local text, applied, skipped, done = src, {}, {}, {}
    for index, p in ipairs(patches) do
        if not done[index] then
            local batch = { index }
            if p.group then
                for other = index + 1, #patches do
                    if patches[other].group == p.group then batch[#batch + 1] = other end
                end
            end
            local trial, problem = text, nil
            for _, i in ipairs(batch) do
                local q = patches[i]
                local changed, n = plainReplace(trial, q.find, q.repl)
                if n ~= (q.count or 1) then
                    problem = q.id .. " (encontrado " .. n .. ", esperado " .. (q.count or 1) .. ")"
                    break
                end
                trial = changed
            end
            for _, i in ipairs(batch) do
                done[i] = true
                if problem == nil then applied[#applied + 1] = patches[i].id end
            end
            if problem == nil then
                text = trial
            else
                skipped[#skipped + 1] = (p.group and ("grupo " .. p.group .. ": ") or "") .. problem
            end
        end
    end
    return text, applied, skipped
end
LXGW._applyPatches = applyPatches -- expuesto para las pruebas

-- rel: ruta dentro del original. Devuelve lo mismo que el original (sus modulos usan require).
function LXGW.LoadPatched(rel, patches)
    if not LXGW.isTargetActive() then return nil end
    local src = readModFile(LXGW.TARGET_MOD, rel)
    if not src then
        log("ERROR: no pude leer " .. rel .. " de " .. LXGW.TARGET_MOD .. " (archivo NO cargado)")
        return nil
    end
    local patched, applied, skipped = applyPatches(src, patches)
    local chunk, err = loadstring(patched, "@" .. LXGW.TARGET_MOD .. "/" .. rel)
    if not chunk then
        log("ERROR compilando " .. rel .. " parcheado: " .. tostring(err) .. " -> uso el ORIGINAL sin parches")
        applied = {}
        chunk, err = loadstring(src, "@" .. LXGW.TARGET_MOD .. "/" .. rel)
        if not chunk then
            log("ERROR compilando el original " .. rel .. ": " .. tostring(err))
            return nil
        end
    end
    LXGW.report[rel] = { applied = applied, skipped = skipped, total = #patches }
    log(rel .. ": " .. #applied .. "/" .. #patches .. " parches OK"
        .. (#skipped > 0 and (", OMITIDOS: " .. table.concat(skipped, "; ")) or ""))
    if LXGW.DRY_RUN then return nil end -- solo lo usan las pruebas offline
    return chunk()
end

-- =====================================================================
-- Granadas y proyectiles: punto de caida con mando
-- =====================================================================

local MIN_LAUNCH = 3        -- casillas: que un toque de stick no tire la carga a los pies
local CHEST_HEIGHT = 0.4    -- altura del punto que marca el fijado de LX_SplitAim

-- Misma cuenta que AimingReticle (Java, no expuesto a Lua): zona muerta y curva del stick.
local function reticleAxis(axis, zoom)
    local sign = axis < 0 and -1 or 1
    local t = math.max(0, math.min(1, (axis * sign - 0.2) / 0.79))
    local near = 0.01 / zoom
    return (near + (0.98 - near) * (1 - (1 - t) * (1 - t))) * sign
end

-- Distancia hasta donde el stick lleva la reticula en la pantalla de ese jugador.
local function reticleDistance(player, num)
    local x, y, z = nil, nil, player:getZ()
    if lxsa_isLocked and lxsa_isLocked(num) then
        local sx, sy = lxsa_getLockScreenX(num), lxsa_getLockScreenY(num)
        if sx == sx and sy == sy then x, y, z = sx, sy, z + CHEST_HEIGHT end -- descarta NaN
    end
    if not x then
        local pad = player:getJoypadBind()
        local ax, ay = getJoypadAimingAxisX(pad), getJoypadAimingAxisY(pad)
        if math.abs(ax) <= 0.2 and math.abs(ay) <= 0.2 then return nil end
        local zoom = getCore():getZoom(num)
        x = getPlayerScreenWidth(num) / 2 * (1 + reticleAxis(ax, zoom))
        y = getPlayerScreenHeight(num) / 2 * (1 + reticleAxis(ay, zoom))
    end
    x, y = x + getPlayerScreenLeft(num), y + getPlayerScreenTop(num)
    local dx = screenToIsoX(num, x, y, z) - player:getX()
    local dy = screenToIsoY(num, x, y, z) - player:getY()
    return math.sqrt(dx * dx + dy * dy)
end

-- Devuelve x, y de caida, o nil si ese jugador usa teclado y mouse (vale la cuenta original).
-- Direccion: hacia donde mira el personaje; al apuntar, el juego la iguala a la reticula.
-- Distancia: a mano, el alcance del arma (regla del juego con mando, IsoGameCharacter.Throw);
-- con lanzagranadas, la de la reticula, o el alcance si el stick esta suelto.
function LXGW.padTarget(player, weapon, params, isAmmoLaunch)
    if player:getJoypadBind() == -1 then return nil end
    local reach = math.min(weapon:getMaxRange(), params.maxThrowDist or 20)
    if isAmmoLaunch then
        local aimed = reticleDistance(player, player:getPlayerNum())
        if aimed then reach = math.max(MIN_LAUNCH, math.min(aimed, params.maxThrowDist or 20)) end
    end
    return player:getX() + player:getForwardDirectionX() * reach,
        player:getY() + player:getForwardDirectionY() * reach
end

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

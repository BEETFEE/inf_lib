-- lib.getVehicleProperties(vehicle) -> table (safe to save as JSON)
-- lib.setVehicleProperties(vehicle, props, fixVehicle)
-- Key names match ox_lib, so properties already saved by ox_lib-based servers still load.
if IsDuplicityVersion() then
    local function no() error('vehicle properties are client only', 2) end
    return { getVehicleProperties = no, setVehicleProperties = no }
end

local V = {}

local mods = {
    modSpoilers = 0, modFrontBumper = 1, modRearBumper = 2, modSideSkirt = 3, modExhaust = 4, modFrame = 5,
    modGrille = 6, modHood = 7, modFender = 8, modRightFender = 9, modRoof = 10, modEngine = 11, modBrakes = 12,
    modTransmission = 13, modHorns = 14, modSuspension = 15, modArmor = 16,
    modFrontWheels = 23, modBackWheels = 24, modPlateHolder = 25, modVanityPlate = 26, modTrimA = 27,
    modOrnaments = 28, modDashboard = 29, modDial = 30, modDoorSpeaker = 31, modSeats = 32, modSteeringWheel = 33,
    modShifterLeavers = 34, modAPlate = 35, modSpeakers = 36, modTrunk = 37, modHydrolic = 38, modEngineBlock = 39,
    modAirFilter = 40, modStruts = 41, modArchCover = 42, modAerials = 43, modTrimB = 44, modTank = 45,
    modWindows = 46, modDoorR = 47, modLivery = 48,
}

local toggles = { modNitrous = 17, modTurbo = 18, modSubwoofer = 19, modSmokeEnabled = 20, modHydraulics = 21, modXenon = 22 }

local function round2(n) return math.floor(n * 100 + 0.5) / 100 end

function V.getVehicleProperties(vehicle)
    if not DoesEntityExist(vehicle) then return end

    local paintType1, colorPrimary, pearlescentColor = GetVehicleModColor_1(vehicle)
    local paintType2, colorSecondary = GetVehicleModColor_2(vehicle)
    local _, wheelColor = GetVehicleExtraColours(vehicle)

    if GetIsVehiclePrimaryColourCustom(vehicle) then
        local r, g, b = GetVehicleCustomPrimaryColour(vehicle)
        colorPrimary = { r, g, b }
    end
    if GetIsVehicleSecondaryColourCustom(vehicle) then
        local r, g, b = GetVehicleCustomSecondaryColour(vehicle)
        colorSecondary = { r, g, b }
    end

    local props = {
        model = GetEntityModel(vehicle),
        plate = (GetVehicleNumberPlateText(vehicle) or ''):match('^%s*(.-)%s*$'),
        plateIndex = GetVehicleNumberPlateTextIndex(vehicle),
        bodyHealth = round2(GetVehicleBodyHealth(vehicle)),
        engineHealth = round2(GetVehicleEngineHealth(vehicle)),
        tankHealth = round2(GetVehiclePetrolTankHealth(vehicle)),
        fuelLevel = round2(GetVehicleFuelLevel(vehicle)),
        oilLevel = round2(GetVehicleOilLevel(vehicle)),
        dirtLevel = round2(GetVehicleDirtLevel(vehicle)),
        paintType1 = paintType1,
        paintType2 = paintType2,
        color1 = colorPrimary,
        color2 = colorSecondary,
        pearlescentColor = pearlescentColor,
        wheelColor = wheelColor,
        interiorColor = GetVehicleInteriorColor(vehicle),
        dashboardColor = GetVehicleDashboardColor(vehicle),
        wheels = GetVehicleWheelType(vehicle),
        windowTint = GetVehicleWindowTint(vehicle),
        xenonColor = GetVehicleXenonLightsColor(vehicle),
        livery = GetVehicleLivery(vehicle),
        bulletProofTyres = not GetVehicleTyresCanBurst(vehicle),
        modCustomTiresF = GetVehicleModVariation(vehicle, 23),
        modCustomTiresR = GetVehicleModVariation(vehicle, 24),
        neonEnabled = {
            IsVehicleNeonLightEnabled(vehicle, 0), IsVehicleNeonLightEnabled(vehicle, 1),
            IsVehicleNeonLightEnabled(vehicle, 2), IsVehicleNeonLightEnabled(vehicle, 3),
        },
        extras = {}, tyres = {}, windows = {}, doors = {},
    }

    local nr, ng, nb = GetVehicleNeonLightsColour(vehicle)
    props.neonColor = { nr, ng, nb }
    local sr, sg, sb = GetVehicleTyreSmokeColor(vehicle)
    props.tyreSmokeColor = { sr, sg, sb }

    for i = 1, 13 do
        if DoesExtraExist(vehicle, i) then props.extras[tostring(i)] = IsVehicleExtraTurnedOn(vehicle, i) and 0 or 1 end
    end
    for i = 0, 7 do
        if IsVehicleTyreBurst(vehicle, i, false) then props.tyres[tostring(i)] = IsVehicleTyreBurst(vehicle, i, true) and 2 or 1 end
        if not IsVehicleWindowIntact(vehicle, i) then props.windows[tostring(i)] = true end
    end
    for i = 0, 5 do
        if IsVehicleDoorDamaged(vehicle, i) then props.doors[tostring(i)] = true end
    end

    SetVehicleModKit(vehicle, 0)
    for key, index in pairs(mods) do props[key] = GetVehicleMod(vehicle, index) end
    for key, index in pairs(toggles) do props[key] = IsToggleModOn(vehicle, index) end

    return props
end

function V.setVehicleProperties(vehicle, props, fixVehicle)
    if not DoesEntityExist(vehicle) then error('setVehicleProperties: vehicle does not exist', 2) end
    if type(props) ~= 'table' then return false end

    SetVehicleModKit(vehicle, 0)
    if fixVehicle then
        SetVehicleFixed(vehicle)
        SetVehicleDeformationFixed(vehicle)
    end

    -- colours
    local colorPrimary, colorSecondary = GetVehicleColours(vehicle)
    local pearlescentColor, wheelColor = GetVehicleExtraColours(vehicle)

    if props.color1 ~= nil then
        if type(props.color1) == 'number' then
            ClearVehicleCustomPrimaryColour(vehicle)
            colorPrimary = props.color1
        else
            SetVehicleCustomPrimaryColour(vehicle, props.color1[1], props.color1[2], props.color1[3])
        end
    end
    if props.color2 ~= nil then
        if type(props.color2) == 'number' then
            ClearVehicleCustomSecondaryColour(vehicle)
            colorSecondary = props.color2
        else
            SetVehicleCustomSecondaryColour(vehicle, props.color2[1], props.color2[2], props.color2[3])
        end
    end
    if props.pearlescentColor ~= nil then pearlescentColor = props.pearlescentColor end
    if props.wheelColor ~= nil then wheelColor = props.wheelColor end

    SetVehicleColours(vehicle, colorPrimary, colorSecondary)
    SetVehicleExtraColours(vehicle, pearlescentColor, wheelColor)
    if props.paintType1 then SetVehicleModColor_1(vehicle, props.paintType1, colorPrimary, pearlescentColor) end
    if props.paintType2 then SetVehicleModColor_2(vehicle, props.paintType2, colorSecondary) end

    if props.interiorColor then SetVehicleInteriorColor(vehicle, props.interiorColor) end
    if props.dashboardColor then SetVehicleDashboardColor(vehicle, props.dashboardColor) end

    -- identity and condition
    if props.plate then SetVehicleNumberPlateText(vehicle, props.plate) end
    if props.plateIndex then SetVehicleNumberPlateTextIndex(vehicle, props.plateIndex) end
    if props.bodyHealth then SetVehicleBodyHealth(vehicle, props.bodyHealth + 0.0) end
    if props.engineHealth then SetVehicleEngineHealth(vehicle, props.engineHealth + 0.0) end
    if props.tankHealth then SetVehiclePetrolTankHealth(vehicle, props.tankHealth + 0.0) end
    if props.fuelLevel then SetVehicleFuelLevel(vehicle, props.fuelLevel + 0.0) end
    if props.oilLevel then SetVehicleOilLevel(vehicle, props.oilLevel + 0.0) end
    if props.dirtLevel then SetVehicleDirtLevel(vehicle, props.dirtLevel + 0.0) end

    -- extras (1 = off)
    if props.extras then
        for id, off in pairs(props.extras) do SetVehicleExtra(vehicle, tonumber(id), off == 1) end
    end

    -- visual
    if props.windowTint then SetVehicleWindowTint(vehicle, props.windowTint) end
    if props.neonEnabled then
        for i = 1, 4 do SetVehicleNeonLightEnabled(vehicle, i - 1, props.neonEnabled[i] and true or false) end
    end
    if props.neonColor then SetVehicleNeonLightsColour(vehicle, props.neonColor[1], props.neonColor[2], props.neonColor[3]) end
    if props.tyreSmokeColor then SetVehicleTyreSmokeColor(vehicle, props.tyreSmokeColor[1], props.tyreSmokeColor[2], props.tyreSmokeColor[3]) end
    if props.xenonColor then SetVehicleXenonLightsColor(vehicle, props.xenonColor) end
    if props.livery then SetVehicleLivery(vehicle, props.livery) end

    -- wheels must be set before wheel mods
    if props.wheels then SetVehicleWheelType(vehicle, props.wheels) end

    for key, index in pairs(mods) do
        local value = props[key]
        if value ~= nil then
            if index == 23 then SetVehicleMod(vehicle, index, value, props.modCustomTiresF and true or false)
            elseif index == 24 then SetVehicleMod(vehicle, index, value, props.modCustomTiresR and true or false)
            else SetVehicleMod(vehicle, index, value, false) end
        end
    end
    for key, index in pairs(toggles) do
        if props[key] ~= nil then ToggleVehicleMod(vehicle, index, props[key] and true or false) end
    end

    if props.bulletProofTyres ~= nil then SetVehicleTyresCanBurst(vehicle, not props.bulletProofTyres) end

    -- damage
    if props.tyres then
        for i, state in pairs(props.tyres) do SetVehicleTyreBurst(vehicle, tonumber(i), state == 2, 1000.0) end
    end
    if props.windows then
        for i in pairs(props.windows) do SmashVehicleWindow(vehicle, tonumber(i)) end
    end
    if props.doors then
        for i in pairs(props.doors) do SetVehicleDoorBroken(vehicle, tonumber(i), true) end
    end

    return true
end

return V

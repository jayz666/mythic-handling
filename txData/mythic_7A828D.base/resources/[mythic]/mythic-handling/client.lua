local DEBUG = true

local function DebugPrint(msg)
    if DEBUG then
        print(msg)
    end
end

local HandlingConfig = {

    -- 🚗 SMALL CARS
    -- Slow acceleration, lower top speed
    [0] = { -- Compacts
        fBrakeForce = 1.0,                 -- how strong the brakes are
        fTractionCurveMax = 2.5,           -- grip on the road
        fInitialDriveForce = 0.30,         -- how fast it takes off
        fInitialDriveMaxFlatVel = 120.0,   -- max speed
    },

    -- 🚘 NORMAL CARS
    -- Balanced everyday vehicles
    [1] = { -- Sedans
        fBrakeForce = 1.2,
        fTractionCurveMax = 2.6,
        fInitialDriveForce = 0.32,
        fInitialDriveMaxFlatVel = 125.0,
    },

    -- 🚙 BIG / HEAVY CARS
    -- Slower, heavier feeling
    [2] = { -- SUVs
        fBrakeForce = 1.1,
        fTractionCurveMax = 2.4,
        fInitialDriveForce = 0.28,
        fInitialDriveMaxFlatVel = 120.0,
    },

    -- 🏎️ FAST CIV CARS
    -- Quick but still balanced
    [6] = { -- Sports
        fBrakeForce = 1.25,
        fTractionCurveMax = 2.7,
        fInitialDriveForce = 0.35,
        fInitialDriveMaxFlatVel = 135.0,
    },

    -- 🚓 POLICE VEHICLES
    -- Faster take-off + higher top speed so PD can catch criminals
    [18] = { -- Emergency / Police
    fBrakeForce = 1.30,
    fTractionCurveMax = 2.8,
    fInitialDriveForce = 0.40,
    fDriveInertia = 1.20,
    fInitialDriveMaxFlatVel = 150.0,
},


    [8] = { -- Motorcycles (realistic)
    fBrakeForce = 1.05,
    fTractionCurveMax = 2.2,
    fInitialDriveForce = 0.27,
    fDriveInertia = 1.10,
    fInitialDriveMaxFlatVel = 145.0,
},

}

local ModelHandlingOverrides = {
    -- 🏍️ SPORT BIKES - Fast, aggressive, high top speed
    [GetHashKey('bati')] = {
        fInitialDriveForce = 2.80,           -- quicker take-off than default
        fDriveInertia = 3.40,                -- pulls harder at speed
        fInitialDriveMaxFlatVel = 320.0,     -- higher top speed
        fTractionCurveMax = 2.4,             -- better grip for corners
    },
    
    [GetHashKey('akuma')] = {
        fInitialDriveForce = 2.85,
        fDriveInertia = 3.50,
        fInitialDriveMaxFlatVel = 325.0,
        fTractionCurveMax = 2.5,
    },
    
    -- 🏍️ CRUISERS - Heavy, slower acceleration, lower top speed
    [GetHashKey('bagger')] = {
        fInitialDriveForce = 2.00,           -- slower take-off
        fDriveInertia = 2.50,                -- less aggressive pull
        fInitialDriveMaxFlatVel = 260.0,     -- lower top speed
        fTractionCurveMax = 2.0,             -- heavier, less nimble
    },
    
    [GetHashKey('sovereign')] = {
        fInitialDriveForce = 1.90,
        fDriveInertia = 2.40,
        fInitialDriveMaxFlatVel = 250.0,
        fTractionCurveMax = 1.95,
    },
    
    -- 🏍️ DIRT BIKES - Quick acceleration, lower top speed, less grip on roads
    [GetHashKey('sanchez')] = {
        fInitialDriveForce = 2.60,           -- good acceleration
        fDriveInertia = 2.80,                -- moderate pull
        fInitialDriveMaxFlatVel = 240.0,     -- not built for highways
        fTractionCurveMax = 1.85,            -- designed for dirt, slips on pavement
    },
    
    [GetHashKey('enduro')] = {
        fInitialDriveForce = 2.55,
        fDriveInertia = 2.75,
        fInitialDriveMaxFlatVel = 235.0,
        fTractionCurveMax = 1.80,
    },
}

local handledVehicles = {}
local originalHandling = {}
local lastVehicle = nil

CreateThread(function()
    DebugPrint('[mythic-handling] Client loaded')
    
    while true do
        Wait(500)
        
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle ~= 0 and vehicle ~= lastVehicle then
            local class = GetVehicleClass(vehicle)
            local modelHash = GetEntityModel(vehicle)
            local model = GetDisplayNameFromVehicleModel(modelHash)
            
            if HandlingConfig[class] then
                DebugPrint(string.format('[mythic-handling] Handling config found for class %s', class))
                
                local netId = NetworkGetNetworkIdFromEntity(vehicle)
                
                if handledVehicles[netId] then
                    DebugPrint('[mythic-handling] Handling already applied, skipping')
                else
                    -- Cache original handling values
                    originalHandling[netId] = {
                        fBrakeForce = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fBrakeForce'),
                        fTractionCurveMax = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fTractionCurveMax'),
                        fInitialDriveForce = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveForce'),
                        fInitialDriveMaxFlatVel = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveMaxFlatVel'),
                        fDriveInertia = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fDriveInertia'),
                    }
                    DebugPrint('[mythic-handling] Cached original handling values')
                    DebugPrint(string.format('[mythic-handling] Cached fInitialDriveMaxFlatVel = %s', originalHandling[netId].fInitialDriveMaxFlatVel))
                    
                    local config = HandlingConfig[class]
                    SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fBrakeForce', config.fBrakeForce)
                    DebugPrint(string.format('[mythic-handling] Applied fBrakeForce = %s', config.fBrakeForce))
                    SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fTractionCurveMax', config.fTractionCurveMax)
                    DebugPrint(string.format('[mythic-handling] Applied fTractionCurveMax = %s', config.fTractionCurveMax))
                    SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveForce', config.fInitialDriveForce)
                    DebugPrint(string.format('[mythic-handling] Applied fInitialDriveForce = %s', config.fInitialDriveForce))
                    
                    if config.fInitialDriveMaxFlatVel then
                        SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveMaxFlatVel', config.fInitialDriveMaxFlatVel)
                        DebugPrint(string.format('[mythic-handling] Applied fInitialDriveMaxFlatVel = %s', config.fInitialDriveMaxFlatVel))
                    end
                    
                    if config.fDriveInertia then
                        SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fDriveInertia', config.fDriveInertia)
                        DebugPrint(string.format('[mythic-handling] Applied fDriveInertia = %s', config.fDriveInertia))
                    end
                    
                    -- Apply model-specific overrides if they exist
                    local modelOverride = ModelHandlingOverrides[modelHash]
                    if modelOverride then
                        DebugPrint(string.format('[mythic-handling] Model override found for hash %s', modelHash))
                        
                        if modelOverride.fBrakeForce then
                            SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fBrakeForce', modelOverride.fBrakeForce)
                            DebugPrint(string.format('[mythic-handling] Model override fBrakeForce = %s', modelOverride.fBrakeForce))
                        end
                        
                        if modelOverride.fTractionCurveMax then
                            SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fTractionCurveMax', modelOverride.fTractionCurveMax)
                            DebugPrint(string.format('[mythic-handling] Model override fTractionCurveMax = %s', modelOverride.fTractionCurveMax))
                        end
                        
                        if modelOverride.fInitialDriveForce then
                            SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveForce', modelOverride.fInitialDriveForce)
                            DebugPrint(string.format('[mythic-handling] Model override fInitialDriveForce = %s', modelOverride.fInitialDriveForce))
                        end
                        
                        if modelOverride.fInitialDriveMaxFlatVel then
                            SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveMaxFlatVel', modelOverride.fInitialDriveMaxFlatVel)
                            DebugPrint(string.format('[mythic-handling] Model override fInitialDriveMaxFlatVel = %s', modelOverride.fInitialDriveMaxFlatVel))
                        end
                        
                        if modelOverride.fDriveInertia then
                            SetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fDriveInertia', modelOverride.fDriveInertia)
                            DebugPrint(string.format('[mythic-handling] Model override fDriveInertia = %s', modelOverride.fDriveInertia))
                        end
                    end
                    
                    -- Apply global failsafe speed cap
                    -- Exclude helicopters (15) and boats (14)
                    if class ~= 14 and class ~= 15 then
                        local maxSpeed = 155.0  -- Default for cars
                        if class == 8 then
                            maxSpeed = 150.0  -- Motorcycles
                        end
                        SetVehicleMaxSpeed(vehicle, maxSpeed)
                        DebugPrint(string.format('[mythic-handling] Applied global speed cap: %s', maxSpeed))
                    end
                    
                    handledVehicles[netId] = true
                end
            else
                DebugPrint(string.format('[mythic-handling] No handling config for class %s', class))
            end
            
            lastVehicle = vehicle
        elseif vehicle == 0 and lastVehicle ~= nil then
            DebugPrint('[mythic-handling] Player exited vehicle')
            
            local netId = NetworkGetNetworkIdFromEntity(lastVehicle)
            
            -- Restore original handling values if they exist
            if originalHandling[netId] then
                if DoesEntityExist(lastVehicle) then
                    SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fBrakeForce', originalHandling[netId].fBrakeForce)
                    SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fTractionCurveMax', originalHandling[netId].fTractionCurveMax)
                    SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fInitialDriveForce', originalHandling[netId].fInitialDriveForce)
                    SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fInitialDriveMaxFlatVel', originalHandling[netId].fInitialDriveMaxFlatVel)
                    SetVehicleHandlingFloat(lastVehicle, 'CHandlingData', 'fDriveInertia', originalHandling[netId].fDriveInertia)
                    DebugPrint('[mythic-handling] Restored original handling values')
                else
                    DebugPrint('[mythic-handling] Vehicle no longer exists, skipping restore')
                end
                originalHandling[netId] = nil
            end
            
            handledVehicles[netId] = nil
            DebugPrint('[mythic-handling] Cleared handled vehicle state')
            
            lastVehicle = nil
        end
    end
end)

-- Test command to verify handling is working
RegisterCommand('testhandling', function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        print('[TEST] You are not in a vehicle')
        return
    end
    
    local class = GetVehicleClass(vehicle)
    local model = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    
    print('========== HANDLING TEST ==========')
    print(string.format('Vehicle: %s | Class: %s', model, class))
    print(string.format('NetID: %s', netId))
    
    if handledVehicles[netId] then
        print('✅ Custom handling APPLIED')
    else
        print('❌ Custom handling NOT applied')
    end
    
    if HandlingConfig[class] then
        print(string.format('✅ Config exists for class %s', class))
    else
        print(string.format('❌ No config for class %s', class))
    end
    
    -- Show current values
    local brake = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fBrakeForce')
    local traction = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fTractionCurveMax')
    local drive = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveForce')
    local maxvel = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveMaxFlatVel')
    local inertia = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fDriveInertia')
    
    print('--- Current Values ---')
    print(string.format('fBrakeForce: %.2f', brake))
    print(string.format('fTractionCurveMax: %.2f', traction))
    print(string.format('fInitialDriveForce: %.2f', drive))
    print(string.format('fInitialDriveMaxFlatVel: %.2f', maxvel))
    print(string.format('fDriveInertia: %.2f', inertia))
    print('===================================')
end, false)

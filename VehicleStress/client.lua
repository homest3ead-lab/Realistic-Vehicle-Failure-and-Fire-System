local lastVehicle = nil
local isStalled = false

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped then
            sleep = 250
            local engineHealth = GetVehicleEngineHealth(vehicle)
            
            -- Stage 1: Engine Smoking (Health < 600)
            if engineHealth < 600.0 and engineHealth > 350.0 then
                if math.random(1, 100) > 95 then
                    SetVehicleEngineOn(vehicle, false, true, true)
                    TriggerEvent('chat:addMessage', {args = {"^1Vehicle", "Your engine is sputtering..."}})
                end

            -- Stage 2: Heavy Damage / Fire Risk (Health < 350)
            elseif engineHealth <= 350.0 and engineHealth > 100.0 then
                SetVehicleHandbrake(vehicle, true)
                SetVehicleEngineOn(vehicle, false, true, true)
                
                -- Chance to burst into flames if driven too hard
                if GetEntitySpeed(vehicle) > 10.0 then
                    StartVehicleFire(vehicle)
                end

            -- Stage 3: Total Failure (Health < 100)
            elseif engineHealth <= 100.0 then
                SetVehicleUndriveable(vehicle, true)
            end
        else
            sleep = 1000
        end
        Citizen.Wait(sleep)
    end
end)

-- Function to start a realistic engine fire
function StartVehicleFire(veh)
    local core = GetEntityCoords(veh)
    if not IsEntityOnFire(veh) then
        StartEntityFire(veh)
        -- Log it to your SimpleLogs script!
        TriggerServerEvent('SimpleLogs:sendLog', "Vehicle Fire", "A vehicle has caught fire due to engine damage.", 16711680)
    end
end
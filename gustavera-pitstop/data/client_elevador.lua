local uiOpen = false


-- =========================================
-- Fecha UI ao spawn
-- =========================================
AddEventHandler("playerSpawned", function()
    SetNuiFocus(false, false)
    SendNUIMessage({action = "close"})
    uiOpen = false
end)
-- =========================================
-- Função de animação de apertar botão
-- =========================================
local function PlayCommonElevatorButtonAnimation()
    local ped = PlayerPedId()
    local dict = "anim@mp_player_intmenu@key_fob@"
    local name = "fob_click"
    local animDuration = 1000

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end

    TaskPlayAnim(ped, dict, name,
        8.0, -8.0, animDuration, 49, 0, false, false, false)

    Wait(math.min(animDuration, 800))
end
-- =========================================
-- INTERAÇÃO
-- =========================================
CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for _, elev in pairs(Config.Elevators) do
            local distance = #(coords - elev.coords)

            if distance < 2.0 and not uiOpen then
                sleep = 0

                DrawMarker(2, elev.coords.x, elev.coords.y, elev.coords.z + 0.2,
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    0.3, 0.3, 0.3, 0, 150, 255, 150,
                    false, true, 2, false)

                SetTextComponentFormat("STRING")
                AddTextComponentString("Press ~b~E~w~ to use the elevator")
                DisplayHelpTextFromStringLabel(0, 0, 1, -1)

                if IsControlJustPressed(0, 38) then
                    uiOpen = true

                    -- 🔥 Animação aqui
                    PlayCommonElevatorButtonAnimation()

                    SetNuiFocus(true, true)
                    SendNUIMessage({
                        action = "open",
                        floors = elev.floors
                    })
                end
            end
        end

        Wait(sleep)
    end
end)
-- =========================================
-- ESC fecha
-- =========================================
CreateThread(function()
    while true do
        Wait(0)
        if uiOpen and IsControlJustPressed(0, 322) then
            SetNuiFocus(false, false)
            SendNUIMessage({action = "close"})
            uiOpen = false
        end
    end
end)
-- =========================================
-- Teleporte
-- =========================================
RegisterNUICallback("selectFloor", function(data, cb)

    local ped = PlayerPedId()

    DoScreenFadeOut(Config.FadeOutTime)
    Wait(Config.TeleportDelay)

    SetEntityCoords(ped, data.coords.x, data.coords.y, data.coords.z)
    SetEntityHeading(ped, data.coords.w)

    Wait(Config.FadeInTime)
    DoScreenFadeIn(Config.FadeInTime)

    SetNuiFocus(false, false)
    SendNUIMessage({action = "close"})
    uiOpen = false

    cb("ok")
end)

RegisterNUICallback("close", function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({action = "close"})
    uiOpen = false
    cb("ok")
end)

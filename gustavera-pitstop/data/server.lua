local liftStates = {

    [1] = false,
    [2] = false,
    [3] = false,
    [4] = false
}

local stateStoreKey = "carlift:states"

local function saveLiftStates()

    SetResourceKvp(
        stateStoreKey,
        json.encode(liftStates)
    )
end

local function loadLiftStates()

    local savedStates = GetResourceKvpString(stateStoreKey)

    if not savedStates then
        return
    end

    local success, decodedStates = pcall(json.decode, savedStates)

    if not success or type(decodedStates) ~= "table" then
        return
    end

    for id, _ in pairs(liftStates) do

        local savedState = decodedStates[id] or decodedStates[tostring(id)]

        if savedState ~= nil then
            liftStates[id] = savedState == true
        end
    end
end

loadLiftStates()

RegisterNetEvent("carlift:toggle")
AddEventHandler("carlift:toggle", function(id)

    if liftStates[id] == nil then
        return
    end

    liftStates[id] = not liftStates[id]

    saveLiftStates()

    TriggerClientEvent(
        "carlift:sync",
        -1,
        id,
        liftStates[id]
    )
end)

RegisterNetEvent("carlift:request")
AddEventHandler("carlift:request", function()

    TriggerClientEvent(
        "carlift:receive",
        source,
        liftStates
    )
end)

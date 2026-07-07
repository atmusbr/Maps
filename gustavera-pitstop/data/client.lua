local config = {
	models = {
		lift_base = 1841311809,
		lift_platform = 430471478
	},
	lifts = {
		{ id = 1, coords = vector4(740.673462, -1387.75647, 27.25, -90.0) },
		{ id = 2, coords = vector4(740.673462, -1378.58923, 27.25, -90.0) },
		{ id = 3, coords = vector4(723.5, -1407.21509, 19.55, 90.0) },
		{ id = 4, coords = vector4(723.5, -1394.008, 19.55, 90.0) }
	},
	model_timeout = 5000,
	spawn_retries = 12,
	spawn_retry_delay = 25,
	interaction_distance = 2.0,
	interaction_offset = vector3(-1.425, -1.956, -0.434),
	interaction_text_offset = vector3(0.0, 0.0, 0.25),
	interaction_marker_offset = vector3(0.0, 0.0, 0.05),
	move_speed = 0.005,
	move_height = 2.0,
	movement_sound = {
		enabled = true,
		name = "OPENING",
		sound_set = "MP_PROPERTIES_ELEVATOR_DOORS",
		loop_delay = 1200
	},
	key = 38
}

local spawned_lifts = {}
local pending_states = {}
local lifts_spawned = false

local function play_button_anim(coords)
	local ped = PlayerPedId()
	local dict = "anim_heist@hs3f@ig6_push_button@"
	local clips = { "push_button", "push_button_player", "button_press", "press_button" }

	if coords then
		TaskTurnPedToFaceCoord(ped, coords.x, coords.y, coords.z, 500)
		Wait(300)
	end

	RequestAnimDict(dict)
	local timeout = GetGameTimer() + 3000

	while not HasAnimDictLoaded(dict) do
		Wait(0)
		if GetGameTimer() > timeout then
			print(string.format("[gustavera-pitstop] Nao foi possivel carregar a animacao %s", dict))
			return
		end
	end

	local clip_to_play = nil
	for _, clip in ipairs(clips) do
		if GetAnimDuration(dict, clip) > 0.0 then
			clip_to_play = clip
			break
		end
	end

	if not clip_to_play then
		print(string.format("[gustavera-pitstop] Nenhum clip valido encontrado no dict %s", dict))
		return
	end

	TaskPlayAnim(ped, dict, clip_to_play, 8.0, -8.0, 1200, 48, 0, false, false, false)
	Wait(800)
end

local function get_lift_target_z(lift_data, is_up)
	if is_up then
		return lift_data.original_z + config.move_height
	end
	return lift_data.original_z
end

local function set_lift_state_instantly(lift_data, is_up)
	if not lift_data or not DoesEntityExist(lift_data.platform) then
		return
	end

	local target_z = get_lift_target_z(lift_data, is_up)
	SetEntityCoordsNoOffset(lift_data.platform, lift_data.base_coords.x, lift_data.base_coords.y, target_z, false, false,
		false)

	lift_data.is_up = is_up
	lift_data.moving = false
end

local function get_interaction_coords(base_entity)
	return GetOffsetFromEntityInWorldCoords(base_entity, config.interaction_offset.x, config.interaction_offset.y,
		config.interaction_offset.z)
end

local function stop_movement_sound(lift_data)
	if not lift_data then
		return
	end

	lift_data.sound_token = (lift_data.sound_token or 0) + 1

	if lift_data.sound_id then
		StopSound(lift_data.sound_id)
		ReleaseSoundId(lift_data.sound_id)
	end

	lift_data.sound_id = nil
end

local function play_movement_sound(lift_data)
	if not config.movement_sound.enabled or not DoesEntityExist(lift_data.platform) then
		return
	end

	lift_data.sound_token = (lift_data.sound_token or 0) + 1
	local current_token = lift_data.sound_token

	CreateThread(function()
		while lift_data.moving and DoesEntityExist(lift_data.platform) and lift_data.sound_token == current_token do
			local sound_id = GetSoundId()
			lift_data.sound_id = sound_id

			PlaySoundFromEntity(sound_id, config.movement_sound.name, lift_data.platform, config.movement_sound.sound_set,
				false, 0)
			Wait(config.movement_sound.loop_delay)

			if lift_data.sound_id == sound_id then
				StopSound(sound_id)
				ReleaseSoundId(sound_id)
				lift_data.sound_id = nil
			end
		end
	end)
end

local function load_model(model_hash)
	if HasModelLoaded(model_hash) then
		return true
	end

	local timeout = GetGameTimer() + config.model_timeout
	RequestModel(model_hash)

	while not HasModelLoaded(model_hash) do
		Wait(10)
		if GetGameTimer() > timeout then
			return false
		end
	end

	return true
end

local function load_lift_models()
	if load_model(config.models.lift_base) then
		return load_model(config.models.lift_platform)
	end
	return false
end

local function release_lift_models()
	SetModelAsNoLongerNeeded(config.models.lift_base)
	SetModelAsNoLongerNeeded(config.models.lift_platform)
end

local function draw_text_3d(coords, text)
	local on_screen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)

	if not on_screen then
		return
	end

	SetTextScale(0.35, 0.35)
	SetTextFont(4)
	SetTextProportional(1)
	SetTextColour(255, 255, 255, 215)
	SetTextEntry("STRING")
	SetTextCentre(true)
	AddTextComponentString(text)
	DrawText(x, y)

	local width = string.len(text) / 370
	DrawRect(x, y + 0.0125, 0.015 + width, 0.03, 0, 0, 0, 120)
end

local function move_lift(lift_data)
	if not lift_data or lift_data.moving then
		return
	end

	lift_data.moving = true
	local target_is_up = not lift_data.is_up
	local target_z = get_lift_target_z(lift_data, target_is_up)

	play_movement_sound(lift_data)

	CreateThread(function()
		while true do
			Wait(1)

			local coords = GetEntityCoords(lift_data.platform)
			local dist_z = target_z - coords.z

			if math.abs(dist_z) < 0.02 then
				SetEntityCoordsNoOffset(lift_data.platform, coords.x, coords.y, target_z, false, false, false)
				break
			end

			local move_step = config.move_speed
			if dist_z < 0 then
				move_step = -move_step
			end

			local new_z = coords.z + move_step
			SetEntityCoordsNoOffset(lift_data.platform, coords.x, coords.y, new_z, false, false, false)

			local vehicles = GetGamePool("CVehicle")
			for _, veh in ipairs(vehicles) do
				if DoesEntityExist(veh) then
					local veh_coords = GetEntityCoords(veh)
					local dist_to_platform = #(veh_coords - vector3(coords.x, coords.y, coords.z))

					if dist_to_platform <= 3.0 then
						SetEntityCoordsNoOffset(veh, veh_coords.x, veh_coords.y, veh_coords.z + move_step, false, false, false)
					end
				end
			end
		end

		lift_data.is_up = target_is_up
		lift_data.moving = false
		stop_movement_sound(lift_data)
	end)
end

local function delete_lift_entities(lift_data)
	if not lift_data then
		return
	end

	stop_movement_sound(lift_data)

	if DoesEntityExist(lift_data.base) then
		DeleteEntity(lift_data.base)
	end

	if DoesEntityExist(lift_data.platform) then
		DeleteEntity(lift_data.platform)
	end
end

local function spawn_lift(lift_config)
	if not lift_config or not lift_config.coords then
		return false
	end

	local existing_lift = spawned_lifts[lift_config.id]
	if existing_lift then
		if DoesEntityExist(existing_lift.base) and DoesEntityExist(existing_lift.platform) then
			return true
		end
		delete_lift_entities(existing_lift)
		spawned_lifts[lift_config.id] = nil
	end

	local z = lift_config.coords.z - 1.0
	local base = CreateObject(config.models.lift_base, lift_config.coords.x, lift_config.coords.y, z, false, false, false)

	if not DoesEntityExist(base) then
		return false
	end

	SetEntityHeading(base, lift_config.coords.w)
	FreezeEntityPosition(base, true)
	SetEntityCollision(base, true, true)
	SetEntityAsMissionEntity(base, true, true)

	local platform = CreateObject(config.models.lift_platform, lift_config.coords.x, lift_config.coords.y, z, false, false,
		false)

	if not DoesEntityExist(platform) then
		DeleteEntity(base)
		return false
	end

	SetEntityHeading(platform, lift_config.coords.w)
	FreezeEntityPosition(platform, true)
	SetEntityCollision(platform, true, true)
	SetEntityAsMissionEntity(platform, true, true)

	local platform_coords = GetEntityCoords(platform)
	local interaction_coords = get_interaction_coords(base)

	spawned_lifts[lift_config.id] = {
		id = lift_config.id,
		base = base,
		platform = platform,
		interaction_coords = interaction_coords,
		base_coords = vector3(lift_config.coords.x, lift_config.coords.y, z),
		original_z = platform_coords.z,
		is_up = false,
		moving = false
	}

	if pending_states[lift_config.id] ~= nil then
		set_lift_state_instantly(spawned_lifts[lift_config.id], pending_states[lift_config.id])
		pending_states[lift_config.id] = nil
	end

	return true
end

local function despawn_lift(id)
	local lift = spawned_lifts[id]
	if not lift then
		return
	end

	delete_lift_entities(lift)
	spawned_lifts[id] = nil
end

local function despawn_all_lifts()
	for id, _ in pairs(spawned_lifts) do
		despawn_lift(id)
	end
end

local function spawn_all_lifts()
	if not load_lift_models() then
		return false
	end

	for _, lift_config in ipairs(config.lifts) do
		local success = false

		for i = 1, config.spawn_retries do
			if spawn_lift(lift_config) then
				success = true
				break
			end

			despawn_lift(lift_config.id)
			Wait(config.spawn_retry_delay)
		end

		if not success then
			print(string.format("[gustavera-pitstop] Falha ao spawnar elevacar ID %s", lift_config.id))
		end
	end

	return true
end

CreateThread(function()
	while true do
		local sleep = 1000
		local ped_coords = GetEntityCoords(PlayerPedId())

		for id, lift_data in pairs(spawned_lifts) do
			if DoesEntityExist(lift_data.base) and DoesEntityExist(lift_data.platform) then
				local interact_coords = lift_data.interaction_coords or get_interaction_coords(lift_data.base)
				local dist = #(ped_coords - interact_coords)

				if dist <= config.interaction_distance then
					sleep = 1

					DrawMarker(
						2,
						interact_coords.x + config.interaction_marker_offset.x,
						interact_coords.y + config.interaction_marker_offset.y,
						interact_coords.z + config.interaction_marker_offset.z,
						0.0, 0.0, 0.0,
						0.0, 0.0, 0.0,
						0.18, 0.18, 0.18,
						0, 150, 255, 160,
						false, true, 2, false
					)

					draw_text_3d(vector3(
						interact_coords.x + config.interaction_text_offset.x,
						interact_coords.y + config.interaction_text_offset.y,
						interact_coords.z + config.interaction_text_offset.z
					), "[E] Use Elevator")

					if IsControlJustPressed(0, config.key) and not lift_data.moving then
						play_button_anim(interact_coords)
						TriggerServerEvent("carlift:toggle", lift_data.id)
					end
				end
			end
		end

		Wait(sleep)
	end
end)

CreateThread(function()
	spawn_all_lifts()
	TriggerServerEvent("carlift:request")
	lifts_spawned = true
end)

CreateThread(function()
	while not NetworkIsPlayerActive(PlayerId()) do
		Wait(100)
	end
	TriggerServerEvent("carlift:request")
end)

CreateThread(function()
	while true do
		Wait(2000)

		if lifts_spawned then
			for _, lift_config in ipairs(config.lifts) do
				local lift = spawned_lifts[lift_config.id]

				if not lift or not DoesEntityExist(lift.base) or not DoesEntityExist(lift.platform) then
					spawn_all_lifts()
					TriggerServerEvent("carlift:request")
					break
				end
			end
		end
	end
end)

AddEventHandler("onResourceStop", function(resource_name)
	if GetCurrentResourceName() == resource_name then
		despawn_all_lifts()
		release_lift_models()
	end
end)

RegisterNetEvent("carlift:sync")
AddEventHandler("carlift:sync", function(id, is_up)
	local lift = spawned_lifts[id]

	if not lift then
		return
	end

	if lift.moving then
		return
	end

	if lift.is_up == is_up then
		return
	end

	move_lift(lift)
end)

RegisterNetEvent("carlift:receive")
AddEventHandler("carlift:receive", function(states)
	CreateThread(function()
		Wait(1000)

		for id, state in pairs(states) do
			local lift = spawned_lifts[id]

			if lift then
				set_lift_state_instantly(lift, state)
			else
				pending_states[id] = state
			end
		end
	end)
end)

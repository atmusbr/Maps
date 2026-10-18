CreateThread(function()
	SetAmbientZoneState("az_los_santos_construction_site_03",false,true)
end)

local bennysCoords = vec3(-219.719025,-1338.33691,38.2293968)
local bennysInteriorType = "horizon_bennys_mlo"
local enableCarLift = true
local propColor = 0

CreateThread(function()
  local interiorId = GetInteriorAtCoordsWithType(bennysCoords.x,bennysCoords.y,bennysCoords.z,bennysInteriorType)
  if not interiorId or interiorId == 0 then
    return
  end

  if enableCarLift then
    EnableInteriorProp(interiorId,"carlift")
  else
    DisableInteriorProp(interiorId,"carlift")
  end

  EnableInteriorProp(interiorId,"mechprops")
  SetInteriorPropColor(interiorId,"mechprops",propColor)

  RefreshInterior(interiorId)
end)

CreateThread(function()
  local interiorId = GetInteriorAtCoordsWithType(-209.759,-1319.61707,30.0836735,"lr_supermod_int")
  if not interiorId or interiorId == 0 then
    return
  end

  DisableInterior(interiorId,true)
  UnpinInterior(interiorId)
end)

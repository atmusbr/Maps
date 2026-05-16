CreateThread(function()
	-- Pillbox
	RequestIpl("atmus_pillbox_milo_")
	local InteriorID = GetInteriorAtCoords(311.2546,-592.4204,42.32737)
	if IsValidInterior(InteriorID) then
		RemoveIpl("rc12b_fixed")
		RemoveIpl("rc12b_destroyed")
		RemoveIpl("rc12b_default")
		RemoveIpl("rc12b_hospitalinterior_lod")
		RemoveIpl("rc12b_hospitalinterior")

		RefreshInterior(InteriorID)
	end
end)
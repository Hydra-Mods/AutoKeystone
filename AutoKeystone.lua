local GetContainerItemID = C_Container.GetContainerItemID
local GetContainerItemInfo = C_Container.GetContainerItemInfo
local GetContainerNumSlots = C_Container.GetContainerNumSlots
local PickupContainerItem = C_Container.PickupContainerItem
local IsItemKeystoneByID = C_Item.IsItemKeystoneByID
local HasSlottedKeystone = C_ChallengeMode.HasSlottedKeystone
local GetCursorInfo = GetCursorInfo

local SlotKeystone = function()
	local Found = false

	for Bag = Enum.BagIndex.Backpack, Enum.BagIndex.Bag_4 do
		for Slot = 1, GetContainerNumSlots(Bag) do
			local ID = GetContainerItemID(Bag, Slot)

			if (ID and IsItemKeystoneByID(ID)) then
				Found = true

				local Info = GetContainerItemInfo(Bag, Slot)

				if (Info and not Info.isLocked) then
					PickupContainerItem(Bag, Slot)

					local CursorType, CursorID = GetCursorInfo()

					if CursorType then
						if (CursorType ~= "item" or CursorID ~= ID) then
							return false, Found
						end

						C_ChallengeMode.SlotKeystone()

						CursorType, CursorID = GetCursorInfo()

						if (not CursorType) then
							return true
						end

						if (CursorType == "item" and CursorID == ID) then
							ClearCursor()
						end

						return HasSlottedKeystone(), Found
					end
				end
			end
		end
	end

	return false, Found
end

local Initialize = function()
	local Frame = ChallengesKeystoneFrame

	if (not Frame) then
		return
	end

	Frame:HookScript("OnShow", function()
		if (IsShiftKeyDown() or GetCursorInfo() or HasSlottedKeystone()) then
			return
		end

		local Success, Found = SlotKeystone()

		if (not Success) then
			if Found then
				print("Unable to insert a keystone from your bags.")
			else
				print("No keystone was found in your bags.")
			end
		end
	end)

	if (not Frame:IsMovable() and not Frame:GetScript("OnDragStart") and not Frame:GetScript("OnDragStop")) then
		Frame:SetMovable(true)
		Frame:SetClampedToScreen(true)
		Frame:RegisterForDrag("LeftButton")
		Frame:SetScript("OnDragStart", Frame.StartMoving)
		Frame:SetScript("OnDragStop", Frame.StopMovingOrSizing)
	end
end

if C_AddOns.IsAddOnLoaded("Blizzard_ChallengesUI") then
	Initialize()
else
	local Listener = CreateFrame("Frame")

	Listener:RegisterEvent("ADDON_LOADED")
	Listener:SetScript("OnEvent", function(self, event, addon)
		if (addon ~= "Blizzard_ChallengesUI") then
			return
		end

		Initialize()

		self:UnregisterEvent(event)
		self:SetScript("OnEvent", nil)
	end)
end
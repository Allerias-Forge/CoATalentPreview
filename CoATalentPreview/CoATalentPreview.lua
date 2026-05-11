local f = CreateFrame("Frame", nil, UIParent);
f:RegisterEvent("ADDON_LOADED");

-- NOTE: We don't use this global variable override anymore since it would cause the Talents UI to appear on every level up until a Spec was selected
-- An alternative could be to just disable the CollectionsMixin:PLAYER_LEVEL_UP event/function but hooking OnShow with our own should be cleaner
-- Enable the Talents tab from level 1 instead of 10
--COA_AUTO_SHOW_TALENTS_LEVEL = 10;

-- This hooks the CollectionsMixin OnShow event and always forcefully enables the Talent tab
if Collections then
	Collections:HookScript("OnShow", function(self)
		local caTab = self.GetCharacterAdvancementTab(self)
		caTab.SetTabEnabled(caTab, not IsCustomClass() or C_Player:GetLevel() >= 1, format(FEATURE_BECOMES_AVAILABLE_AT_LEVEL, COA_AUTO_SHOW_TALENTS_LEVEL));
	end)
end

f:SetScript("OnEvent", function(self, event, arg1)
	local addonName = arg1;
	--print("Loaded Addon: " .. addonName)

	--[[
	if addonName == "Ascension_VanityCollection" then
		-- Using this event directly requires reopening the window to take effect
		-- Enable the Talents tab from level 1 instead of 10
		COA_AUTO_SHOW_TALENTS_LEVEL = 1;
		return;
	end
	--]]

	if addonName ~= "Ascension_CoATalents" then
		return;
	end

	local actives = CoATalentFrame.SpecView.SpecChoicePool.activeObjects
	for key, value in pairs(actives) do
		-- Key = CoATalentFrameSpecViewPoolFrameCoASpecChoiceTemplate<#>
		local specInfo = key.specInfo;
		if not specInfo then
			return
		end

		if not specInfo.ID then
			return
		end

		local addNewPreviewButton = false;
		if addNewPreviewButton then
			local newButton = CreateFrame("Button", "PreviewTalentsBtn", key.SelectButton:GetParent(), "StandardButtonTemplate");

			newButton:SetSize(240, 28);

			-- Anchor below original "Choose Talents" button
			newButton:SetPoint("TOP", key.SelectButton, "BOTTOM", 0, 0);

			newButton:SetText("Preview Talent Tree");

			newButton:SetScript("OnClick", function()
				--print("Previewing Talents for SpecId: " .. specInfo.ID);
				CoATalentFrame.TreeView:SetSpecID(specInfo.ID);
				CoATalentFrame:ShowTreeView();
			end)
		end
		
		if key.Banner then
			-- Enable mouse inputs for the banner art as they are normally disabled by default
			key.Banner:EnableMouse(true);

			-- Make the mouse button click event trigger the talent preview logic
			key.Banner:SetScript("OnMouseUp", function(self, button)
			if button == "LeftButton" then
				--print("Previewing Talents for SpecId: " .. specInfo.ID);
				CoATalentFrame.TreeView:SetSpecID(specInfo.ID);
				CoATalentFrame:ShowTreeView();
			end
		end)
		end
		
	end

end);

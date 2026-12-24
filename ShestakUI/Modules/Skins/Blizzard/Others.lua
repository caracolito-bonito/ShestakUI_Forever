local T, C, L = unpack(ShestakUI)

----------------------------------------------------------------------------------------
--	Reskin Blizzard windows(by Tukz and Co)
----------------------------------------------------------------------------------------
-- Paint only render regions: Blizzard owns the Esc menu layout and all click handlers.
local function SkinEscapeMenu(menu)
	if not menu or not menu.Border or not menu.buttonPool then return end
	menu.Border:SetAlpha(0)

	local border = menu:CreateTexture(nil, "BACKGROUND", nil, -2)
	border:SetAllPoints(menu)
	border:SetColorTexture(unpack(C.media.border_color))

	local fill = menu:CreateTexture(nil, "BACKGROUND", nil, -1)
	fill:SetPoint("TOPLEFT", menu, "TOPLEFT", 1, -1)
	fill:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -1, 1)
	fill:SetColorTexture(unpack(C.media.backdrop_color))

	-- Blizzard swaps these slices' atlases for hover/pressed/disabled states.
	local function TintButtons(self)
		for button in self.buttonPool:EnumerateActive() do
			if button.Left and button.Center and button.Right then
				for _, texture in ipairs({button.Left, button.Center, button.Right}) do
					texture:SetDesaturated(true)
					texture:SetVertexColor(0.65, 0.65, 0.65)
				end
			end
		end
	end
	hooksecurefunc(menu, "InitButtons", TintButtons)
	TintButtons(menu)
end

local SkinBlizzUI = CreateFrame("Frame")
SkinBlizzUI:RegisterEvent("ADDON_LOADED")
SkinBlizzUI:SetScript("OnEvent", function(_, _, addon)
	if C_AddOns.IsAddOnLoaded("Skinner") or C_AddOns.IsAddOnLoaded("Aurora") then return end

	-- Stuff not in Blizzard load-on-demand
	if addon == "ShestakUI" then
		-- Skin checkButtons
		local checkButtons = {
			"LFDRoleCheckPopupRoleButtonTank",
			"LFDRoleCheckPopupRoleButtonDPS",
			"LFDRoleCheckPopupRoleButtonHealer"
		}

		for _, object in pairs(checkButtons) do
			-- T.SkinCheckBox(_G[object].checkButton)
		end

		-- Blizzard Frame reskin
		SkinEscapeMenu(GameMenuFrame)
		local bgskins = {
			"BNToastFrame",
			"ReadyCheckFrame",
			"ColorPickerFrame",
			-- "LFDRoleCheckPopup",
			"GuildInviteFrame",
			"RolePollPopup",
			"OpacityFrame",
			"GeneralDockManagerOverflowButtonList",
			"QueueStatusFrame",
			"BasicScriptErrors"
		}

		QueueStatusFrame:StripTextures()
		-- LFDRoleCheckPopup:StripTextures()
		RolePollPopup:StripTextures()
		OpacityFrame:StripTextures()
		ColorPickerFrame.Border:Hide()
		AutoCompleteBox.NineSlice:SetTemplate("Transparent")
		TicketStatusFrameButton.NineSlice:SetTemplate("Transparent")

		for i = 1, getn(bgskins) do
			local frame = _G[bgskins[i]]
			if frame then
				frame:SetTemplate("Transparent")
			end
		end

		-- Reskin popups
		for i = 1, 4 do
			for j = 1, 4 do
				_G["StaticPopup"..i.."Button"..j]:SkinButton()
			end
			local frame = _G["StaticPopup"..i]
			frame:StripTextures()
			frame:CreateBackdrop("Transparent")
			frame.backdrop:SetPoint("TOPLEFT", 2, -2)
			frame.backdrop:SetPoint("BOTTOMRIGHT", -2, 2)

			local editBox = _G["StaticPopup"..i.."EditBox"]
			editBox.NineSlice:StripTextures()
			editBox:CreateBackdrop("Overlay")
			editBox.backdrop:SetPoint("TOPLEFT", 3, -1)
			editBox.backdrop:SetPoint("BOTTOMRIGHT", -3, 2)

			local gold = _G["StaticPopup"..i.."MoneyInputFrameGold"]
			local silver = _G["StaticPopup"..i.."MoneyInputFrameSilver"]
			local copper = _G["StaticPopup"..i.."MoneyInputFrameCopper"]
			T.SkinEditBox(gold)
			T.SkinEditBox(silver)
			T.SkinEditBox(copper)
			gold.backdrop:SetPoint("TOPLEFT", -3, 0)
			silver.backdrop:SetPoint("TOPLEFT", -3, 0)
			copper.backdrop:SetPoint("TOPLEFT", -3, 0)

			local itemFrame = frame.ItemFrame
			if itemFrame.NameFrame then
				itemFrame.NameFrame:Kill()
			end

			itemFrame.Item:GetNormalTexture():Kill()
			itemFrame.Item:SetTemplate("Default")
			itemFrame.Item:StyleButton()
			itemFrame.Item.IconBorder:SetAlpha(0)
			itemFrame.Item.IconOverlay:SetAlpha(0)

			local icon = _G["StaticPopup"..i.."IconTexture"]
			icon:CropIcon()

			local close = _G["StaticPopup"..i.."CloseButton"]
			close:SetNormalTexture(0)
			close.SetNormalTexture = T.dummy
			close:SetPushedTexture(0)
			close.SetPushedTexture = T.dummy
			T.SkinCloseButton(close)
		end
		_G["StaticPopup1ExtraButton"]:SkinButton()

		T.SkinCloseButton(_G["RolePollPopupCloseButton"])

		-- Cinematic popup
		_G["CinematicFrameCloseDialog"]:SetScale(C.general.uiscale)
		_G["CinematicFrameCloseDialog"]:StripTextures()
		_G["CinematicFrameCloseDialog"]:SetTemplate("Transparent")
		_G["CinematicFrameCloseDialogConfirmButton"]:SkinButton()
		_G["CinematicFrameCloseDialogResumeButton"]:SkinButton()
		_G["CinematicFrameCloseDialogResumeButton"]:SetPoint("LEFT", _G["CinematicFrameCloseDialogConfirmButton"], "RIGHT", 15, 0)

		-- Movie popup /run MovieFrame_PlayMovie(MovieFrame, 18)
		MovieFrame.CloseDialog:SetScale(C.general.uiscale)
		MovieFrame.CloseDialog:StripTextures()
		MovieFrame.CloseDialog:SetTemplate("Transparent")
		if MovieFrame.CloseDialog.ConfirmButton then -- BETA
			MovieFrame.CloseDialog.ConfirmButton:SkinButton()
			MovieFrame.CloseDialog.ResumeButton:SkinButton()
			MovieFrame.CloseDialog.ResumeButton:SetPoint("LEFT", MovieFrame.CloseDialog.ConfirmButton, "RIGHT", 15, 0)
		elseif MovieFrame.CloseDialog.Buttons.ConfirmButton then
			MovieFrame.CloseDialog.Buttons.ConfirmButton:SkinButton()
			MovieFrame.CloseDialog.Buttons.ResumeButton:SkinButton()
			MovieFrame.CloseDialog.Buttons.ResumeButton:SetPoint("LEFT", MovieFrame.CloseDialog.Buttons.ConfirmButton, "RIGHT", 15, 0)
		end

		-- PetBattle popup
		_G["PetBattleQueueReadyFrame"]:SetTemplate("Transparent")
		_G["PetBattleQueueReadyFrame"].AcceptButton:SkinButton()
		_G["PetBattleQueueReadyFrame"].DeclineButton:SkinButton()

		-- Reskin Dropdown menu
		local dropdowns = {"DropDownList", "L_DropDownList", "Lib_DropDownList"}
		hooksecurefunc("UIDropDownMenu_InitializeHelper", function()
			for _, name in next, dropdowns do
				for i = 1, UIDROPDOWNMENU_MAXLEVELS do
					local backdrop = _G[name..i.."Backdrop"]
					if backdrop then
						backdrop:SetTemplate("Transparent")
						local menu = _G[name..i.."MenuBackdrop"].NineSlice or _G[name..i.."MenuBackdrop"]
						if menu then
							menu:SetTemplate("Transparent")
						end
						if backdrop.Bg then
							backdrop.Bg:SetAlpha(0)
						end
					end
				end
			end
		end)

		hooksecurefunc("ToggleDropDownMenu", function(level)
			if not level then
				level = 1
			end

			for i = 1, _G.UIDROPDOWNMENU_MAXBUTTONS do
				local button = _G["DropDownList"..level.."Button"..i]
				local check = _G["DropDownList"..level.."Button"..i.."Check"]
				local uncheck = _G["DropDownList"..level.."Button"..i.."UnCheck"]

				if not button.backdrop then
					button:CreateBackdrop("Transparent")
					button.backdrop:SetBackdropColor(C.media.backdrop_color[1], C.media.backdrop_color[2], C.media.backdrop_color[3], 0.3)
				end

				button.backdrop:Hide()

				local texture = check:GetTexture()
				if not button.notCheckable and texture == 375502 then
					uncheck:SetTexture()
					local _, co = check:GetTexCoord()
					if co == 0 then
						check:SetTexture([[Interface\Buttons\UI-CheckBox-Check]])
						check:SetVertexColor(1, 0.9, 0, 1)
						check:SetSize(18, 18)
						check:SetDesaturated(true)
						button.backdrop:SetInside(check, 4, 4)
					else
						check:SetTexture(C.media.blank)
						check:SetVertexColor(1, 0.82, 0, 0.8)
						check:SetSize(6, 6)
						check:SetDesaturated(false)
						button.backdrop:SetOutside(check)
					end

					button.backdrop:Show()
					check:SetTexCoord(0, 1, 0, 1)
				else
					check:SetSize(16, 16)
				end
			end
		end)

		if RaiderIO_CustomDropDownListMenuBackdrop then
			RaiderIO_CustomDropDownListMenuBackdrop:StripTextures()
		end

		if MyFrameDropDownBackdrop then
			MyFrameDropDownBackdrop:SetTemplate("Transparent")
		end

		--	Blizzard_Menu skin
		do
			local backdrops = {}
			local function SkinFrame(frame)
				frame:StripTextures()

				if backdrops[frame] then
					frame.backdrop = backdrops[frame] -- relink it back
					if frame:GetFrameLevel() - 1 >= 0 then
						frame.backdrop:SetFrameLevel(frame:GetFrameLevel() - 1)
					end
				else
					T.CreateMenuBackdrop(frame) -- no Lua arithmetic on secret menu dimensions
					frame.backdrop:SetInside(frame, 0, 0)
					frame.backdrop:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 8)
					backdrops[frame] = frame.backdrop
				end

				if frame.ScrollBar and not frame.ScrollBar.styled then
						T.SkinScrollBar(frame.ScrollBar)
						frame.ScrollBar.styled = true
					end

				for i = 1, frame:GetNumChildren() do
					local child = select(i, frame:GetChildren())

					local level = {
						child.MinLevel,
						child.MaxLevel
					}

					for i = 1, #level do
						local frame = level[i]
						if frame and not frame.styled then
							T.SkinEditBox(frame)
							frame.backdrop:SetPoint("BOTTOMRIGHT", -3, 0)
							frame.styled = true
						end
					end
				end
			end

			local function OpenMenu(manager, _, menuDescription)
				local menu = manager:GetOpenMenu()
				if menu then
					SkinFrame(menu)
					menuDescription:AddMenuAcquiredCallback(SkinFrame)
				end
			end

			local manager = _G.Menu.GetManager()
			hooksecurefunc(manager, "OpenMenu", OpenMenu)
			hooksecurefunc(manager, "OpenContextMenu", OpenMenu)
		end

		-- Hide header textures and move text/buttons
		local BlizzardHeader = {
			ColorPickerFrame
		}

		for _, frame in pairs(BlizzardHeader) do
			local title = frame.Header
			if title then
				title:StripTextures()
				title:ClearAllPoints()
				title:SetPoint("TOP", frame, 0, 7)
			end
		end

		-- Reskin buttons
		local BlizzardButtons = {
			"ReadyCheckFrameYesButton",
			"ReadyCheckFrameNoButton",
			"GuildInviteFrameJoinButton",
			"GuildInviteFrameDeclineButton",
			"RolePollPopupAcceptButton",
			"LFDRoleCheckPopupDeclineButton",
			"LFDRoleCheckPopupAcceptButton",
			"RaidUtilityConvertButton",
			"RaidUtilityMainTankButton",
			"RaidUtilityMainAssistButton",
			"RaidUtilityRoleButton",
			"RaidUtilityReadyCheckButton",
			"RaidUtilityShowButton",
			"RaidUtilityCloseButton",
			"RaidUtilityDisbandButton",
			"RaidUtilityRaidControlButton",
			"RaidUtilityMarkerToggle",
			"BasicScriptErrorsButton"
		}

		for i = 1, getn(BlizzardButtons) do
			local buttons = _G[BlizzardButtons[i]]
			if buttons then
				buttons:SkinButton()
			end
		end

		-- ColorPickerFrame
		ColorPickerFrame.Footer.OkayButton:SkinButton(true)
		ColorPickerFrame.Footer.CancelButton:SkinButton(true)
		T.SkinEditBox(ColorPickerFrame.Content.HexBox, nil, 18)
		_G.ColorPickerFrame.Footer.OkayButton:ClearAllPoints()
		_G.ColorPickerFrame.Footer.OkayButton:SetPoint("BOTTOMLEFT", _G["ColorPickerFrame"], "BOTTOMLEFT", 6, 6)
		_G.ColorPickerFrame.Footer.CancelButton:ClearAllPoints()
		_G.ColorPickerFrame.Footer.CancelButton:SetPoint("BOTTOMRIGHT", _G["ColorPickerFrame"], "BOTTOMRIGHT", -6, 6)

		-- ReadyCheckFrame
		_G["ReadyCheckFrameYesButton"]:SetParent(_G["ReadyCheckFrame"])
		_G["ReadyCheckFrameYesButton"]:ClearAllPoints()
		_G["ReadyCheckFrameNoButton"]:SetParent(_G["ReadyCheckFrame"])
		_G["ReadyCheckFrameNoButton"]:ClearAllPoints()
		_G["ReadyCheckFrameYesButton"]:SetPoint("RIGHT", _G["ReadyCheckFrame"], "CENTER", 0, -22)
		_G["ReadyCheckFrameNoButton"]:SetPoint("LEFT", _G["ReadyCheckFrameYesButton"], "RIGHT", 6, 0)
		_G["ReadyCheckFrameText"]:SetParent(_G["ReadyCheckFrame"])
		_G["ReadyCheckFrameText"]:ClearAllPoints()
		_G["ReadyCheckFrameText"]:SetPoint("TOP", 0, -12)

		-- Others
		for i = 1, 10 do
			select(i, GuildInviteFrame:GetRegions()):Hide()
		end
		_G["GeneralDockManagerOverflowButtonList"]:SetFrameStrata("HIGH")
		_G["ReadyCheckListenerFrame"]:SetAlpha(0)
		_G["ReadyCheckFrame"]:HookScript("OnShow", function(self) if T.unitIsUnit("player", self.initiator) then self:Hide() end end)

		-- StackSplit
		StackSplitFrame:SetFrameStrata("TOOLTIP")
		StackSplitFrame:StripTextures()
		StackSplitFrame:CreateBackdrop("Transparent")
		StackSplitFrame.backdrop:SetPoint("TOPLEFT", 5, -5)
		StackSplitFrame.backdrop:SetPoint("BOTTOMRIGHT", -5, 10)
		StackSplitFrame.OkayButton:SkinButton()
		StackSplitFrame.CancelButton:SkinButton()

		if C.skins.blizzard_frames == true then
			-- What's new frame
			SplashFrame:CreateBackdrop("Transparent")
			SplashFrame.BottomCloseButton:SkinButton()
			T.SkinCloseButton(SplashFrame.TopCloseButton)

			-- Campaign finish
			UIWidgetCenterDisplayFrame:StripTextures()
			UIWidgetCenterDisplayFrame:SetTemplate("Transparent")
			UIWidgetCenterDisplayFrame.CloseButton:SkinButton()

			-- NavBar Buttons (Used in EncounterJournal and HelpFrame)
			local function NavButtonXOffset(button, point, anchor, point2, _, yoffset, skip)
				if not skip then
					button:SetPoint(point, anchor, point2, 1, yoffset, true)
				end
			end

			local function SkinNavBarButtons(self)
				if self:GetParent():GetName() == "WorldMapFrame" then return end
				local total = #self.navList
				local navButton = self.navList[total]
				if navButton then
					if total == 2 then
						-- EJ.navBar.home.xoffset = 1 (this causes a taint, use the hook below instead)
						NavButtonXOffset(navButton, navButton:GetPoint())
						hooksecurefunc(navButton, "SetPoint", NavButtonXOffset)
					end

					if not navButton.isSkinned then
						navButton:SkinButton(true, "Name")
						if navButton.MenuArrowButton then
							navButton.MenuArrowButton:SetNormalTexture(0)
							navButton.MenuArrowButton:SetPushedTexture(0)
							navButton.MenuArrowButton:SetHighlightTexture(0)
						end

						navButton.xoffset = 1
						navButton.isSkinned = true
					end
				end
			end
			hooksecurefunc("NavBar_AddButton", SkinNavBarButtons)

			if T.client == "ruRU" then
				_G["DeclensionFrame"]:SetTemplate("Transparent")
				_G["DeclensionFrameCancelButton"]:SkinButton()
				_G["DeclensionFrameOkayButton"]:SkinButton()
				T.SkinNextPrevButton(_G["DeclensionFrameSetNext"])
				T.SkinNextPrevButton(_G["DeclensionFrameSetPrev"])
				for i = 1, 5 do
					_G["DeclensionFrameDeclension"..i.."Edit"]:StripTextures(true)
					_G["DeclensionFrameDeclension"..i.."Edit"]:SetTemplate("Overlay")
					_G["DeclensionFrameDeclension"..i.."Edit"]:SetTextInsets(3, 0, 0, 0)
				end
			end

			hooksecurefunc(HelpTipTemplateMixin, "ApplyText", function(self)
				T.SkinHelpBox(self)
			end)

			local ReportFrame = _G.ReportFrame
			T.SkinFrame(ReportFrame)

			ReportFrame.ScreenshotReportingFrame.TakeScreenshotButton:SkinButton()

			T.SkinDropDownBox(ReportFrame.ReportingMajorCategoryDropdown)
			ReportFrame.ReportButton:SkinButton()
			T.SkinEditBox(ReportFrame.Comment)

			T.SkinFrame(ReportCheatingDialog)

			_G.ReportCheatingDialogCommentFrame:StripTextures()
			_G.ReportCheatingDialogReportButton:SkinButton()
			_G.ReportCheatingDialogCancelButton:SkinButton()
			T.SkinEditBox(_G.ReportCheatingDialogCommentFrameEditBox)
		end
	end
end)
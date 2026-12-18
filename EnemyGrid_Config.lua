-- EnemyGrid_Config.lua: Polestar-inspired Dusk Settings & Help UI (Multi-Class)

local _, ns = ...

local configFrame, settingsPanel, helpPanel
local tabSettingsBtn, tabHelpBtn
local controls = {}

local function T()
	return ns.THEME
end

local function createFlatButton(parent, label, width, height, onClick, isAccent)
	local theme = T()
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(width, height)

	local bg = b:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(b)
	if isAccent then
		bg:SetColorTexture(theme.accent[1], theme.accent[2], theme.accent[3], 0.90)
	else
		bg:SetColorTexture(theme.panelAlt[1], theme.panelAlt[2], theme.panelAlt[3], 0.95)
	end
	b.bg = bg

	ns.AddHairlineBorder(b, theme.hairline[1], theme.hairline[2], theme.hairline[3], isAccent and 0.35 or 0.16)

	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints(b)
	hl:SetColorTexture(1, 1, 1, 0.14)

	local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	txt:SetPoint("CENTER", 0, 0)
	txt:SetText(label)
	if isAccent then
		txt:SetTextColor(0.05, 0.06, 0.09)
	else
		txt:SetTextColor(theme.text[1], theme.text[2], theme.text[3])
	end
	b.txt = txt

	b:SetScript("OnClick", onClick)
	return b
end

local function createCard(parent, titleText, topY, height)
	local theme = T()
	local card = CreateFrame("Frame", nil, parent)
	card:SetPoint("TOPLEFT", 12, topY)
	card:SetPoint("TOPRIGHT", -12, topY)
	card:SetHeight(height)

	local bg = card:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(card)
	bg:SetColorTexture(theme.panel[1], theme.panel[2], theme.panel[3], 0.92)

	ns.AddHairlineBorder(card, theme.hairline[1], theme.hairline[2], theme.hairline[3], 0.13)

	if titleText then
		local lbl = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		lbl:SetPoint("TOPLEFT", 10, -8)
		lbl:SetText(titleText)
		lbl:SetTextColor(theme.accent[1], theme.accent[2], theme.accent[3])
	end

	return card
end

local function createToggle(parent, label, storeName, key, yOffset)
	local theme = T()
	local row = CreateFrame("Button", nil, parent)
	row:SetPoint("TOPLEFT", 8, yOffset)
	row:SetPoint("TOPRIGHT", -8, yOffset)
	row:SetHeight(20)

	local hl = row:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints(row)
	hl:SetColorTexture(1, 1, 1, 0.05)

	local txt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	txt:SetPoint("LEFT", 4, 0)
	txt:SetText(label)
	txt:SetTextColor(theme.text[1], theme.text[2], theme.text[3])

	local track = CreateFrame("Frame", nil, row)
	track:SetSize(30, 14)
	track:SetPoint("RIGHT", -4, 0)

	local trackBg = track:CreateTexture(nil, "BACKGROUND")
	trackBg:SetAllPoints(track)
	ns.AddHairlineBorder(track, theme.hairline[1], theme.hairline[2], theme.hairline[3], 0.22)

	local knob = track:CreateTexture(nil, "ARTWORK")
	knob:SetSize(10, 10)

	local function getStore()
		return storeName == "cdb" and ns.cdb or ns.db
	end

	local function paint()
		local store = getStore()
		local on = store and store[key] and true or false
		if on then
			trackBg:SetColorTexture(theme.accent[1], theme.accent[2], theme.accent[3], 0.85)
			knob:SetColorTexture(0.06, 0.07, 0.10, 1)
			knob:ClearAllPoints()
			knob:SetPoint("RIGHT", track, "RIGHT", -2, 0)
		else
			trackBg:SetColorTexture(theme.panelAlt[1], theme.panelAlt[2], theme.panelAlt[3], 1)
			knob:SetColorTexture(theme.textMuted[1], theme.textMuted[2], theme.textMuted[3], 1)
			knob:ClearAllPoints()
			knob:SetPoint("LEFT", track, "LEFT", 2, 0)
		end
	end

	row:SetScript("OnClick", function()
		local store = getStore()
		if not store then return end
		store[key] = not store[key]
		paint()
		if ns.RefreshGrid then ns.RefreshGrid() end
		if ns.UpdateMinimapButton then ns.UpdateMinimapButton() end
	end)

	controls[storeName .. "." .. key] = paint
	return row
end

local function createSpellInput(parent, label, key, yOffset)
	local theme = T()
	local presets = ns.classCfg.presets or { { label = "Off", spell = "" } }

	local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	lbl:SetPoint("TOPLEFT", 10, yOffset)
	lbl:SetText(label)
	lbl:SetTextColor(theme.textDim[1], theme.textDim[2], theme.textDim[3])

	local eb = CreateFrame("EditBox", nil, parent)
	eb:SetSize(218, 20)
	eb:SetPoint("TOPLEFT", 10, yOffset - 15)
	eb:SetAutoFocus(false)
	eb:SetFontObject("GameFontHighlightSmall")
	eb:SetTextInsets(6, 6, 0, 0)

	local bg = eb:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(eb)
	bg:SetColorTexture(theme.bg[1], theme.bg[2], theme.bg[3], 1)
	ns.AddHairlineBorder(eb, theme.hairline[1], theme.hairline[2], theme.hairline[3], 0.20)

	local presetBtns = {}

	local function paintPresets()
		local cur = ns.cdb and ns.cdb[key] or ""
		for _, pb in ipairs(presetBtns) do
			if pb._spell == cur then
				pb.bg:SetColorTexture(theme.accent[1], theme.accent[2], theme.accent[3], 0.85)
				pb.txt:SetTextColor(0.05, 0.06, 0.09)
			else
				pb.bg:SetColorTexture(theme.panelAlt[1], theme.panelAlt[2], theme.panelAlt[3], 0.92)
				pb.txt:SetTextColor(theme.textDim[1], theme.textDim[2], theme.textDim[3])
			end
		end
	end

	local function applySpell(val)
		val = (val or ""):match("^%s*(.-)%s*$")
		if val:lower() == "off" or val:lower() == "none" then val = "" end
		ns.cdb[key] = val
		eb:SetText(val)
		eb:ClearFocus()
		paintPresets()
		if ns.RefreshGrid then ns.RefreshGrid() end
	end

	eb:SetScript("OnEnterPressed", function(self) applySpell(self:GetText()) end)
	eb:SetScript("OnEscapePressed", function(self)
		self:SetText(ns.cdb[key] or "")
		self:ClearFocus()
	end)

	local saveBtn = createFlatButton(parent, "Apply", 48, 20, function() applySpell(eb:GetText()) end, true)
	saveBtn:SetPoint("LEFT", eb, "RIGHT", 6, 0)

	local chipX = 10
	for i = 1, #presets do
		local p = presets[i]
		local w = math.max(36, math.min(58, #p.label * 7 + 12))
		local pb = createFlatButton(parent, p.label, w, 17, function()
			applySpell(p.spell)
		end)
		pb:SetPoint("TOPLEFT", chipX, yOffset - 38)
		pb._spell = p.spell
		presetBtns[i] = pb
		chipX = chipX + w + 5
	end

	controls["cdb." .. key] = function()
		eb:SetText(ns.cdb[key] or "")
		paintPresets()
	end
	return eb
end

local function createStepper(parent, label, key, minVal, maxVal, step, suffix, yOffset)
	local theme = T()
	local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	lbl:SetPoint("TOPLEFT", 10, yOffset)
	lbl:SetText(label)
	lbl:SetTextColor(theme.text[1], theme.text[2], theme.text[3])

	local plusBtn = createFlatButton(parent, "+", 22, 18, function()
		ns.db[key] = math.min(maxVal, (ns.db[key] or minVal) + step)
		controls["db." .. key]()
		if ns.RefreshGrid then ns.RefreshGrid() end
	end)
	plusBtn:SetPoint("TOPRIGHT", -10, yOffset + 3)

	local valTxt = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	valTxt:SetPoint("RIGHT", plusBtn, "LEFT", -6, 0)
	valTxt:SetWidth(42)
	valTxt:SetJustifyH("CENTER")
	valTxt:SetTextColor(theme.accent[1], theme.accent[2], theme.accent[3])

	local minusBtn = createFlatButton(parent, "-", 22, 18, function()
		ns.db[key] = math.max(minVal, (ns.db[key] or minVal) - step)
		controls["db." .. key]()
		if ns.RefreshGrid then ns.RefreshGrid() end
	end)
	minusBtn:SetPoint("RIGHT", valTxt, "LEFT", -6, 0)

	controls["db." .. key] = function()
		valTxt:SetText(tostring(ns.db[key] or minVal) .. (suffix or ""))
	end
end

local function syncControls()
	if not ns.db then return end
	for _, fn in pairs(controls) do fn() end
end

local function selectTab(which)
	local theme = T()
	if which == "help" then
		settingsPanel:Hide()
		helpPanel:Show()
		tabSettingsBtn.bg:SetColorTexture(theme.panel[1], theme.panel[2], theme.panel[3], 0.9)
		tabSettingsBtn.txt:SetTextColor(theme.textMuted[1], theme.textMuted[2], theme.textMuted[3])
		tabSettingsBtn.underline:Hide()
		tabHelpBtn.bg:SetColorTexture(theme.panelAlt[1], theme.panelAlt[2], theme.panelAlt[3], 1)
		tabHelpBtn.txt:SetTextColor(theme.accent[1], theme.accent[2], theme.accent[3])
		tabHelpBtn.underline:Show()
	else
		helpPanel:Hide()
		settingsPanel:Show()
		syncControls()
		tabSettingsBtn.bg:SetColorTexture(theme.panelAlt[1], theme.panelAlt[2], theme.panelAlt[3], 1)
		tabSettingsBtn.txt:SetTextColor(theme.accent[1], theme.accent[2], theme.accent[3])
		tabSettingsBtn.underline:Show()
		tabHelpBtn.bg:SetColorTexture(theme.panel[1], theme.panel[2], theme.panel[3], 0.9)
		tabHelpBtn.txt:SetTextColor(theme.textMuted[1], theme.textMuted[2], theme.textMuted[3])
		tabHelpBtn.underline:Hide()
	end
end

local function makeTab(parent, label, width, onClick)
	local theme = T()
	local b = createFlatButton(parent, label, width, 24, onClick)
	local ul = b:CreateTexture(nil, "OVERLAY")
	ul:SetPoint("BOTTOMLEFT", 0, 0)
	ul:SetPoint("BOTTOMRIGHT", 0, 0)
	ul:SetHeight(2)
	ul:SetColorTexture(theme.accent[1], theme.accent[2], theme.accent[3], 1)
	b.underline = ul
	return b
end

local function buildConfigFrame()
	local theme = T()
	local cfg = ns.classCfg
	local prettyClass = ns.playerClass:sub(1, 1) .. ns.playerClass:sub(2):lower()

	configFrame = CreateFrame("Frame", "EnemyGridConfigFrame", UIParent)
	configFrame:SetSize(376, 702)
	configFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
	configFrame:SetFrameStrata("DIALOG")
	configFrame:SetClampedToScreen(true)
	configFrame:SetMovable(true)
	configFrame:EnableMouse(true)
	configFrame:RegisterForDrag("LeftButton")
	configFrame:SetScript("OnDragStart", configFrame.StartMoving)
	configFrame:SetScript("OnDragStop", configFrame.StopMovingOrSizing)
	configFrame:Hide()

	if UISpecialFrames then
		table.insert(UISpecialFrames, "EnemyGridConfigFrame")
	end

	local shadow = configFrame:CreateTexture(nil, "BACKGROUND", nil, -2)
	shadow:SetPoint("TOPLEFT", -4, 4)
	shadow:SetPoint("BOTTOMRIGHT", 4, -5)
	shadow:SetColorTexture(theme.shadow[1], theme.shadow[2], theme.shadow[3], 0.60)

	local bg = configFrame:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(configFrame)
	bg:SetColorTexture(theme.bg[1], theme.bg[2], theme.bg[3], 0.98)
	ns.AddHairlineBorder(configFrame, theme.hairline[1], theme.hairline[2], theme.hairline[3], 0.22)

	local header = configFrame:CreateTexture(nil, "ARTWORK")
	header:SetPoint("TOPLEFT", 1, -1)
	header:SetPoint("TOPRIGHT", -1, -1)
	header:SetHeight(30)
	ns.ApplyHeaderGradient(header)

	local headerLine = configFrame:CreateTexture(nil, "OVERLAY")
	headerLine:SetPoint("TOPLEFT", 1, -31)
	headerLine:SetPoint("TOPRIGHT", -1, -31)
	headerLine:SetHeight(1)
	headerLine:SetColorTexture(theme.accent[1], theme.accent[2], theme.accent[3], 0.35)

	local title = configFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetPoint("LEFT", configFrame, "TOPLEFT", 12, -16)
	title:SetText("EnemyGrid  ·  " .. prettyClass)
	title:SetTextColor(theme.accent[1], theme.accent[2], theme.accent[3])

	local closeBtn = createFlatButton(configFrame, "x", 22, 20, function() configFrame:Hide() end)
	closeBtn:SetPoint("TOPRIGHT", -6, -6)

	tabSettingsBtn = makeTab(configFrame, "Settings", 110, function() selectTab("settings") end)
	tabSettingsBtn:SetPoint("TOPLEFT", 12, -40)

	tabHelpBtn = makeTab(configFrame, "Help & Controls", 124, function() selectTab("help") end)
	tabHelpBtn:SetPoint("LEFT", tabSettingsBtn, "RIGHT", 6, 0)

	---------------------------------------------------------------------------
	-- Settings Panel
	---------------------------------------------------------------------------
	settingsPanel = CreateFrame("Frame", nil, configFrame)
	settingsPanel:SetPoint("TOPLEFT", 0, -68)
	settingsPanel:SetPoint("BOTTOMRIGHT", 0, 8)

	local alertLabel = "Show 'Not Facing' alerts"
	if cfg.hasDeadzone and cfg.hasPet then
		alertLabel = "Show 'Not Facing', Deadzone & Mend Pet alerts"
	elseif cfg.hasPet then
		alertLabel = "Show 'Not Facing' & Low Pet HP alerts"
	end

	local displayCard = createCard(settingsPanel, "DISPLAY & FILTERS (SHARED)", -4, 272)
	createToggle(displayCard, "Show minimap toggle icon", "db", "minimapShown", -26)
	createToggle(displayCard, "Lock grid position", "db", "locked", -48)
	createToggle(displayCard, "Auto-hide when no enemies nearby", "db", "autoHideEmpty", -70)
	createToggle(displayCard, "Hide floating world nameplates (clean screen)", "db", "hideWorldPlates", -92)
	createToggle(displayCard, "Show matching 1-5 numbers over mobs in 3D", "db", "showWorldNumbers", -114)
	createToggle(displayCard, "Spotlight mob in 3D when hovering a square", "db", "hoverSpotlight", -136)
	createToggle(displayCard, "Show only enemies in range", "db", "inRangeOnly", -158)
	createToggle(displayCard, "Hide tapped / no-XP enemies", "db", "hideNoXP", -180)
	createToggle(displayCard, "Show tracked class debuff icons", "db", "showDebuffs", -202)
	createToggle(displayCard, alertLabel, "db", "showAlerts", -224)
	createToggle(displayCard, "Show bottom click-hint bar", "db", "showHints", -246)

	local clickCard = createCard(settingsPanel, "CLICK ACTIONS (" .. ns.playerClass .. ")", -284, 206)
	createToggle(clickCard, "Left-click: also " .. cfg.autoLabel, "cdb", "autoAttackOnLeft", -24)
	createToggle(clickCard, "Shift + Left: " .. cfg.shiftLabel, "cdb", "shiftAction", -46)
	createSpellInput(clickCard, "Right-Click Spell:", "rightClickSpell", -72)
	createSpellInput(clickCard, "Ctrl + Left-Click Spell:", "ctrlClickSpell", -136)

	local layoutCard = createCard(settingsPanel, "GRID LAYOUT", -498, 94)
	createStepper(layoutCard, "Max Enemies (Closest)", "maxEnemies", 1, 16, 1, "", -26)
	createStepper(layoutCard, "Grid Columns", "cols", 1, 8, 1, "", -48)
	createStepper(layoutCard, "Square Size", "cellSize", 44, 96, 4, "px", -70)

	local resetBtn = createFlatButton(settingsPanel, "Reset Position", 118, 24, function()
		if ns.ResetPosition then ns.ResetPosition() end
	end)
	resetBtn:SetPoint("BOTTOMLEFT", 12, 6)

	local testBtn = createFlatButton(settingsPanel, "Test Alert Banner", 126, 24, function()
		if ns.TriggerTestAlert then ns.TriggerTestAlert() end
	end)
	testBtn:SetPoint("LEFT", resetBtn, "RIGHT", 8, 0)

	---------------------------------------------------------------------------
	-- Help Panel
	---------------------------------------------------------------------------
	helpPanel = CreateFrame("Frame", nil, configFrame)
	helpPanel:SetPoint("TOPLEFT", 0, -68)
	helpPanel:SetPoint("BOTTOMRIGHT", 0, 8)
	helpPanel:Hide()

	local c1 = createCard(helpPanel, "CLICK CONTROLS (" .. ns.playerClass .. ")", -4, 96)
	local t1 = c1:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	t1:SetPoint("TOPLEFT", 10, -24); t1:SetPoint("BOTTOMRIGHT", -10, 8)
	t1:SetJustifyH("LEFT"); t1:SetJustifyV("TOP"); t1:SetSpacing(3)
	t1:SetTextColor(theme.textDim[1], theme.textDim[2], theme.textDim[3])
	t1:SetText(
		"|cffffffffLeft-click:|r Target enemy (+ " .. cfg.autoLabel .. " if enabled)\n" ..
		"|cffffffffRight-click:|r Target + Right-click spell (" .. (cfg.defaultRight ~= "" and cfg.defaultRight or "custom") .. ")\n" ..
		"|cffffffffShift + Left:|r " .. cfg.shiftLabel .. "\n" ..
		"|cffffffffCtrl + Left:|r Target + Ctrl spell (" .. (cfg.defaultCtrl ~= "" and cfg.defaultCtrl or "custom") .. ")"
	)

	local c2 = createCard(helpPanel, "COLORS & BADGES", -108, 152)
	local t2 = c2:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	t2:SetPoint("TOPLEFT", 10, -24); t2:SetPoint("BOTTOMRIGHT", -10, 8)
	t2:SetJustifyH("LEFT"); t2:SetJustifyV("TOP"); t2:SetSpacing(3)
	t2:SetTextColor(theme.textDim[1], theme.textDim[2], theme.textDim[3])
	t2:SetText(
		"|cff6bd999Green Border:|r Valid XP target in range\n" ..
		"|cfff57373Pulsing Red (AGGRO):|r Mob is attacking YOU\n" ..
		"|cff94c9ffBlue Border:|r Mob is attacking your Pet\n" ..
		"|cfffabf4dOrange (CLOSE / GAP):|r Deadzone (Hunter) or gap-closer range (Melee)\n" ..
		"|cff999999Gray (TAG / LOW):|r Tapped or trivial (No XP)\n" ..
		"|cffe6ba66Gold Ring:|r Current target  |cff94c9ffPET:|r Pet's target  |cffe6ba66FOCUS:|r Party target\n" ..
		"|cffb3b8c7LCK:|r Appeared mid-combat (becomes clickable after combat)"
	)

	local c3 = createCard(helpPanel, "NOTES & COMMANDS", -268, 162)
	local t3 = c3:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	t3:SetPoint("TOPLEFT", 10, -24); t3:SetPoint("BOTTOMRIGHT", -10, 8)
	t3:SetJustifyH("LEFT"); t3:SetJustifyV("TOP"); t3:SetSpacing(3)
	t3:SetTextColor(theme.textDim[1], theme.textDim[2], theme.textDim[3])
	t3:SetText(
		"- Hover any square to spotlight that exact mob in 3D.\n" ..
		"- Click actions are saved per class so alts never overwrite each other.\n" ..
		"- |cff6bd999Green dot|r = out of combat (grid updates click targets).\n" ..
		"- |cfff57373Red dot|r = in combat (HP, aggro, debuffs & gray-out update live).\n\n" ..
		"|cffe6ba66Slash:|r /eg  |  /eg help  |  /eg toggle  |  /eg lock  |  /eg np  |  /eg reset"
	)
end

function ns.OpenConfig(tab)
	if not configFrame then
		buildConfigFrame()
	end
	if configFrame:IsShown() and tab == nil then
		configFrame:Hide()
		return
	end
	selectTab(tab or "settings")
	configFrame:Show()
end

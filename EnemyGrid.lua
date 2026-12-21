-- EnemyGrid: Multi-class clickable nearby-enemy grid for WoW Forever (Interface 16001)
-- Polestar-inspired Dusk UI, per-class spells/debuffs/range, no-XP gray-out,
-- aggro/pet/party-focus badges, alerts, and 3D hover spotlight.

local ADDON_NAME, ns = ...
EnemyGridNS = ns

-- Polestar-inspired Dusk palette: deep navy grounds, 1px hairlines, warm gold accent
local THEME = {
	accent     = { 0.90, 0.73, 0.40, 1.00 },
	bg         = { 0.095, 0.115, 0.178, 0.95 },
	panel      = { 0.110, 0.133, 0.203, 0.98 },
	panelAlt   = { 0.139, 0.166, 0.249, 1.00 },
	sky        = { 0.156, 0.196, 0.329, 0.98 },
	hairline   = { 1.00, 1.00, 1.00, 0.14 },
	hairStrong = { 1.00, 1.00, 1.00, 0.24 },
	text       = { 0.967, 0.974, 0.991, 1.00 },
	textDim    = { 0.765, 0.793, 0.868, 1.00 },
	textMuted  = { 0.606, 0.637, 0.726, 1.00 },
	success    = { 0.42, 0.85, 0.60, 1.00 },
	warning    = { 0.98, 0.75, 0.30, 1.00 },
	danger     = { 0.96, 0.45, 0.45, 1.00 },
	pet        = { 0.58, 0.79, 1.00, 1.00 },
	rare       = { 1.00, 0.50, 0.32, 1.00 },
	shadow     = { 0.00, 0.00, 0.02, 0.55 },
}
ns.THEME = THEME

function ns.ApplyHeaderGradient(tex)
	tex:SetColorTexture(1, 1, 1, 1)
	if tex.SetGradient and CreateColor then
		local ok = pcall(function()
			tex:SetGradient("VERTICAL",
				CreateColor(THEME.panel[1], THEME.panel[2], THEME.panel[3], THEME.panel[4]),
				CreateColor(THEME.sky[1], THEME.sky[2], THEME.sky[3], THEME.sky[4])
			)
		end)
		if ok then return end
	end
	tex:SetColorTexture(THEME.sky[1], THEME.sky[2], THEME.sky[3], THEME.sky[4])
end

function ns.AddHairlineBorder(frame, r, g, b, a)
	local cr, cg, cb, ca = r or THEME.hairline[1], g or THEME.hairline[2], b or THEME.hairline[3], a or THEME.hairline[4]
	local function edge()
		local t = frame:CreateTexture(nil, "OVERLAY")
		t:SetColorTexture(cr, cg, cb, ca)
		return t
	end
	local top, bot, left, right = edge(), edge(), edge(), edge()
	top:SetPoint("TOPLEFT", 0, 0); top:SetPoint("TOPRIGHT", 0, 0); top:SetHeight(1)
	bot:SetPoint("BOTTOMLEFT", 0, 0); bot:SetPoint("BOTTOMRIGHT", 0, 0); bot:SetHeight(1)
	left:SetPoint("TOPLEFT", 0, 0); left:SetPoint("BOTTOMLEFT", 0, 0); left:SetWidth(1)
	right:SetPoint("TOPRIGHT", 0, 0); right:SetPoint("BOTTOMRIGHT", 0, 0); right:SetWidth(1)
	return { top, bot, left, right }
end

-------------------------------------------------------------------------------
-- Per-Class Definitions (Range, Debuffs, Pet/Deadzone, Click Defaults & Presets)
-------------------------------------------------------------------------------

local CLASS_CONFIG = {
	HUNTER = {
		isMelee = false,
		hasDeadzone = true,
		hasPet = true,
		petAlertText = "Mend Pet!",
		autoLabel = "Auto Shot",
		autoMacro = "/cast !Auto Shot",
		rangedSpells = { 3044, 1978, 5116, 75, 1130 },
		meleeSpells = { 2973, 2974 },
		debuffs = {
			{ id = 1130, fallbackIcon = 132212 }, -- Hunter's Mark
			{ id = 1978, fallbackIcon = 132204 }, -- Serpent Sting
			{ id = 5116, fallbackIcon = 135860 }, -- Concussive Shot
		},
		defaultRight = "Hunter's Mark",
		defaultCtrl = "Concussive Shot",
		shiftLabel = "Hunter's Mark + Pet Attack",
		shiftShort = "Mark+Pet",
		shiftSpell = "Hunter's Mark",
		shiftPet = true,
		presets = {
			{ label = "Mark", spell = "Hunter's Mark" },
			{ label = "Conc", spell = "Concussive Shot" },
			{ label = "Sting", spell = "Serpent Sting" },
			{ label = "Arcane", spell = "Arcane Shot" },
			{ label = "Off", spell = "" },
		},
	},
	WARLOCK = {
		isMelee = false,
		hasDeadzone = false,
		hasPet = true,
		petAlertText = "Health Funnel!",
		autoLabel = "Shoot (Wand)",
		autoMacro = "/cast !Shoot",
		rangedSpells = { 686, 172, 980, 348 },
		meleeSpells = {},
		debuffs = {
			{ id = 172, fallbackIcon = 136118 }, -- Corruption
			{ id = 980, fallbackIcon = 136139 }, -- Curse of Agony
			{ id = 348, fallbackIcon = 135817 }, -- Immolate
		},
		defaultRight = "Corruption",
		defaultCtrl = "Curse of Agony",
		shiftLabel = "Corruption + Pet Attack",
		shiftShort = "Corr+Pet",
		shiftSpell = "Corruption",
		shiftPet = true,
		presets = {
			{ label = "Corrupt", spell = "Corruption" },
			{ label = "Agony", spell = "Curse of Agony" },
			{ label = "Immo", spell = "Immolate" },
			{ label = "Fear", spell = "Fear" },
			{ label = "Off", spell = "" },
		},
	},
	MAGE = {
		isMelee = false,
		hasDeadzone = false,
		hasPet = false,
		autoLabel = "Shoot (Wand)",
		autoMacro = "/cast !Shoot",
		rangedSpells = { 133, 116, 2136, 118 },
		meleeSpells = {},
		debuffs = {
			{ id = 116, fallbackIcon = 135846 }, -- Frostbolt
			{ id = 122, fallbackIcon = 135848 }, -- Frost Nova
			{ id = 118, fallbackIcon = 136071 }, -- Polymorph
		},
		defaultRight = "Frostbolt",
		defaultCtrl = "Polymorph",
		shiftLabel = "Target + Fire Blast",
		shiftShort = "FBlast",
		shiftSpell = "Fire Blast",
		shiftPet = false,
		presets = {
			{ label = "Frost", spell = "Frostbolt" },
			{ label = "Fire", spell = "Fireball" },
			{ label = "Blast", spell = "Fire Blast" },
			{ label = "Poly", spell = "Polymorph" },
			{ label = "Off", spell = "" },
		},
	},
	PRIEST = {
		isMelee = false,
		hasDeadzone = false,
		hasPet = false,
		autoLabel = "Shoot (Wand)",
		autoMacro = "/cast !Shoot",
		rangedSpells = { 585, 589, 8092 },
		meleeSpells = {},
		debuffs = {
			{ id = 589, fallbackIcon = 136207 }, -- Shadow Word: Pain
			{ id = 15407, fallbackIcon = 136208 }, -- Mind Flay
			{ id = 8122, fallbackIcon = 136184 }, -- Psychic Scream
		},
		defaultRight = "Shadow Word: Pain",
		defaultCtrl = "Mind Blast",
		shiftLabel = "Target + Smite",
		shiftShort = "Smite",
		shiftSpell = "Smite",
		shiftPet = false,
		presets = {
			{ label = "SW:P", spell = "Shadow Word: Pain" },
			{ label = "Blast", spell = "Mind Blast" },
			{ label = "Smite", spell = "Smite" },
			{ label = "Flay", spell = "Mind Flay" },
			{ label = "Off", spell = "" },
		},
	},
	DRUID = {
		isMelee = false,
		hasDeadzone = false,
		hasPet = false,
		autoLabel = "Auto Attack",
		autoMacro = "/startattack",
		rangedSpells = { 5176, 8921, 770, 339 },
		meleeSpells = { 6807, 1082 },
		debuffs = {
			{ id = 8921, fallbackIcon = 136096 }, -- Moonfire
			{ id = 770, fallbackIcon = 136033 }, -- Faerie Fire
			{ id = 339, fallbackIcon = 136100 }, -- Entangling Roots
		},
		defaultRight = "Moonfire",
		defaultCtrl = "Faerie Fire",
		shiftLabel = "Target + Entangling Roots",
		shiftShort = "Roots",
		shiftSpell = "Entangling Roots",
		shiftPet = false,
		presets = {
			{ label = "Moon", spell = "Moonfire" },
			{ label = "Faerie", spell = "Faerie Fire" },
			{ label = "Wrath", spell = "Wrath" },
			{ label = "Roots", spell = "Entangling Roots" },
			{ label = "Off", spell = "" },
		},
	},
	SHAMAN = {
		isMelee = false,
		hasDeadzone = false,
		hasPet = false,
		autoLabel = "Auto Attack",
		autoMacro = "/startattack",
		rangedSpells = { 403, 8050, 8042, 8056 },
		meleeSpells = {},
		debuffs = {
			{ id = 8050, fallbackIcon = 135813 }, -- Flame Shock
			{ id = 8056, fallbackIcon = 135849 }, -- Frost Shock
		},
		defaultRight = "Flame Shock",
		defaultCtrl = "Earth Shock",
		shiftLabel = "Target + Frost Shock",
		shiftShort = "FShock",
		shiftSpell = "Frost Shock",
		shiftPet = false,
		presets = {
			{ label = "Flame", spell = "Flame Shock" },
			{ label = "Earth", spell = "Earth Shock" },
			{ label = "Frost", spell = "Frost Shock" },
			{ label = "Bolt", spell = "Lightning Bolt" },
			{ label = "Off", spell = "" },
		},
	},
	WARRIOR = {
		isMelee = true,
		hasDeadzone = false,
		hasPet = false,
		autoLabel = "Auto Attack",
		autoMacro = "/startattack",
		rangedSpells = { 100, 355 }, -- Charge, Taunt
		meleeSpells = { 78, 772, 1715 }, -- Heroic Strike, Rend, Hamstring
		debuffs = {
			{ id = 772, fallbackIcon = 132155 }, -- Rend
			{ id = 1715, fallbackIcon = 132316 }, -- Hamstring
			{ id = 1160, fallbackIcon = 132366 }, -- Demoralizing Shout
		},
		defaultRight = "Charge",
		defaultCtrl = "Taunt",
		shiftLabel = "Target + Hamstring",
		shiftShort = "Hamstr",
		shiftSpell = "Hamstring",
		shiftPet = false,
		presets = {
			{ label = "Charge", spell = "Charge" },
			{ label = "Taunt", spell = "Taunt" },
			{ label = "Rend", spell = "Rend" },
			{ label = "Hamstr", spell = "Hamstring" },
			{ label = "Off", spell = "" },
		},
	},
	ROGUE = {
		isMelee = true,
		hasDeadzone = false,
		hasPet = false,
		autoLabel = "Auto Attack",
		autoMacro = "/startattack",
		rangedSpells = { 6770 }, -- Sap
		meleeSpells = { 1752, 1776, 1943 }, -- Sinister Strike, Gouge, Rupture
		debuffs = {
			{ id = 1943, fallbackIcon = 132302 }, -- Rupture
			{ id = 703, fallbackIcon = 132297 }, -- Garrote
			{ id = 1776, fallbackIcon = 132155 }, -- Gouge
		},
		defaultRight = "Sinister Strike",
		defaultCtrl = "Gouge",
		shiftLabel = "Target + Sap",
		shiftShort = "Sap",
		shiftSpell = "Sap",
		shiftPet = false,
		presets = {
			{ label = "Sinist", spell = "Sinister Strike" },
			{ label = "Gouge", spell = "Gouge" },
			{ label = "Sap", spell = "Sap" },
			{ label = "Kick", spell = "Kick" },
			{ label = "Off", spell = "" },
		},
	},
	PALADIN = {
		isMelee = true,
		hasDeadzone = false,
		hasPet = false,
		autoLabel = "Auto Attack",
		autoMacro = "/startattack",
		rangedSpells = { 20271, 853 }, -- Judgement, Hammer of Justice
		meleeSpells = { 20271 },
		debuffs = {
			{ id = 853, fallbackIcon = 135963 }, -- Hammer of Justice
			{ id = 20185, fallbackIcon = 135959 }, -- Judgement of Light
			{ id = 20186, fallbackIcon = 135960 }, -- Judgement of Wisdom
		},
		defaultRight = "Judgement",
		defaultCtrl = "Hammer of Justice",
		shiftLabel = "Target + Exorcism",
		shiftShort = "Exorc",
		shiftSpell = "Exorcism",
		shiftPet = false,
		presets = {
			{ label = "Judge", spell = "Judgement" },
			{ label = "HoJ", spell = "Hammer of Justice" },
			{ label = "Exorc", spell = "Exorcism" },
			{ label = "Cleanse", spell = "Cleanse" },
			{ label = "Off", spell = "" },
		},
	},
}

local DEFAULT_CLASS_CFG = {
	isMelee = false,
	hasDeadzone = false,
	hasPet = false,
	autoLabel = "Auto Attack",
	autoMacro = "/startattack",
	rangedSpells = {},
	meleeSpells = {},
	debuffs = {},
	defaultRight = "",
	defaultCtrl = "",
	shiftLabel = "Target + Auto Attack",
	shiftShort = "Attack",
	shiftSpell = "",
	shiftPet = false,
	presets = {
		{ label = "Off", spell = "" },
	},
}

local playerClass = select(2, UnitClass("player")) or "WARRIOR"
local classCfg = CLASS_CONFIG[playerClass] or DEFAULT_CLASS_CFG
ns.playerClass = playerClass
ns.classCfg = classCfg

local MAX_CELLS = 16
local UPDATE_INTERVAL = 0.15

local DEFAULTS = {
	shown = true,
	locked = false,
	autoHideEmpty = false,
	cols = 5,
	maxEnemies = 5,
	cellSize = 68,
	spacing = 4,
	inRangeOnly = false,
	hideNoXP = false,
	hideWorldPlates = true,
	showDebuffs = true,
	showAlerts = true,
	showHints = true,
	hoverSpotlight = true,
	showWorldNumbers = false,
	minimapShown = true,
	minimapAngle = 220,
	point = "CENTER",
	relPoint = "CENTER",
	x = 0,
	y = -180,
}

ns.DEFAULTS = DEFAULTS

local db, cdb -- db = shared layout/filters; cdb = per-class click spells
local mainFrame, headerFrame, statusDot, titleText, lockBtn, npWarnBtn, hintBar, hintText, alertFrame, alertText, minimapBtn
local visualCells = {}
local secureCells = {}
local secureCache = {}
local activeEntries = {}
local hoveredCellIndex = nil
local worldBadges = {}
local elapsedAccum = 0
local facingAlertUntil = 0

-------------------------------------------------------------------------------
-- Safe API helpers (guards WoW Forever / 16001 secret values)
-------------------------------------------------------------------------------

local function isSecret(v)
	return v ~= nil and issecretvalue ~= nil and issecretvalue(v)
end

local function safeVal(v)
	if isSecret(v) then return nil end
	return v
end

local function safeBool(v)
	if isSecret(v) then return nil end
	return v and true or false
end

local function inCombat()
	return InCombatLockdown and InCombatLockdown() or false
end
ns.InCombat = inCombat

local function getSpellNameByID(spellID)
	if C_Spell and C_Spell.GetSpellName then
		return safeVal(C_Spell.GetSpellName(spellID))
	elseif GetSpellInfo then
		local name = GetSpellInfo(spellID)
		return safeVal(name)
	end
	return nil
end

local function isSpellKnownSafe(spellID)
	if C_SpellBook and C_SpellBook.IsSpellKnown then
		return safeBool(C_SpellBook.IsSpellKnown(spellID)) or false
	elseif IsSpellKnown then
		return safeBool(IsSpellKnown(spellID)) or false
	elseif IsPlayerSpell then
		return safeBool(IsPlayerSpell(spellID)) or false
	end
	return false
end

local function checkSpellInRange(spellID, unit)
	if C_Spell and C_Spell.IsSpellInRange then
		local ok, res = pcall(C_Spell.IsSpellInRange, spellID, unit)
		if ok then
			local v = safeVal(res)
			if v ~= nil then return v == true or v == 1 end
		end
	end
	if IsSpellInRange then
		local name = getSpellNameByID(spellID)
		if name then
			local ok, res = pcall(IsSpellInRange, name, unit)
			if ok then
				local v = safeVal(res)
				if v ~= nil then return v == 1 or v == true end
			end
		end
	end
	return nil
end

-- Returns: rangeState ("inrange", "deadzone", "gap", "oor", "unknown") and distTier (1=closest .. 5=farthest)
local function getUnitRangeState(unit)
	local distTier = 5
	if CheckInteractDistance then
		local ok3, c3 = pcall(CheckInteractDistance, unit, 3) -- ~9.9 yds
		if ok3 and safeVal(c3) then
			distTier = 1
		else
			local ok2, c2 = pcall(CheckInteractDistance, unit, 2) -- ~11.1 yds
			if ok2 and safeVal(c2) then
				distTier = 2
			else
				local ok4, c4 = pcall(CheckInteractDistance, unit, 4) -- ~28 yds
				if ok4 and safeVal(c4) then
					distTier = 3
				end
			end
		end
	end

	-- Check melee spells first for melee classes
	local inMelee = false
	local anyMeleeChecked = false
	for i = 1, #classCfg.meleeSpells do
		local id = classCfg.meleeSpells[i]
		if isSpellKnownSafe(id) then
			local res = checkSpellInRange(id, unit)
			if res ~= nil then
				anyMeleeChecked = true
				if res then inMelee = true; break end
			end
		end
	end

	if classCfg.isMelee then
		if inMelee or (not anyMeleeChecked and distTier == 1) then
			return "inrange", 1
		end
		-- Check gap-closer / ranged pull spells (e.g. Charge, Taunt, Judgement)
		for i = 1, #classCfg.rangedSpells do
			local id = classCfg.rangedSpells[i]
			if isSpellKnownSafe(id) and checkSpellInRange(id, unit) == true then
				return "gap", math.min(distTier, 3)
			end
		end
		return "oor", distTier
	end

	-- Ranged classes (Hunter + Casters)
	local anyRangedChecked = false
	for i = 1, #classCfg.rangedSpells do
		local id = classCfg.rangedSpells[i]
		if id == 75 or isSpellKnownSafe(id) then
			local res = checkSpellInRange(id, unit)
			if res ~= nil then
				anyRangedChecked = true
				if res then
					if distTier > 4 then distTier = 4 end
					return "inrange", distTier
				end
			end
		end
	end

	if classCfg.hasDeadzone then
		if inMelee or distTier == 1 then
			return "deadzone", 1
		end
	elseif distTier <= 3 then
		-- Casters have no deadzone: close enemies are still in range
		return "inrange", distTier
	end

	if anyRangedChecked then
		return "oor", 5
	end
	return "unknown", distTier
end

local function isUnitNoXP(unit)
	local tapped = false
	local trivial = false
	if UnitIsTapDenied then
		tapped = safeBool(UnitIsTapDenied(unit)) or false
	end
	if UnitIsTrivial then
		trivial = safeBool(UnitIsTrivial(unit)) or false
	end
	return (tapped or trivial), tapped, trivial
end

local function safeUnitIsUnit(u1, u2)
	if not UnitIsUnit then return false end
	local ok, res = pcall(UnitIsUnit, u1, u2)
	return ok and (safeBool(res) or false)
end

local function getAggroAndPetState(unit)
	local unitTarget = unit .. "target"
	local aggroPlayer = false
	local aggroPet = false
	local petTarget = false
	local partyFocus = 0

	if safeBool(UnitExists(unitTarget)) then
		aggroPlayer = safeUnitIsUnit(unitTarget, "player")
		if not aggroPlayer and safeBool(UnitExists("pet")) then
			aggroPet = safeUnitIsUnit(unitTarget, "pet")
		end
	end

	if safeBool(UnitExists("pettarget")) then
		petTarget = safeUnitIsUnit(unit, "pettarget")
	end

	if IsInGroup and IsInGroup() then
		for p = 1, 4 do
			local pt = "party" .. p .. "target"
			if safeBool(UnitExists(pt)) and safeUnitIsUnit(unit, pt) then
				partyFocus = partyFocus + 1
			end
		end
	end

	return aggroPlayer, aggroPet, petTarget, partyFocus
end

local trackedNamesInitialized = false
local function ensureTrackedDebuffNames()
	if trackedNamesInitialized then return end
	trackedNamesInitialized = true
	for i = 1, #classCfg.debuffs do
		classCfg.debuffs[i].name = getSpellNameByID(classCfg.debuffs[i].id)
	end
end

local function scanUnitDebuffs(unit)
	if not db or not db.showDebuffs or #classCfg.debuffs == 0 then return nil end
	ensureTrackedDebuffNames()

	local found = {}
	local now = GetTime()

	if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
		for i = 1, 40 do
			local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, "HARMFUL")
			if not ok or not aura then break end
			local aName = safeVal(aura.name)
			if aName then
				local aIcon = safeVal(aura.icon)
				local expTime = safeVal(aura.expirationTime) or 0
				for t = 1, #classCfg.debuffs do
					local spec = classCfg.debuffs[t]
					if spec.name and aName == spec.name then
						found[t] = {
							icon = aIcon or spec.fallbackIcon,
							remain = (expTime > now) and (expTime - now) or 0,
						}
					end
				end
			end
		end
	elseif UnitDebuff then
		for i = 1, 40 do
			local ok, aName, aIcon, _, _, _, expTime = pcall(UnitDebuff, unit, i)
			aName = ok and safeVal(aName) or nil
			if not aName then break end
			aIcon = safeVal(aIcon)
			expTime = safeVal(expTime) or 0
			for t = 1, #classCfg.debuffs do
				local spec = classCfg.debuffs[t]
				if spec.name and aName == spec.name then
					found[t] = {
						icon = aIcon or spec.fallbackIcon,
						remain = (expTime > now) and (expTime - now) or 0,
					}
				end
			end
		end
	end

	return found
end

local function getClassificationTag(unit)
	if not UnitClassification then return "" end
	local cls = safeVal(UnitClassification(unit))
	if cls == "worldboss" then return "B" end
	if cls == "rareelite" then return "R+" end
	if cls == "elite" then return "+" end
	if cls == "rare" then return "R" end
	return ""
end

-------------------------------------------------------------------------------
-- 3D World Hover Spotlight & Optional Number Badges
-------------------------------------------------------------------------------

local function getOrCreateWorldBadge(plate)
	local badge = worldBadges[plate]
	if badge then return badge end
	badge = CreateFrame("Frame", nil, plate)
	badge:SetSize(22, 22)
	badge:SetPoint("CENTER", plate, "CENTER", 0, 8)
	badge:SetFrameStrata("HIGH")

	local bg = badge:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(badge)
	bg:SetColorTexture(THEME.bg[1], THEME.bg[2], THEME.bg[3], 0.88)
	badge.bg = bg

	ns.AddHairlineBorder(badge, THEME.accent[1], THEME.accent[2], THEME.accent[3], 0.75)

	local txt = badge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	local fp = txt:GetFont()
	if fp then txt:SetFont(fp, 11, "OUTLINE") end
	txt:SetPoint("CENTER", 0, 0)
	txt:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
	badge.txt = txt

	local arrow = badge:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	local afp = arrow:GetFont()
	if afp then arrow:SetFont(afp, 14, "OUTLINE") end
	arrow:SetPoint("TOP", badge, "BOTTOM", 0, 2)
	arrow:SetText("v")
	arrow:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
	arrow:Hide()
	badge.arrow = arrow

	badge:Hide()
	worldBadges[plate] = badge
	return badge
end

local function updateWorldBadges(count)
	for _, badge in pairs(worldBadges) do
		if badge and badge:IsShown() then badge:Hide() end
	end

	if not db or (not db.showWorldNumbers and not db.hoverSpotlight) then return end
	if not C_NamePlate or not C_NamePlate.GetNamePlateForUnit then return end

	for i = 1, count do
		local entry = activeEntries[i]
		if entry and entry.unit then
			local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, entry.unit)
			if ok and plate and not (plate.IsForbidden and plate:IsForbidden()) then
				local isHovered = (hoveredCellIndex == i) and db.hoverSpotlight
				local showNum = db.showWorldNumbers
				if isHovered or showNum then
					local badge = getOrCreateWorldBadge(plate)
					badge.txt:SetText(tostring(i))
					if isHovered then
						badge:SetSize(28, 28)
						badge.bg:SetColorTexture(THEME.accent[1], THEME.accent[2], THEME.accent[3], 0.96)
						badge.txt:SetTextColor(0.05, 0.06, 0.09)
						badge.arrow:Show()
						badge:SetAlpha(1.0)
					else
						badge:SetSize(18, 18)
						badge.bg:SetColorTexture(THEME.bg[1], THEME.bg[2], THEME.bg[3], 0.85)
						if entry.noXP then
							badge.txt:SetTextColor(0.60, 0.60, 0.60)
							badge:SetAlpha(0.55)
						else
							badge.txt:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
							badge:SetAlpha(0.92)
						end
						badge.arrow:Hide()
					end
					badge:Show()
				end
			end
		end
	end
end

local function isRaidTargetChild(uf, child)
	if not child then return false end
	if uf.RaidTargetFrame and child == uf.RaidTargetFrame then return true end
	if uf.raidTargetIcon and child == uf.raidTargetIcon then return true end
	local n = child.GetName and child:GetName()
	if type(n) == "string" and n:find("RaidTarget", 1, true) then return true end
	return false
end

local function applyRaidIconTexture(tex, rawIdx)
	if rawIdx == nil then
		tex:Hide()
		return
	end
	if tex.SetSpriteSheetCell then
		local ok = pcall(tex.SetSpriteSheetCell, tex, rawIdx, 4, 4, 64, 64)
		if ok then
			tex:Show()
			return
		end
	end
	local idx = safeVal(rawIdx)
	if type(idx) == "number" and idx >= 1 and idx <= 8 then
		local col = (idx - 1) % 4
		local row = math.floor((idx - 1) / 4)
		tex:SetTexCoord(col * 0.25, (col + 1) * 0.25, row * 0.25, (row + 1) * 0.25)
		tex:Show()
	else
		tex:Hide()
	end
end

local function applyWorldNameplateVisibility()
	if not db or not C_NamePlate or not C_NamePlate.GetNamePlates then return end
	local plates = C_NamePlate.GetNamePlates()
	if not plates then return end

	-- Only hide world nameplate bars when EnemyGrid itself is shown AND hideWorldPlates is enabled
	local hidePlates = (db.shown == true) and (db.hideWorldPlates == true)
	local targetAlpha = hidePlates and 0 or 1

	for i = 1, #plates do
		local p = plates[i]
		if p and not (p.IsForbidden and p:IsForbidden()) then
			local unit = p.namePlateUnitToken or (p.UnitFrame and p.UnitFrame.unit)
			if type(unit) == "string" and safeBool(UnitCanAttack("player", unit)) then
				local uf = p.UnitFrame
				if uf and not (uf.IsForbidden and uf:IsForbidden()) then
					-- Keep UnitFrame itself at alpha 1 so RaidTargetFrame (Skull/Diamond/etc.) is NEVER hidden
					if uf.SetAlpha then pcall(uf.SetAlpha, uf, 1) end
					local children = { uf:GetChildren() }
					for c = 1, #children do
						local child = children[c]
						if child and not (child.IsForbidden and child:IsForbidden()) and not isRaidTargetChild(uf, child) then
							if child.SetAlpha then pcall(child.SetAlpha, child, targetAlpha) end
						end
					end
					local regions = { uf:GetRegions() }
					for r = 1, #regions do
						local reg = regions[r]
						if reg and not (reg.IsForbidden and reg:IsForbidden()) and not isRaidTargetChild(uf, reg) then
							if reg.SetAlpha then pcall(reg.SetAlpha, reg, targetAlpha) end
						end
					end
				end
			end
		end
	end
end

-------------------------------------------------------------------------------
-- Enemy Collection & Sorting
-------------------------------------------------------------------------------

local function collectEnemyNameplates()
	local units = {}
	local seenUnits = {}
	local seenGUIDs = {}

	local function isAlreadyAdded(unit, guid)
		if guid and seenGUIDs[guid] then return true end
		for j = 1, #units do
			if safeUnitIsUnit(unit, units[j].unit) then return true end
		end
		return false
	end

	local function tryAddUnit(unit)
		if type(unit) ~= "string" or seenUnits[unit] then return end
		seenUnits[unit] = true

		if not safeBool(UnitExists(unit)) then return end
		if safeBool(UnitIsDead(unit)) == true then return end
		if UnitIsDeadOrGhost and safeBool(UnitIsDeadOrGhost(unit)) == true then return end
		local canAttack = safeBool(UnitCanAttack("player", unit))
		if canAttack == false then return end

		local rawHP = UnitHealth(unit)
		local rawHPMax = UnitHealthMax(unit)
		local hp = safeVal(rawHP)
		local hpMax = safeVal(rawHPMax)
		if hp ~= nil and hp <= 0 then return end

		local rawName = UnitName(unit)
		if rawName == nil then return end
		local name = safeVal(rawName)
		if name == "" then return end

		local guid = safeVal(UnitGUID(unit))
		if isAlreadyAdded(unit, guid) then return end
		if guid then seenGUIDs[guid] = true end

		local noXP, tapped, trivial = isUnitNoXP(unit)
		if db.hideNoXP and noXP then return end

		local rangeState, distTier = getUnitRangeState(unit)
		if db.inRangeOnly and rangeState == "oor" then return end

		local hpPct = (hp and hpMax and hpMax > 0) and (hp / hpMax) or 1
		local level = safeVal(UnitLevel(unit)) or 0
		local aggroPlayer, aggroPet, petTarget, partyFocus = getAggroAndPetState(unit)

		units[#units + 1] = {
			unit = unit,
			guid = guid,
			name = name,
			rawName = rawName,
			noXP = noXP,
			tapped = tapped,
			trivial = trivial,
			rangeState = rangeState,
			distTier = distTier or 5,
			rawHP = rawHP,
			rawHPMax = rawHPMax,
			hp = hp,
			hpMax = hpMax,
			hpPct = hpPct,
			level = level,
			clsTag = getClassificationTag(unit),
			aggroPlayer = aggroPlayer,
			aggroPet = aggroPet,
			petTarget = petTarget,
			partyFocus = partyFocus or 0,
		}
	end

	if C_NamePlate and C_NamePlate.GetNamePlates then
		local plates = C_NamePlate.GetNamePlates()
		if plates then
			for i = 1, #plates do
				local p = plates[i]
				local unit = p.namePlateUnitToken or (p.UnitFrame and p.UnitFrame.unit)
				tryAddUnit(unit)
			end
		end
	end

	for i = 1, 40 do
		tryAddUnit("nameplate" .. i)
	end

	local tGuid = safeVal(UnitGUID("target"))
	if tGuid or #units == 0 then
		tryAddUnit("target")
	end

	table.sort(units, function(a, b)
		if a.noXP ~= b.noXP then return not a.noXP end
		if a.distTier ~= b.distTier then return a.distTier < b.distTier end
		if a.hpPct ~= b.hpPct then return a.hpPct < b.hpPct end
		local an, bn = a.name or "", b.name or ""
		if an ~= bn then return an < bn end
		return a.unit < b.unit
	end)

	return units
end

-------------------------------------------------------------------------------
-- Per-Class Click Macros
-------------------------------------------------------------------------------

local function buildLeftMacro(name)
	local lines = {
		"/cleartarget [dead]",
		"/targetexact " .. name,
	}
	if cdb.autoAttackOnLeft and classCfg.autoMacro then
		lines[#lines + 1] = classCfg.autoMacro
	end
	return table.concat(lines, "\n")
end

local function buildRightMacro(name)
	local spell = cdb.rightClickSpell
	if not spell or spell == "" then return nil end
	return table.concat({
		"/cleartarget [dead]",
		"/targetexact " .. name,
		"/cast " .. spell,
	}, "\n")
end

local function buildShiftLeftMacro(name)
	if not cdb.shiftAction then return nil end
	local lines = {
		"/cleartarget [dead]",
		"/targetexact " .. name,
	}
	if classCfg.shiftSpell and classCfg.shiftSpell ~= "" then
		lines[#lines + 1] = "/cast " .. classCfg.shiftSpell
	end
	if classCfg.shiftPet then
		lines[#lines + 1] = "/petattack"
	elseif not classCfg.shiftSpell or classCfg.shiftSpell == "" then
		lines[#lines + 1] = "/startattack"
	end
	return table.concat(lines, "\n")
end

local function buildCtrlLeftMacro(name)
	local spell = cdb.ctrlClickSpell
	if not spell or spell == "" then return nil end
	return table.concat({
		"/cleartarget [dead]",
		"/targetexact " .. name,
		"/cast " .. spell,
	}, "\n")
end

-------------------------------------------------------------------------------
-- Alert Banner ("Not Facing" / Low Pet HP / Hunter Deadzone)
-------------------------------------------------------------------------------

local function updateAlertBanner()
	if not alertFrame or not db then return end
	if not db.showAlerts then
		alertFrame:Hide()
		return
	end

	local now = GetTime()
	if now < facingAlertUntil then
		alertText:SetText("TURN! Target is behind you")
		alertFrame.bg:SetColorTexture(0.75, 0.14, 0.14, 0.94)
		alertFrame:Show()
		return
	end

	if classCfg.hasPet and safeBool(UnitExists("pet")) and not safeBool(UnitIsDead("pet")) then
		local pHP = safeVal(UnitHealth("pet"))
		local pMax = safeVal(UnitHealthMax("pet"))
		if pHP and pMax and pMax > 0 then
			local pct = math.floor((pHP / pMax) * 100 + 0.5)
			if pct <= 35 then
				alertText:SetText("PET LOW (" .. pct .. "%) - " .. (classCfg.petAlertText or "Heal Pet!"))
				alertFrame.bg:SetColorTexture(0.10, 0.42, 0.68, 0.94)
				alertFrame:Show()
				return
			end
		end
	end

	if classCfg.hasDeadzone and safeBool(UnitExists("target")) and not safeBool(UnitIsDead("target")) and safeBool(UnitCanAttack("player", "target")) then
		local tRange = getUnitRangeState("target")
		if tRange == "deadzone" then
			alertText:SetText("DEADZONE (<8y) - Step back to shoot!")
			alertFrame.bg:SetColorTexture(0.78, 0.42, 0.06, 0.92)
			alertFrame:Show()
			return
		end
	end

	alertFrame:Hide()
end

function ns.TriggerTestAlert()
	if db and not db.showAlerts then
		ns.Print("Enable alerts in Settings to use the alert banner.")
		return
	end
	facingAlertUntil = GetTime() + 2.5
	updateAlertBanner()
end

-------------------------------------------------------------------------------
-- Grid Cell UI
-------------------------------------------------------------------------------

local function showCellTooltip(owner, index)
	local entry = activeEntries[index]
	if not entry then return end
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	if entry.name then
		local title = entry.name
		if entry.clsTag and entry.clsTag ~= "" then
			title = title .. " (" .. entry.clsTag .. ")"
		end
		GameTooltip:AddLine(title, 1, 1, 1)
	else
		GameTooltip:AddLine("Enemy (In Combat)", 1, 1, 1)
	end
	if entry.tapped then
		GameTooltip:AddLine("Tapped by another player (No XP)", 0.65, 0.65, 0.65)
	elseif entry.trivial then
		GameTooltip:AddLine("Too low level (No XP)", 0.65, 0.65, 0.65)
	else
		GameTooltip:AddLine("Valid XP target", 0.2, 0.95, 0.3)
	end
	if entry.aggroPlayer then
		GameTooltip:AddLine("Attacking YOU!", 1, 0.25, 0.25)
	elseif entry.aggroPet then
		GameTooltip:AddLine("Attacking your Pet", 0.35, 0.80, 1.0)
	end
	if entry.petTarget then
		GameTooltip:AddLine("Your Pet's current target", 0.35, 0.80, 1.0)
	end
	if entry.rangeState == "deadzone" then
		GameTooltip:AddLine("Melee deadzone (<8y)", 1, 0.65, 0.15)
	elseif entry.rangeState == "gap" then
		GameTooltip:AddLine("Gap-closer / pull range", 1, 0.78, 0.25)
	elseif entry.rangeState == "oor" then
		GameTooltip:AddLine("Out of range", 1, 0.3, 0.3)
	end
	if not inCombat() and entry.name then
		GameTooltip:AddLine(" ", 1, 1, 1)
		GameTooltip:AddLine("Left-click: Target" .. (cdb.autoAttackOnLeft and (" + " .. classCfg.autoLabel) or ""), 0.85, 0.85, 0.85)
		if cdb.rightClickSpell and cdb.rightClickSpell ~= "" then
			GameTooltip:AddLine("Right-click: Target + " .. cdb.rightClickSpell, 0.85, 0.85, 0.85)
		end
		if cdb.shiftAction then
			GameTooltip:AddLine("Shift+Left: " .. classCfg.shiftLabel, 0.85, 0.85, 0.85)
		end
		if cdb.ctrlClickSpell and cdb.ctrlClickSpell ~= "" then
			GameTooltip:AddLine("Ctrl+Left: Target + " .. cdb.ctrlClickSpell, 0.85, 0.85, 0.85)
		end
	end
	GameTooltip:Show()
end

local function createCell(index)
	local b = CreateFrame("Frame", "EnemyGridVisual" .. index, mainFrame)
	b:Hide()

	local border = b:CreateTexture(nil, "BACKGROUND")
	border:SetAllPoints(b)
	border:SetColorTexture(THEME.hairline[1], THEME.hairline[2], THEME.hairline[3], 0.22)
	b.border = border

	local bg = b:CreateTexture(nil, "BORDER")
	bg:SetPoint("TOPLEFT", 1, -1)
	bg:SetPoint("BOTTOMRIGHT", -1, 1)
	bg:SetColorTexture(THEME.bg[1], THEME.bg[2], THEME.bg[3], 0.96)
	b.bg = bg

	-- Current target inner Polestar-gold highlight ring
	local targetRing = CreateFrame("Frame", nil, b)
	targetRing:SetAllPoints(b)
	targetRing:SetFrameLevel(b:GetFrameLevel() + 3)
	local function makeEdge()
		local t = targetRing:CreateTexture(nil, "OVERLAY")
		t:SetColorTexture(THEME.accent[1], THEME.accent[2], THEME.accent[3], 1)
		return t
	end
	local topE, botE, leftE, rightE = makeEdge(), makeEdge(), makeEdge(), makeEdge()
	topE:SetPoint("TOPLEFT", 1, -1); topE:SetPoint("TOPRIGHT", -1, -1); topE:SetHeight(2)
	botE:SetPoint("BOTTOMLEFT", 1, 1); botE:SetPoint("BOTTOMRIGHT", -1, 1); botE:SetHeight(2)
	leftE:SetPoint("TOPLEFT", 1, -1); leftE:SetPoint("BOTTOMLEFT", 1, 1); leftE:SetWidth(2)
	rightE:SetPoint("TOPRIGHT", -1, -1); rightE:SetPoint("BOTTOMRIGHT", -1, 1); rightE:SetWidth(2)
	targetRing:Hide()
	b.targetRing = targetRing

	local portrait = b:CreateTexture(nil, "ARTWORK")
	portrait:SetPoint("TOPLEFT", 2, -2)
	portrait:SetPoint("BOTTOMRIGHT", -2, 12)
	portrait:SetTexCoord(0.10, 0.90, 0.10, 0.90)
	b.portrait = portrait

	local scrim = b:CreateTexture(nil, "ARTWORK", nil, 1)
	scrim:SetPoint("BOTTOMLEFT", 2, 12)
	scrim:SetPoint("BOTTOMRIGHT", -2, 12)
	scrim:SetHeight(15)
	scrim:SetColorTexture(0, 0, 0, 0.58)
	b.scrim = scrim

	local hpBg = b:CreateTexture(nil, "ARTWORK", nil, 1)
	hpBg:SetPoint("BOTTOMLEFT", 2, 2)
	hpBg:SetPoint("BOTTOMRIGHT", -2, 2)
	hpBg:SetHeight(10)
	hpBg:SetColorTexture(0.08, 0.08, 0.08, 0.95)

	local hpBar = CreateFrame("StatusBar", nil, b)
	hpBar:SetPoint("BOTTOMLEFT", 2, 2)
	hpBar:SetPoint("BOTTOMRIGHT", -2, 2)
	hpBar:SetHeight(10)
	hpBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	hpBar:SetMinMaxValues(0, 1)
	hpBar:SetValue(1)
	b.hpBar = hpBar

	local function setCrispFont(fs, size)
		local fontPath = fs:GetFont()
		if fontPath then fs:SetFont(fontPath, size, "OUTLINE") end
	end

	local hpText = hpBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	setCrispFont(hpText, 8)
	hpText:SetPoint("CENTER", hpBar, "CENTER", 0, 0)
	hpText:SetTextColor(1, 1, 1)
	b.hpText = hpText

	local nameText = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	setCrispFont(nameText, 10)
	nameText:SetPoint("BOTTOMLEFT", 3, 14)
	nameText:SetPoint("BOTTOMRIGHT", -3, 14)
	nameText:SetJustifyH("CENTER")
	nameText:SetWordWrap(false)
	b.nameText = nameText

	local levelText = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	setCrispFont(levelText, 10)
	levelText:SetPoint("TOPLEFT", 3, -3)
	levelText:SetJustifyH("LEFT")
	b.levelText = levelText

	local badgeText = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	setCrispFont(badgeText, 9)
	badgeText:SetPoint("TOPRIGHT", -3, -3)
	badgeText:SetJustifyH("RIGHT")
	b.badgeText = badgeText

	local petBadge = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	setCrispFont(petBadge, 9)
	petBadge:SetPoint("TOPLEFT", 3, -14)
	petBadge:Hide()
	b.petBadge = petBadge

	local numPill = CreateFrame("Frame", nil, b)
	numPill:SetSize(14, 13)
	numPill:SetPoint("TOP", b, "TOP", 0, -2)
	local numBg = numPill:CreateTexture(nil, "BACKGROUND")
	numBg:SetAllPoints(numPill)
	numBg:SetColorTexture(THEME.bg[1], THEME.bg[2], THEME.bg[3], 0.82)
	local numTxt = numPill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	setCrispFont(numTxt, 9)
	numTxt:SetPoint("CENTER", 0, 0)
	numTxt:SetText(tostring(index))
	numTxt:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
	b.numPill = numPill

	local raidIcon = b:CreateTexture(nil, "OVERLAY")
	raidIcon:SetSize(16, 16)
	raidIcon:SetPoint("CENTER", b, "CENTER", 0, 2)
	raidIcon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
	raidIcon:Hide()
	b.raidIcon = raidIcon

	local lockBadge = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	setCrispFont(lockBadge, 8)
	lockBadge:SetPoint("BOTTOMRIGHT", -3, 25)
	lockBadge:SetText("LCK")
	lockBadge:SetTextColor(0.70, 0.72, 0.78)
	lockBadge:Hide()
	b.lockBadge = lockBadge

	-- Up to 3 tracked class debuff mini-icons
	b.debuffIcons = {}
	for d = 1, 3 do
		local df = CreateFrame("Frame", nil, b)
		df:SetSize(15, 15)
		df:SetPoint("TOPRIGHT", -3 - (d - 1) * 16, -15)
		local dBorder = df:CreateTexture(nil, "BACKGROUND")
		dBorder:SetAllPoints(df)
		dBorder:SetColorTexture(0, 0, 0, 0.9)
		local tex = df:CreateTexture(nil, "ARTWORK")
		tex:SetPoint("TOPLEFT", 1, -1)
		tex:SetPoint("BOTTOMRIGHT", -1, 1)
		tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		local txt = df:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		setCrispFont(txt, 9)
		txt:SetPoint("CENTER", 0, 0)
		df.tex = tex
		df.txt = txt
		df:Hide()
		b.debuffIcons[d] = df
	end

	-- Secure click overlay: anchored ONLY to UIParent (never to mainFrame/v -> zero taint!)
	local sec = CreateFrame("Button", "EnemyGridCell" .. index, UIParent, "SecureActionButtonTemplate")
	sec:SetFrameStrata("MEDIUM")
	sec:SetFrameLevel(b:GetFrameLevel() + 15)
	sec:EnableMouse(true)
	sec:RegisterForClicks("LeftButtonUp", "LeftButtonDown", "RightButtonUp", "RightButtonDown")
	sec:SetAttribute("useOnKeyDown", false)
	sec:SetAttribute("type1", "macro")
	sec:SetAttribute("type2", "macro")
	sec:SetAttribute("shift-type1", "macro")
	sec:SetAttribute("ctrl-type1", "macro")
	sec:Hide()

	local hl = sec:CreateTexture(nil, "HIGHLIGHT")
	hl:SetPoint("TOPLEFT", 1, -1)
	hl:SetPoint("BOTTOMRIGHT", -1, 1)
	hl:SetColorTexture(1, 1, 1, 0.16)

	sec:SetScript("OnEnter", function(self)
		hoveredCellIndex = index
		updateWorldBadges(#activeEntries)
		showCellTooltip(self, index)
	end)
	sec:SetScript("OnLeave", function()
		if hoveredCellIndex == index then
			hoveredCellIndex = nil
			updateWorldBadges(#activeEntries)
		end
		GameTooltip:Hide()
	end)

	visualCells[index] = b
	secureCells[index] = sec
	secureCache[index] = {}
	return b, sec
end

local function layoutGrid(count)
	local cols = math.max(1, math.min(8, db.cols or 5))
	local size = math.max(44, math.min(96, db.cellSize or 68))
	local pad = db.spacing or 4
	local headerH = 20

	local visibleCount = math.min(count, MAX_CELLS)
	if titleText then
		titleText:SetText(visibleCount > 0 and ("Enemy Grid (" .. visibleCount .. ")") or "Enemy Grid")
	end

	if db.autoHideEmpty and visibleCount == 0 then
		for i = 1, MAX_CELLS do
			if visualCells[i] then visualCells[i]:Hide() end
			if not inCombat() and secureCells[i] then secureCells[i]:Hide() end
		end
		mainFrame:Hide()
		return
	elseif db.shown then
		mainFrame:Show()
	end

	if visibleCount == 0 then
		local minW = (npWarnBtn and npWarnBtn:IsShown()) and 262 or 204
		mainFrame:SetSize(minW, headerH + 2)
		if hintBar then hintBar:Hide() end
		for i = 1, MAX_CELLS do
			if visualCells[i] then visualCells[i]:Hide() end
			if not inCombat() and secureCells[i] then secureCells[i]:Hide() end
		end
		return
	end

	local usedCols = math.max(1, math.min(cols, visibleCount))
	local rows = math.max(1, math.ceil(visibleCount / cols))
	local hintH = (db.showHints and hintBar) and 16 or 0

	local minW = (npWarnBtn and npWarnBtn:IsShown()) and 262 or 204
	local totalW = math.max(minW, usedCols * size + (usedCols + 1) * pad)
	local totalH = headerH + rows * size + (rows + 1) * pad + hintH

	mainFrame:SetSize(totalW, totalH)

	if hintBar then
		if db.showHints then
			local parts = { "L:Tar" }
			if cdb.rightClickSpell and cdb.rightClickSpell ~= "" then
				parts[#parts + 1] = "R:" .. cdb.rightClickSpell:sub(1, 6)
			end
			if cdb.shiftAction then
				parts[#parts + 1] = "S+L:" .. classCfg.shiftShort
			end
			if cdb.ctrlClickSpell and cdb.ctrlClickSpell ~= "" then
				parts[#parts + 1] = "C+L:" .. cdb.ctrlClickSpell:sub(1, 6)
			end
			hintText:SetText(table.concat(parts, " · "))
			hintBar:Show()
		else
			hintBar:Hide()
		end
	end

	local locked = inCombat()
	for i = 1, MAX_CELLS do
		local v = visualCells[i]
		local s = secureCells[i]
		if i <= visibleCount then
			local col = (i - 1) % cols
			local row = math.floor((i - 1) / cols)
			local xOff = pad + col * (size + pad)
			local yOff = -(headerH + pad + row * (size + pad))
			local posKey = xOff .. ":" .. yOff .. ":" .. size

			if v._posKey ~= posKey then
				v:ClearAllPoints()
				v:SetSize(size, size)
				v:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", xOff, yOff)
				v._posKey = posKey
			end
			if not v:IsShown() then v:Show() end

			if not locked and s then
				local left, top = v:GetLeft(), v:GetTop()
				local scale = (v:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
				if left and top then
					local uLeft = math.floor(left * scale + 0.5)
					local uTop = math.floor(top * scale + 0.5)
					local uSize = math.floor(size * scale + 0.5)
					local sPosKey = uLeft .. ":" .. uTop .. ":" .. uSize
					local cache = secureCache[i]
					if cache.posKey ~= sPosKey then
						s:ClearAllPoints()
						s:SetSize(uSize, uSize)
						s:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", uLeft, uTop)
						s:SetFrameStrata(mainFrame:GetFrameStrata())
						s:SetFrameLevel(v:GetFrameLevel() + 15)
						cache.posKey = sPosKey
					end
					if activeEntries[i] and activeEntries[i].name then
						if not s:IsShown() then s:Show() end
					else
						if s:IsShown() then s:Hide() end
					end
				end
			end
		else
			if v:IsShown() then v:Hide() end
			if not locked and s and s:IsShown() then s:Hide() end
		end
	end
end

local function updateCellVisuals(cell, entry, targetGUID, targetName, cellIndex)
	local unit = entry.unit
	local exists = unit and safeBool(UnitExists(unit))

	local debuffs = nil
	if exists then
		local noXP, tapped, trivial = isUnitNoXP(unit)
		entry.noXP, entry.tapped, entry.trivial = noXP, tapped, trivial
		entry.rangeState = getUnitRangeState(unit)
		local rawHP = UnitHealth(unit)
		local rawHPMax = UnitHealthMax(unit)
		entry.rawHP, entry.rawHPMax = rawHP, rawHPMax
		entry.hp = safeVal(rawHP) or entry.hp
		entry.hpMax = safeVal(rawHPMax) or entry.hpMax
		entry.hpPct = (entry.hp and entry.hpMax and entry.hpMax > 0) and (entry.hp / entry.hpMax) or 1
		entry.level = safeVal(UnitLevel(unit)) or entry.level or 0
		entry.clsTag = getClassificationTag(unit)
		entry.aggroPlayer, entry.aggroPet, entry.petTarget, entry.partyFocus = getAggroAndPetState(unit)
		debuffs = scanUnitDebuffs(unit)
		if SetPortraitTexture then
			pcall(SetPortraitTexture, cell.portrait, unit)
		end
	end

	local isTarget = false
	if exists and safeUnitIsUnit(unit, "target") then
		isTarget = true
	elseif targetGUID and entry.guid and targetGUID == entry.guid then
		isTarget = true
	elseif not targetGUID and targetName and entry.name and targetName == entry.name then
		isTarget = true
	end
	cell.targetRing:SetShown(isTarget)

	pcall(cell.nameText.SetText, cell.nameText, entry.rawName or entry.name or "")

	local lvlStr = ""
	if entry.level and entry.level > 0 then
		lvlStr = tostring(entry.level)
	elseif entry.level == -1 then
		lvlStr = "??"
	end
	if entry.clsTag and entry.clsTag ~= "" then
		lvlStr = lvlStr .. entry.clsTag
	end
	cell.levelText:SetText(lvlStr)

	if entry.rawHP ~= nil and entry.rawHPMax ~= nil and isSecret(entry.rawHP) then
		pcall(cell.hpBar.SetMinMaxValues, cell.hpBar, 0, entry.rawHPMax)
		pcall(cell.hpBar.SetValue, cell.hpBar, entry.rawHP)
		cell.hpText:SetText("")
	else
		cell.hpBar:SetMinMaxValues(0, 1)
		cell.hpBar:SetValue(entry.hpPct or 1)
		cell.hpText:SetText(tostring(math.floor((entry.hpPct or 1) * 100 + 0.5)) .. "%")
	end

	if entry.petTarget then
		cell.petBadge:SetText("PET")
		cell.petBadge:SetTextColor(THEME.pet[1], THEME.pet[2], THEME.pet[3])
		cell.petBadge:Show()
	elseif entry.partyFocus and entry.partyFocus > 0 then
		cell.petBadge:SetText(entry.partyFocus > 1 and ("FOC x" .. entry.partyFocus) or "FOCUS")
		cell.petBadge:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
		cell.petBadge:Show()
	else
		cell.petBadge:Hide()
	end

	local sec = cellIndex and secureCells[cellIndex]
	cell.lockBadge:SetShown(inCombat() and (not sec or not sec:IsShown()))
	cell.numPill:SetShown(db.showWorldNumbers == true)

	if cell.raidIcon and GetRaidTargetIndex then
		local rawIdx = exists and GetRaidTargetIndex(unit) or nil
		applyRaidIconTexture(cell.raidIcon, rawIdx)
	end

	-- Debuff mini-icons
	local slot = 0
	for d = 1, #classCfg.debuffs do
		local info = debuffs and debuffs[d]
		if info and slot < 3 then
			slot = slot + 1
			local iconFrame = cell.debuffIcons[slot]
			iconFrame.tex:SetTexture(info.icon)
			if info.remain and info.remain > 0 and info.remain < 60 then
				iconFrame.txt:SetText(tostring(math.ceil(info.remain)))
			else
				iconFrame.txt:SetText("")
			end
			iconFrame:Show()
		end
	end
	for d = slot + 1, 3 do
		cell.debuffIcons[d]:Hide()
	end

	if entry.noXP then
		cell.portrait:SetDesaturated(true)
		cell.portrait:SetVertexColor(0.55, 0.55, 0.55)
		cell.hpBar:SetStatusBarColor(0.45, 0.45, 0.45)
		cell.nameText:SetTextColor(0.65, 0.65, 0.65)
		cell.levelText:SetTextColor(0.60, 0.60, 0.60)
		cell.badgeText:SetText(entry.tapped and "TAG" or "LOW")
		cell.badgeText:SetTextColor(0.65, 0.65, 0.65)
		cell:SetAlpha(isTarget and 0.85 or 0.46)
		cell.border:SetColorTexture(0.30, 0.30, 0.32, 0.9)
	else
		cell.portrait:SetDesaturated(false)
		if entry.rangeState == "oor" then
			cell.portrait:SetVertexColor(0.76, 0.56, 0.58)
			cell.hpBar:SetStatusBarColor(THEME.danger[1] * 0.8, THEME.danger[2] * 0.6, THEME.danger[3] * 0.6)
			cell:SetAlpha(isTarget and 1.0 or 0.74)
		elseif entry.rangeState == "deadzone" or entry.rangeState == "gap" then
			cell.portrait:SetVertexColor(1, 0.93, 0.82)
			cell.hpBar:SetStatusBarColor(THEME.warning[1], THEME.warning[2], THEME.warning[3])
			cell:SetAlpha(1.0)
		else
			cell.portrait:SetVertexColor(1, 1, 1)
			cell.hpBar:SetStatusBarColor(THEME.success[1], THEME.success[2], THEME.success[3])
			cell:SetAlpha(1.0)
		end

		if entry.aggroPlayer then
			cell.badgeText:SetText("AGGRO")
			cell.badgeText:SetTextColor(THEME.danger[1], THEME.danger[2], THEME.danger[3])
		elseif entry.rangeState == "deadzone" then
			cell.badgeText:SetText("CLOSE")
			cell.badgeText:SetTextColor(THEME.warning[1], THEME.warning[2], THEME.warning[3])
		elseif entry.rangeState == "gap" then
			cell.badgeText:SetText("GAP")
			cell.badgeText:SetTextColor(THEME.warning[1], THEME.warning[2], THEME.warning[3])
		elseif entry.rangeState == "oor" then
			cell.badgeText:SetText("OOR")
			cell.badgeText:SetTextColor(THEME.danger[1], THEME.danger[2], THEME.danger[3])
		else
			cell.badgeText:SetText("")
		end

		cell.nameText:SetTextColor(THEME.text[1], THEME.text[2], THEME.text[3])
		if entry.clsTag == "R" then
			cell.levelText:SetTextColor(THEME.rare[1], THEME.rare[2], THEME.rare[3])
		elseif entry.clsTag == "+" or entry.clsTag == "R+" or entry.clsTag == "B" then
			cell.levelText:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
		else
			cell.levelText:SetTextColor(THEME.textDim[1], THEME.textDim[2], THEME.textDim[3])
		end

		if entry.aggroPlayer then
			local pulse = 0.55 + 0.45 * math.abs(math.sin(GetTime() * 5.5))
			cell.border:SetColorTexture(THEME.danger[1], THEME.danger[2] * pulse, THEME.danger[3] * pulse, 1)
		elseif entry.aggroPet then
			cell.border:SetColorTexture(THEME.pet[1], THEME.pet[2], THEME.pet[3], 1)
		elseif entry.rangeState == "oor" then
			cell.border:SetColorTexture(THEME.danger[1] * 0.65, THEME.danger[2] * 0.55, THEME.danger[3] * 0.55, 0.9)
		elseif entry.rangeState == "deadzone" or entry.rangeState == "gap" then
			cell.border:SetColorTexture(THEME.warning[1], THEME.warning[2], THEME.warning[3], 0.95)
		else
			cell.border:SetColorTexture(THEME.success[1], THEME.success[2], THEME.success[3], 0.90)
		end
	end
end

local function updateNameplateButton()
	if not npWarnBtn then return end
	local npOn = GetCVar and GetCVar("nameplateShowEnemies") == "1"
	npWarnBtn:SetShown(not npOn)
end

local function refreshGrid()
	if not mainFrame or not db then return end
	updateAlertBanner()
	updateNameplateButton()
	applyWorldNameplateVisibility()

	if lockBtn and lockBtn.txt then
		lockBtn.txt:SetText(db.locked and "Lk" or "Mv")
		if db.locked then
			lockBtn.txt:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
		else
			lockBtn.txt:SetTextColor(THEME.textDim[1], THEME.textDim[2], THEME.textDim[3])
		end
	end

	if not db.shown then return end

	local targetGUID = safeVal(UnitGUID("target"))
	local targetName = safeVal(UnitName("target"))
	local locked = inCombat()

	if locked then
		statusDot:SetColorTexture(THEME.danger[1], THEME.danger[2], THEME.danger[3], 1)
	else
		statusDot:SetColorTexture(THEME.success[1], THEME.success[2], THEME.success[3], 1)
	end

	local enemies = collectEnemyNameplates()
	local maxShow = math.max(1, math.min(MAX_CELLS, db.maxEnemies or 5))
	local count = math.min(#enemies, maxShow)

	for i = 1, MAX_CELLS do
		local v = visualCells[i]
		local s = secureCells[i]
		if not v then v, s = createCell(i) end

		if i <= count then
			local entry = enemies[i]
			activeEntries[i] = entry

			if not locked and s and entry.name then
				local cache = secureCache[i]
				local leftMacro = buildLeftMacro(entry.name)
				if cache.leftMacro ~= leftMacro then
					s:SetAttribute("macrotext1", leftMacro)
					cache.leftMacro = leftMacro
				end

				local rightMacro = buildRightMacro(entry.name)
				if cache.rightMacro ~= rightMacro then
					s:SetAttribute("macrotext2", rightMacro)
					cache.rightMacro = rightMacro
				end

				local shiftMacro = buildShiftLeftMacro(entry.name)
				if cache.shiftMacro ~= shiftMacro then
					s:SetAttribute("shift-macrotext1", shiftMacro)
					cache.shiftMacro = shiftMacro
				end

				local ctrlMacro = buildCtrlLeftMacro(entry.name)
				if cache.ctrlMacro ~= ctrlMacro then
					s:SetAttribute("ctrl-macrotext1", ctrlMacro)
					cache.ctrlMacro = ctrlMacro
				end
			end

			updateCellVisuals(v, entry, targetGUID, targetName, i)
		else
			activeEntries[i] = nil
		end
	end

	layoutGrid(count)
	updateWorldBadges(count)
end
ns.RefreshGrid = refreshGrid

function ns.ToggleGrid()
	if inCombat() then
		ns.Print("Cannot show/hide during combat.")
		return
	end
	db.shown = not db.shown
	mainFrame:SetShown(db.shown)
	if db.shown then
		refreshGrid()
	else
		for i = 1, MAX_CELLS do
			if visualCells[i] then visualCells[i]:Hide() end
			if secureCells[i] then secureCells[i]:Hide() end
		end
		updateWorldBadges(0)
		applyWorldNameplateVisibility()
	end
	if ns.UpdateMinimapButton then ns.UpdateMinimapButton() end
	ns.Print(db.shown and "Shown." or "Hidden.")
end

local function positionMinimapButton()
	if not minimapBtn or not db then return end
	local angle = math.rad(db.minimapAngle or 220)
	local radius = (Minimap:GetWidth() / 2) + 5
	minimapBtn:ClearAllPoints()
	minimapBtn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

function ns.UpdateMinimapButton()
	if not minimapBtn or not db then return end
	minimapBtn:SetShown(db.minimapShown ~= false)
	if minimapBtn.icon then
		if db.shown then
			minimapBtn.icon:SetDesaturated(false)
			minimapBtn.icon:SetVertexColor(1, 1, 1)
		else
			minimapBtn.icon:SetDesaturated(true)
			minimapBtn.icon:SetVertexColor(0.55, 0.55, 0.55)
		end
	end
end

local function buildMinimapButton()
	minimapBtn = CreateFrame("Button", "EnemyGridMinimapButton", Minimap)
	minimapBtn:SetSize(31, 31)
	minimapBtn:SetFrameStrata("MEDIUM")
	minimapBtn:SetFrameLevel(8)
	minimapBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	minimapBtn:RegisterForDrag("LeftButton")
	minimapBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

	local bg = minimapBtn:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(20, 20)
	bg:SetPoint("CENTER", 0, 0)
	bg:SetColorTexture(THEME.bg[1], THEME.bg[2], THEME.bg[3], 0.95)

	local icon = minimapBtn:CreateTexture(nil, "ARTWORK")
	icon:SetSize(18, 18)
	icon:SetPoint("CENTER", 0, 0)
	icon:SetTexture("Interface\\Icons\\Ability_Hunter_SniperShot")
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	minimapBtn.icon = icon

	local border = minimapBtn:CreateTexture(nil, "OVERLAY")
	border:SetSize(53, 53)
	border:SetPoint("TOPLEFT", 0, 0)
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

	minimapBtn:SetScript("OnClick", function(_, button)
		if button == "RightButton" then
			if ns.OpenConfig then ns.OpenConfig("settings") end
		else
			ns.ToggleGrid()
		end
	end)

	minimapBtn:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local cx, cy = GetCursorPosition()
			local scale = Minimap:GetEffectiveScale()
			cx, cy = cx / scale, cy / scale
			db.minimapAngle = math.deg(math.atan2(cy - my, cx - mx))
			positionMinimapButton()
		end)
	end)

	minimapBtn:SetScript("OnDragStop", function(self)
		self:SetScript("OnUpdate", nil)
	end)

	minimapBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("EnemyGrid", THEME.accent[1], THEME.accent[2], THEME.accent[3])
		GameTooltip:AddLine("Status: " .. (db.shown and "|cff6bd999Shown|r" or "|cff999999Hidden|r"), 1, 1, 1)
		GameTooltip:AddLine("Left-click: Show / Hide grid", 0.85, 0.85, 0.85)
		GameTooltip:AddLine("Right-click: Open Settings", 0.85, 0.85, 0.85)
		GameTooltip:AddLine("Drag: Move around minimap", 0.65, 0.68, 0.76)
		GameTooltip:Show()
	end)

	minimapBtn:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	positionMinimapButton()
	ns.UpdateMinimapButton()
end

function ns.ResetPosition()
	if inCombat() then
		ns.Print("Cannot reset position during combat.")
		return
	end
	db.point, db.relPoint, db.x, db.y = DEFAULTS.point, DEFAULTS.relPoint, DEFAULTS.x, DEFAULTS.y
	mainFrame:ClearAllPoints()
	mainFrame:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
	for i = 1, MAX_CELLS do
		if secureCache[i] then secureCache[i].posKey = nil end
	end
	refreshGrid()
	ns.Print("Position reset.")
end

local function makeHeaderButton(parent, label, width, anchorTo, xOffset, onClick, tip)
	local btn = CreateFrame("Button", nil, parent)
	btn:SetSize(width, 16)
	btn:SetPoint("RIGHT", anchorTo, anchorTo == parent and "RIGHT" or "LEFT", xOffset, 0)

	local bg = btn:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(btn)
	bg:SetColorTexture(THEME.panelAlt[1], THEME.panelAlt[2], THEME.panelAlt[3], 0.92)
	btn.bg = bg

	ns.AddHairlineBorder(btn, THEME.hairline[1], THEME.hairline[2], THEME.hairline[3], 0.16)

	local hl = btn:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints(btn)
	hl:SetColorTexture(THEME.accent[1], THEME.accent[2], THEME.accent[3], 0.22)

	local txt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	txt:SetPoint("CENTER", 0, 0)
	txt:SetText(label)
	txt:SetTextColor(THEME.textDim[1], THEME.textDim[2], THEME.textDim[3])
	btn.txt = txt

	btn:SetScript("OnClick", onClick)
	btn:SetScript("OnEnter", function(self)
		txt:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(tip, THEME.text[1], THEME.text[2], THEME.text[3])
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function()
		if btn ~= lockBtn or not db.locked then
			txt:SetTextColor(THEME.textDim[1], THEME.textDim[2], THEME.textDim[3])
		end
		GameTooltip:Hide()
	end)
	return btn
end

local function buildMainFrame()
	mainFrame = CreateFrame("Frame", "EnemyGridFrame", UIParent)
	mainFrame:SetSize(204, 22)
	mainFrame:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
	mainFrame:SetClampedToScreen(true)
	mainFrame:SetMovable(true)
	mainFrame:EnableMouse(false)

	local shadow = mainFrame:CreateTexture(nil, "BACKGROUND", nil, -2)
	shadow:SetPoint("TOPLEFT", -3, 3)
	shadow:SetPoint("BOTTOMRIGHT", 3, -4)
	shadow:SetColorTexture(THEME.shadow[1], THEME.shadow[2], THEME.shadow[3], 0.48)

	local bg = mainFrame:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints(mainFrame)
	bg:SetColorTexture(THEME.bg[1], THEME.bg[2], THEME.bg[3], THEME.bg[4])

	ns.AddHairlineBorder(mainFrame, THEME.hairline[1], THEME.hairline[2], THEME.hairline[3], 0.18)

	headerFrame = CreateFrame("Frame", nil, mainFrame)
	headerFrame:SetPoint("TOPLEFT", 1, -1)
	headerFrame:SetPoint("TOPRIGHT", -1, -1)
	headerFrame:SetHeight(20)
	headerFrame:EnableMouse(true)
	headerFrame:RegisterForDrag("LeftButton")
	headerFrame:SetScript("OnDragStart", function()
		if not db.locked and not inCombat() then
			mainFrame:StartMoving()
		end
	end)
	headerFrame:SetScript("OnDragStop", function()
		mainFrame:StopMovingOrSizing()
		local point, _, relPoint, x, y = mainFrame:GetPoint()
		db.point, db.relPoint, db.x, db.y = point, relPoint, math.floor(x + 0.5), math.floor(y + 0.5)
		for i = 1, MAX_CELLS do
			if secureCache[i] then secureCache[i].posKey = nil end
		end
		refreshGrid()
	end)

	local headerBg = headerFrame:CreateTexture(nil, "BACKGROUND")
	headerBg:SetAllPoints(headerFrame)
	ns.ApplyHeaderGradient(headerBg)

	local headerLine = headerFrame:CreateTexture(nil, "ARTWORK")
	headerLine:SetPoint("BOTTOMLEFT", 0, 0)
	headerLine:SetPoint("BOTTOMRIGHT", 0, 0)
	headerLine:SetHeight(1)
	headerLine:SetColorTexture(THEME.accent[1], THEME.accent[2], THEME.accent[3], 0.30)

	statusDot = headerFrame:CreateTexture(nil, "ARTWORK")
	statusDot:SetSize(6, 6)
	statusDot:SetPoint("LEFT", 7, 0)
	statusDot:SetColorTexture(THEME.success[1], THEME.success[2], THEME.success[3], 1)

	titleText = headerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	titleText:SetPoint("LEFT", statusDot, "RIGHT", 6, 0)
	titleText:SetTextColor(THEME.accent[1], THEME.accent[2], THEME.accent[3])
	titleText:SetText("Enemy Grid")

	local helpBtn = makeHeaderButton(headerFrame, "?", 16, headerFrame, -3, function()
		if ns.OpenConfig then ns.OpenConfig("help") end
	end, "Open Help & Controls")

	local cfgBtn = makeHeaderButton(headerFrame, "Cfg", 26, helpBtn, -3, function()
		if ns.OpenConfig then ns.OpenConfig("settings") end
	end, "Open Settings")

	lockBtn = makeHeaderButton(headerFrame, db.locked and "Lk" or "Mv", 22, cfgBtn, -3, function()
		db.locked = not db.locked
		refreshGrid()
		ns.Print(db.locked and "Grid locked." or "Grid unlocked (drag header to move).")
	end, "Toggle Lock / Move grid")

	npWarnBtn = makeHeaderButton(headerFrame, "NP OFF", 46, lockBtn, -3, function()
		if inCombat() then
			ns.Print("Exit combat first to enable Enemy Nameplates.")
			return
		end
		if SetCVar then
			SetCVar("nameplateShowEnemies", "1")
			ns.Print("Enemy Nameplates enabled!")
			refreshGrid()
		end
	end, "Enemy Nameplates are OFF! Click to turn them ON.")
	npWarnBtn.bg:SetColorTexture(0.72, 0.36, 0.08, 0.95)
	npWarnBtn:Hide()

	hintBar = CreateFrame("Frame", nil, mainFrame)
	hintBar:SetPoint("BOTTOMLEFT", 1, 1)
	hintBar:SetPoint("BOTTOMRIGHT", -1, 1)
	hintBar:SetHeight(15)
	local hintBg = hintBar:CreateTexture(nil, "BACKGROUND")
	hintBg:SetAllPoints(hintBar)
	hintBg:SetColorTexture(THEME.panel[1], THEME.panel[2], THEME.panel[3], 0.94)
	hintText = hintBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	local hFont = hintText:GetFont()
	if hFont then hintText:SetFont(hFont, 8, "OUTLINE") end
	hintText:SetPoint("CENTER", 0, 0)
	hintText:SetTextColor(THEME.textMuted[1], THEME.textMuted[2], THEME.textMuted[3])
	hintBar:Hide()

	alertFrame = CreateFrame("Frame", "EnemyGridAlert", UIParent)
	alertFrame:SetSize(248, 24)
	alertFrame:SetPoint("BOTTOM", mainFrame, "TOP", 0, 6)
	alertFrame:SetFrameStrata("TOOLTIP")
	alertFrame.bg = alertFrame:CreateTexture(nil, "BACKGROUND")
	alertFrame.bg:SetAllPoints(alertFrame)
	alertFrame.bg:SetColorTexture(0.75, 0.14, 0.14, 0.94)
	ns.AddHairlineBorder(alertFrame, THEME.hairStrong[1], THEME.hairStrong[2], THEME.hairStrong[3], 0.30)
	alertText = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	local fontPath = alertText:GetFont()
	if fontPath then alertText:SetFont(fontPath, 11, "OUTLINE") end
	alertText:SetPoint("CENTER", 0, 0)
	alertFrame:Hide()

	for i = 1, MAX_CELLS do
		createCell(i)
	end

	mainFrame:SetShown(db.shown)
end

-------------------------------------------------------------------------------
-- Events & Slash Commands
-------------------------------------------------------------------------------

function ns.Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffe6ba66EnemyGrid:|r " .. msg)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
eventFrame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("UNIT_HEALTH")
eventFrame:RegisterEvent("UNIT_FLAGS")
eventFrame:RegisterEvent("UNIT_AURA")
eventFrame:RegisterEvent("UNIT_TARGET")
eventFrame:RegisterEvent("RAID_TARGET_UPDATE")
eventFrame:RegisterEvent("UI_ERROR_MESSAGE")

eventFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON_NAME then return end
		EnemyGridDB = EnemyGridDB or {}
		db = EnemyGridDB
		for k, v in pairs(DEFAULTS) do
			if db[k] == nil then db[k] = v end
		end
		db.classes = db.classes or {}
		db.classes[playerClass] = db.classes[playerClass] or {
			autoAttackOnLeft = false,
			shiftAction = true,
			rightClickSpell = classCfg.defaultRight,
			ctrlClickSpell = classCfg.defaultCtrl,
		}
		cdb = db.classes[playerClass]
		ns.db = db
		ns.cdb = cdb
		buildMainFrame()
		buildMinimapButton()
		refreshGrid()
	elseif event == "UI_ERROR_MESSAGE" then
		if db and db.showAlerts then
			local msg = safeVal(arg2) or safeVal(arg1)
			if type(msg) == "string" then
				local notInFront = SPELL_FAILED_UNIT_NOT_INFRONT or "Target needs to be in front of you"
				if msg == notInFront or msg:lower():find("in front", 1, true) then
					facingAlertUntil = GetTime() + 1.8
					updateAlertBanner()
				end
			end
		end
	elseif event == "PLAYER_REGEN_ENABLED" then
		refreshGrid()
	elseif event == "UNIT_HEALTH" or event == "UNIT_FLAGS" or event == "UNIT_AURA" or event == "UNIT_TARGET" then
		if type(arg1) == "string" and (arg1:sub(1, 9) == "nameplate" or arg1 == "pet") then
			refreshGrid()
		end
	else
		refreshGrid()
	end
end)

eventFrame:SetScript("OnUpdate", function(_, dt)
	elapsedAccum = elapsedAccum + dt
	if elapsedAccum < UPDATE_INTERVAL then return end
	elapsedAccum = 0
	if mainFrame and db then
		refreshGrid()
	end
end)

SLASH_ENEMYGRID1 = "/eg"
SLASH_ENEMYGRID2 = "/enemygrid"
SlashCmdList["ENEMYGRID"] = function(raw)
	local cmd, rest = (raw or ""):match("^%s*(%S*)%s*(.-)%s*$")
	cmd = cmd:lower()

	if cmd == "" or cmd == "config" or cmd == "options" or cmd == "ui" then
		if ns.OpenConfig then ns.OpenConfig("settings") end
	elseif cmd == "help" then
		if ns.OpenConfig then ns.OpenConfig("help") end
	elseif cmd == "toggle" then
		ns.ToggleGrid()
	elseif cmd == "lock" then
		db.locked = not db.locked
		refreshGrid()
		ns.Print(db.locked and "Grid locked." or "Grid unlocked.")
	elseif cmd == "np" then
		if inCombat() then
			ns.Print("Exit combat first to toggle Enemy Nameplates.")
			return
		end
		if SetCVar and GetCVar then
			local cur = GetCVar("nameplateShowEnemies") == "1"
			SetCVar("nameplateShowEnemies", cur and "0" or "1")
			ns.Print("Enemy Nameplates: " .. (cur and "OFF" or "ON"))
			refreshGrid()
		end
	elseif cmd == "max" then
		local n = tonumber(rest)
		if n and n >= 1 and n <= MAX_CELLS then
			db.maxEnemies = math.floor(n)
			refreshGrid()
			ns.Print("Max enemies set to " .. db.maxEnemies)
		else
			ns.Print("Usage: /eg max <1-" .. MAX_CELLS .. ">")
		end
	elseif cmd == "cols" then
		local n = tonumber(rest)
		if n and n >= 1 and n <= 8 then
			db.cols = math.floor(n)
			refreshGrid()
			ns.Print("Columns set to " .. db.cols)
		else
			ns.Print("Usage: /eg cols <1-8>")
		end
	elseif cmd == "size" then
		local n = tonumber(rest)
		if n and n >= 44 and n <= 96 then
			db.cellSize = math.floor(n)
			refreshGrid()
			ns.Print("Square size set to " .. db.cellSize .. "px")
		else
			ns.Print("Usage: /eg size <44-96>")
		end
	elseif cmd == "reset" then
		ns.ResetPosition()
	elseif cmd == "debug" then
		local npCvar = GetCVar and GetCVar("nameplateShowEnemies") or "?"
		local s1 = secureCells[1]
		local s1Info = s1 and string.format("s1Shown=%s | m1=%s", tostring(s1:IsShown()), tostring((s1:GetAttribute("macrotext1") or "nil"):gsub("\n", " / "))) or "noS1"
		ns.Print(string.format("Debug [%s]: combat=%s | np=%s | shown=%d | %s",
			playerClass, tostring(inCombat()), tostring(npCvar), #activeEntries, s1Info))
	else
		if ns.OpenConfig then ns.OpenConfig("help") end
	end
end

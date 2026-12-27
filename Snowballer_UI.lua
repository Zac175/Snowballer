-- Snowballer_UI - the settings window: /snowballer (or /snow). Its own
-- flat widgets; every setting the addon has is on it, in four
-- short sections, with the long explanations in tooltips.

local SB = _G.Snowballer
if not SB then return end

local win
local PAD = 22               -- the window's side margin
local W = 400                -- the window's width

-- THE LOOK: the charcoal of Zac's other addons. Flat fills, black
-- one-pixel edges, white titles, gold only as the accent (the line under
-- the title, a hovered edge, a tick).
local FLAT = "Interface\\Buttons\\WHITE8X8"
local COL = {
    window = { 0.110, 0.110, 0.110, 0.97 },
    header = { 0.140, 0.140, 0.140, 1 },
    field  = { 0.160, 0.160, 0.160, 1 },
    button = { 0.165, 0.165, 0.165, 1 },
    hover  = { 0.215, 0.215, 0.215, 1 },
    down   = { 0.090, 0.090, 0.090, 1 },
    accent = { 0.85, 0.65, 0.25 },
}
local function Fill(tex, c, a) tex:SetColorTexture(c[1], c[2], c[3], a or c[4] or 1) end
-- a one-pixel edge around a frame; returns its four lines
local function Edge(f)
    local e = {}
    for i, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local t = f:CreateTexture(nil, "BORDER")
        t:SetColorTexture(0, 0, 0, 1)
        if side == "TOP" or side == "BOTTOM" then
            t:SetHeight(1)
            t:SetPoint(side .. "LEFT") t:SetPoint(side .. "RIGHT")
        else
            t:SetWidth(1)
            t:SetPoint("TOP" .. side) t:SetPoint("BOTTOM" .. side)
        end
        e[i] = t
    end
    return e
end
local function EdgeColor(e, r, g, b, a) for _, t in ipairs(e) do t:SetColorTexture(r, g, b, a or 1) end end

local function Backdrop(f)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    Fill(bg, COL.window)
    Edge(f)
end

local function Tip(frame, title, body)
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 1, 1)
        if body then GameTooltip:AddLine(body, nil, nil, nil, true) end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Check(parent, label, tip)
    local cb = CreateFrame("CheckButton", nil, parent)
    cb:SetSize(24, 24)
    local box = CreateFrame("Frame", nil, cb)
    box:SetSize(16, 16)
    box:SetPoint("CENTER")
    local bg = box:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    Fill(bg, COL.field)
    local edge = Edge(box)
    local tick = box:CreateTexture(nil, "OVERLAY")
    tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    tick:SetVertexColor(COL.accent[1], COL.accent[2], COL.accent[3], 1)
    tick:SetPoint("TOPLEFT", box, "TOPLEFT", -3, 3)
    tick:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 3, -3)
    cb:SetCheckedTexture(tick)
    local t = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    t:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    t:SetText(label)
    cb.label = t
    cb:SetHitRectInsets(0, -(t:GetStringWidth() or 0) - 4, 0, 0)
    if tip then Tip(cb, label, tip) end
    cb:HookScript("OnEnter", function() EdgeColor(edge, COL.accent[1], COL.accent[2], COL.accent[3]) end)
    cb:HookScript("OnLeave", function() EdgeColor(edge, 0, 0, 0) end)
    return cb
end

local function Button(parent, label, width, onClick, tip)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width or 100, 22)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    Fill(bg, COL.button)
    local edge = Edge(b)
    b:SetNormalFontObject("GameFontHighlightSmall")
    b:SetHighlightFontObject("GameFontHighlightSmall")
    b:SetDisabledFontObject("GameFontDisableSmall")
    b:SetText(label)
    b:SetScript("OnClick", onClick)
    if tip then Tip(b, label, tip) end
    b:HookScript("OnEnter", function() Fill(bg, COL.hover) EdgeColor(edge, COL.accent[1], COL.accent[2], COL.accent[3]) end)
    b:HookScript("OnLeave", function() Fill(bg, COL.button) EdgeColor(edge, 0, 0, 0) end)
    b:HookScript("OnMouseDown", function() Fill(bg, COL.down) end)
    b:HookScript("OnMouseUp", function(self) Fill(bg, self:IsMouseOver() and COL.hover or COL.button) end)
    return b
end

local function Edit(parent, width, tip)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetSize(width, 20)
    e:SetAutoFocus(false)
    e:SetFontObject("GameFontHighlightSmall")
    e:SetTextInsets(5, 5, 0, 0)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local bg = e:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    Fill(bg, COL.field)
    local edge = Edge(e)
    e:HookScript("OnEditFocusGained", function() EdgeColor(edge, COL.accent[1], COL.accent[2], COL.accent[3]) end)
    e:HookScript("OnEditFocusLost", function() EdgeColor(edge, 0, 0, 0) end)
    if tip then Tip(e, tip[1], tip[2]) end
    return e
end

local function Header(parent, text, y)
    local h = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    h:SetPoint("TOPLEFT", PAD, y)
    h:SetText(text)
    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 1, 1, 0.12)
    line:SetPoint("TOPLEFT", PAD, y - 16)
    line:SetPoint("TOPRIGHT", -PAD, y - 16)
    line:SetHeight(1)
    return h
end

-- the X in the corner: two crossed lines, red under the mouse
local function CloseX(parent, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(22, 22)
    local lines = {}
    for i, rot in ipairs({ 45, -45 }) do
        local t = b:CreateTexture(nil, "ARTWORK")
        t:SetSize(12, 2)
        t:SetPoint("CENTER")
        t:SetColorTexture(0.7, 0.7, 0.7, 1)
        t:SetRotation(math.rad(rot))
        lines[i] = t
    end
    b:SetScript("OnEnter", function() for _, t in ipairs(lines) do t:SetColorTexture(0.9, 0.3, 0.3, 1) end end)
    b:SetScript("OnLeave", function() for _, t in ipairs(lines) do t:SetColorTexture(0.7, 0.7, 0.7, 1) end end)
    b:SetScript("OnClick", onClick)
    return b
end

local function Note(parent, text, y, h)
    local n = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    n:SetPoint("TOPLEFT", PAD + 4, y)
    n:SetPoint("RIGHT", -PAD, 0)
    n:SetJustifyH("LEFT")
    n:SetJustifyV("TOP")
    n:SetWordWrap(true)
    n:SetText(text)
    if h then n:SetHeight(h) end
    return n
end

local function Build()
    if win then return win end
    win = CreateFrame("Frame", "SnowballerConfig", UIParent)
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetMovable(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:SetClampedToScreen(true)
    Backdrop(win)
    win:Hide()
    tinsert(UISpecialFrames, "SnowballerConfig")      -- Escape closes it

    -- the title band, with the accent line under it
    local band = win:CreateTexture(nil, "BACKGROUND", nil, 1)
    band:SetPoint("TOPLEFT", 1, -1)
    band:SetPoint("TOPRIGHT", -1, -1)
    band:SetHeight(44)
    Fill(band, COL.header)
    local rule = win:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("TOPLEFT", band, "BOTTOMLEFT")
    rule:SetPoint("TOPRIGHT", band, "BOTTOMRIGHT")
    rule:SetHeight(1)
    rule:SetColorTexture(COL.accent[1], COL.accent[2], COL.accent[3], 0.6)
    local title = win:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
    title:SetPoint("TOPLEFT", PAD, -8)
    title:SetText("Snowballer")
    local sub = win:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    sub:SetText("a Snowball button that only throws while you are in the air")
    local close = CloseX(win, function() win:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -12)

    local y = -54
    local function Row(h) local at = y y = y - h return at end

    -- ---- when it is up ----
    Header(win, "When it is up", Row(24))
    win.enabled = Check(win, "Enabled", "Off, and nothing of Snowballer is on screen or listening.")
    win.enabled:SetPoint("TOPLEFT", PAD - 4, Row(24))
    win.enabled:SetScript("OnClick", function(self) SB.Cfg().enabled = self:GetChecked() and true or false SB.Apply() SB.RefreshWindow() end)
    win.raids = Check(win, "Only in raids",
        "Shown only inside a raid instance (Naxxramas and the rest). Off, and it is up everywhere - handy for testing.")
    win.raids:SetPoint("TOPLEFT", PAD - 4, Row(24))
    win.raids:SetScript("OnClick", function(self) SB.Cfg().raidsOnly = self:GetChecked() and true or false SB.Apply() SB.RefreshWindow() end)
    win.chatty = Check(win, "Explain in chat",
        "Chat lines on why a throw did not happen (locked on the ground, no Snowballs, the game's own error) and what a press of the mouse button did. Off by default.")
    win.chatty:SetPoint("TOPLEFT", PAD - 4, Row(24))
    win.chatty:SetScript("OnClick", function(self) SB.Cfg().chatty = self:GetChecked() and true or false end)

    local tgLabel = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    tgLabel:SetPoint("TOPLEFT", PAD + 4, Row(22) - 4)
    tgLabel:SetText("Only while targeting (empty = always)")
    local tgTip = { "Only while targeting", "Mob names, comma-separated; empty = always. Press Enter or Set.\n\n"
        .. "Decided out of combat (the game lets no addon show or hide a secure button in a fight): target Maexxna "
        .. "before the pull and the button is up for the whole fight; the next change of target after the fight takes it down." }
    -- the box on its own row, so Set and Clear stay inside the window
    win.targets = Edit(win, 236, tgTip)
    win.targets:SetPoint("TOPLEFT", PAD + 10, Row(28) - 4)
    win.targets:SetScript("OnEnterPressed", function(self) SB.SetTargets(self:GetText()) self:ClearFocus() SB.RefreshWindow() end)
    local tset = Button(win, "Set", 44, function() SB.SetTargets(win.targets:GetText()) win.targets:ClearFocus() SB.RefreshWindow() end)
    tset:SetPoint("LEFT", win.targets, "RIGHT", 6, 0)
    local tclear = Button(win, "Clear", 50, function() SB.SetTargets("") SB.RefreshWindow() end)
    tclear:SetPoint("LEFT", tset, "RIGHT", 2, 0)
    -- a boss or trash mob from the list (Readycheck's when it is loaded, else the copy)
    if UIDropDownMenu_Initialize and ToggleDropDownMenu then
        local menu = CreateFrame("Frame", "SnowballerBossMenu", UIParent, "UIDropDownMenuTemplate")
        local function Pick(name)
            SB.SetTargets(SB.AddTarget(SB.Cfg().targets, name))
            SB.RefreshWindow()
            CloseDropDownMenus()
        end
        -- raid > bosses, then "Trash: <section>" > mobs
        local function Init(self, level, list)
            level = level or 1
            if level == 1 then
                for _, entry in ipairs(SB.BossLists()) do
                    local info = UIDropDownMenu_CreateInfo()
                    info.text, info.hasArrow, info.notCheckable, info.menuList = entry[1], true, true, entry
                    UIDropDownMenu_AddButton(info, level)
                end
            elseif type(list) == "table" and list.names then
                for _, mob in ipairs(list.names) do
                    local info = UIDropDownMenu_CreateInfo()
                    info.text, info.notCheckable = mob, true
                    info.func = function() Pick(mob) end
                    UIDropDownMenu_AddButton(info, level)
                end
            elseif type(list) == "table" then
                for _, boss in ipairs(list[2]) do
                    local info = UIDropDownMenu_CreateInfo()
                    info.text, info.notCheckable = boss, true
                    info.func = function() Pick(boss) end
                    UIDropDownMenu_AddButton(info, level)
                end
                for _, sec in ipairs(list.trash or {}) do
                    local info = UIDropDownMenu_CreateInfo()
                    info.text, info.hasArrow, info.notCheckable = "Trash: " .. sec[1], true, true
                    info.menuList = { names = sec[2] }
                    UIDropDownMenu_AddButton(info, level)
                end
            end
        end
        UIDropDownMenu_Initialize(menu, Init, "MENU")
        local pickBtn = Button(win, "Pick a boss or trash mob...", 190,
            function(self) ToggleDropDownMenu(1, nil, menu, self, 0, 0) end,
            "Adds one to the list. Readycheck's raid lists when it is loaded, else Snowballer's own copy.")
        pickBtn:SetPoint("TOPLEFT", PAD + 4, Row(30) - 2)
    end
    Note(win, "e.g. Maexxna: target her before the pull and the button is up for the fight.", Row(26))

    -- ---- the icon ----
    Header(win, "The icon", Row(26))
    win.icon = Check(win, "Show the icon", "Off, and there is nothing on screen to click: only the mouse button below throws.")
    win.icon:SetPoint("TOPLEFT", PAD - 4, Row(24))
    win.icon:SetScript("OnClick", function(self) SB.Cfg().showIcon = self:GetChecked() and true or false SB.Apply() SB.RefreshWindow() end)
    local sizeLabel = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    sizeLabel:SetPoint("TOPLEFT", PAD + 4, Row(28) - 4)
    sizeLabel:SetText("Size")
    win.size = Edit(win, 44, { "Icon size", "24 to 200. Press Enter, or use - and +." })
    win.size:SetPoint("LEFT", sizeLabel, "RIGHT", 16, 0)
    win.size:SetNumeric(true)
    win.size:SetMaxLetters(3)
    win.size:SetScript("OnEnterPressed", function(self) SB.SetSize(self:GetText()) self:ClearFocus() SB.RefreshWindow() end)
    local minus = Button(win, "-", 24, function() SB.SetSize((SB.Cfg().size or 45) - 5) SB.RefreshWindow() end)
    minus:SetPoint("LEFT", win.size, "RIGHT", 6, 0)
    local plus = Button(win, "+", 24, function() SB.SetSize((SB.Cfg().size or 45) + 5) SB.RefreshWindow() end)
    plus:SetPoint("LEFT", minus, "RIGHT", 2, 0)
    win.move = Button(win, "Move", 70, function() SB.ToggleMove() SB.RefreshWindow() end,
        "Drag the icon where you want it, then press this again to lock it.")
    win.move:SetPoint("LEFT", plus, "RIGHT", 14, 0)
    local reset = Button(win, "Reset spot", 90, function() SB.ResetSpot() SB.RefreshWindow() end,
        "Back to the default spot: right of the centre of the screen, a little up.")
    reset:SetPoint("LEFT", win.move, "RIGHT", 2, 0)

    -- the count's font: a menu of LibSharedMedia's fonts (or the few built in),
    -- split into alphabetical groups when there are many
    local fontLabel = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    fontLabel:SetPoint("TOPLEFT", PAD + 4, Row(30) - 6)
    fontLabel:SetText("Font")
    win.font = Button(win, SB.DEFAULT_FONT, 180, nil,
        "The font of the count on the icon. Every font LibSharedMedia knows when it is installed, else the game's own.")
    win.font:SetPoint("LEFT", fontLabel, "RIGHT", 16, 0)
    if UIDropDownMenu_Initialize and ToggleDropDownMenu then
        local fmenu = CreateFrame("Frame", "SnowballerFontMenu", UIParent, "UIDropDownMenuTemplate")
        local function Pick(name)
            SB.SetFont(name)
            SB.RefreshWindow()
            CloseDropDownMenus()
        end
        local function AddFont(name, level)
            local info = UIDropDownMenu_CreateInfo()
            info.text = name
            info.checked = (SB.Cfg().font == name)
            info.func = function() Pick(name) end
            UIDropDownMenu_AddButton(info, level)
        end
        local function Init(self, level, group)
            level = level or 1
            local names = SB.FontList()
            if level == 1 then
                if #names <= 24 then
                    for _, n in ipairs(names) do AddFont(n, level) end
                else
                    -- groups of up to 24, by first letter
                    local i = 1
                    while i <= #names do
                        local j = math.min(#names, i + 23)
                        local info = UIDropDownMenu_CreateInfo()
                        info.text = names[i]:sub(1, 1):upper() .. " - " .. names[j]:sub(1, 1):upper()
                        info.hasArrow, info.notCheckable = true, true
                        info.menuList = { from = i, to = j }
                        UIDropDownMenu_AddButton(info, level)
                        i = j + 1
                    end
                end
            elseif type(group) == "table" then
                for k = group.from, group.to do if names[k] then AddFont(names[k], level) end end
            end
        end
        UIDropDownMenu_Initialize(fmenu, Init, "MENU")
        win.font:SetScript("OnClick", function(self) ToggleDropDownMenu(1, nil, fmenu, self, 0, 0) end)
    else
        win.font:SetScript("OnClick", function() SB.Print("/snow font <name> sets the font (no menu on this client).") end)
    end

    -- ---- the mouse button ----
    Header(win, "Mouse button that throws only in the air", Row(32))
    local mbLabel = win:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    mbLabel:SetPoint("TOPLEFT", PAD + 4, Row(26) - 4)
    mbLabel:SetText("Button")
    local mbTip = { "Mouse button", "BUTTON3 (middle), BUTTON4 or BUTTON5 (the side buttons), with modifiers in front: "
        .. "SHIFT-BUTTON4, ALT-BUTTON5. Press Enter or Set.\n\n"
        .. "Only that exact combination becomes the snowball; the button's other combinations keep doing what your "
        .. "Key Bindings say.\n\n"
        .. "Why a mouse button and not a key: the game runs a key or a macro line without looking at the screen, "
        .. "but offers a mouse press to what is under the cursor first - the only place an addon can stand in the way "
        .. "on the ground. A \"/click SnowballerButton\" line in a macro throws wherever you are.\n\n"
        .. "The game's limits: the press has to land on the world (over a window, the window eats it), and while "
        .. "you hold the right mouse button to steer, a press throws on the ground too." }
    win.button = Edit(win, 150, mbTip)
    win.button:SetPoint("LEFT", mbLabel, "RIGHT", 16, 0)
    win.button:SetScript("OnEnterPressed", function(self)
        if SB.SetButton(self:GetText()) then self:ClearFocus() end
        SB.RefreshWindow()
    end)
    local set = Button(win, "Set", 44, function()
        if SB.SetButton(win.button:GetText()) then win.button:ClearFocus() end
        SB.RefreshWindow()
    end)
    set:SetPoint("LEFT", win.button, "RIGHT", 6, 0)
    local off = Button(win, "Off", 44, function() SB.SetButton("") SB.RefreshWindow() end)
    off:SetPoint("LEFT", set, "RIGHT", 2, 0)
    Note(win, "BUTTON3, BUTTON4 or BUTTON5, modifiers in front (SHIFT-BUTTON4). Only that exact combination "
        .. "becomes the snowball; its other combinations keep your own bindings. Hover the box for the why and the limits.",
        Row(44))

    -- ---- the status line ----
    win.status = win:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    win.status:SetPoint("TOPLEFT", PAD, Row(30) - 6)
    win.status:SetPoint("RIGHT", -PAD, 0)
    win.status:SetJustifyH("LEFT")
    win.status:SetWordWrap(true)
    win:SetSize(W, -y + 24)
    return win
end

function SB.RefreshWindow()
    if not (win and win:IsShown()) then return end
    local c = SB.Cfg()
    win.enabled:SetChecked(c.enabled)
    win.raids:SetChecked(c.raidsOnly)
    win.icon:SetChecked(c.showIcon)
    win.chatty:SetChecked(c.chatty)
    if not win.size:HasFocus() then win.size:SetText(tostring(c.size or 45)) end
    if not win.button:HasFocus() then win.button:SetText(c.airButton or "") end
    if not win.targets:HasFocus() then win.targets:SetText(c.targets or "") end
    win.move:SetText(SB.moving and "Lock" or "Move")
    win.font:SetText(c.font or SB.DEFAULT_FONT)
    local why = ""
    if c.enabled and c.raidsOnly then
        local inInstance, kind = IsInInstance()
        if not (inInstance and kind == "raid") then why = " - not in a raid, so it is hidden right now" end
    end
    if why == "" and c.enabled and c.targets ~= "" and SB.TargetListed and not SB.TargetListed(c) then
        why = " - not targeting one of the listed mobs, so it is hidden right now"
    end
    win.status:SetText("now: " .. SB.Status() .. why)
end

-- A window that has just been asked for comes up over a moment instead of
-- all at once: shown at alpha 0, then to the alpha it had, a step on every
-- drawn frame. One OnUpdate does every fade and runs only while one is
-- under way.
local fadeDriver
local fading = {}
local function FadeIn(frame, dur)
    if not frame then return end
    local r = fading[frame]
    local to = r and r.to or frame:GetAlpha() or 1
    if to <= 0 then to = 1 end
    frame:SetAlpha(0)
    frame:Show()
    fading[frame] = { t0 = GetTime(), dur = dur or 0.3, to = to }
    if not fadeDriver then
        fadeDriver = CreateFrame("Frame")
        fadeDriver:SetScript("OnUpdate", function(self)
            local now, any = GetTime(), false
            for f, rec in pairs(fading) do
                local t = (now - rec.t0) / rec.dur
                if t >= 1 or not f:IsShown() then
                    f:SetAlpha(rec.to)
                    fading[f] = nil
                else
                    f:SetAlpha(rec.to * (1 - (1 - t) * (1 - t)))
                    any = true
                end
            end
            if not any then self:Hide() end
        end)
    end
    fadeDriver:Show()
end

function SB.ToggleWindow()
    local w = Build()
    if w:IsShown() then w:Hide() return end
    FadeIn(w)
    SB.RefreshWindow()
end

-- in the game's own AddOns settings list too, when that list takes addons
if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    local panel = CreateFrame("Frame")
    local t = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    t:SetPoint("TOPLEFT", 16, -16)
    t:SetText("Snowballer")
    local open = Button(panel, "Open the settings window", 200, function() SB.ToggleWindow() end)
    open:SetPoint("TOPLEFT", 16, -44)
    local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, panel, "Snowballer")
    if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
end

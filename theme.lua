local _, AzerothCompendium = ...
local hooksecurefunc, C_Timer, CreateFrame = AzerothCompendium.TraceEnv("theme")
local Theme = {}
AzerothCompendium.Theme = Theme
Theme.records = {}
Theme.roots = {}
Theme.MEDIA = "Interface\\AddOns\\AzerothCompendium\\media\\ui\\modern\\"
Theme.WHITE = "Interface\\Buttons\\WHITE8X8"
Theme.shapes = setmetatable({}, {__mode = "k"})
Theme.tints = setmetatable({}, {__mode = "k"})
Theme.PALETTES = {
    modern = {
        window = {0.067, 0.071, 0.082, 1},
        edge = {0.16, 0.17, 0.19, 1},
        panel = {0.094, 0.098, 0.114, 1},
        control = {0.125, 0.13, 0.15, 1},
        hover = {0.17, 0.18, 0.205, 1},
        selected = {0.2, 0.21, 0.245, 1},
        thumb = {0.3, 0.31, 0.35, 1},
        border = {0.22, 0.23, 0.26, 1},
        accent = {0.36, 0.78, 0.98, 1},
        accentDark = {0.13, 0.36, 0.48, 1},
        title = {1, 0.82, 0.2, 1},
        muted = {0.55, 0.56, 0.6, 1},
        detail = {0.133, 0.137, 0.153, 1},
    },
    materialdark = {
        window = {0.071, 0.071, 0.071, 1},
        edge = {0.2, 0.2, 0.2, 1},
        panel = {0.118, 0.118, 0.118, 1},
        control = {0.173, 0.173, 0.173, 1},
        hover = {0.208, 0.208, 0.208, 1},
        selected = {0.235, 0.235, 0.235, 1},
        thumb = {0.38, 0.38, 0.38, 1},
        border = {0.259, 0.259, 0.259, 1},
        accent = {0.733, 0.525, 0.988, 1},
        accentDark = {0.3, 0.2, 0.45, 1},
        title = {0.87, 0.87, 0.87, 1},
        muted = {0.6, 0.6, 0.6, 1},
        detail = {0.133, 0.137, 0.153, 1},
    },
    materiallight = {
        window = {0.565, 0.643, 0.682, 1},
        edge = {0.69, 0.745, 0.773, 1},
        panel = {0.471, 0.565, 0.612, 1},
        control = {0.376, 0.49, 0.545, 1},
        hover = {0.329, 0.431, 0.478, 1},
        selected = {0.271, 0.353, 0.392, 1},
        thumb = {0.812, 0.847, 0.863, 1},
        border = {0.271, 0.353, 0.392, 1},
        accent = {0.082, 0.396, 0.753, 1},
        accentDark = {0.733, 0.871, 0.984, 1},
        title = {1, 1, 1, 1},
        muted = {0.925, 0.937, 0.945, 1},
        detail = {0.11, 0.115, 0.133, 1},
    },
}

Theme.colors = {}
for key, color in pairs(Theme.PALETTES.modern) do
    Theme.colors[key] = {unpack(color)}
end

Theme.radius = {
    window = 8,
    panel = 6,
    control = 5,
    tab = 6,
}

Theme.FLATBACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
}

Theme.CORNERS = {{"TOPLEFT", 0, 0.5, 0, 0.5}, {"TOPRIGHT", 0.5, 1, 0, 0.5}, {"BOTTOMLEFT", 0, 0.5, 0.5, 1}, {"BOTTOMRIGHT", 0.5, 1, 0.5, 1}}
Theme.WINDOWKEYS = {"NineSlice", "Bg", "TopTileStreaks", "TitleBg", "PortraitContainer", "portrait", "PortraitFrame", "TopLeftCorner", "TopRightCorner", "TopBorder", "LeftBorder", "RightBorder", "BottomBorder", "BotLeftCorner", "BotRightCorner", "BottomLeftCorner", "BottomRightCorner", "BtnCornerLeft", "BtnCornerRight", "ButtonBottomBorder", "fallbackBackground"}
Theme.INSETKEYS = {"NineSlice", "Bg", "InsetBorderTop", "InsetBorderBottom", "InsetBorderLeft", "InsetBorderRight", "InsetBorderTopLeft", "InsetBorderTopRight", "InsetBorderBottomLeft", "InsetBorderBottomRight"}
Theme.BUTTONKEYS = {"Left", "Middle", "Right", "Center", "Background"}
Theme.TEXTUREGETTERS = {"GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture"}

function AzerothCompendium:GetDesign()
    local raw = type(ACOTAB) == "table" and ACOTAB["DESIGN"] or nil
    if Theme.design ~= nil and raw == Theme.rawDesign then return Theme.design end
    local value = self:GetConfig("DESIGN", "modern")
    if value ~= "forever" and not Theme.PALETTES[value] then value = "modern" end
    Theme.rawDesign = ACOTAB["DESIGN"]
    Theme.design = value
    return value
end

function AzerothCompendium:SetDesign(value, fromShared)
    if value ~= "forever" and not Theme.PALETTES[value] then value = "modern" end
    self:SetConfig("DESIGN", value)
    Theme.rawDesign = value
    Theme.design = value
    if self.SetUIDesign ~= nil then self:SetUIDesign(value) end
    Theme:Refresh()
    Theme.PageText:RefreshAll()
    if AzerothCompendium.Abilities and AzerothCompendium.Abilities.RefreshAll then AzerothCompendium.Abilities:RefreshAll() end
    if AzerothCompendium.SyncSettingsAppearance then AzerothCompendium:SyncSettingsAppearance() end
    if not fromShared and self.SetSharedSetting ~= nil then self:SetSharedSetting("DESIGN", value) end
end

function Theme:IsModern()
    return AzerothCompendium:GetDesign() ~= "forever"
end

function Theme:ApplyPalette()
    local palette = self.PALETTES[AzerothCompendium:GetDesign()] or self.PALETTES.modern
    if self.palette == palette then return end
    self.palette = palette
    for key, color in pairs(palette) do
        local target = self.colors[key]
        for i = 1, 4 do
            target[i] = color[i]
        end
    end

    for shape, color in pairs(self.shapes) do
        self:Paint(shape, color)
    end

    for texture, color in pairs(self.tints) do
        texture:SetVertexColor(unpack(color))
    end
end

function Theme:Tint(texture, color)
    self.tints[texture] = color
    texture:SetVertexColor(unpack(color))
end

function Theme:Child(frame, key)
    local value = frame[key]
    if value == nil and type(frame.GetName) == "function" then
        local name = frame:GetName()
        if name then value = _G[name .. key] end
    end

    if type(value) == "table" and type(value.SetAlpha) == "function" then return value end
    return nil
end

function Theme:NewRecord(frame)
    local record = {
        frame = frame,
        hide = {},
        alpha = {},
        show = {},
    }

    frame.acoTheme = record
    tinsert(self.records, record)
    return record
end

function Theme:Hide(record, region)
    if region == nil or record.alpha[region] ~= nil then return end
    record.alpha[region] = region:GetAlpha()
    tinsert(record.hide, region)
end

function Theme:HideKeys(record, frame, keys)
    for _, key in ipairs(keys) do
        self:Hide(record, self:Child(frame, key))
    end
end

function Theme:HideButtonTextures(record, button)
    for _, getter in ipairs(self.TEXTUREGETTERS) do
        if type(button[getter]) == "function" then self:Hide(record, button[getter](button)) end
    end
end

function Theme:SavePoints(region)
    local points = {}
    for index = 1, region:GetNumPoints() do
        points[index] = {region:GetPoint(index)}
    end
    return points
end

function Theme:RestorePoints(region, points)
    region:ClearAllPoints()
    for _, point in ipairs(points or {}) do
        region:SetPoint(unpack(point))
    end
end

function Theme:Piece(record, parent, layer, sublevel, file)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel)
    texture:SetTexture(file)
    texture:Hide()
    tinsert(record.show, texture)
    return texture
end

function Theme:Anchor(parent)
    local anchor = parent:CreateTexture(nil, "BACKGROUND")
    anchor:SetSize(1, 1)
    return anchor
end

function Theme:Round(record, parent, layer, sublevel, color, radius, anchor, inset)
    anchor = anchor or parent
    inset = inset or 0
    local shape = {}
    local corners = {}
    for _, def in ipairs(self.CORNERS) do
        local corner = self:Piece(record, parent, layer, sublevel, self.MEDIA .. "circle")
        corner:SetSize(radius, radius)
        corner:SetTexCoord(def[2], def[3], def[4], def[5])
        corner:SetPoint(def[1], anchor, def[1], def[1]:find("LEFT") and inset or -inset, def[1]:find("TOP") and -inset or inset)
        corners[def[1]] = corner
        tinsert(shape, corner)
    end

    local top = self:Piece(record, parent, layer, sublevel, self.WHITE)
    top:SetPoint("TOPLEFT", corners.TOPLEFT, "TOPRIGHT")
    top:SetPoint("BOTTOMRIGHT", corners.TOPRIGHT, "BOTTOMLEFT")
    local bottom = self:Piece(record, parent, layer, sublevel, self.WHITE)
    bottom:SetPoint("TOPLEFT", corners.BOTTOMLEFT, "TOPRIGHT")
    bottom:SetPoint("BOTTOMRIGHT", corners.BOTTOMRIGHT, "BOTTOMLEFT")
    local middle = self:Piece(record, parent, layer, sublevel, self.WHITE)
    middle:SetPoint("TOPLEFT", corners.TOPLEFT, "BOTTOMLEFT")
    middle:SetPoint("BOTTOMRIGHT", corners.BOTTOMRIGHT, "TOPRIGHT")
    tinsert(shape, top)
    tinsert(shape, bottom)
    tinsert(shape, middle)
    self.shapes[shape] = color
    self:Paint(shape, color)
    return shape
end

function Theme:Paint(shape, color)
    for _, piece in ipairs(shape) do
        piece:SetVertexColor(unpack(color))
    end
end

function Theme:ShowShape(shape, shown)
    for _, piece in ipairs(shape) do
        piece:SetShown(shown)
    end
end

function Theme:Bar(record, parent, target, side)
    local anchor = self:Anchor(parent)
    if side == "BOTTOM" then
        anchor:SetHeight(3)
        anchor:SetPoint("TOPLEFT", target, "BOTTOMLEFT", 7, -1)
        anchor:SetPoint("TOPRIGHT", target, "BOTTOMRIGHT", -7, -1)
        return self:Round(record, parent, "OVERLAY", 7, self.colors.accent, 1.5, anchor)
    end

    anchor:SetWidth(3)
    if side == "LEFT" then
        anchor:SetPoint("TOPRIGHT", target, "TOPLEFT", -4, -8)
        anchor:SetPoint("BOTTOMRIGHT", target, "BOTTOMLEFT", -4, 8)
    else
        anchor:SetPoint("TOPLEFT", target, "TOPRIGHT", 4, -8)
        anchor:SetPoint("BOTTOMLEFT", target, "BOTTOMRIGHT", 4, 8)
    end
    return self:Round(record, parent, "OVERLAY", 7, self.colors.accent, 1.5, anchor)
end

function Theme:SwapMask(record, icon, original, modern)
    if record.mask == nil and modern then
        local holder = icon:GetParent()
        local ok, mask = pcall(holder.CreateMaskTexture, holder)
        if ok and mask then
            mask:SetTexture(self.MEDIA .. "roundmask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(icon)
            record.mask = mask
        else
            record.mask = false
        end
    end

    if record.masked == modern then return end
    record.masked = modern
    if original then pcall(modern and icon.RemoveMaskTexture or icon.AddMaskTexture, icon, original) end
    if record.mask then pcall(modern and icon.AddMaskTexture or icon.RemoveMaskTexture, icon, record.mask) end
end

function Theme:AddHover(frame, shape, isActive, idle)
    frame:HookScript("OnEnter", function()
        if Theme:IsModern() and not (isActive and isActive()) then Theme:Paint(shape, Theme.colors.hover) end
    end)

    frame:HookScript("OnLeave", function()
        if Theme:IsModern() and not (isActive and isActive()) then Theme:Paint(shape, idle or Theme.colors.control) end
    end)
end

function Theme:HideFrames(record, frame, keys)
    record.frames = record.frames or {}
    record.shown = record.shown or {}
    for _, key in ipairs(keys) do
        local region = self:Child(frame, key)
        if region and region.IsObjectType and region:IsObjectType("Frame") and record.shown[region] == nil then
            record.shown[region] = region:IsShown()
            tinsert(record.frames, region)
        end
    end
end

function Theme:ApplyRecord(record, modern)
    for _, region in ipairs(record.hide) do
        region:SetAlpha(modern and 0 or record.alpha[region])
    end

    for _, region in ipairs(record.frames or {}) do
        region:SetShown(not modern and record.shown[region])
    end

    for _, region in ipairs(record.show) do
        region:SetShown(modern)
    end

    if record.update then record.update(modern) end
end

function Theme:UpdateFrame(frame)
    local record = frame and frame.acoTheme
    if record and record.update and self:IsModern() then record.update(true) end
end

function Theme:SkinClose(record, close)
    self:HideButtonTextures(record, close)
    local hover = self:Round(record, close, "BACKGROUND", -8, self.colors.hover, self.radius.control)
    self:ShowShape(hover, false)
    local cross = self:Piece(record, close, "OVERLAY", 0, self.MEDIA .. "close")
    cross:SetSize(20, 20)
    cross:SetPoint("CENTER", close, "CENTER", 0, 0)
    Theme:Tint(cross, Theme.colors.muted)
    close:HookScript("OnEnter", function()
        if not Theme:IsModern() then return end
        Theme:ShowShape(hover, true)
        cross:SetVertexColor(1, 0.4, 0.4)
    end)
    close:HookScript("OnLeave", function()
        if not Theme:IsModern() then return end
        Theme:ShowShape(hover, false)
        cross:SetVertexColor(unpack(Theme.colors.muted))
    end)
    return hover
end

function Theme:GetTitleText(frame)
    if type(frame.GetTitleText) == "function" then
        local ok, title = pcall(frame.GetTitleText, frame)
        if ok and title then return title end
    end

    if type(frame.TitleContainer) == "table" and frame.TitleContainer.TitleText then return frame.TitleContainer.TitleText end
    if frame.TitleText then return frame.TitleText end
    local name = frame:GetName()
    return name and _G[name .. "TitleText"] or nil
end

function Theme:SkinWindow(frame)
    local record = self:NewRecord(frame)
    self:HideKeys(record, frame, self.WINDOWKEYS)
    self:HideFrames(record, frame, self.WINDOWKEYS)
    local inset = self:Child(frame, "Inset")
    if inset then
        self:HideKeys(record, inset, self.INSETKEYS)
        self:HideFrames(record, inset, self.INSETKEYS)
    end
    self:Round(record, frame, "BACKGROUND", -8, self.colors.edge, self.radius.window)
    self:Round(record, frame, "BACKGROUND", -7, self.colors.window, self.radius.window - 1, frame, 1)
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(22, 22)
    icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -9)
    icon:SetTexture(AzerothCompendium:GetIcon())
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon:Hide()
    tinsert(record.show, icon)
    local title = self:GetTitleText(frame)
    local close = self:Child(frame, "CloseButton")
    local closeHover = close and self:SkinClose(record, close)
    if title then
        record.titlePoints = self:SavePoints(title)
        record.titleColor = {title:GetTextColor()}
    end

    if close then
        record.closePoints = self:SavePoints(close)
        record.closeWidth, record.closeHeight = close:GetSize()
    end

    record.update = function(modern)
        if title then
            if modern then
                title:ClearAllPoints()
                title:SetPoint("LEFT", icon, "RIGHT", 8, frame.acoSubtitle and 6 or 0)
                title:SetTextColor(unpack(Theme.colors.title))
            else
                Theme:RestorePoints(title, record.titlePoints)
                title:SetTextColor(unpack(record.titleColor))
            end
        end

        if close then
            if modern then
                Theme:ShowShape(closeHover, false)
                close:ClearAllPoints()
                close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, -8)
                close:SetSize(24, 24)
            else
                Theme:RestorePoints(close, record.closePoints)
                close:SetSize(record.closeWidth, record.closeHeight)
            end
        end
    end
end

function Theme:SkinContent(frame)
    local record = self:NewRecord(frame)
    self:Hide(record, frame.contentBackground)
    self:Hide(record, frame.border)
    self:Round(record, frame, "BACKGROUND", -8, self.colors.panel, self.radius.panel)
end

function Theme:SkinTopTab(button)
    local record = self:NewRecord(button)
    self:HideKeys(record, button, {"SquareBackground", "SquareBackgroundActive", "SquareBackgroundActiveGlow"})
    local parent = button.chrome or button
    local background = self:Round(record, parent, "BACKGROUND", -8, self.colors.control, self.radius.tab, button)
    local accent = self:Bar(record, parent, button, "BOTTOM")
    local function IsSelected() return button.isSelected == true end
    record.buttonWidth, record.buttonHeight = button:GetSize()
    record.iconWidth, record.iconHeight = button.Icon:GetSize()
    record.masked = false
    record.chromeLevel = parent:GetFrameLevel()
    record.update = function(modern)
        Theme:SwapMask(record, button.Icon, button.IconMask, modern)
        button.Icon:ClearAllPoints()
        if parent ~= button then parent:SetFrameLevel(modern and max(record.chromeLevel, button:GetFrameLevel() - 1) or record.chromeLevel) end
        if not modern then
            button:SetSize(record.buttonWidth, record.buttonHeight)
            button.Icon:SetSize(record.iconWidth, record.iconHeight)
            button.Icon:SetPoint("CENTER", button, "CENTER", button.questIcon and -2 or 0, button:GetIconYOffset(IsSelected()))
            if button.SquareBackground and button.SquareBackgroundActive then
                button.SquareBackground:SetShown(not IsSelected())
                button.SquareBackgroundActive:SetShown(IsSelected())
                if button.SquareBackgroundActiveGlow then button.SquareBackgroundActiveGlow:SetShown(IsSelected()) end
            end
            return
        end

        for _, key in ipairs({"SquareBackground", "SquareBackgroundActive", "SquareBackgroundActiveGlow"}) do
            if button[key] then button[key]:Hide() end
        end

        local inner = 28 * (button.iconScale or 1)
        button:SetSize(32, 32)
        button.Icon:SetSize(inner, inner)
        button.Icon:SetPoint("CENTER", button, "CENTER", 0, 0)
        Theme:ShowShape(accent, IsSelected())
        Theme:Paint(background, IsSelected() and Theme.colors.selected or Theme.colors.control)
    end

    for _, key in ipairs({"SquareBackground", "SquareBackgroundActive", "SquareBackgroundActiveGlow"}) do
        local art = self:Child(button, key)
        if art then
            local function Suppress()
                if Theme:IsModern() and art:IsShown() then art:Hide() end
            end

            hooksecurefunc(art, "Show", Suppress)
            hooksecurefunc(art, "SetShown", Suppress)
            hooksecurefunc(art, "SetAlpha", function(_, alpha)
                if Theme:IsModern() and alpha > 0 then art:SetAlpha(0) end
            end)
        end
    end

    self:AddHover(button, background, IsSelected)
    hooksecurefunc(button, "SetTabSelected", function() if Theme:IsModern() then record.update(true) end end)
end

function Theme:SkinSideTab(tab)
    local record = self:NewRecord(tab)
    self:HideKeys(record, tab, {"Background", "SelectedTexture", "HighlightTexture"})
    local holder = self:Anchor(tab)
    holder:SetPoint("TOPLEFT", tab.Icon, "TOPLEFT", -2, 2)
    holder:SetPoint("BOTTOMRIGHT", tab.Icon, "BOTTOMRIGHT", 2, -2)
    local background = self:Round(record, tab, "BACKGROUND", -8, self.colors.control, self.radius.tab, holder)
    local accent = self:Bar(record, tab, holder, "RIGHT")
    record.checked = tab.SelectedTexture ~= nil and tab.SelectedTexture:IsShown()
    record.tabWidth, record.tabHeight = tab:GetSize()
    record.iconWidth, record.iconHeight = tab.Icon:GetSize()
    record.iconPoints = self:SavePoints(tab.Icon)
    record.masked = false
    local function Center()
        tab.Icon:ClearAllPoints()
        tab.Icon:SetPoint("CENTER", tab, "CENTER", 0, 0)
        tab.Icon:SetSize(40, 40)
        tab.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end

    record.update = function(modern)
        Theme:SwapMask(record, tab.Icon, tab.Mask, modern)
        if not modern then
            tab:SetSize(record.tabWidth, record.tabHeight)
            tab.Icon:SetSize(record.iconWidth, record.iconHeight)
            Theme:RestorePoints(tab.Icon, record.iconPoints)
            if tab.UpdateIconInterior then tab:UpdateIconInterior() end
            return
        end

        tab:SetSize(48, 48)
        Center()
        Theme:ShowShape(accent, record.checked)
        Theme:Paint(background, record.checked and Theme.colors.selected or Theme.colors.control)
    end

    self:AddHover(tab, background, function() return record.checked end)
    if tab.UpdateIconInterior then hooksecurefunc(tab, "UpdateIconInterior", function() if Theme:IsModern() then Center() end end) end
    tab:HookScript("OnMouseDown", function() if Theme:IsModern() then Center() end end)
    tab:HookScript("OnMouseUp", function() if Theme:IsModern() then Center() end end)
    hooksecurefunc(tab, "SetChecked", function(_, checked)
        record.checked = checked == true
        if Theme:IsModern() then record.update(true) end
    end)
end

function Theme:SkinCheck(check)
    local record = self:NewRecord(check)
    self:HideButtonTextures(record, check)
    local inset = max(2, floor((check:GetWidth() or 0) * 0.18 + 0.5))
    local holder = self:Anchor(check)
    holder:SetPoint("TOPLEFT", check, "TOPLEFT", inset, -inset)
    holder:SetPoint("BOTTOMRIGHT", check, "BOTTOMRIGHT", -inset, inset)
    local border = self:Round(record, check, "BACKGROUND", -8, self.colors.border, 4, holder)
    local background = self:Round(record, check, "BACKGROUND", -7, self.colors.control, 3, holder, 1)
    self:Hide(record, check:GetCheckedTexture())
    if check.GetDisabledCheckedTexture then self:Hide(record, check:GetDisabledCheckedTexture()) end
    local mark = self:Piece(record, check, "OVERLAY", 7, self.MEDIA .. "check")
    mark:SetPoint("TOPLEFT", holder, "TOPLEFT", -1, 1)
    mark:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", 1, -1)
    record.update = function(modern)
        if not modern then return end
        local isChecked = check:GetChecked() == true
        local enabled = not check.IsEnabled or check:IsEnabled()
        mark:SetShown(isChecked)
        mark:SetVertexColor(Theme.colors.accent[1], Theme.colors.accent[2], Theme.colors.accent[3], enabled and 1 or 0.45)
        Theme:Paint(border, isChecked and Theme.colors.accentDark or Theme.colors.border)
        Theme:Paint(background, isChecked and Theme.colors.accentDark or Theme.colors.control)
    end

    hooksecurefunc(check, "SetChecked", function() if Theme:IsModern() then record.update(true) end end)
    check:HookScript("OnClick", function() if Theme:IsModern() then record.update(true) end end)
end

function Theme:GetPlaceholder(box)
    local text = type(box.acoPlaceholder) == "function" and box.acoPlaceholder() or box.acoPlaceholder or ""
    return (text:gsub("[:%s]+$", ""))
end

function Theme:SkinEdit(box)
    local record = self:NewRecord(box)
    self:HideKeys(record, box, {"Left", "Middle", "Right"})
    local holder = self:Anchor(box)
    holder:SetPoint("TOPLEFT", box, "TOPLEFT", box.acoSearch and 0 or -5, 0)
    holder:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 0, 0)
    self:Round(record, box, "BACKGROUND", -8, self.colors.control, self.radius.control, holder)
    if not box.acoSearch then return end
    local icon = box:CreateTexture(nil, "OVERLAY")
    icon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    icon:SetSize(14, 14)
    icon:SetPoint("LEFT", box, "LEFT", 9, -1)
    icon:SetVertexColor(0.75, 0.76, 0.8)
    icon:Hide()
    tinsert(record.show, icon)
    local placeholder = box:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    placeholder:SetPoint("LEFT", icon, "RIGHT", 7, 1)
    placeholder:SetPoint("RIGHT", box, "RIGHT", -8, 0)
    placeholder:SetJustifyH("LEFT")
    placeholder:Hide()
    record.insets = {box:GetTextInsets()}
    local function UpdatePlaceholder()
        local shown = Theme:IsModern() and (box:GetText() or "") == "" and (box.acoPlaceholderFocus or not box:HasFocus())
        placeholder:SetText(Theme:GetPlaceholder(box))
        placeholder:SetShown(shown)
    end

    record.update = function(modern)
        if modern then
            box:SetTextInsets(30, 8, 0, 0)
        else
            box:SetTextInsets(unpack(record.insets))
        end

        UpdatePlaceholder()
    end

    box:HookScript("OnTextChanged", UpdatePlaceholder)
    box:HookScript("OnEditFocusGained", UpdatePlaceholder)
    box:HookScript("OnEditFocusLost", UpdatePlaceholder)
end

function Theme:SkinButton(button)
    local record = self:NewRecord(button)
    self:HideKeys(record, button, self.BUTTONKEYS)
    self:HideButtonTextures(record, button)
    local background = self:Round(record, button, "BACKGROUND", -8, self.colors.control, self.radius.control)
    self:AddHover(button, background)
end

function Theme:SkinDropdown(button)
    local record = self:NewRecord(button)
    self:HideKeys(record, button, self.BUTTONKEYS)
    self:HideKeys(record, button, {"Arrow"})
    self:HideButtonTextures(record, button)
    local background = self:Round(record, button, "BACKGROUND", -8, self.colors.control, self.radius.control)
    local chevron = self:Piece(record, button, "OVERLAY", 0, self.MEDIA .. "chevron")
    chevron:SetSize(16, 16)
    chevron:SetPoint("RIGHT", button, "RIGHT", -8, 0)
    Theme:Tint(chevron, Theme.colors.muted)
    local text = button.Text or (button.GetFontString and button:GetFontString())
    if text then
        record.textColor = {text:GetTextColor()}
        record.textPoints = self:SavePoints(text)
    end

    record.update = function(modern)
        if text == nil then return end
        if modern then
            text:SetTextColor(0.9, 0.9, 0.92)
            text:ClearAllPoints()
            text:SetPoint("LEFT", button, "LEFT", 12, 0)
            text:SetPoint("RIGHT", chevron, "LEFT", -6, 0)
            text:SetJustifyH("LEFT")
        else
            text:SetTextColor(unpack(record.textColor))
            Theme:RestorePoints(text, record.textPoints)
        end
    end

    self:AddHover(button, background)
    button:HookScript("OnEnter", function() if Theme:IsModern() and text then text:SetTextColor(1, 1, 1) end end)
    button:HookScript("OnLeave", function() if Theme:IsModern() and text then text:SetTextColor(0.9, 0.9, 0.92) end end)
end

function Theme:SkinSegment(button)
    local record = self:NewRecord(button)
    self:HideKeys(record, button, self.BUTTONKEYS)
    self:HideKeys(record, button, {"Arrow"})
    self:HideButtonTextures(record, button)
    local pill = self:Round(record, button, "BACKGROUND", -6, self.colors.selected, self.radius.control)
    local hovered = false
    local chevron, text = nil, nil
    if button.acoDropdown then
        chevron = self:Piece(record, button, "OVERLAY", 0, self.MEDIA .. "chevron")
        chevron:SetSize(14, 14)
        chevron:SetPoint("RIGHT", button, "RIGHT", -6, 0)
        Theme:Tint(chevron, Theme.colors.muted)
        text = button.Text or (button.GetFontString and button:GetFontString())
        if text then record.textPoints = self:SavePoints(text) end
    end

    local function Selected() return button.acoSegment() == true end
    record.update = function(modern)
        if text then
            if modern then
                text:ClearAllPoints()
                text:SetPoint("LEFT", button, "LEFT", 8, 0)
                text:SetPoint("RIGHT", chevron, "LEFT", -2, 0)
            else
                Theme:RestorePoints(text, record.textPoints)
            end
        end
        if not modern then return end
        local selected = Selected()
        Theme:ShowShape(pill, selected or hovered)
        Theme:Paint(pill, selected and Theme.colors.selected or Theme.colors.hover)
    end

    button:HookScript("OnEnter", function()
        hovered = true
        if Theme:IsModern() then record.update(true) end
    end)

    button:HookScript("OnLeave", function()
        hovered = false
        if Theme:IsModern() then record.update(true) end
    end)
end

function Theme:SkinSegmentGroup(frame)
    local record = self:NewRecord(frame)
    self:Round(record, frame, "BACKGROUND", -8, frame.acoSegmentColor or self.colors.panel, self.radius.panel)
end

function Theme:SkinScrollBar(bar)
    local record = self:NewRecord(bar)
    local track = bar.Track
    local thumb = track.Thumb or bar.Thumb
    for _, region in ipairs({track:GetRegions()}) do
        if region:GetObjectType() == "Texture" then self:Hide(record, region) end
    end

    if thumb then
        for _, region in ipairs({thumb:GetRegions()}) do
            if region:GetObjectType() == "Texture" then self:Hide(record, region) end
        end

        local holder = self:Anchor(thumb)
        if thumb.isHorizontal or bar.isHorizontal then
            holder:SetHeight(6)
            holder:SetPoint("LEFT", thumb, "LEFT", 0, 0)
            holder:SetPoint("RIGHT", thumb, "RIGHT", 0, 0)
        else
            holder:SetWidth(6)
            holder:SetPoint("TOP", thumb, "TOP", 0, 0)
            holder:SetPoint("BOTTOM", thumb, "BOTTOM", 0, 0)
        end
        local fill = self:Round(record, thumb, "ARTWORK", 0, self.colors.thumb, 3, holder)
        if thumb.HookScript then
            thumb:HookScript("OnEnter", function() Theme:Paint(fill, Theme.colors.accent) end)
            thumb:HookScript("OnLeave", function() Theme:Paint(fill, Theme.colors.thumb) end)
        end
    end

    self:SkinStepper(bar.Back, bar.isHorizontal and -math.pi / 2 or math.pi)
    self:SkinStepper(bar.Forward, bar.isHorizontal and math.pi / 2 or 0)
end

function Theme:HideTextures(record, frame, keep)
    for _, region in ipairs({frame:GetRegions()}) do
        if region:GetObjectType() == "Texture" and region ~= keep then self:Hide(record, region) end
    end
end

function Theme:Chevron(record, parent, rotation)
    local chevron = self:Piece(record, parent, "OVERLAY", 0, self.MEDIA .. "chevron")
    chevron:SetSize(14, 14)
    chevron:SetPoint("CENTER", parent, "CENTER", 0, 0)
    Theme:Tint(chevron, Theme.colors.muted)
    if rotation ~= 0 then pcall(chevron.SetRotation, chevron, rotation) end
    return chevron
end

function Theme:SkinStepper(button, rotation)
    if button == nil or button.acoTheme ~= nil then return end
    local record = self:NewRecord(button)
    self:HideTextures(record, button)
    self:HideButtonTextures(record, button)
    local background = self:Round(record, button, "BACKGROUND", -8, self.colors.control, self.radius.control)
    local chevron = self:Chevron(record, button, rotation)
    record.update = function(modern) if modern then chevron:SetAlpha(button:IsEnabled() and 1 or 0.35) end end
    button:HookScript("OnEnable", function() if Theme:IsModern() then record.update(true) end end)
    button:HookScript("OnDisable", function() if Theme:IsModern() then record.update(true) end end)
    self:AddHover(button, background)
    button:HookScript("OnEnter", function() if Theme:IsModern() then chevron:SetVertexColor(1, 1, 1) end end)
    button:HookScript("OnLeave", function() if Theme:IsModern() then chevron:SetVertexColor(unpack(Theme.colors.muted)) end end)
end

function Theme:SkinSteppers(frame, back, forward)
    self:NewRecord(frame)
    self:SkinStepper(back, -math.pi / 2)
    self:SkinStepper(forward, math.pi / 2)
end

function Theme:SkinSlider(frame)
    local slider = frame.Slider or frame
    self:SkinSteppers(frame, frame.Back, frame.Forward)
    local record = slider.acoTheme or self:NewRecord(slider)
    local thumb = slider.GetThumbTexture and slider:GetThumbTexture()
    self:HideTextures(record, slider)
    self:HideKeys(record, slider, {"Left", "Middle", "Right"})
    local track = self:Anchor(slider)
    track:SetHeight(4)
    track:SetPoint("LEFT", slider, "LEFT", 0, 0)
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
    self:Round(record, slider, "BACKGROUND", -8, self.colors.selected, 2, track)
    if thumb == nil then return end
    local fill = self:Anchor(slider)
    fill:SetHeight(4)
    fill:SetPoint("LEFT", track, "LEFT", 0, 0)
    fill:SetPoint("RIGHT", thumb, "CENTER", 0, 0)
    self:Round(record, slider, "BACKGROUND", -7, self.colors.accentDark, 2, fill)
    local handle = self:Anchor(slider)
    handle:SetSize(14, 14)
    handle:SetPoint("CENTER", thumb, "CENTER", 0, 0)
    self:Round(record, slider, "ARTWORK", 7, self.colors.accent, 7, handle)
end

function Theme:IsTexture(texture, file)
    local current = texture:GetTexture()
    if type(current) == "string" then return strlower(current):find(strlower(file:match("[^\\]+$")), 1, true) ~= nil end
    self.sample = self.sample or UIParent:CreateTexture(nil, "BACKGROUND")
    self.sample:SetTexture(file)
    return current ~= nil and current == self.sample:GetTexture()
end

function Theme:SkinCategory(header)
    local record = self:NewRecord(header)
    self:Hide(record, header.Icon)
    for _, region in ipairs({header:GetRegions()}) do
        if region:GetObjectType() == "Texture" and region:GetDrawLayer() == "HIGHLIGHT" then self:Hide(record, region) end
    end

    local background = self:Round(record, header, "BACKGROUND", -8, self.colors.control, self.radius.control)
    local chevron = self:Piece(record, header, "OVERLAY", 7, self.MEDIA .. "chevron")
    chevron:SetSize(16, 16)
    chevron:SetPoint("CENTER", header.Icon, "CENTER", 0, 0)
    Theme:Tint(chevron, Theme.colors.muted)
    local collapsed = self:IsTexture(header.Icon, "Interface\\Buttons\\UI-PlusButton-Up")
    record.iconPoints = self:SavePoints(header.Icon)
    record.update = function(modern)
        if modern then
            header.Icon:ClearAllPoints()
            header.Icon:SetPoint("LEFT", header, "LEFT", 10, 0)
        else
            Theme:RestorePoints(header.Icon, record.iconPoints)
        end

        if modern then pcall(chevron.SetRotation, chevron, collapsed and math.pi / 2 or 0) end
    end

    self:AddHover(header, background)
    hooksecurefunc(header.Icon, "SetTexture", function(_, file)
        collapsed = type(file) == "string" and strlower(file):find("plus", 1, true) ~= nil
        if Theme:IsModern() then record.update(true) end
    end)
end

function Theme:SetCollapseIcon(texture, collapsed)
    if self:IsModern() then
        texture:SetTexture(self.MEDIA .. "chevron")
        Theme:Tint(texture, Theme.colors.muted)
        pcall(texture.SetRotation, texture, collapsed and math.pi / 2 or 0)
    else
        texture:SetTexture(collapsed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up")
        texture:SetVertexColor(1, 1, 1)
        pcall(texture.SetRotation, texture, 0)
    end
end

function Theme:IsCollapseButton(button)
    local normal = button.GetNormalTexture and button:GetNormalTexture()
    if normal == nil then return false end
    return self:IsTexture(normal, "Interface\\Buttons\\UI-PlusButton-Up") or self:IsTexture(normal, "Interface\\Buttons\\UI-MinusButton-Up")
end

function Theme:SkinCollapseButton(button)
    local record = self:NewRecord(button)
    local chevron = self:Piece(record, button, "OVERLAY", 7, self.MEDIA .. "chevron")
    chevron:SetSize(16, 16)
    chevron:SetPoint("CENTER", button, "CENTER", 0, 0)
    Theme:Tint(chevron, Theme.colors.muted)
    local collapsed = self:IsTexture(button:GetNormalTexture(), "Interface\\Buttons\\UI-PlusButton-Up")
    local function HideArt()
        for _, getter in ipairs(Theme.TEXTUREGETTERS) do
            local texture = button[getter] and button[getter](button)
            if texture then
                if record.alpha[texture] == nil then Theme:Hide(record, texture) end
                texture:SetAlpha(0)
            end
        end
    end

    record.update = function(modern)
        if not modern then return end
        HideArt()
        pcall(chevron.SetRotation, chevron, collapsed and math.pi / 2 or 0)
    end

    hooksecurefunc(button, "SetNormalTexture", function(_, file)
        collapsed = type(file) == "string" and strlower(file):find("plus", 1, true) ~= nil
        if Theme:IsModern() then record.update(true) end
    end)
    button:HookScript("OnEnter", function() if Theme:IsModern() then chevron:SetVertexColor(1, 1, 1) end end)
    button:HookScript("OnLeave", function() if Theme:IsModern() then chevron:SetVertexColor(unpack(Theme.colors.muted)) end end)
end

function Theme:SkinLegacyScrollBar(bar)
    local record = self:NewRecord(bar)
    local thumb = bar:GetThumbTexture()
    self:HideTextures(record, bar)
    self:SkinStepper(self:Child(bar, "ScrollUpButton"), math.pi)
    self:SkinStepper(self:Child(bar, "ScrollDownButton"), 0)

    if thumb == nil then return end
    local holder = self:Anchor(bar)
    holder:SetWidth(6)
    holder:SetPoint("TOP", thumb, "TOP", 0, -2)
    holder:SetPoint("BOTTOM", thumb, "BOTTOM", 0, 2)
    self:Round(record, bar, "ARTWORK", 7, self.colors.thumb, 3, holder)
end

function Theme:IsChromeBackdrop(frame)
    local ok, backdrop = pcall(frame.GetBackdrop, frame)
    if not ok or type(backdrop) ~= "table" or type(backdrop.edgeFile) ~= "string" then return false end
    local edge = strlower(backdrop.edgeFile)
    return edge:find("tooltip", 1, true) ~= nil or edge:find("dialogframe", 1, true) ~= nil
end

function Theme:SkinBackdrop(frame)
    local record = self:NewRecord(frame)
    local original = frame:GetBackdrop()
    local color = {frame:GetBackdropColor()}
    local borderColor = {frame:GetBackdropBorderColor()}
    self:Round(record, frame, "BACKGROUND", -8, self.colors.control, self.radius.control)
    record.update = function(modern)
        if modern then
            frame:SetBackdrop(nil)
        else
            frame:SetBackdrop(original)
            frame:SetBackdropColor(unpack(color))
            frame:SetBackdropBorderColor(unpack(borderColor))
        end
    end
end

function Theme:Detect(frame)
    if frame.acoTheme ~= nil then return end
    local kind = frame:GetObjectType()
    if type(frame.acoSegment) == "function" then return self:SkinSegment(frame) end
    if frame.acoSegmentGroup then return self:SkinSegmentGroup(frame) end
    if frame.contentBackground and frame.border then return self:SkinContent(frame) end
    if frame.chrome and frame.SquareBackground and frame.SetTabSelected then return self:SkinTopTab(frame) end
    if kind ~= "CheckButton" and frame.SelectedTexture and frame.Background and frame.Icon and frame.SetChecked then return self:SkinSideTab(frame) end
    if kind == "CheckButton" and frame.GetCheckedTexture and frame:GetCheckedTexture() then return self:SkinCheck(frame) end
    if kind == "EditBox" and self:Child(frame, "Left") and self:Child(frame, "Middle") and self:Child(frame, "Right") then return self:SkinEdit(frame) end
    if frame.Arrow and frame.Background and (frame.Text or frame.SetupMenu) then return self:SkinDropdown(frame) end
    if kind == "DropdownButton" and frame.Background then return self:SkinDropdown(frame) end
    if kind == "Button" and self:Child(frame, "Left") and self:Child(frame, "Right") and (self:Child(frame, "Middle") or self:Child(frame, "Center")) then return self:SkinButton(frame) end
    if frame.Track and frame.Back and frame.Forward then return self:SkinScrollBar(frame) end
    if frame.DecrementButton and frame.IncrementButton then return self:SkinSteppers(frame, frame.DecrementButton, frame.IncrementButton) end
    if frame.Back and frame.Forward and (frame.Slider or kind == "Slider") then return self:SkinSlider(frame) end
    if kind == "Slider" and self:Child(frame, "ScrollUpButton") and self:Child(frame, "ScrollDownButton") then return self:SkinLegacyScrollBar(frame) end
    if kind == "Slider" and frame:GetThumbTexture() then return self:SkinSlider(frame) end
    if kind == "Button" and self:IsCollapseButton(frame) then return self:SkinCollapseButton(frame) end
    if kind == "Button" and frame.Icon and frame.Label and frame:GetName() and frame:GetName():find("Category", 1, true) then return self:SkinCategory(frame) end
    if frame.GetBackdrop and frame.SetBackdrop and self:IsChromeBackdrop(frame) then return self:SkinBackdrop(frame) end
    frame.acoTheme = false
end

function Theme:ScanChildren(...)
    for i = 1, select("#", ...) do
        self:Scan(select(i, ...))
    end
end

function Theme:Scan(frame)
    if frame.IsForbidden and frame:IsForbidden() then return end
    if not frame:IsShown() then
        if not frame.acoThemeShowHook and frame.HookScript then
            frame.acoThemeShowHook = true
            frame:HookScript("OnShow", function(sel) if Theme:IsModern() then Theme:QueueScan(sel) end end)
        end
        return
    end
    if frame.acoTheme == nil then self:Detect(frame) end
    if frame:GetNumChildren() > 0 then self:ScanChildren(frame:GetChildren()) end
end

function Theme:ApplyPageBackground(texture)
    local page = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("spellbook-Page-Right-C60")
    if page then
        local l, r, t, b = page.leftTexCoord, page.rightTexCoord, page.topTexCoord, page.bottomTexCoord
        local w, h = r - l, b - t
        texture:SetTexture(page.file or page.filename)
        texture:SetTexCoord(l + w * 0.2, r - w * 0.2, t + h * 0.2, b - h * 0.2)
    else
        texture:SetAtlas("collections-background-tile")
        texture:SetHorizTile(true)
        texture:SetVertTile(true)
    end
end

local PageText = {
    TEXT = {0, 0, 0},
    NEUTRAL_RANGE = 0.15,
    WHITE_MIN = 0.75,
    INLINE_NEUTRAL_MIN = 0.35,
    roots = {},
}
Theme.PageText = PageText

function PageText:DetectControl(frame)
    local kind = frame:GetObjectType()
    if kind == "EditBox" or kind == "DropdownButton" then return true end
    if frame.DecrementButton and frame.IncrementButton then return true end
    if frame.Dropdown ~= nil or (frame.Background and (frame.Text or frame.SetupMenu or frame.Arrow)) then return true end
    if kind == "Button" and Theme:Child(frame, "Left") and Theme:Child(frame, "Right") and (Theme:Child(frame, "Middle") or Theme:Child(frame, "Center")) then return true end
    return false
end

function PageText:IsControl(frame)
    local cached = frame.acoPageControl
    if cached == nil then
        cached = self:DetectControl(frame)
        frame.acoPageControl = cached
    end
    return cached
end

function PageText:IsInside(fontString, root)
    local x, y = fontString:GetCenter()
    local left, bottom, width, height = root:GetRect()
    if x == nil or left == nil then return false end
    local scale = fontString:GetEffectiveScale() / root:GetEffectiveScale()
    x, y = x * scale, y * scale
    return x >= left and x <= left + width and y >= bottom and y <= bottom + height
end

function PageText:IsWhite(color)
    local r, g, b = color[1] or 1, color[2] or 1, color[3] or 1
    local hi, lo = max(r, g, b), min(r, g, b)
    return hi - lo < self.NEUTRAL_RANGE and lo >= self.WHITE_MIN
end

function PageText:IsCheckboxLabel(fontString)
    local parent = fontString:GetParent()
    return parent ~= nil and parent:GetObjectType() == "CheckButton"
end

function PageText:IsNormalGold(color)
    local r, g, b = color[1] or 0, color[2] or 0, color[3] or 0
    return r >= 0.9 and g >= 0.7 and g <= 0.9 and b <= 0.15
end

function PageText:StripOutline(flags)
    if type(flags) ~= "string" or flags == "" then return "" end
    local cache = self.stripCache
    if not cache then
        cache = {}
        self.stripCache = cache
    end
    local stripped = cache[flags]
    if stripped then return stripped end
    local out = {}
    for token in flags:gmatch("[^,%s]+") do
        if token ~= "OUTLINE" and token ~= "THICKOUTLINE" then tinsert(out, token) end
    end
    stripped = table.concat(out, ",")
    cache[flags] = stripped
    return stripped
end

function PageText:StyleText(text)
    if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) or not text:find("|c", 1, true) then return text end
    return (text:gsub("|c(%x%x)(%x%x)(%x%x)(%x%x)", function(alpha, r, g, b)
        local nr, ng, nb = tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255
        local hi, lo = max(nr, ng, nb), min(nr, ng, nb)
        if hi - lo < self.NEUTRAL_RANGE and hi >= self.INLINE_NEUTRAL_MIN then return "|c" .. alpha .. "000000" end
    end))
end

function PageText:ShouldStyle(fontString)
    if Theme:IsModern() then return false, false end
    local frame, scrolled, blackNormal = fontString:GetParent(), false, false
    while frame do
        if frame.acoKeepLight or frame.vendorMap ~= nil or self:IsControl(frame) then return false, false end
        if frame.loadingScreen and frame.loadingScreen:IsShown() then return false, false end
        if frame.categoryBackground and frame.categoryBackground:IsShown() then return false, false end
        if frame.acoBlackNormal then blackNormal = true end
        if frame.ScrollTarget or frame:GetObjectType() == "ScrollFrame" then scrolled = true end
        if frame.acoPageRoot then return frame.acoPageWhole or scrolled or self:IsInside(fontString, frame), blackNormal end
        frame = frame:GetParent()
    end
    return false, false
end

function PageText:Capture(fontString, state)
    state.color = {fontString:GetTextColor()}
    state.font = {fontString:GetFont()}
    state.shadow = {fontString:GetShadowColor()}
end

function PageText:ApplyText(fontString, state, active)
    if issecretvalue and issecretvalue(state.text) then return end
    if active then
        local styled = self:StyleText(state.text)
        if styled ~= state.text and state.styledText ~= styled then
            fontString:SetText(styled)
            state.styledText = styled
        end
    elseif state.styledText ~= nil then
        fontString:SetText(state.text)
        state.styledText = nil
    end
end

function PageText:Apply(fontString, active, blackNormal, known)
    local state = fontString.acoPage
    if not known then active, blackNormal = self:ShouldStyle(fontString) end
    state.blackNormal = blackNormal
    if not active and not state.active then return end
    state.busy = true
    local color, font, shadow = state.color, state.font, state.shadow
    if active then
        if self:IsWhite(color) or self:IsCheckboxLabel(fontString) or (blackNormal and self:IsNormalGold(color)) then
            fontString:SetTextColor(self.TEXT[1], self.TEXT[2], self.TEXT[3], color[4] or 1)
            fontString:SetShadowColor(0, 0, 0, 0)
        else
            fontString:SetTextColor(color[1], color[2], color[3], color[4])
            if shadow and shadow[1] ~= nil then fontString:SetShadowColor(shadow[1], shadow[2], shadow[3], shadow[4]) end
        end

        if font[1] then fontString:SetFont(font[1], font[2], self:StripOutline(font[3])) end
        self:ApplyText(fontString, state, true)
    else
        fontString:SetTextColor(color[1], color[2], color[3], color[4])
        if shadow and shadow[1] ~= nil then fontString:SetShadowColor(shadow[1], shadow[2], shadow[3], shadow[4]) end
        if font[1] then fontString:SetFont(font[1], font[2], font[3] or "") end
        self:ApplyText(fontString, state, false)
    end

    state.active = active
    state.busy = false
end

function PageText:Track(fontString, mode, blackNormal, root)
    local active
    if mode == nil then
        active, blackNormal = self:ShouldStyle(fontString)
    elseif self.scanModern then
        active, blackNormal = false, false
    elseif mode == "inside" then
        active = self:IsInside(fontString, root)
    else
        active = mode
    end
    local existing = fontString.acoPage
    if existing then
        if active ~= (existing.active == true) or blackNormal ~= existing.blackNormal then self:Apply(fontString, active, blackNormal, true) end
        return
    end
    local state = {text = fontString:GetText()}
    self:Capture(fontString, state)
    fontString.acoPage = state
    hooksecurefunc(fontString, "SetText", AzerothCompendium.Profile("theme PageText SetText", function(sel, text)
        if state.busy then return end
        state.text = text
        state.styledText = nil
        PageText:Apply(sel)
    end))
    hooksecurefunc(fontString, "SetTextColor", AzerothCompendium.Profile("theme PageText SetTextColor", function(sel, r, g, b, a)
        if state.busy then return end
        state.color = {r, g, b, a or 1}
        PageText:Apply(sel)
    end))
    hooksecurefunc(fontString, "SetFont", AzerothCompendium.Profile("theme PageText SetFont", function(sel)
        if state.busy then return end
        state.font = {sel:GetFont()}
        state.active = true
        PageText:Apply(sel)
    end))
    hooksecurefunc(fontString, "SetFontObject", AzerothCompendium.Profile("theme PageText SetFontObject", function(sel)
        if state.busy then return end
        PageText:Capture(sel, state)
        state.active = true
        PageText:Apply(sel)
    end))
    self:Apply(fontString, active, blackNormal, true)
end

function PageText:ScanRegions(mode, blackNormal, root, ...)
    for i = 1, select("#", ...) do
        local region = select(i, ...)
        if region:GetObjectType() == "FontString" then self:Track(region, mode, blackNormal, root) end
    end
end

function PageText:ScanChildren(mode, blackNormal, root, ...)
    for i = 1, select("#", ...) do
        self:Scan(select(i, ...), mode, blackNormal, root)
    end
end

function PageText:Scan(frame, mode, blackNormal, root)
    if (not self.scanModern and not frame:IsShown()) or (frame.IsForbidden and frame:IsForbidden()) or frame.acoKeepLight or self:IsControl(frame) then return end
    if frame.acoPageRoot then mode, blackNormal, root = frame.acoPageWhole and true or "inside", false, frame end
    if mode ~= nil and mode ~= false then
        if frame.vendorMap ~= nil or (frame.loadingScreen and frame.loadingScreen:IsShown()) or (frame.categoryBackground and frame.categoryBackground:IsShown()) then
            mode = false
        else
            if frame.acoBlackNormal then blackNormal = true end
            if mode == "inside" and (frame.ScrollTarget or frame:GetObjectType() == "ScrollFrame") then mode = true end
        end
    end
    if frame:GetNumRegions() > 0 then self:ScanRegions(mode, blackNormal, root, frame:GetRegions()) end
    if frame:GetNumChildren() > 0 then self:ScanChildren(mode, blackNormal, root, frame:GetChildren()) end
end

function PageText:Refresh(root)
    local modern = Theme:IsModern()
    if modern and not root.acoPageTouched then return end
    root.acoPageTouched = true
    local previous = self.scanModern
    self.scanModern = modern
    self:Scan(root)
    self.scanModern = previous
end

function PageText:Register(root, whole)
    if whole then root.acoPageWhole = true end
    if root.acoPageRoot then return end
    root.acoPageRoot = true
    tinsert(self.roots, root)
    root:HookScript("OnShow", function(sel) PageText:Refresh(sel) end)
    local elapsed = 0
    local ticker = CreateFrame("Frame", nil, root)
    root.acoPageTicker = ticker
    ticker:SetShown(not Theme:IsModern())
    ticker:SetScript("OnUpdate", AzerothCompendium.Profile("theme PageText Ticker OnUpdate", function(_, delta)
        if Theme:IsModern() then
            ticker:Hide()
            return
        end
        elapsed = elapsed + delta
        if elapsed < 0.5 then return end
        elapsed = 0
        PageText:Refresh(root)
    end))
end

function PageText:RefreshAll()
    local modern = Theme:IsModern()
    for _, root in ipairs(self.roots) do
        if root.acoPageTicker then root.acoPageTicker:SetShown(not modern) end
        if root:IsShown() then self:Refresh(root) end
    end
end

function Theme:Refresh()
    local design = AzerothCompendium:GetDesign()
    local modern = design ~= "forever"
    local designChanged = self.appliedDesign ~= design
    self.appliedDesign = design
    if designChanged then
        for _, root in ipairs(self.PageText.roots) do
            if root.acoPageTicker then root.acoPageTicker:SetShown(not modern) end
        end
        for _, root in ipairs(self.roots) do
            if root.acoThemeWatcher then root.acoThemeWatcher:SetShown(modern) end
        end
    end

    local prevRecords = #self.records
    if modern then
        self:ApplyPalette()
        for _, root in ipairs(self.roots) do
            if root.acoTheme == nil then self:SkinWindow(root) end
            if root:IsShown() then self:Scan(root) end
        end
    end

    if designChanged then
        for _, record in ipairs(self.records) do
            self:ApplyRecord(record, modern)
        end
    else
        for i = prevRecords + 1, #self.records do
            self:ApplyRecord(self.records[i], modern)
        end
    end

    if self.layoutModern ~= modern then
        self.layoutModern = modern
        if type(AzerothCompendium.ApplyCompendiumLayout) == "function" then AzerothCompendium:ApplyCompendiumLayout() end
        if AzerothCompendium.QuestWidget then
            if AzerothCompendium.QuestWidget.frame and AzerothCompendium.QuestWidget.frame:IsShown() then AzerothCompendium.QuestWidget:Layout() end
            AzerothCompendium.QuestWidget:RefreshEmbedded()
        end
    end

    if designChanged and AzerothCompendium.DungeonTracker and AzerothCompendium.DungeonTracker.frame and AzerothCompendium.DungeonTracker.frame:IsShown() then AzerothCompendium.DungeonTracker:Layout() end

    if modern and (designChanged or #self.records > prevRecords) then
        for _, root in ipairs(self.roots) do
            self:Nudge(root)
        end
    end
end

function Theme:Nudge(frame)
    if frame.acoNudging or not frame:IsShown() or frame:GetNumPoints() == 0 or (InCombatLockdown and InCombatLockdown()) then return end
    local points = self:SavePoints(frame)
    frame.acoNudging = true
    frame:ClearAllPoints()
    for _, point in ipairs(points) do
        frame:SetPoint(point[1], point[2], point[3], (point[4] or 0) + 0.01, point[5] or 0)
    end

    C_Timer.After(0, function()
        frame.acoNudging = nil
        if InCombatLockdown and InCombatLockdown() then return end
        Theme:RestorePoints(frame, points)
    end)
end

function Theme:QueueScan(frame)
    self.pendingScans = self.pendingScans or {}
    self.pendingScans[frame] = true
    if self.scanQueued then return end
    self.scanQueued = true
    C_Timer.After(0, function()
        Theme.scanQueued = false
        local pending = Theme.pendingScans
        Theme.pendingScans = {}
        if not Theme:IsModern() then return end
        local prevRecords = #Theme.records
        for target in pairs(pending) do
            if target:IsVisible() then Theme:Scan(target) end
        end

        if #Theme.records == prevRecords then return end
        for i = prevRecords + 1, #Theme.records do
            Theme:ApplyRecord(Theme.records[i], true)
        end

        for _, root in ipairs(Theme.roots) do
            Theme:Nudge(root)
        end
    end)
end

function Theme:QueueRefresh()
    if self.queued then return end
    self.queued = true
    C_Timer.After(0, function()
        Theme.queued = false
        Theme:Refresh()
    end)
end

function Theme:RegisterRoot(frame)
    tinsert(self.roots, frame)
    frame:HookScript("OnShow", function() Theme:QueueRefresh() end)
    if C_Timer ~= nil and C_Timer.NewTicker ~= nil then
        local lastCount = nil
        frame.acoThemeTicker = C_Timer.NewTicker(1, AzerothCompendium.Profile("theme RootWatcher Ticker", function()
            if not Theme:IsModern() or not frame:IsShown() then return end
            local count = frame:GetNumChildren()
            if count == lastCount then return end
            lastCount = count
            Theme:QueueRefresh()
        end))
    else
        local watcher = CreateFrame("Frame", nil, frame)
        frame.acoThemeWatcher = watcher
        watcher.elapsed = 0
        watcher:SetShown(Theme:IsModern())
        watcher:SetScript("OnUpdate", AzerothCompendium.Profile("theme RootWatcher OnUpdate", function(sel, delta)
            sel.elapsed = sel.elapsed + delta
            if sel.elapsed < 0.5 then return end
            sel.elapsed = 0
            if not Theme:IsModern() then
                sel:Hide()
                return
            end
            local count = frame:GetNumChildren()
            if count == sel.count then return end
            sel.count = count
            Theme:QueueRefresh()
        end))
    end

    if not self.hooked and type(AzerothCompendium.RefreshCompendium) == "function" then
        self.hooked = true
        hooksecurefunc(AzerothCompendium, "RefreshCompendium", AzerothCompendium.Profile("theme RefreshCompendium hook", function() if Theme:IsModern() then Theme:QueueRefresh() end end))
        if type(AzerothCompendium.RefreshModuleView) == "function" then hooksecurefunc(AzerothCompendium, "RefreshModuleView", AzerothCompendium.Profile("theme RefreshModuleView hook", function() if Theme:IsModern() then Theme:QueueRefresh() else Theme.PageText:RefreshAll() end end)) end
    end

    self:QueueRefresh()
end

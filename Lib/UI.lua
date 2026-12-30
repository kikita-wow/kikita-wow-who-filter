-- Generated native fallback from kikita-wow-ui. Do not edit this copy.
if KikitaUI and KikitaUI.apiVersion==1 then return end

do
KikitaUI = { apiVersion = 1, revision = 1 }
local UI = KikitaUI
UI.hasMedia=true

function UI.Frame(kind, name, parent, template)
    return CreateFrame(kind or "Frame", name, parent, template)
end
-- =============================================================================
--  KikitaUIWorkspace (WoW 3.3.5a / Interface 30300)
--  Полная визуальная песочница всех компонентов UI Kit с живым переключением:
--    1. Blizzard (нативные шаблоны игры)
--    2. Kikita Dark (современная тёмная тема со скруглениями)
--    3. Kikita Light (светлая тема со скруглениями)
--  Команда в игре: /kui
-- =============================================================================

local ADDON = (...) or "KikitaWoWUI"
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Lib\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"

local uid = 0
local function NextName(prefix)
    uid = uid + 1
    return "KUI_" .. prefix .. "_" .. uid
end

-- =============================================================================
--  Состояние и токены тем
-- =============================================================================
local State = { theme="blizzard", density="normal" }

local SIZE = {
    sm = 26,
    md = 32,
    lg = 38,
}

-- Токены плотности (как в Material / Ant Design):
--   compact: контролы sm (26), отступы x0.75
--   normal:  контролы md (32), отступы x1.00
--   large:   контролы lg (38), отступы x1.25
local DENSITY = {
    compact = { ctrl = "sm", mul = 0.75 },
    normal  = { ctrl = "md", mul = 1.00 },
    large   = { ctrl = "lg", mul = 1.25 },
}

local function CurDensity()
    return DENSITY[State.density] or DENSITY.normal
end

local function CtrlSizeKey(override)
    return override or CurDensity().ctrl
end

local function CtrlH(override)
    return SIZE[CtrlSizeKey(override)] or SIZE.md
end

-- Округление до целого пикселя, чтобы линии и шрифты в WoW не мылились
local function Sp(px)
    return math.floor(px * CurDensity().mul + 0.5)
end

local SPACE = {
    xs = function() return Sp(4) end,
    sm = function() return Sp(8) end,
    md = function() return Sp(12) end,
    lg = function() return Sp(16) end,
    xl = function() return Sp(24) end,
}

local PALETTES = {
    dark = {
        bgDialog   = { 0.114, 0.125, 0.157, 0.97 },
        bgPanel    = { 0.094, 0.106, 0.133, 1.00 },
        bgElevated = { 0.145, 0.161, 0.204, 1.00 },
        bgInput    = { 0.082, 0.094, 0.125, 1.00 },
        bdStrong   = { 0.263, 0.286, 0.353, 1.00 },
        bdSubtle   = { 0.173, 0.192, 0.247, 1.00 },
        textMain   = { 0.933, 0.945, 0.969 },
        textMuted  = { 0.604, 0.639, 0.710 },
        gold       = { 0.941, 0.753, 0.353 },
        accent     = { 0.231, 0.510, 0.965, 1.00 },
        accentSoft = { 0.231, 0.510, 0.965, 0.18 },
        accentBd   = { 0.376, 0.647, 0.980, 1.00 },
        ok         = { 0.133, 0.773, 0.369, 1.00 },
        okSoft     = { 0.133, 0.773, 0.369, 0.16 },
        warn       = { 0.961, 0.620, 0.043, 1.00 },
        warnSoft   = { 0.961, 0.620, 0.043, 0.17 },
        danger     = { 0.937, 0.267, 0.267, 1.00 },
        dangerSoft = { 0.937, 0.267, 0.267, 0.17 },
    },
    light = {
        bgDialog   = { 1.000, 1.000, 1.000, 0.98 },
        bgPanel    = { 0.953, 0.957, 0.965, 1.00 },
        bgElevated = { 0.945, 0.953, 0.969, 1.00 },
        bgInput    = { 0.973, 0.976, 0.988, 1.00 },
        bdStrong   = { 0.612, 0.639, 0.686, 1.00 },
        bdSubtle   = { 0.886, 0.898, 0.925, 1.00 },
        textMain   = { 0.067, 0.094, 0.153 },
        textMuted  = { 0.373, 0.400, 0.459 },
        gold       = { 0.604, 0.404, 0.000 },
        accent     = { 0.145, 0.388, 0.922, 1.00 },
        accentSoft = { 0.145, 0.388, 0.922, 0.13 },
        accentBd   = { 0.231, 0.510, 0.965, 1.00 },
        ok         = { 0.082, 0.502, 0.239, 1.00 },
        okSoft     = { 0.082, 0.502, 0.239, 0.12 },
        warn       = { 0.706, 0.325, 0.035, 1.00 },
        warnSoft   = { 0.706, 0.325, 0.035, 0.12 },
        danger     = { 0.725, 0.110, 0.110, 1.00 },
        dangerSoft = { 0.725, 0.110, 0.110, 0.11 },
    },
}



local function IsNative()
    return State.theme == "blizzard"
end

local function Pal()
    return PALETTES[State.theme] or PALETTES.dark
end

UI.ADDON = ADDON
UI.MEDIA = MEDIA
UI.WHITE = WHITE
UI.NextName = NextName
UI.State = State
UI.SIZE = SIZE
UI.DENSITY = DENSITY
UI.CurDensity = CurDensity
UI.CtrlSizeKey = CtrlSizeKey
UI.CtrlH = CtrlH
UI.Sp = Sp
UI.SPACE = SPACE
UI.PALETTES = PALETTES
UI.IsNative = IsNative
UI.Pal = Pal

end

do
local UI = KikitaUI
local ADDON = UI.ADDON
local MEDIA = UI.MEDIA
local WHITE = UI.WHITE
local NextName = UI.NextName
local State = UI.State
local SIZE = UI.SIZE
local DENSITY = UI.DENSITY
local CurDensity = UI.CurDensity
local CtrlSizeKey = UI.CtrlSizeKey
local CtrlH = UI.CtrlH
local Sp = UI.Sp
local SPACE = UI.SPACE
local PALETTES = UI.PALETTES
local ZONE_TREE = UI.ZONE_TREE
local IsNative = UI.IsNative
local Pal = UI.Pal
-- =============================================================================
--  Утилиты отрисовки скруглённых рамок для тем Kikita Dark / Light
-- =============================================================================
local function SetSolid(tex, c)
    tex:SetTexture(WHITE)
    tex:SetVertexColor(c[1], c[2], c[3], c[4] or 1)
end

local function DrawRoundedBox(frame, radius, fillCol, borderCol, layerOffset)
    local r = radius or 7
    local bgLayer = (layerOffset == 1) and "BORDER" or "BACKGROUND"
    local bdLayer = (layerOffset == 1) and "ARTWORK" or "BORDER"

    if not frame._kuiBox then
        local b = {}
        b.cfTL = frame:CreateTexture(nil, bgLayer)
        b.cfTR = frame:CreateTexture(nil, bgLayer)
        b.cfBL = frame:CreateTexture(nil, bgLayer)
        b.cfBR = frame:CreateTexture(nil, bgLayer)
        for _, t in ipairs({ b.cfTL, b.cfTR, b.cfBL, b.cfBR }) do
            t:SetTexture(MEDIA .. "corner_fill")
        end
        b.cfTR:SetTexCoord(1, 0, 0, 1)
        b.cfBL:SetTexCoord(0, 1, 1, 0)
        b.cfBR:SetTexCoord(1, 0, 1, 0)

        b.fMid = frame:CreateTexture(nil, bgLayer)
        b.fTop = frame:CreateTexture(nil, bgLayer)
        b.fBot = frame:CreateTexture(nil, bgLayer)
        b.fL   = frame:CreateTexture(nil, bgLayer)
        b.fR   = frame:CreateTexture(nil, bgLayer)

        b.csTL = frame:CreateTexture(nil, bdLayer)
        b.csTR = frame:CreateTexture(nil, bdLayer)
        b.csBL = frame:CreateTexture(nil, bdLayer)
        b.csBR = frame:CreateTexture(nil, bdLayer)
        for _, t in ipairs({ b.csTL, b.csTR, b.csBL, b.csBR }) do
            t:SetTexture(MEDIA .. "corner_stroke")
        end
        b.csTR:SetTexCoord(1, 0, 0, 1)
        b.csBL:SetTexCoord(0, 1, 1, 0)
        b.csBR:SetTexCoord(1, 0, 1, 0)

        b.eTop = frame:CreateTexture(nil, bdLayer)
        b.eBot = frame:CreateTexture(nil, bdLayer)
        b.eL   = frame:CreateTexture(nil, bdLayer)
        b.eR   = frame:CreateTexture(nil, bdLayer)

        frame._kuiBox = b
    end

    local b = frame._kuiBox
    b.cfTL:ClearAllPoints(); b.cfTL:SetPoint("TOPLEFT", 0, 0); b.cfTL:SetSize(r, r)
    b.cfTR:ClearAllPoints(); b.cfTR:SetPoint("TOPRIGHT", 0, 0); b.cfTR:SetSize(r, r)
    b.cfBL:ClearAllPoints(); b.cfBL:SetPoint("BOTTOMLEFT", 0, 0); b.cfBL:SetSize(r, r)
    b.cfBR:ClearAllPoints(); b.cfBR:SetPoint("BOTTOMRIGHT", 0, 0); b.cfBR:SetSize(r, r)

    b.fMid:ClearAllPoints(); b.fMid:SetPoint("TOPLEFT", r, -r); b.fMid:SetPoint("BOTTOMRIGHT", -r, r)
    b.fTop:ClearAllPoints(); b.fTop:SetPoint("TOPLEFT", r, 0); b.fTop:SetPoint("TOPRIGHT", -r, 0); b.fTop:SetHeight(r)
    b.fBot:ClearAllPoints(); b.fBot:SetPoint("BOTTOMLEFT", r, 0); b.fBot:SetPoint("BOTTOMRIGHT", -r, 0); b.fBot:SetHeight(r)
    b.fL:ClearAllPoints(); b.fL:SetPoint("TOPLEFT", 0, -r); b.fL:SetPoint("BOTTOMLEFT", 0, r); b.fL:SetWidth(r)
    b.fR:ClearAllPoints(); b.fR:SetPoint("TOPRIGHT", 0, -r); b.fR:SetPoint("BOTTOMRIGHT", 0, r); b.fR:SetWidth(r)

    for _, t in ipairs({ b.cfTL, b.cfTR, b.cfBL, b.cfBR, b.fMid, b.fTop, b.fBot, b.fL, b.fR }) do
        t:SetVertexColor(fillCol[1], fillCol[2], fillCol[3], fillCol[4] or 1)
    end
    for _, t in ipairs({ b.fMid, b.fTop, b.fBot, b.fL, b.fR }) do
        t:SetTexture(WHITE)
    end

    local bw = 1
    b.csTL:ClearAllPoints(); b.csTL:SetPoint("TOPLEFT", 0, 0); b.csTL:SetSize(r, r)
    b.csTR:ClearAllPoints(); b.csTR:SetPoint("TOPRIGHT", 0, 0); b.csTR:SetSize(r, r)
    b.csBL:ClearAllPoints(); b.csBL:SetPoint("BOTTOMLEFT", 0, 0); b.csBL:SetSize(r, r)
    b.csBR:ClearAllPoints(); b.csBR:SetPoint("BOTTOMRIGHT", 0, 0); b.csBR:SetSize(r, r)

    b.eTop:ClearAllPoints(); b.eTop:SetPoint("TOPLEFT", r, 0); b.eTop:SetPoint("TOPRIGHT", -r, 0); b.eTop:SetHeight(bw)
    b.eBot:ClearAllPoints(); b.eBot:SetPoint("BOTTOMLEFT", r, 0); b.eBot:SetPoint("BOTTOMRIGHT", -r, 0); b.eBot:SetHeight(bw)
    b.eL:ClearAllPoints(); b.eL:SetPoint("TOPLEFT", 0, -r); b.eL:SetPoint("BOTTOMLEFT", 0, r); b.eL:SetWidth(bw)
    b.eR:ClearAllPoints(); b.eR:SetPoint("TOPRIGHT", 0, -r); b.eR:SetPoint("BOTTOMRIGHT", 0, r); b.eR:SetWidth(bw)

    for _, t in ipairs({ b.csTL, b.csTR, b.csBL, b.csBR, b.eTop, b.eBot, b.eL, b.eR }) do
        if borderCol then
            t:Show()
            t:SetVertexColor(borderCol[1], borderCol[2], borderCol[3], borderCol[4] or 1)
        else
            t:Hide()
        end
    end
    for _, t in ipairs({ b.eTop, b.eBot, b.eL, b.eR }) do
        t:SetTexture(WHITE)
    end
end

local function SetBoxBorder(frame, borderCol)
    local b = frame and frame._kuiBox
    if not b then return end
    for _, t in ipairs({ b.csTL, b.csTR, b.csBL, b.csBR, b.eTop, b.eBot, b.eL, b.eR }) do
        t:SetVertexColor(borderCol[1], borderCol[2], borderCol[3], borderCol[4] or 1)
    end
end

local function SetBoxFill(frame, fillCol)
    local b = frame and frame._kuiBox
    if not b then return end
    for _, t in ipairs({ b.cfTL, b.cfTR, b.cfBL, b.cfBR, b.fMid, b.fTop, b.fBot, b.fL, b.fR }) do
        t:SetVertexColor(fillCol[1], fillCol[2], fillCol[3], fillCol[4] or 1)
    end
end

-- Цельная вертикальная пилюля из 3 текстур (не разъезжается на узких скроллбарах 6-8px)
local function DrawVPill(frame, fillCol, layer)
    local lyr = layer or "ARTWORK"
    if not frame._kuiVPill then
        local p = {}
        p.top = frame:CreateTexture(nil, lyr)
        p.top:SetTexture(MEDIA .. "circle")
        p.top:SetTexCoord(0, 1, 0, 0.5)
        p.mid = frame:CreateTexture(nil, lyr)
        p.mid:SetTexture(WHITE)
        p.bot = frame:CreateTexture(nil, lyr)
        p.bot:SetTexture(MEDIA .. "circle")
        p.bot:SetTexCoord(0, 1, 0.5, 1)
        frame._kuiVPill = p
    end
    local w = frame:GetWidth() or 6
    local r = w / 2
    local p = frame._kuiVPill
    p.top:ClearAllPoints()
    p.top:SetPoint("TOPLEFT", 0, 0)
    p.top:SetPoint("TOPRIGHT", 0, 0)
    p.top:SetHeight(r)

    p.bot:ClearAllPoints()
    p.bot:SetPoint("BOTTOMLEFT", 0, 0)
    p.bot:SetPoint("BOTTOMRIGHT", 0, 0)
    p.bot:SetHeight(r)

    p.mid:ClearAllPoints()
    p.mid:SetPoint("TOPLEFT", 0, -r)
    p.mid:SetPoint("BOTTOMRIGHT", 0, r)

    for _, t in ipairs({ p.top, p.mid, p.bot }) do
        t:SetVertexColor(fillCol[1], fillCol[2], fillCol[3], fillCol[4] or 1)
    end
end

local function MakeLabel(parent, text, size, color, fontObj)
    local fs = parent:CreateFontString(nil, "OVERLAY", fontObj or "GameFontNormal")
    fs:SetText(text or "")
    if size then
        local font = fs:GetFont()
        fs:SetFont(font, size, "")
    end
    if not color and not IsNative() then
        local p=Pal()
        color=fontObj and fontObj:find("GameFontNormal",1,true) and p.gold or p.textMain
    end
    if color then
        fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    end
    if not IsNative() then
        fs:SetShadowOffset(0, 0)
    end
    return fs
end

UI.SetSolid = SetSolid
UI.DrawRoundedBox = DrawRoundedBox
UI.SetBoxBorder = SetBoxBorder
UI.SetBoxFill = SetBoxFill
UI.DrawVPill = DrawVPill
UI.MakeLabel = MakeLabel

end

do
local UI = KikitaUI
local ADDON = UI.ADDON
local MEDIA = UI.MEDIA
local WHITE = UI.WHITE
local NextName = UI.NextName
local State = UI.State
local SIZE = UI.SIZE
local DENSITY = UI.DENSITY
local CurDensity = UI.CurDensity
local CtrlSizeKey = UI.CtrlSizeKey
local CtrlH = UI.CtrlH
local Sp = UI.Sp
local SPACE = UI.SPACE
local PALETTES = UI.PALETTES
local ZONE_TREE = UI.ZONE_TREE
local IsNative = UI.IsNative
local Pal = UI.Pal
local SetSolid = UI.SetSolid
local DrawRoundedBox = UI.DrawRoundedBox
local SetBoxBorder = UI.SetBoxBorder
local SetBoxFill = UI.SetBoxFill
local DrawVPill = UI.DrawVPill
local MakeLabel = UI.MakeLabel
-- =============================================================================
--  Универсальный декоратор бейджика (без тени, строго по центру)
-- =============================================================================
local function UI_WithBadge(target, count, variant)
    local badge = UI.Frame("Frame", nil, target)
    badge:SetSize(18, 18)
    badge:SetPoint("TOPRIGHT", target, "TOPRIGHT", 6, 6)
    badge:SetFrameLevel(target:GetFrameLevel() + 5)

    local bg = badge:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture(IsNative() and "Interface\\Buttons\\WHITE8X8" or (MEDIA .. "circle"))

    local col
    if variant == "ok" then
        col = { 0.13, 0.72, 0.35, 1 }
    elseif variant == "warn" then
        col = { 0.96, 0.62, 0.04, 1 }
    elseif variant == "danger" then
        col = { 0.90, 0.24, 0.24, 1 }
    else
        col = IsNative() and { 0.85, 0.16, 0.16, 1 } or Pal().accent
    end
    bg:SetVertexColor(col[1], col[2], col[3], 1)

    local txt = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    txt:SetShadowOffset(0, 0)
    txt:SetSize(18, 18)
    txt:SetJustifyH("CENTER")
    txt:SetJustifyV("MIDDLE")
    txt:SetPoint("CENTER", badge, "CENTER", 0, 0)
    txt:SetText(tostring(count))
    if variant == "warn" then
        txt:SetTextColor(0.08, 0.08, 0.08, 1)
    else
        txt:SetTextColor(1, 1, 1, 1)
    end
    badge.text=txt
    badge.SetCount=function(self,n)
        txt:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    badge:SetCount(count)
    return badge
end

-- =============================================================================
--  Глобальные закрывашки выпадающих меню
-- =============================================================================
State.activePopover = nil
State.activeEditBox = nil

local function ClearAllFocus()
    if State.activeEditBox then
        local eb = State.activeEditBox
        State.activeEditBox = nil
        if eb.ClearFocus then eb:ClearFocus() end
    end
end

local function CloseAllMenus()
    if State.activePopover then
        State.activePopover:Hide()
        State.activePopover = nil
    end
    if CloseDropDownMenus then
        CloseDropDownMenus()
    end
    ClearAllFocus()
end

-- =============================================================================
--  Фабрика UI (Blizzard Native / Kikita Dark / Kikita Light)
-- =============================================================================
local Rebuild -- forward

local function UI_Divider(parent, width)
    local div = parent:CreateTexture(nil, "ARTWORK")
    div:SetSize(width, 1)
    SetSolid(div, IsNative() and { 0.32, 0.32, 0.32, 0.7 } or Pal().bdSubtle)
    return div
end

local function UI_Pill(parent, text, variant)
    local native = IsNative()
    local p = native and nil or Pal()
    local fill, bd, txtCol
    if variant == "ok" then
        fill = native and { 0.08, 0.35, 0.16, 0.9 } or p.okSoft
        bd   = native and { 0.15, 0.65, 0.30, 1 } or p.ok
        txtCol = native and { 0.85, 1, 0.85 } or p.textMain
    elseif variant == "warn" then
        fill = native and { 0.42, 0.28, 0.05, 0.9 } or p.warnSoft
        bd   = native and { 0.90, 0.62, 0.12, 1 } or p.warn
        txtCol = native and { 1, 0.92, 0.7 } or p.textMain
    elseif variant == "danger" then
        fill = native and { 0.42, 0.08, 0.08, 0.9 } or p.dangerSoft
        bd   = native and { 0.88, 0.25, 0.25, 1 } or p.danger
        txtCol = native and { 1, 0.82, 0.82 } or p.textMain
    else
        fill = native and { 0.10, 0.22, 0.42, 0.9 } or p.accentSoft
        bd   = native and { 0.32, 0.58, 0.95, 1 } or p.accentBd
        txtCol = native and { 0.85, 0.93, 1 } or p.textMain
    end

    local fs = MakeLabel(parent, text, 11, txtCol, "GameFontHighlightSmall")
    fs:SetShadowOffset(0, 0)
    local w = math.max(58, fs:GetStringWidth() + 18)
    fs:Hide()

    local pill = UI.Frame("Frame", nil, parent)
    pill:SetSize(w, 22)
    DrawRoundedBox(pill, 9, fill, bd)
    local lbl = MakeLabel(pill, text, 11, txtCol, "GameFontHighlightSmall")
    lbl:SetShadowOffset(0, 0)
    lbl:SetPoint("CENTER", 0, 0)
    return pill
end

local function UI_Alert(parent, width, text, variant)
    local native = IsNative()
    local p = native and nil or Pal()
    local box = UI.Frame("Frame", nil, parent)
    box:SetSize(width, 28)

    local fill, bd, txtCol
    if variant == "ok" then
        fill = native and { 0.08, 0.35, 0.16, 0.85 } or p.okSoft
        bd   = native and { 0.16, 0.65, 0.30, 0.95 } or p.ok
    elseif variant == "danger" then
        fill = native and { 0.40, 0.09, 0.09, 0.88 } or p.dangerSoft
        bd   = native and { 0.88, 0.26, 0.26, 0.95 } or p.danger
    else
        fill = native and { 0.40, 0.26, 0.05, 0.88 } or p.warnSoft
        bd   = native and { 0.92, 0.60, 0.10, 0.95 } or p.warn
    end
    txtCol = native and { 1, 1, 1 } or p.textMain

    if native then
        box:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 10,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        box:SetBackdropColor(fill[1], fill[2], fill[3], fill[4])
        box:SetBackdropBorderColor(bd[1], bd[2], bd[3], bd[4])
    else
        DrawRoundedBox(box, 6, fill, bd)
    end
    local at = MakeLabel(box, text, 11, txtCol, "GameFontHighlightSmall")
    at:SetShadowOffset(0, 0)
    at:SetPoint("LEFT", 10, 0)
    return box
end

local function UI_CloseButton(parent, onClick)
    if IsNative() then
        local cb = UI.Frame("Button", nil, parent, "UIPanelCloseButton")
        cb:SetSize(32, 32)
        if onClick then cb:SetScript("OnClick", onClick) end
        return cb
    else
        local p = Pal()
        local btn = UI.Frame("Button", nil, parent)
        btn:SetSize(CtrlH(), CtrlH())
        DrawRoundedBox(btn, 7, p.bgElevated, p.bdStrong)
        local ic = btn:CreateTexture(nil, "ARTWORK")
        ic:SetSize(12, 12)
        ic:SetPoint("CENTER", 0, 0)
        ic:SetTexture(MEDIA .. "close_x")
        ic:SetVertexColor(p.textMain[1], p.textMain[2], p.textMain[3], 1)
        btn:SetScript("OnEnter", function(self) SetBoxBorder(self, p.accentBd); SetBoxFill(self, p.bgPanel) end)
        btn:SetScript("OnLeave", function(self) SetBoxBorder(self, p.bdStrong); SetBoxFill(self, p.bgElevated); ic:SetPoint("CENTER", 0, 0) end)
        btn:SetScript("OnMouseDown", function(self) SetBoxFill(self, p.bgInput); ic:SetPoint("CENTER", 0, -1) end)
        btn:SetScript("OnMouseUp", function(self) SetBoxFill(self, p.bgPanel); ic:SetPoint("CENTER", 0, 0) end)
        if onClick then btn:SetScript("OnClick", onClick) end
        return btn
    end
end

local function UI_Button(parent, opts)
    local h = opts.height or CtrlH(opts.size)
    local w = opts.width or (opts.iconOnly and h or 120)
    local btn

    if IsNative() then
        btn = UI.Frame("Button", nil, parent, "UIPanelButtonTemplate")
        local bh = opts.iconOnly and math.max(22, h) or math.max(22, h - 6)
        btn:SetSize(w, bh)
        if opts.iconOnly and opts.iconTex then
            btn:SetText("")
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(math.max(12, math.floor(bh * 0.52)), math.max(12, math.floor(bh * 0.52)))
            ic:SetPoint("CENTER", 0, 0)
            ic:SetTexture(opts.iconTex)
        elseif opts.iconTex and opts.label and opts.label ~= "" then
            btn:SetText("")
            local icSize = 13
            local gap = 6
            local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            fs:SetText(opts.label)
            local totalW = icSize + gap + (fs:GetStringWidth() or 0)
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(icSize, icSize)
            ic:SetPoint("CENTER", btn, "CENTER", -totalW / 2 + icSize / 2, 0)
            ic:SetTexture(opts.iconTex)
            ic:SetVertexColor(1, 0.82, 0, 1)
            fs:SetPoint("LEFT", ic, "RIGHT", gap, 0)
            btn:SetScript("OnEnter", function()
                fs:SetTextColor(1, 1, 1, 1)
                ic:SetVertexColor(1, 1, 1, 1)
            end)
            btn:SetScript("OnLeave", function()
                fs:SetTextColor(1, 0.82, 0, 1)
                ic:SetVertexColor(1, 0.82, 0, 1)
            end)
        else
            btn:SetText(opts.label or "")
        end
        if opts.disabled then btn:Disable() end
    else
        local p = Pal()
        btn = UI.Frame("Button", nil, parent)
        btn:SetSize(w, h)
        local fill, bd, txtCol = p.bgElevated, p.bdStrong, p.textMain
        if opts.variant == "primary" then
            fill, bd, txtCol = p.accent, p.accent, { 1, 1, 1 }
        elseif opts.variant == "danger" then
            fill, bd, txtCol = p.dangerSoft, p.danger, p.textMain
        elseif opts.variant == "ghost" then
            fill, bd, txtCol = { 0, 0, 0, 0 }, nil, p.accentBd
        end
        DrawRoundedBox(btn, 7, fill, bd)

        if opts.iconOnly and opts.iconTex then
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(14, 14)
            ic:SetPoint("CENTER", 0, 0)
            ic:SetTexture(opts.iconTex)
            ic:SetVertexColor(txtCol[1], txtCol[2], txtCol[3], 1)
        elseif opts.iconTex and opts.label and opts.label ~= "" then
            local icSize = 13
            local gap = 6
            local fs = MakeLabel(btn, opts.label, (opts.size == "sm") and 11 or 12, txtCol, "GameFontHighlightSmall")
            btn:SetFontString(fs)
            fs:SetShadowOffset(0, 0)
            local totalW = icSize + gap + (fs:GetStringWidth() or 0)
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(icSize, icSize)
            ic:SetPoint("CENTER", btn, "CENTER", -totalW / 2 + icSize / 2, 0)
            ic:SetTexture(opts.iconTex)
            ic:SetVertexColor(txtCol[1], txtCol[2], txtCol[3], 1)
            fs:SetPoint("LEFT", ic, "RIGHT", gap, 0)
        else
            local fs = MakeLabel(btn, opts.label or "", (opts.size == "sm") and 11 or 12, txtCol, "GameFontHighlightSmall")
            btn:SetFontString(fs)
            fs:SetShadowOffset(0, 0)
            fs:SetPoint("CENTER", 0, 0)
        end

        if opts.disabled then
            btn:Disable()
            btn:SetAlpha(0.45)
        else
            btn:SetScript("OnEnter", function(self)
                if opts.variant == "ghost" then
                    SetBoxFill(self, p.bgElevated)
                elseif opts.variant == "danger" then
                    SetBoxFill(self, p.danger)
                    SetBoxBorder(self, p.danger)
                elseif opts.variant == "primary" then
                    SetBoxBorder(self, { 0.65, 0.80, 1.0, 1.0 })
                    self:SetAlpha(0.94)
                else
                    SetBoxBorder(self, p.accentBd)
                    SetBoxFill(self, p.bgPanel)
                end
            end)
            btn:SetScript("OnLeave", function(self)
                self:SetAlpha(1.0)
                if opts.variant == "ghost" then
                    SetBoxFill(self, { 0, 0, 0, 0 })
                else
                    SetBoxFill(self, fill)
                    if bd then SetBoxBorder(self, bd) end
                end
            end)
            btn:SetScript("OnMouseDown", function(self)
                self:SetAlpha(0.76)
                if opts.variant == "danger" then
                    SetBoxFill(self, p.danger)
                elseif opts.variant ~= "primary" and opts.variant ~= "ghost" then
                    SetBoxFill(self, p.bgInput)
                end
            end)
            btn:SetScript("OnMouseUp", function(self)
                self:SetAlpha(0.94)
                if opts.variant == "danger" then
                    SetBoxFill(self, p.danger)
                elseif opts.variant ~= "primary" and opts.variant ~= "ghost" then
                    SetBoxFill(self, p.bgPanel)
                end
            end)
        end
    end

    btn:SetScript("OnClick", function(self, button)
        CloseAllMenus()
        if opts.onClick then opts.onClick(self, button) end
    end)
    if opts.badge and opts.badge > 0 then
        UI_WithBadge(btn, opts.badge, opts.badgeVariant)
    end
    return btn
end

function UI.Segmented(parent,options,value,onChange,width)
    local f=UI.Frame("Frame",nil,parent)
    local gap=4
    width=width or 360
    f:SetSize(width,UI.CtrlH())
    local buttons={}
    local selected=value
    local function sync()
        for i,item in ipairs(options) do
            local active=item[1]==selected
            if active then buttons[i]:LockHighlight() else buttons[i]:UnlockHighlight() end
            if not UI.IsNative() then
                local p=UI.Pal()
                UI.SetBoxFill(buttons[i],active and p.accentSoft or p.bgInput)
                UI.SetBoxBorder(buttons[i],active and p.accentBd or p.bdSubtle)
            end
        end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=UI.Button(f,{label=item[2],width=(width-gap*(#options-1))/#options,onClick=function()
            selected=key
            sync()
            if onChange then onChange(key) end
        end})
        b:SetPoint("LEFT",(i-1)*(width+gap)/#options,0)
        buttons[i]=b
        b:HookScript("OnLeave",sync)
        b:HookScript("OnMouseUp",sync)
    end
    f.SetValue=function(_,v) selected=v;sync() end
    f.GetValue=function() return selected end
    sync()
    return f
end
UI.UI_Segmented=UI.Segmented


UI.UI_WithBadge = UI_WithBadge
UI.ClearAllFocus = ClearAllFocus
UI.CloseAllMenus = CloseAllMenus
UI.UI_Divider = UI_Divider
UI.UI_Pill = UI_Pill
UI.UI_Alert = UI_Alert
UI.UI_CloseButton = UI_CloseButton
UI.UI_Button = UI_Button
UI.UI_Segmented = UI.Segmented

end

do
local UI = KikitaUI
local ADDON = UI.ADDON
local MEDIA = UI.MEDIA
local WHITE = UI.WHITE
local NextName = UI.NextName
local State = UI.State
local SIZE = UI.SIZE
local DENSITY = UI.DENSITY
local CurDensity = UI.CurDensity
local CtrlSizeKey = UI.CtrlSizeKey
local CtrlH = UI.CtrlH
local Sp = UI.Sp
local SPACE = UI.SPACE
local PALETTES = UI.PALETTES
local ZONE_TREE = UI.ZONE_TREE
local IsNative = UI.IsNative
local Pal = UI.Pal
local SetSolid = UI.SetSolid
local DrawRoundedBox = UI.DrawRoundedBox
local SetBoxBorder = UI.SetBoxBorder
local SetBoxFill = UI.SetBoxFill
local DrawVPill = UI.DrawVPill
local MakeLabel = UI.MakeLabel
local UI_WithBadge = UI.UI_WithBadge
local ClearAllFocus = UI.ClearAllFocus
local CloseAllMenus = UI.CloseAllMenus
local UI_Divider = UI.UI_Divider
local UI_Pill = UI.UI_Pill
local UI_Alert = UI.UI_Alert
local UI_CloseButton = UI.UI_CloseButton
local UI_Button = UI.UI_Button
local UI_Segmented = UI.UI_Segmented
local function UI_Input(parent, width, text, onTextChanged, isNum, size)
    local h = CtrlH(size)
    if IsNative() then
        local eb = UI.Frame("EditBox", NextName("Edit"), parent, "InputBoxTemplate")
        eb:SetSize(width, math.max(20, h - 8))
        eb:SetAutoFocus(false)
        eb:SetTextInsets(6, 6, 0, 0)
        if isNum then eb:SetNumeric(true); eb:SetJustifyH("CENTER") end
        eb:SetText(text or "")
        eb:SetScript("OnEditFocusGained", function(self) State.activeEditBox = self end)
        eb:SetScript("OnEditFocusLost", function(self) if State.activeEditBox == self then State.activeEditBox = nil end end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
        if onTextChanged then
            eb:SetScript("OnTextChanged", function(self, user)
                if user then onTextChanged(self:GetText()) end
            end)
        end
        eb.editBox=eb
        return eb
    else
        local p = Pal()
        local wrap = UI.Frame("Frame", nil, parent)
        wrap:SetSize(width, h)
        DrawRoundedBox(wrap, 7, p.bgInput, p.bdStrong)
        local eb = UI.Frame("EditBox", nil, wrap)
        eb:SetPoint("TOPLEFT", 9, -4)
        eb:SetPoint("BOTTOMRIGHT", -9, 4)
        eb:SetFontObject("GameFontHighlightSmall")
        eb:SetShadowOffset(0, 0)
        eb:SetTextColor(p.textMain[1], p.textMain[2], p.textMain[3], 1)
        eb:SetAutoFocus(false)
        if isNum then eb:SetNumeric(true); eb:SetJustifyH("CENTER") end
        eb:SetText(text or "")
        eb:SetScript("OnEditFocusGained", function(self) State.activeEditBox = self; SetBoxBorder(wrap, p.accentBd) end)
        eb:SetScript("OnEditFocusLost", function(self) if State.activeEditBox == self then State.activeEditBox = nil end; SetBoxBorder(wrap, p.bdStrong) end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
        if onTextChanged then
            eb:SetScript("OnTextChanged", function(self, user)
                if user then onTextChanged(self:GetText()) end
            end)
        end
        wrap.editBox=eb
        for _,method in ipairs({"SetText","GetText","ClearFocus","SetFocus","SetMaxLetters","SetNumeric","HighlightText"}) do
            local name=method
            wrap[name]=function(_,...) return eb[name](eb,...) end
        end
        wrap:HookScript("OnHide",function() eb:ClearFocus() end)
        return wrap
    end
end

-- Прокручиваемый TextArea с авто-расширением до maxHeight и авто-скрытием скроллбара
local function UI_TextArea(parent, width, minHeight, maxHeight, text, onTextChanged)
    local native = IsNative()
    local p = native and nil or Pal()
    local box = UI.Frame("Frame", nil, parent)
    box:SetSize(width, minHeight)
    if native then
        box:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        box:SetBackdropColor(0.05, 0.05, 0.05, 0.92)
    else
        DrawRoundedBox(box, 7, p.bgInput, p.bdStrong)
    end

    local sf = UI.Frame("ScrollFrame", NextName("TextScroll"), box, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 8, -7)
    sf:SetPoint("BOTTOMRIGHT", -8, 7)

    local nativeSB = _G[sf:GetName() .. "ScrollBar"]
    local nativeUp = _G[sf:GetName() .. "ScrollBarScrollUpButton"]
    local nativeDn = _G[sf:GetName() .. "ScrollBarScrollDownButton"]
    if nativeSB then
        nativeSB:Hide()
        nativeSB:SetScript("OnValueChanged", function(self, value)
            sf:SetVerticalScroll(value or 0)
        end)
    end

    -- Кастомный плоский скроллбар для Kikita Dark / Light
    local taTrack = UI.Frame("Frame", nil, box)
    taTrack:SetWidth(6)
    taTrack:SetPoint("TOPRIGHT", -7, -7)
    taTrack:SetPoint("BOTTOMRIGHT", -7, 7)
    local taThumb = UI.Frame("Frame", nil, taTrack)
    taThumb:SetWidth(6)
    taThumb:SetHeight(24)
    if not native then
        DrawVPill(taTrack, p.bdSubtle, "BORDER")
        DrawVPill(taThumb, p.bdStrong, "ARTWORK")
    end
    taTrack:Hide()

    local eb = UI.Frame("EditBox", nil, sf)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetWidth(width - 20)
    eb:SetFontObject("GameFontHighlightSmall")
    if not native then
        eb:SetShadowOffset(0, 0)
        eb:SetTextColor(p.textMain[1], p.textMain[2], p.textMain[3], 1)
    end
    eb:SetText(text or "")

    local function updateNativeArrows(cur, maxS)
        if not nativeUp or not nativeDn then return end
        if cur <= 0.5 then nativeUp:Disable() else nativeUp:Enable() end
        if cur >= maxS - 0.5 then nativeDn:Disable() else nativeDn:Enable() end
    end

    local function syncScroll()
        local maxS = sf:GetVerticalScrollRange() or 0
        local cur = sf:GetVerticalScroll() or 0
        if cur > maxS then cur = maxS; sf:SetVerticalScroll(cur) end
        if maxS <= 1 then
            sf:EnableMouseWheel(false)
            if nativeSB then
                nativeSB:SetMinMaxValues(0, 0)
                nativeSB:SetValue(0)
                nativeSB:Hide()
            end
            taTrack:Hide()
            sf:SetPoint("BOTTOMRIGHT", -8, 7)
            eb:SetWidth(width - 20)
            sf:SetVerticalScroll(0)
        elseif native then
            sf:EnableMouseWheel(true)
            taTrack:Hide()
            sf:SetPoint("BOTTOMRIGHT", -28, 7)
            eb:SetWidth(width - 40)
            if nativeSB then
                nativeSB:SetMinMaxValues(0, maxS)
                nativeSB:SetValueStep(14)
                nativeSB:SetValue(cur)
                nativeSB:Show()
                updateNativeArrows(cur, maxS)
            end
        else
            sf:EnableMouseWheel(true)
            if nativeSB then nativeSB:Hide() end
            sf:SetPoint("BOTTOMRIGHT", -20, 7)
            eb:SetWidth(width - 32)
            taTrack:Show()
            local trackH = taTrack:GetHeight() or 40
            local viewH = sf:GetHeight() or 40
            local totalH = viewH + maxS
            local thumbH = math.max(18, math.floor(trackH * (viewH / totalH)))
            taThumb:SetHeight(thumbH)
            local pct = math.max(0, math.min(1, cur / maxS))
            taThumb:ClearAllPoints()
            taThumb:SetPoint("TOP", taTrack, "TOP", 0, -math.floor((trackH - thumbH) * pct))
        end
    end

    if nativeUp then
        nativeUp:SetScript("OnClick", function()
            local cur = sf:GetVerticalScroll() or 0
            local maxS = sf:GetVerticalScrollRange() or 0
            local nextS = math.max(0, cur - 14)
            sf:SetVerticalScroll(nextS)
            if nativeSB then nativeSB:SetValue(nextS) end
            updateNativeArrows(nextS, maxS)
        end)
    end
    if nativeDn then
        nativeDn:SetScript("OnClick", function()
            local cur = sf:GetVerticalScroll() or 0
            local maxS = sf:GetVerticalScrollRange() or 0
            local nextS = math.min(maxS, cur + 14)
            sf:SetVerticalScroll(nextS)
            if nativeSB then nativeSB:SetValue(nextS) end
            updateNativeArrows(nextS, maxS)
        end)
    end

    local syncTimer = UI.Frame("Frame", nil, box)
    local function scheduleSync()
        syncTimer:SetScript("OnUpdate", function(self)
            self:SetScript("OnUpdate", nil)
            sf:UpdateScrollChildRect()
            syncScroll()
        end)
    end

    local function syncHeight()
        local raw = eb:GetText() or ""
        local lines = 1
        for _ in raw:gmatch("\n") do lines = lines + 1 end
        local want = math.max(minHeight, math.min(maxHeight, lines * 14 + 18))
        box:SetHeight(want)
        sf:UpdateScrollChildRect()
        syncScroll()
        scheduleSync()
    end

    sf:SetScript("OnScrollRangeChanged", function(self, xrange, yrange)
        if ScrollFrame_OnScrollRangeChanged then
            ScrollFrame_OnScrollRangeChanged(self, xrange or 0, yrange or 0)
        end
        syncScroll()
    end)
    sf:HookScript("OnVerticalScroll", function(_, offset)
        if native and nativeSB then
            nativeSB:SetValue(offset or 0)
            updateNativeArrows(offset or 0, sf:GetVerticalScrollRange() or 0)
        end
        syncScroll()
    end)
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local maxS = self:GetVerticalScrollRange() or 0
        if maxS <= 1 then return end
        local cur = self:GetVerticalScroll() or 0
        local nextS = math.max(0, math.min(maxS, cur - delta * 24))
        self:SetVerticalScroll(nextS)
        if native and nativeSB then
            nativeSB:SetValue(nextS)
            updateNativeArrows(nextS, maxS)
        end
        syncScroll()
    end)

    taTrack:EnableMouse(true)
    taTrack:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        local maxS = sf:GetVerticalScrollRange() or 0
        if maxS <= 1 then return end
        local trackTop = taTrack:GetTop()
        local trackH = taTrack:GetHeight()
        local thumbH = taThumb:GetHeight()
        if not trackTop or trackH <= thumbH then return end
        local _, cy = GetCursorPosition()
        cy = cy / taTrack:GetEffectiveScale()
        local pct = math.max(0, math.min(1, (trackTop - cy - thumbH / 2) / (trackH - thumbH)))
        sf:SetVerticalScroll(pct * maxS)
        syncScroll()
    end)

    taThumb:EnableMouse(true)
    taThumb:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local _, cy = GetCursorPosition()
        local startY = cy / taTrack:GetEffectiveScale()
        local startScroll = sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate", function()
            local maxS = sf:GetVerticalScrollRange() or 0
            local trackH = taTrack:GetHeight()
            local thumbH = taThumb:GetHeight()
            if maxS <= 1 or trackH <= thumbH then return end
            local _, nowY = GetCursorPosition()
            nowY = nowY / taTrack:GetEffectiveScale()
            local dy = startY - nowY
            local nextS = math.max(0, math.min(maxS, startScroll + (dy / (trackH - thumbH)) * maxS))
            sf:SetVerticalScroll(nextS)
            syncScroll()
        end)
    end)
    taThumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    taThumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)

    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnCursorChanged", function(_, _, cy, _, ch)
        if not cy or not ch then return end
        local cur = sf:GetVerticalScroll() or 0
        local viewH = sf:GetHeight() or 0
        local cursorTop = -cy
        local cursorBot = -cy + ch
        if cursorTop < cur then
            sf:SetVerticalScroll(math.max(0, cursorTop))
        elseif cursorBot > cur + viewH then
            sf:SetVerticalScroll(math.max(0, cursorBot - viewH))
        end
        syncScroll()
    end)
    eb:SetScript("OnTextChanged", function(self, user)
        if user and onTextChanged then onTextChanged(self:GetText()) end
        syncHeight()
    end)
    sf:SetScrollChild(eb)
    box:SetScript("OnMouseDown", function() eb:SetFocus() end)
    syncHeight()
    box.editBox = eb
    box:HookScript("OnHide",function() eb:ClearFocus();syncTimer:SetScript("OnUpdate",nil) end)
    eb:SetMaxLetters(65536)
    return box
end

UI.UI_Input = UI_Input
UI.UI_TextArea = UI_TextArea

end

do
local UI = KikitaUI
local ADDON = UI.ADDON
local MEDIA = UI.MEDIA
local WHITE = UI.WHITE
local NextName = UI.NextName
local State = UI.State
local SIZE = UI.SIZE
local DENSITY = UI.DENSITY
local CurDensity = UI.CurDensity
local CtrlSizeKey = UI.CtrlSizeKey
local CtrlH = UI.CtrlH
local Sp = UI.Sp
local SPACE = UI.SPACE
local PALETTES = UI.PALETTES
local ZONE_TREE = UI.ZONE_TREE
local IsNative = UI.IsNative
local Pal = UI.Pal
local SetSolid = UI.SetSolid
local DrawRoundedBox = UI.DrawRoundedBox
local SetBoxBorder = UI.SetBoxBorder
local SetBoxFill = UI.SetBoxFill
local DrawVPill = UI.DrawVPill
local MakeLabel = UI.MakeLabel
local UI_WithBadge = UI.UI_WithBadge
local ClearAllFocus = UI.ClearAllFocus
local CloseAllMenus = UI.CloseAllMenus
local UI_Divider = UI.UI_Divider
local UI_Pill = UI.UI_Pill
local UI_Alert = UI.UI_Alert
local UI_CloseButton = UI.UI_CloseButton
local UI_Button = UI.UI_Button
local UI_Segmented = UI.UI_Segmented
local UI_Input = UI.UI_Input
local UI_TextArea = UI.UI_TextArea
local function UI_Check(parent, label, checked, onChange)
    local native = IsNative()
    local row = UI.Frame("Frame", nil, parent)
    row:SetSize(300, 24)
    if native then
        local cb = UI.Frame("CheckButton", nil, row, "UICheckButtonTemplate")
        cb:SetSize(24, 24)
        cb:SetPoint("LEFT", 0, 0)
        cb:SetChecked(checked)
        row.SetChecked=function(_,value) cb:SetChecked(value and true or false) end
        row.GetChecked=function() return cb:GetChecked() and true or false end
        cb:SetScript("OnClick", function(self)
            CloseAllMenus()
            if onChange then onChange(self:GetChecked() and true or false) end
        end)
        local fs = MakeLabel(row, label, 12, { 1, 1, 1 }, "GameFontHighlightSmall")
        fs:SetPoint("LEFT", cb, "RIGHT", 6, 0)
        cb:SetHitRectInsets(0, -math.max(120, fs:GetStringWidth() + 14), 0, 0)
    else
        local p = Pal()
        local isChecked = checked and true or false
        local btn = UI.Frame("Button", nil, row)
        btn:SetSize(18, 18)
        btn:SetPoint("LEFT", 2, 0)

        local checkTex = btn:CreateTexture(nil, "OVERLAY")
        checkTex:SetSize(16, 16)
        checkTex:SetPoint("CENTER", 0, 0)
        checkTex:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        checkTex:SetDesaturated(true)
        checkTex:SetVertexColor(1, 1, 1, 1)

        local function syncCheck()
            if isChecked then
                DrawRoundedBox(btn, 5, p.accent, p.accent)
                checkTex:Show()
            else
                DrawRoundedBox(btn, 5, p.bgInput, p.bdStrong)
                checkTex:Hide()
            end
        end
        syncCheck()

        row.SetChecked=function(_,value) isChecked=value and true or false;syncCheck() end
        row.GetChecked=function() return isChecked end

        local fs = MakeLabel(row, label, 12, p.textMain, "GameFontHighlightSmall")
        fs:SetShadowOffset(0, 0)
        fs:SetPoint("LEFT", btn, "RIGHT", 8, 0)
        btn:SetHitRectInsets(0, -math.max(120, fs:GetStringWidth() + 16), -3, -3)

        btn:SetScript("OnEnter", function(self)
            if isChecked then
                self:SetAlpha(0.90)
                SetBoxBorder(self, p.accentBd)
            else
                SetBoxBorder(self, p.accentBd)
                SetBoxFill(self, p.bgElevated)
            end
        end)
        btn:SetScript("OnLeave", function(self)
            self:SetAlpha(1.0)
            syncCheck()
        end)
        btn:SetScript("OnMouseDown", function(self)
            self:SetAlpha(0.76)
        end)
        btn:SetScript("OnMouseUp", function(self)
            self:SetAlpha(0.92)
        end)
        btn:SetScript("OnClick", function()
            CloseAllMenus()
            isChecked = not isChecked
            syncCheck()
            if onChange then onChange(isChecked) end
        end)
    end
    return row
end

-- Единая геометрия для ОБЫЧНОГО ползунка (теперь отлично хватается и с заливкой слева!)
local function UI_Slider(parent, width, label, minV, maxV, step, value, onChange)
    local wrap = UI.Frame("Frame", nil, parent)
    wrap:SetSize(width, 46)
    local native = IsNative()
    local p = native and nil or Pal()

    local lbl = MakeLabel(wrap, label, 12, native and { 1, 0.82, 0 } or p.textMain, "GameFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    local valText = MakeLabel(wrap, tostring(value), 12, native and { 1, 1, 1 } or p.textMain, "GameFontHighlightSmall")
    valText:SetPoint("TOPRIGHT", 0, 0)

    local bar = UI.Frame("Frame", nil, wrap)
    bar:SetSize(width, 24)
    bar:SetPoint("BOTTOMLEFT", 0, 0)

    local fill = bar:CreateTexture(nil, "BORDER")
    if native then
        bar:SetBackdrop({
            bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
            edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
            tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 3, right = 3, top = 7, bottom = 7 },
        })
        fill:SetHeight(4)
        SetSolid(fill, { 0.85, 0.68, 0.12, 0.9 })
    else
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetHeight(5)
        track:SetPoint("LEFT", 0, 0)
        track:SetPoint("RIGHT", 0, 0)
        SetSolid(track, p.bdSubtle)
        fill:SetHeight(5)
        SetSolid(fill, p.accent)
    end

    local thumbSize = native and 24 or 16
    local thumb = UI.Frame("Button", nil, bar)
    thumb:SetSize(thumbSize, thumbSize)
    local tTex = thumb:CreateTexture(nil, "OVERLAY")
    tTex:SetAllPoints()
    if native then
        tTex:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    else
        tTex:SetTexture(MEDIA .. "circle")
        tTex:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1)
    end

    local cur = value
    local function sync()
        local usable = width - thumbSize
        local x = ((cur - minV) / (maxV - minV)) * usable
        thumb:ClearAllPoints()
        thumb:SetPoint("LEFT", bar, "LEFT", x, 0)
        fill:ClearAllPoints()
        fill:SetPoint("LEFT", bar, "LEFT", 4, 0)
        fill:SetWidth(math.max(1, x + thumbSize / 2 - 4))
        valText:SetText(tostring(cur))
    end

    local function updateFromCursor()
        local cx = GetCursorPosition() / bar:GetEffectiveScale()
        local left = bar:GetLeft()
        local pct = math.max(0, math.min(1, (cx - left - thumbSize / 2) / (width - thumbSize)))
        local v = math.floor((minV + pct * (maxV - minV)) / step + 0.5) * step
        v = math.max(minV, math.min(maxV, v))
        if v ~= cur then
            cur = v
            sync()
            if onChange then onChange(cur) end
        end
    end

    thumb:SetScript("OnMouseDown", function(self) self:SetScript("OnUpdate", updateFromCursor) end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown", function() updateFromCursor() end)
    sync()
    wrap.SetValue=function(_,v) cur=math.max(minV,math.min(maxV,v));sync() end
    wrap.GetValue=function() return cur end
    return wrap
end

-- Двойной RangeSlider — идентичная геометрия и размер бегунков с UI_Slider!
local function UI_RangeSlider(parent, width, label, minV, maxV, lo, hi, onChange)
    local wrap = UI.Frame("Frame", nil, parent)
    wrap:SetSize(width, 46)
    local native = IsNative()
    local p = native and nil or Pal()

    local lbl = MakeLabel(wrap, label, 12, native and { 1, 0.82, 0 } or p.textMain, "GameFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    local valText = MakeLabel(wrap, tostring(lo) .. "-" .. tostring(hi), 12, native and { 1, 1, 1 } or p.textMain, "GameFontHighlightSmall")
    valText:SetPoint("TOPRIGHT", 0, 0)

    local bar = UI.Frame("Frame", nil, wrap)
    bar:SetSize(width, 24)
    bar:SetPoint("BOTTOMLEFT", 0, 0)

    local fill = bar:CreateTexture(nil, "BORDER")
    if native then
        bar:SetBackdrop({
            bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
            edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
            tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 3, right = 3, top = 7, bottom = 7 },
        })
        fill:SetHeight(4)
        SetSolid(fill, { 0.85, 0.68, 0.12, 0.9 })
    else
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetHeight(5)
        track:SetPoint("LEFT", 0, 0)
        track:SetPoint("RIGHT", 0, 0)
        SetSolid(track, p.bdSubtle)
        fill:SetHeight(5)
        SetSolid(fill, p.accent)
    end

    local thumbSize = native and 24 or 16
    local function makeThumb()
        local t = UI.Frame("Button", nil, bar)
        t:SetSize(thumbSize, thumbSize)
        local tex = t:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints()
        if native then
            tex:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        else
            tex:SetTexture(MEDIA .. "circle")
            tex:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1)
        end
        return t
    end

    local thumbLo = makeThumb()
    local thumbHi = makeThumb()
    local curLo, curHi = lo, hi

    local function sync()
        local usable = width - thumbSize
        local x1 = ((curLo - minV) / (maxV - minV)) * usable
        local x2 = ((curHi - minV) / (maxV - minV)) * usable
        thumbLo:ClearAllPoints(); thumbLo:SetPoint("LEFT", bar, "LEFT", x1, 0)
        thumbHi:ClearAllPoints(); thumbHi:SetPoint("LEFT", bar, "LEFT", x2, 0)
        fill:ClearAllPoints()
        fill:SetPoint("LEFT", bar, "LEFT", x1 + thumbSize / 2, 0)
        fill:SetWidth(math.max(1, x2 - x1))
        valText:SetText(tostring(curLo) .. "-" .. tostring(curHi))
    end

    local function bindDrag(thumb, isLo)
        thumb:SetScript("OnMouseDown", function(self)
            self:SetScript("OnUpdate", function()
                local cx = GetCursorPosition() / bar:GetEffectiveScale()
                local left = bar:GetLeft()
                local pct = math.max(0, math.min(1, (cx - left - thumbSize / 2) / (width - thumbSize)))
                local v = math.floor(minV + pct * (maxV - minV) + 0.5)
                if isLo then curLo = math.min(v, curHi) else curHi = math.max(v, curLo) end
                sync()
                if onChange then onChange(curLo, curHi) end
            end)
        end)
        thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
        thumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    end
    bindDrag(thumbLo, true)
    bindDrag(thumbHi, false)
    sync()
    wrap.SetValues=function(_,a,b)
        curLo=math.max(minV,math.min(maxV,a))
        curHi=math.max(curLo,math.min(maxV,b))
        sync()
    end
    wrap.GetValues=function() return curLo,curHi end
    return wrap
end

-- Селектор с каскадным подменю и автопереворотом
UI.UI_Check = UI_Check
UI.UI_Slider = UI_Slider
UI.UI_RangeSlider = UI_RangeSlider

end

do
local UI=KikitaUI
-- A single implementation provides identical selection behavior in all themes.
function UI.Dropdown(parent,width,value,onSelect,items)
    local data=items or {}
    local selected=value
    local function findLabel(nodes,key)
        for _,item in ipairs(nodes) do
            if item.children then
                local found=findLabel(item.children,key)
                if found then return found end
            elseif item.value==key then return item.label end
        end
    end
    local native=UI.IsNative()
    local control,menu,submenu
    local mainRows,subRows={},{}
    if native then
        control=UI.Frame("Frame",UI.NextName("Dropdown"),parent,"UIDropDownMenuTemplate")
        UIDropDownMenu_SetWidth(control,width-32)
    else
        control=UI.Button(parent,{label="",width=width})
        local function popup()
            local frame=UI.Frame("Frame",nil,UIParent)
            frame:SetClampedToScreen(true)
            frame.scroll=UI.Frame("ScrollFrame",nil,frame)
            frame.scroll:SetPoint("TOPLEFT",4,-4)
            frame.scroll:SetPoint("BOTTOMRIGHT",-4,4)
            frame.content=UI.Frame("Frame",nil,frame.scroll)
            frame.scroll:SetScrollChild(frame.content)
            frame.scroll:EnableMouseWheel(true)
            frame.scroll:SetScript("OnMouseWheel",function(self,delta)
                self:SetVerticalScroll(math.max(0,math.min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-delta*28)))
            end)
            return frame
        end
        menu=popup()
        submenu=popup()
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        submenu:SetFrameStrata("FULLSCREEN_DIALOG")
        submenu:SetFrameLevel(menu:GetFrameLevel()+2)
        local p=UI.Pal()
        UI.DrawRoundedBox(menu,7,p.bgDialog,p.bdStrong)
        UI.DrawRoundedBox(submenu,7,p.bgDialog,p.bdStrong)
        menu:Hide();submenu:Hide()
    end
    local function sync()
        local text=findLabel(data,selected) or tostring(selected or "Выберите")
        if native then UIDropDownMenu_SetText(control,text) else control:SetText(text.."  ▾") end
    end
    local function choose(key)
        selected=key
        sync()
        UI.CloseAllMenus()
        if menu then menu:Hide();submenu:Hide() end
        if onSelect then onSelect(key) end
    end
    if native then
        UIDropDownMenu_Initialize(control,function(_,level,list)
            level=level or 1
            if level>1 then list=list or UIDROPDOWNMENU_MENU_VALUE end
            for _,item in ipairs(level==1 and data or (list or {})) do
                local entry=item
                local info=UIDropDownMenu_CreateInfo()
                info.text=entry.label
                info.checked=entry.value==selected
                if entry.children then
                    info.hasArrow=true;info.notCheckable=true;info.menuList=entry.children;info.value=entry.children
                else info.func=function() choose(entry.value) end end
                UIDropDownMenu_AddButton(info,level)
            end
        end)
    else
        local render
        render=function(frame,pool,nodes,rowWidth)
            for _,row in ipairs(pool) do row:Hide() end
            frame:SetSize(rowWidth+8,math.min(math.max(80,UIParent:GetHeight()-80),#nodes*28)+8)
            frame.content:SetSize(rowWidth,#nodes*28)
            frame.scroll:SetVerticalScroll(0)
            for i=1,#nodes do
                local item=nodes[i]
                local row=pool[i]
                if not row then row=UI.Button(frame.content,{label="",width=rowWidth});pool[i]=row end
                row:SetSize(rowWidth,26)
                row:ClearAllPoints();row:SetPoint("TOPLEFT",4,-4-(i-1)*28)
                row:SetText(item.label..(item.children and "  >" or ""))
                row:SetScript("OnClick",function()
                    if item.children then
                        render(submenu,subRows,item.children,math.max(210,rowWidth))
                        submenu:ClearAllPoints()
                        if (row:GetRight() or 0)+submenu:GetWidth()>UIParent:GetWidth() then
                            submenu:SetPoint("TOPRIGHT",row,"TOPLEFT",-4,0)
                        else submenu:SetPoint("TOPLEFT",row,"TOPRIGHT",4,0) end
                        submenu:Show()
                    else choose(item.value) end
                end)
                row:Show()
            end
            frame.scroll:UpdateScrollChildRect()
        end
        control:SetScript("OnClick",function(self)
            if menu:IsShown() then menu:Hide();return end
            UI.CloseAllMenus()
            render(menu,mainRows,data,width-8)
            menu:ClearAllPoints()
            if (self:GetBottom() or 0)<menu:GetHeight()+8 then menu:SetPoint("BOTTOMLEFT",self,"TOPLEFT",0,4)
            else menu:SetPoint("TOPLEFT",self,"BOTTOMLEFT",0,-4) end
            menu:Show()
            UI.State.activePopover=menu
        end)
        menu:SetScript("OnHide",function() submenu:Hide() end)
        control:HookScript("OnHide",function() menu:Hide();submenu:Hide() end)
    end
    control.SetValue=function(_,key) selected=key;sync() end
    control.GetValue=function() return selected end
    control.SetItems=function(_,nodes) data=nodes or {};sync();if menu then menu:Hide() end end
    sync()
    return control
end
UI.UI_Dropdown=UI.Dropdown

end

do
local UI = KikitaUI
UI.Button = UI.UI_Button
UI.CloseButton = UI.UI_CloseButton
UI.Input = UI.UI_Input
UI.TextArea = UI.UI_TextArea
UI.Check = UI.UI_Check
UI.Segmented = UI.UI_Segmented
UI.Slider = UI.UI_Slider
UI.RangeSlider = UI.UI_RangeSlider
UI.Dropdown = UI.UI_Dropdown
UI.WithBadge = UI.UI_WithBadge
UI.Pill = UI.UI_Pill
UI.Alert = UI.UI_Alert
UI.Label = UI.MakeLabel
function UI.Keybind(parent, value, onChange, width)
    local current=value or ""
    local button,capture
    local function stop()
        button:EnableKeyboard(false)
        button:UnregisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",nil)
        button:SetText("Клавиша "..current)
        if capture then capture:Hide() end
        if UI.cancelCapture==stop then UI.cancelCapture=nil end
    end
    local function captured(key)
        if key=="ESCAPE" then stop();return end
        if key=="LSHIFT" or key=="RSHIFT" or key=="LCTRL" or key=="RCTRL" or key=="LALT" or key=="RALT" or key=="SHIFT" or key=="CTRL" or key=="ALT" or key=="UNKNOWN" then return end
        if key=="ENTER" or key=="NUMPADENTER" or key=="PRINTSCREEN" then return end
        local prefix=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")
        current=prefix..key
        stop()
        if onChange then onChange(current) end
    end
    button=UI.Button(parent,{label="Клавиша "..current,width=width or 240,onClick=function()
        if InCombatLockdown() then return end
        if UI.cancelCapture then UI.cancelCapture() end
        UI.cancelCapture=stop
        button:SetText("Нажмите клавишу")
        button:EnableKeyboard(true)
        button:RegisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",function(_,key) captured(key) end)
        capture:Show()
    end})
    capture=UI.Frame("Button",nil,button)
    capture:SetAllPoints(UIParent)
    capture:SetFrameStrata("FULLSCREEN_DIALOG")
    capture:SetFrameLevel(button:GetFrameLevel()+30)
    capture:RegisterForClicks("AnyUp")
    capture:SetScript("OnClick",function(_,mouse)
        captured(({MiddleButton="BUTTON3",Button4="BUTTON4",Button5="BUTTON5"})[mouse] or "ESCAPE")
    end)
    capture:Hide()
    button.capture=capture
    button.SetValue=function(_,key) current=key or "";stop() end
    button.GetValue=function() return current end
    button.CancelCapture=stop
    button:SetScript("OnEvent",stop)
    button:HookScript("OnHide",stop)
    button:EnableKeyboard(false)
    return button
end
function UI.Tooltip(target,title,text)
    target:HookScript("OnEnter",function(self)
        local anchor=((self:GetRight() or 0)+220>UIParent:GetWidth()) and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
        GameTooltip:SetOwner(self,anchor)
        GameTooltip:SetText(title,1,0.82,0)
        if text then GameTooltip:AddLine(text,1,1,1,true) end
        GameTooltip:Show()
    end)
    target:HookScript("OnLeave",function() GameTooltip:Hide() end)
    target:HookScript("OnHide",function() GameTooltip:Hide() end)
end
function UI.Dialog(name, title, width, height)
    local f = UI.Frame("Frame", name, UIParent)
    f:SetSize(width or 460, height or 500)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetScript("OnHide", UI.CloseAllMenus)
    if UI.IsNative() then
        f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border", tile=true,tileSize=32,edgeSize=32,insets={left=11,right=12,top=12,bottom=11}})
    else
        local p=UI.Pal()
        UI.DrawRoundedBox(f,10,p.bgDialog,p.bdStrong)
    end
    local label=UI.Label(f,title,16,nil,"GameFontNormalLarge")
    label:SetPoint("TOPLEFT",60,-20)
    if UI.hasMedia then
        local logo=f:CreateTexture(nil,"ARTWORK")
        logo:SetSize(28,28)
        logo:SetPoint("TOPLEFT",22,-14)
        logo:SetTexture(UI.MEDIA.."Kikita-logo")
    end
    local close=UI.CloseButton(f,function() f:Hide() end)
    close:SetPoint("TOPRIGHT",-8,-8)
    if name then table.insert(UISpecialFrames,name) end
    f:Hide()
    return f
end

end

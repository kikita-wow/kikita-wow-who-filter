-- Generated native fallback from kikita-wow-ui. Do not edit this copy.
if KikitaUI and KikitaUI.apiVersion==1 and (KikitaUI.hasMedia or (KikitaUI.revision or 1)>=4) then return end
local function T(...) return KikitaLocale.Shared(...) end

do
local wasFallback=KikitaUI and KikitaUI.hasMedia==false
KikitaUI = KikitaUI or {}
KikitaUI.apiVersion=1
KikitaUI.revision=4
local UI = KikitaUI
UI.hasMedia=false
UI.wasFallback=wasFallback

function UI.Frame(kind, name, parent, template)
    local frame=CreateFrame(kind or "Frame", name, parent, template)
    if kind=="Button" or kind=="CheckButton" or kind=="EditBox" or kind=="ScrollFrame" then
        frame:HookScript("OnMouseDown",function(self)
            local p=self
            while p do
                if p._kuiDialog then UI.FocusDialog(p);return end
                p=p:GetParent()
            end
        end)
    end
    return frame
end
-- =============================================================================
--  KikitaUIWorkspace (WoW 3.3.5a / Interface 30300)
--  Полная визуальная песочница всех компонентов UI Kit с живым переключением:
--    1. Blizzard (нативные шаблоны игры)
--    2. Kikita Dark (современная тёмная тема со скруглениями)
--    3. Kikita Light (светлая тема со скруглениями)
--  Команда в игре: /kui
-- =============================================================================

local ADDON = "KikitaWoWUI"
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"

local function NextName(prefix)
    local name
    repeat
        UI._uid=(UI._uid or 0)+1
        name="KUI_"..prefix.."_"..UI._uid
    until not _G[name]
    return name
end

-- =============================================================================
--  Состояние и токены тем
-- =============================================================================
local State = { theme="blizzard", density="normal" }
if UI.wasFallback then State.theme="dark";UI.wasFallback=nil end

local SIZE = {
    sm = 28,
    md = 34,
    lg = 40,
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
    return override or "md"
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
        bgDialog   = { 29/255, 32/255, 40/255, 1 },
        bgPanel    = { 24/255, 27/255, 34/255, 1 },
        bgElevated = { 37/255, 41/255, 52/255, 1 },
        bgInput    = { 21/255, 24/255, 32/255, 1 },
        bdStrong   = { 67/255, 73/255, 90/255, 1 },
        bdSubtle   = { 44/255, 49/255, 63/255, 1 },
        textMain   = { 238/255, 241/255, 247/255 },
        textMuted  = { 154/255, 163/255, 181/255 },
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
    return not UI.hasMedia or State.theme == "blizzard"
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

-- Repaint existing frames in place. No controls, edit boxes or scroll children
-- are replaced when preferences change.
local painters = UI._painters or setmetatable({}, {__mode="k"})
UI._painters=painters
function UI.OnTheme(frame, paint)
    painters[frame] = paint
    paint(frame)
end
function UI.RefreshTheme()
    if UI.CloseAllMenus then UI.CloseAllMenus() end
    for frame,paint in pairs(painters) do paint(frame) end
end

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
        p.top:SetTexture(IsNative() and WHITE or MEDIA .. "circle")
        p.top:SetTexCoord(0, 1, 0, 0.5)
        p.mid = frame:CreateTexture(nil, lyr)
        p.mid:SetTexture(WHITE)
        p.bot = frame:CreateTexture(nil, lyr)
        p.bot:SetTexture(IsNative() and WHITE or MEDIA .. "circle")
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
    local object=fontObj or "GameFontNormal"
    local fs=parent:CreateFontString(nil,"OVERLAY",object)
    fs:SetText(text or "")
    local function paint()
        if IsNative() then
            fs:SetFontObject(object)
        else
            fs:SetFontObject(object)
            if size then
                local font=fs:GetFont()
                fs:SetFont(font,size,"")
            end
            local p=Pal()
            local c=type(color)=="string" and p[color] or color
            c=c or (object:find("GameFontNormal",1,true) and p.gold or p.textMain)
            fs:SetTextColor(c[1],c[2],c[3],c[4] or 1)
            fs:SetShadowOffset(0,0)
        end
    end
    fs.SetTone=function(_,tone) color=tone;paint() end
    UI.OnTheme(fs,paint)
    return fs
end

local function BoxVisible(frame,visible)
    local box=frame._kuiBox
    if not box then return end
    for _,t in pairs(box) do if visible then t:Show() else t:Hide() end end
end

-- Native surfaces use the unmodified Blizzard textures.
local function NativeSurface(frame,dialog)
    frame:SetBackdrop({
        bgFile=dialog and "Interface\\DialogFrame\\UI-DialogBox-Background" or "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile=dialog and "Interface\\DialogFrame\\UI-DialogBox-Border" or "Interface\\Tooltips\\UI-Tooltip-Border",
        tile=true,tileSize=dialog and 32 or 16,edgeSize=dialog and 32 or 12,
        insets=dialog and {left=11,right=12,top=12,bottom=11} or {left=3,right=3,top=3,bottom=3}
    })
    frame:SetBackdropColor(1,1,1,1)
    frame:SetBackdropBorderColor(1,1,1,1)
end
local function Surface(frame,r,fill,border)
    if IsNative() then
        BoxVisible(frame,false)
        NativeSurface(frame,false)
    else
        frame:SetBackdrop(nil)
        DrawRoundedBox(frame,r,fill,border)
        BoxVisible(frame,true)
        if not border then
            local b=frame._kuiBox
            for _,k in ipairs({"csTL","csTR","csBL","csBR","eTop","eBot","eL","eR"}) do b[k]:Hide() end
        end
    end
end
function UI.DividerPaint(line)
    if IsNative() then
        line:SetTexture("Interface\\FriendsFrame\\UI-FriendsFrame-OnlineDivider")
        line:SetVertexColor(1,1,1,1)
    else
        SetSolid(line,Pal().bdSubtle)
    end
end
UI.NativeSurface=NativeSurface

UI.SetSolid = SetSolid
UI.DrawRoundedBox = DrawRoundedBox
UI.SetBoxBorder = SetBoxBorder
UI.SetBoxFill = SetBoxFill
UI.DrawVPill = DrawVPill
UI.MakeLabel = MakeLabel
UI.Label = MakeLabel
UI.BoxVisible = BoxVisible
UI.Surface = Surface

end

do
local UI=KikitaUI

local function tint(texture,c)
    texture:SetVertexColor(c[1],c[2],c[3],c[4] or 1)
end

-- The stock control owns all its textures, fonts and pressed/disabled states.
-- Its sibling renderer is shown only for Kikita themes.
local function panelButton(parent,opts,segment)
    local h=opts.height or UI.CtrlH(opts.size)
    local button=UI.Frame("Button",nil,parent)
    button:SetSize(opts.width or (opts.iconOnly and h or 120),h)
    local stock=UI.Frame("Button",nil,button,"UIPanelButtonTemplate")
    button._kuiNative=stock
    local inset=(segment or opts.iconOnly) and 0 or 3
    local minHeight=segment and 20 or 22
    local stockHeight=math.max(minHeight,h-inset*2)
    stock:SetPoint("CENTER",button,"CENTER",0,0)
    stock:SetWidth(button:GetWidth());stock:SetHeight(stockHeight)
    -- The wrapper owns mouse input so dragging and consumer hooks work in both skins.
    stock:EnableMouse(false)

    local label,icon
    label=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    local font=label:GetFont()
    label:SetFont(font,opts.size=="sm" and 11 or 12,"")
    label:SetJustifyH("CENTER");label:SetJustifyV("MIDDLE")
    label:SetHeight(16)
    if opts.iconTex then
        icon=button:CreateTexture(nil,"ARTWORK")
        icon:SetTexture(opts.iconTex)
    end
    local stockIcon
    if opts.iconTex then
        stockIcon=stock:CreateTexture(nil,"ARTWORK")
        stockIcon:SetTexture(opts.iconTex)
    end
    local text=opts.label or ""
    local hover,down,active=false,false,false
    local function layout()
        local width=button:GetWidth() or 120
        stockHeight=math.max(minHeight,(button:GetHeight() or h)-inset*2)
        stock:SetSize(width,stockHeight)
        if stockIcon then
            local n=opts.iconOnly and math.max(12,math.floor(stockHeight*.52)) or 13
            stockIcon:SetSize(n,n);stockIcon:ClearAllPoints()
            local fs=stock:GetFontString()
            if opts.iconOnly or text=="" then
                stockIcon:SetPoint("CENTER",stock,"CENTER",0,0)
            else
                local tw=math.min(fs:GetStringWidth() or 0,math.max(1,width-n-20))
                fs:ClearAllPoints();fs:SetPoint("CENTER",stock,"CENTER",(n+6)/2,0)
                fs:SetWidth(tw)
                stockIcon:SetPoint("RIGHT",fs,"LEFT",-6,0)
            end
        elseif stock:GetFontString() then
            stock:GetFontString():SetWidth(math.max(1,width-12))
        end
        if label then
            label:ClearAllPoints()
            if icon and (opts.iconOnly or text=="") then
                label:Hide();icon:SetSize(14,14);icon:ClearAllPoints();icon:SetPoint("CENTER",button,"CENTER",0,0)
            elseif icon then
                local tw=math.min(label:GetStringWidth() or 0,math.max(1,width-34))
                label:SetWidth(tw);label:SetPoint("CENTER",button,"CENTER",10,0)
                icon:SetSize(13,13);icon:ClearAllPoints();icon:SetPoint("RIGHT",label,"LEFT",-6,0)
            else
                label:SetWidth(math.max(1,width-14));label:SetPoint("CENTER",button,"CENTER",0,0)
            end
        end
    end
    button.SetText=function(_,s)
        text=s or ""
        stock:SetText((opts.iconOnly and opts.iconTex) and "" or text)
        if label then label:SetText(text) end
        layout()
    end
    button.GetText=function() return text end
    local function paint()
        if UI.IsNative() then
            UI.BoxVisible(button,false)
            if label then label:Hide() end
            if icon then icon:Hide() end
            stock:Show()
            if button:IsEnabled() then stock:Enable() else stock:Disable() end
            if button:IsEnabled() then
                stock:SetButtonState(down and "PUSHED" or "NORMAL")
                if active or hover then stock:LockHighlight() else stock:UnlockHighlight() end
            end
            button:SetAlpha(1)
            return
        end
        stock:Hide()
        local p=UI.Pal()
        local fill,bd,fg=p.bgElevated,p.bdStrong,p.textMain
        if segment then
            fill,bd,fg=active and p.accentSoft or {0,0,0,0},active and p.accentBd or nil,active and p.textMain or p.textMuted
            if hover and not active then fill,fg=p.bgElevated,p.textMain end
            if down and not active then fill=p.accentSoft end
        else
            if opts.variant=="primary" then fill,bd,fg=p.accent,p.accent,{1,1,1}
            elseif opts.variant=="danger" then fill,bd=p.dangerSoft,p.danger
            elseif opts.variant=="ghost" then fill,bd,fg={0,0,0,0},nil,p.accentBd end
            if hover then
                if opts.variant=="ghost" then fill=p.bgElevated
                elseif opts.variant=="danger" then fill,bd=p.danger,p.danger
                elseif opts.variant=="primary" then bd={0.65,0.80,1,1}
                else fill,bd=p.bgPanel,p.accentBd end
            end
            if down then
                if opts.variant=="danger" then fill=p.danger
                elseif opts.variant~="primary" and opts.variant~="ghost" then fill=p.bgInput end
            end
        end
        UI.DrawRoundedBox(button,segment and 5 or 7,fill,bd,segment and 1 or nil)
        UI.BoxVisible(button,true)
        if not bd then
            local b=button._kuiBox
            for _,k in ipairs({"csTL","csTR","csBL","csBR","eTop","eBot","eL","eR"}) do b[k]:Hide() end
        end
        if label then
            label:SetTextColor(fg[1],fg[2],fg[3],fg[4] or 1)
            label:SetShadowOffset(0,0);label:Show()
            if icon and (opts.iconOnly or text=="") then label:Hide() end
            if icon then tint(icon,fg);icon:Show() end
            label:ClearAllPoints()
            if icon and not opts.iconOnly and text~="" then
                label:SetPoint("CENTER",button,"CENTER",9.5,segment and down and -1 or 0)
            else label:SetPoint("CENTER",button,"CENTER",0,segment and down and -1 or 0) end
        end
        button:SetAlpha(not button:IsEnabled() and 0.45 or down and (segment and 0.78 or 0.76) or hover and ((segment and active) and 0.92 or opts.variant=="primary" and 0.94 or 1) or 1)
    end
    button._kuiSelect=function(v) active=v and true or false;paint() end
    button.SetSelected=function(_,v) active=v and true or false;paint() end
    button:HookScript("OnSizeChanged",layout)
    button:HookScript("OnEnter",function() hover=true;paint() end)
    button:HookScript("OnLeave",function() hover=false;down=false;paint() end)
    button:HookScript("OnMouseDown",function() down=true;paint() end)
    button:HookScript("OnMouseUp",function() down=false;paint() end)
    button:HookScript("OnEnable",paint);button:HookScript("OnDisable",paint)
    button:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if opts.onClick then opts.onClick(self,mouse) end
    end)
    button:SetText(text)
    if opts.disabled then button:Disable() end
    UI.OnTheme(button,paint)
    if opts.badge then UI.WithBadge(button,opts.badge,opts.badgeVariant) end
    return button
end

function UI.Button(parent,opts) return panelButton(parent,opts or {},false) end

function UI.CloseButton(parent,onClick)
    local button=UI.Frame("Button",nil,parent)
    button:SetSize(34,34)
    local stock=UI.Frame("Button",nil,button,"UIPanelCloseButton")
    button._kuiNative=stock
    stock:SetSize(32,32);stock:SetPoint("CENTER",button,"CENTER",0,0)
    stock:EnableMouse(false)
    local icon=button:CreateTexture(nil,"ARTWORK")
    icon:SetSize(12,12)
    icon:SetPoint("CENTER",button,"CENTER",0,0)
    local hover,down=false,false
    local function paint()
        if UI.IsNative() then
            UI.BoxVisible(button,false);if icon then icon:Hide() end
            stock:Show()
            stock:SetButtonState(down and "PUSHED" or "NORMAL")
            if hover then stock:LockHighlight() else stock:UnlockHighlight() end
        else
            stock:Hide()
            local p=UI.Pal()
            UI.DrawRoundedBox(button,7,down and p.bgInput or hover and p.bgPanel or p.bgElevated,hover and p.accentBd or p.bdStrong)
            UI.BoxVisible(button,true)
            if icon then icon:SetTexture(UI.MEDIA.."close_x");tint(icon,p.textMain);icon:Show();icon:ClearAllPoints()
                icon:SetPoint("CENTER",button,"CENTER",0,down and -1 or 0) end
        end
    end
    button:HookScript("OnEnter",function() hover=true;paint() end)
    button:HookScript("OnLeave",function() hover=false;down=false;paint() end)
    button:HookScript("OnMouseDown",function() down=true;paint() end)
    button:HookScript("OnMouseUp",function() down=false;paint() end)
    button:SetScript("OnClick",onClick)
    UI.OnTheme(button,paint)
    return button
end

function UI.Segmented(parent,options,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH()
    width=width or 360
    frame:SetSize(width,h)
    local selected=value
    local buttons={}
    local gap,pad=3,3
    local w=math.floor((width-pad*2-gap*math.max(0,#options-1))/math.max(1,#options))
    local function paint()
        if UI.IsNative() then UI.BoxVisible(frame,false)
        else
            local p=UI.Pal()
            UI.DrawRoundedBox(frame,7,p.bgInput,p.bdSubtle);UI.BoxVisible(frame,true)
        end
        for i,b in ipairs(buttons) do b._kuiSelect(options[i][1]==selected) end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=panelButton(frame,{label=item[2],width=w,height=h-pad*2,onClick=function()
            if selected~=key then selected=key;paint();if onChange then onChange(key) end end
        end},true)
        b:SetPoint("LEFT",frame,"LEFT",pad+(i-1)*(w+gap),0)
        buttons[i]=b
    end
    frame.SetValue=function(_,v) selected=v;paint() end
    frame.GetValue=function() return selected end
    UI.OnTheme(frame,paint)
    return frame
end

function UI.Pill(parent,text,variant)
    local f=UI.Frame("Frame",nil,parent)
    local label=UI.Label(f,text,11,nil,"GameFontHighlightSmall")
    label:SetPoint("CENTER")
    f:SetSize(math.max(58,(label:GetStringWidth() or 0)+18),22)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        UI.Surface(f,9,p[(variant or "accent").."Soft"] or p.accentSoft,
            p[(variant or "accent").."Bd"] or p[variant or "accent"] or p.bdSubtle)
    end)
    return f
end

function UI.Alert(parent,width,text,variant)
    local f=UI.Frame("Frame",nil,parent)
    f:SetSize(width,28)
    local label=UI.Label(f,text,11,nil,"GameFontHighlightSmall")
    label:SetPoint("LEFT",10,0)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        local v=variant or "warn"
        UI.Surface(f,6,p[v.."Soft"] or p.warnSoft,p[v] or p.warn)
    end)
    return f
end

function UI.WithBadge(target,count,variant)
    local f=UI.Frame("Frame",nil,target)
    f:SetSize(18,18);f:SetPoint("TOPRIGHT",target,"TOPRIGHT",6,6)
    f:SetFrameLevel(target:GetFrameLevel()+5)
    local bg=f:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    local label=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER")
    UI.OnTheme(f,function()
        if UI.IsNative() then bg:Hide();label:SetFontObject("GameFontHighlightSmall")
        else
            local p=UI.Pal()
            bg:SetTexture(UI.MEDIA.."circle");tint(bg,p[variant or "accent"] or p.accent);bg:Show()
            label:SetTextColor(1,1,1,1)
        end
    end)
    f.SetCount=function(self,n)
        label:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    f:SetCount(count)
    return f
end

UI.UI_Button=UI.Button;UI.UI_CloseButton=UI.CloseButton
UI.UI_Segmented=UI.Segmented;UI.UI_Pill=UI.Pill
UI.UI_Alert=UI.Alert;UI.UI_WithBadge=UI.WithBadge

end

do
local UI=KikitaUI

-- The scroll child stays attached to the same ScrollFrame for every theme.
-- UIPanelScrollFrameTemplate supplies the native arrows, track and thumb.
function UI.Scroll(parent,width,height,trackWidth)
    trackWidth=trackWidth or 8
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width or 200,height or 100)
    local sf=UI.Frame("ScrollFrame",UI.NextName("Scroll"),frame,"UIPanelScrollFrameTemplate")
    local native=_G[sf:GetName().."ScrollBar"]
    local up=_G[sf:GetName().."ScrollBarScrollUpButton"]
    local dn=_G[sf:GetName().."ScrollBarScrollDownButton"]
    local track=UI.Frame("Frame",nil,frame)
    track:SetWidth(trackWidth);track:SetPoint("TOPRIGHT",0,-2);track:SetPoint("BOTTOMRIGHT",0,2)
    local thumb=UI.Frame("Button",nil,track)
    thumb:SetWidth(trackWidth);thumb:SetHeight(24)
    local syncing,mode=false,nil
    local function sync()
        if syncing then return end
        syncing=true
        local max=sf:GetVerticalScrollRange() or 0
        local cur=math.max(0,math.min(max,sf:GetVerticalScroll() or 0))
        local nativeMode=UI.IsNative()
        local overflow=max>1
        local nextMode=not overflow and "none" or nativeMode and "native" or "custom"
        if mode~=nextMode then
            mode=nextMode
            sf:ClearAllPoints();sf:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0)
            sf:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",nextMode=="native" and -24 or nextMode=="custom" and -(trackWidth+4) or 0,0)
        end
        sf:EnableMouseWheel(overflow)
        if cur~=(sf:GetVerticalScroll() or 0) then sf:SetVerticalScroll(cur) end
        if native then
            if nextMode=="native" then
                native:Show();native:SetMinMaxValues(0,max);native:SetValueStep(14)
                if native:GetValue()~=cur then native:SetValue(cur) end
                if up then if cur<=0.5 then up:Disable() else up:Enable() end end
                if dn then if cur>=max-0.5 then dn:Disable() else dn:Enable() end end
            else native:Hide() end
        end
        if nextMode=="custom" then
            track:Show()
            local h=track:GetHeight() or 0
            local view=sf:GetHeight() or 0
            local th=math.max(20,math.min(h,h*view/math.max(1,view+max)))
            thumb:SetHeight(th);thumb:ClearAllPoints()
            thumb:SetPoint("TOP",track,"TOP",0,-(h-th)*math.max(0,math.min(1,cur/max)))
        else track:Hide() end
        syncing=false
    end
    if native then
        native:SetScript("OnValueChanged",function(_,v)
            if not syncing then sf:SetVerticalScroll(v or 0) end
        end)
    end
    local function paint()
        if not UI.IsNative() then
            local p=UI.Pal()
            UI.DrawVPill(track,p.bdSubtle,"BACKGROUND")
            UI.DrawVPill(thumb,p.bdStrong,"ARTWORK")
        end
        sync()
    end
    frame.scroll=sf;frame.track=track;frame._kuiNative=native
    frame.SetContent=function(_,child)
        sf:SetScrollChild(child);sf:UpdateScrollChildRect();sync()
    end
    frame.SyncScroll=sync
    sf:SetScript("OnScrollRangeChanged",sync)
    sf:SetScript("OnVerticalScroll",sync)
    sf:SetScript("OnMouseWheel",function(_,delta)
        sf:SetVerticalScroll(math.max(0,math.min(sf:GetVerticalScrollRange() or 0,(sf:GetVerticalScroll() or 0)-delta*28)))
        sync()
    end)
    track:EnableMouse(true)
    track:SetScript("OnMouseDown",function()
        local top=track:GetTop()
        local h=track:GetHeight()-thumb:GetHeight()
        if not top or h<=0 then return end
        local _,y=GetCursorPosition();y=y/track:GetEffectiveScale()
        sf:SetVerticalScroll(math.max(0,math.min(1,(top-y-thumb:GetHeight()/2)/h))*(sf:GetVerticalScrollRange() or 0))
    end)
    thumb:SetScript("OnMouseDown",function(self)
        local _,y=GetCursorPosition()
        local start=y/track:GetEffectiveScale()
        local scroll=sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate",function()
            local h=track:GetHeight()-thumb:GetHeight()
            if h<=0 then return end
            local _,now=GetCursorPosition()
            local value=scroll+(start-now/track:GetEffectiveScale())/h*(sf:GetVerticalScrollRange() or 0)
            sf:SetVerticalScroll(math.max(0,math.min(sf:GetVerticalScrollRange() or 0,value)))
        end)
    end)
    thumb:SetScript("OnMouseUp",function(self) self:SetScript("OnUpdate",nil) end)
    thumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    UI.OnTheme(frame,paint)
    return frame
end

function UI.Input(parent,width,text,onChange,numeric,size)
    local box=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH(size)
    box:SetSize(width,h)
    local name=UI.NextName("Edit")
    local eb=UI.Frame("EditBox",name,box,"InputBoxTemplate")
    local pieces={_G[name.."Left"],_G[name.."Middle"],_G[name.."Right"]}
    local font,fs,flags=eb:GetFont()
    local r,g,b,a=eb:GetTextColor()
    local sx,sy=eb:GetShadowOffset()
    eb:SetAutoFocus(false)
    if numeric then eb:SetNumeric(true);eb:SetJustifyH("CENTER") end
    eb:SetText(text or "")
    local function paint()
        local native=UI.IsNative()
        for _,t in pairs(pieces) do if native then t:Show() else t:Hide() end end
        eb:ClearAllPoints()
        if native then
            box:SetBackdrop(nil);UI.BoxVisible(box,false)
            eb:SetSize(width,math.max(20,h-8));eb:SetPoint("CENTER",box,"CENTER",0,0)
            eb:SetTextInsets(6,6,0,0)
            eb:SetFont(font,fs,flags or "");eb:SetTextColor(r or 1,g or 1,b or 1,a or 1)
            eb:SetShadowOffset(sx or 0,sy or 0)
        else
            local p=UI.Pal()
            UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
            eb:SetPoint("TOPLEFT",box,"TOPLEFT",9,-4);eb:SetPoint("BOTTOMRIGHT",box,"BOTTOMRIGHT",-9,4)
            eb:SetTextInsets(0,0,0,0);eb:SetFontObject("GameFontHighlightSmall")
            eb:SetTextColor(p.textMain[1],p.textMain[2],p.textMain[3],1);eb:SetShadowOffset(0,0)
        end
    end
    UI.OnTheme(box,paint)
    eb:SetScript("OnEditFocusGained",function(self) UI.State.activeEditBox=self;paint() end)
    eb:SetScript("OnEditFocusLost",function(self) if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end;paint() end)
    eb:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    eb:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    eb:SetScript("OnTextChanged",function(self,user) if user and onChange then onChange(self:GetText()) end end)
    box.editBox=eb
    for _,method in ipairs({"SetText","GetText","SetFocus","ClearFocus","SetMaxLetters","SetNumeric","HighlightText"}) do
        local name=method
        box[name]=function(_,...) return eb[name](eb,...) end
    end
    box:HookScript("OnHide",function() eb:ClearFocus() end)
    return box
end

function UI.TextArea(parent,width,minHeight,maxHeight,text,onChange)
    local box=UI.Frame("Frame",nil,parent)
    box:SetSize(width,minHeight)
    local scroll=UI.Scroll(box,width-16,minHeight-16,6)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT",8,-8);scroll:SetPoint("BOTTOMRIGHT",-8,8)
    local eb=UI.Frame("EditBox",nil,scroll.scroll)
    eb:SetMultiLine(true);eb:SetAutoFocus(false)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetWidth(width-22);eb:SetText(text or "");eb:SetMaxLetters(65536)
    local function resize()
        local raw=eb:GetText() or ""
        local lines=1
        for _ in raw:gmatch("\n") do lines=lines+1 end
        box:SetHeight(math.max(minHeight,math.min(maxHeight,lines*15+18)))
        eb:SetWidth(width-22)
        scroll.scroll:UpdateScrollChildRect();scroll:SyncScroll()
        if (scroll.scroll:GetVerticalScrollRange() or 0)>1 then
            eb:SetWidth(width-(UI.IsNative() and 46 or 33));scroll.scroll:UpdateScrollChildRect()
        end
    end
    local function paint()
        local p=UI.Pal()
        UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
        if UI.IsNative() then
            eb:SetFontObject("GameFontHighlightSmall")
        else
            eb:SetFontObject("GameFontHighlightSmall")
            eb:SetTextColor(p.textMain[1],p.textMain[2],p.textMain[3],1);eb:SetShadowOffset(0,0)
        end
    end
    local ready=false
    UI.OnTheme(box,function() paint();if ready then resize() end end)
    eb:SetScript("OnEditFocusGained",function(self) UI.State.activeEditBox=self;paint() end)
    eb:SetScript("OnEditFocusLost",function(self) if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end;paint() end)
    eb:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    eb:SetScript("OnTextChanged",function(self,user) if user and onChange then onChange(self:GetText()) end;resize() end)
    eb:SetScript("OnCursorChanged",function(_,_,y,_,h)
        if not y or not h then return end
        local sf=scroll.scroll
        local cur=sf:GetVerticalScroll() or 0
        if -y<cur then sf:SetVerticalScroll(math.max(0,-y))
        elseif -y+h>cur+(sf:GetHeight() or 0) then sf:SetVerticalScroll(-y+h-(sf:GetHeight() or 0)) end
    end)
    box.editBox=eb;box.scroll=scroll
    box:EnableMouse(true);box:SetScript("OnMouseDown",function() eb:SetFocus() end)
    box:HookScript("OnHide",function() eb:ClearFocus() end)
    scroll:SetContent(eb);ready=true;resize()
    return box
end
UI.UI_Input=UI.Input;UI.UI_TextArea=UI.TextArea

end

do
local UI=KikitaUI

function UI.Check(parent,label,checked,onChange,radio)
    local row=UI.Frame("Frame",nil,parent)
    row:SetSize(300,24)
    local native=UI.Frame("CheckButton",UI.NextName("Check"),row,radio and "UIRadioButtonTemplate" or "UICheckButtonTemplate")
    native._kuiStock=true
    native:SetSize(24,24);native:SetPoint("LEFT",row,"LEFT",0,0)
    local btn=UI.Frame("Button",nil,row)
    btn:SetSize(18,18);btn:SetPoint("LEFT",row,"LEFT",2,0)
    local icon=btn:CreateTexture(nil,"OVERLAY")
    icon:SetSize(radio and 8 or 16,radio and 8 or 16)
    icon:SetPoint("CENTER",btn,"CENTER",0,0)
    local text=UI.Label(row,label,12,nil,"GameFontHighlightSmall")
    text:SetPoint("LEFT",row,"LEFT",28,0)
    local value=checked and true or false
    local hover,down=false,false
    local function paint()
        text:ClearAllPoints();text:SetPoint("LEFT",row,"LEFT",UI.IsNative() and 30 or 28,0)
        native:SetChecked(value)
        local hit=math.max(120,(text:GetStringWidth() or 0)+16)
        native:SetHitRectInsets(0,-hit,0,0)
        btn:SetHitRectInsets(0,-hit,-3,-3)
        if UI.IsNative() then
            native:Show();btn:Hide()
            return
        end
        native:Hide();btn:Show()
        local p=UI.Pal()
        local fill=value and p.accent or hover and p.bgElevated or p.bgInput
        UI.DrawRoundedBox(btn,5,fill,value and p.accent or hover and p.accentBd or p.bdStrong)
        UI.BoxVisible(btn,true)
        if icon then
            icon:SetTexture(radio and UI.MEDIA.."circle" or "Interface\\Buttons\\UI-CheckBox-Check")
            if not radio then icon:SetDesaturated(true) end
            icon:SetVertexColor(1,1,1,1)
            if value then icon:Show() else icon:Hide() end
        end
        btn:SetAlpha(down and 0.76 or hover and value and 0.90 or 1)
    end
    local function change(v)
        UI.CloseAllMenus()
        if radio then v=true end
        if value~=v then value=v;paint();if onChange then onChange(value) end end
    end
    native:SetScript("OnClick",function(self)
        if radio and value then self:SetChecked(true);return end
        change(self:GetChecked() and true or false)
    end)
    btn:SetScript("OnClick",function() change(not value) end)
    btn:HookScript("OnEnter",function() hover=true;paint() end)
    btn:HookScript("OnLeave",function() hover=false;down=false;paint() end)
    btn:HookScript("OnMouseDown",function() down=true;paint() end)
    btn:HookScript("OnMouseUp",function() down=false;paint() end)
    row.SetChecked=function(_,v) value=v and true or false;paint() end
    row.GetChecked=function() return value end
    UI.OnTheme(row,paint)
    return row
end
function UI.Radio(parent,label,checked,onChange) return UI.Check(parent,label,checked,onChange,true) end

local function slider(parent,width,label,minV,maxV,step,lo,hi,onChange)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,46)
    local title=UI.Label(frame,label,12,"textMain","GameFontNormalSmall")
    title:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0)
    local value=UI.Label(frame,"",12,"textMain","GameFontHighlightSmall")
    value:SetPoint("TOPRIGHT",frame,"TOPRIGHT",0,0)
    local bar=UI.Frame("Frame",nil,frame)
    bar:SetSize(width,24);bar:SetPoint("BOTTOMLEFT",frame,"BOTTOMLEFT",0,0)
    local track=bar:CreateTexture(nil,"BACKGROUND")
    local fill=bar:CreateTexture(nil,"BORDER")
    local nativeBar=UI.Frame("Frame",nil,bar)
    nativeBar:SetAllPoints(bar)
    local nativeSlider
    if hi==nil then
        local name=UI.NextName("Slider")
        nativeSlider=UI.Frame("Slider",name,bar,"OptionsSliderTemplate")
        nativeSlider:SetSize(width,24);nativeSlider:SetPoint("CENTER",bar,"CENTER",0,0)
        nativeSlider:SetMinMaxValues(minV,maxV);nativeSlider:SetValueStep(step)
        for _,suffix in ipairs({"Low","High","Text"}) do
            local region=_G[name..suffix]
            if region then region:Hide() end
        end
        nativeSlider:Hide()
    end
    local stockBackdrop={
        bgFile="Interface\\Buttons\\UI-SliderBar-Background",
        edgeFile="Interface\\Buttons\\UI-SliderBar-Border",
        tile=true,tileSize=8,edgeSize=8,insets={left=3,right=3,top=7,bottom=7}
    }
    local function thumb()
        local b=UI.Frame("Button",nil,bar)
        local stock=b:CreateTexture(nil,"OVERLAY")
        stock:SetAllPoints(b);stock:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        local custom=b:CreateTexture(nil,"ARTWORK")
        custom:SetAllPoints(b)
        b.stock=stock;b.custom=custom
        return b
    end
    local lower=thumb()
    local upper=hi and thumb() or nil
    local function clamp(v)
        v=tonumber(v) or minV
        return math.max(minV,math.min(maxV,math.floor((v-minV)/step+0.5)*step+minV))
    end
    lo=clamp(lo);if hi then hi=math.max(lo,clamp(hi)) end
    local function thumbSize() return UI.IsNative() and 24 or 16 end
    local function x(v)
        local n=thumbSize()
        return (v-minV)/math.max(1,maxV-minV)*math.max(0,width-n)
    end
    local settingNative=false
    local function sync()
        local n=thumbSize()
        local function place(b,v)
            b:SetSize(n,n);b:ClearAllPoints();b:SetPoint("LEFT",bar,"LEFT",x(v),0)
        end
        place(lower,lo);if upper then place(upper,hi) end
        local a=upper and x(lo)+n/2 or 4
        local b=upper and x(hi)+n/2 or x(lo)+n/2
        fill:ClearAllPoints();fill:SetPoint("LEFT",bar,"LEFT",a,0);fill:SetWidth(math.max(1,b-a))
        value:SetText(upper and (tostring(lo).."-"..tostring(hi)) or tostring(lo))
        if nativeSlider then
            settingNative=true;nativeSlider:SetValue(lo);settingNative=false
        end
    end
    local function paint()
        if UI.IsNative() then
            if nativeSlider then nativeSlider:Show();nativeBar:Hide()
            else nativeBar:SetBackdrop(stockBackdrop);nativeBar:Show() end
            if track then track:Hide() end
            fill:Hide()
        else
            local p=UI.Pal()
            nativeBar:Hide();if nativeSlider then nativeSlider:Hide() end
            track:Show();track:SetHeight(5)
            track:ClearAllPoints();track:SetPoint("LEFT",bar,"LEFT",0,0);track:SetPoint("RIGHT",bar,"RIGHT",0,0)
            UI.SetSolid(track,p.bdSubtle)
            fill:Show();fill:SetHeight(5);UI.SetSolid(fill,p.accent)
        end
        for _,b in ipairs(upper and {lower,upper} or {lower}) do
            if UI.IsNative() and nativeSlider then
                b:Hide()
            elseif UI.IsNative() then
                b:Show()
                b.stock:Show();if b.custom then b.custom:Hide() end
            else
                b:Show()
                b.stock:Hide();b.custom:SetTexture(UI.MEDIA.."circle");b.custom:Show()
                local p=UI.Pal().accent;b.custom:SetVertexColor(p[1],p[2],p[3],1)
            end
        end
        sync()
    end
    if nativeSlider then
        nativeSlider:SetScript("OnValueChanged",function(_,v)
            if settingNative or not UI.IsNative() then return end
            local nextValue=clamp(v)
            if lo~=nextValue then lo=nextValue;sync();if onChange then onChange(lo) end end
        end)
        frame._kuiNative=nativeSlider
    end
    local dragging,dragWhich=false,nil
    local function update(which)
        local left=bar:GetLeft()
        if not left then return end
        local n=thumbSize()
        local cx=GetCursorPosition()/bar:GetEffectiveScale()
        local pct=math.max(0,math.min(1,(cx-left-n/2)/math.max(1,width-n)))
        local v=clamp(minV+pct*(maxV-minV))
        local a,b=lo,hi
        if dragging then
            which=dragWhich
            if not which and upper then
                which=v<lo and lower or v>hi and upper or nil
                dragWhich=which
            end
            if not which then return end
        end
        if which==upper and upper then hi=math.max(lo,v)
        else lo=upper and math.min(v,hi) or v end
        if lo~=a or hi~=b then
            sync()
            if onChange then if upper then onChange(lo,hi) else onChange(lo) end end
        end
    end
    for _,b in ipairs(upper and {lower,upper} or {lower}) do
        b:SetScript("OnMouseDown",function(self)
            dragging=true;dragWhich=self
            if upper and lo==hi then dragWhich=nil end
            update(self);self:SetScript("OnUpdate",function() update(self) end)
        end)
        b:SetScript("OnMouseUp",function(self) dragging=false;dragWhich=nil;self:SetScript("OnUpdate",nil) end)
        b:HookScript("OnHide",function(self) dragging=false;dragWhich=nil;self:SetScript("OnUpdate",nil) end)
    end
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown",function()
        local left=bar:GetLeft()
        if not left then return end
        local cx=GetCursorPosition()/bar:GetEffectiveScale()-left-thumbSize()/2
        update(upper and (math.abs(cx-x(lo))<math.abs(cx-x(hi)) and lower or upper) or lower)
    end)
    if upper then
        frame.SetValues=function(_,a,b) lo=clamp(a);hi=math.max(lo,clamp(b));sync() end
        frame.GetValues=function() return lo,hi end
    else
        frame.SetValue=function(_,v) lo=clamp(v);sync() end
        frame.GetValue=function() return lo end
    end
    UI.OnTheme(frame,paint)
    return frame
end
function UI.Slider(parent,width,label,minV,maxV,step,value,onChange)
    return slider(parent,width,label,minV,maxV,step,value,nil,onChange)
end
function UI.RangeSlider(parent,width,label,minV,maxV,lo,hi,onChange)
    return slider(parent,width,label,minV,maxV,1,lo,hi,onChange)
end
UI.UI_Check=UI.Check;UI.UI_Slider=UI.Slider;UI.UI_RangeSlider=UI.RangeSlider

end

do
local UI=KikitaUI
UI.State.activePopover=nil
function UI.CloseAllMenus()
    local menu=UI.State.activePopover
    UI.State.activePopover=nil
    if menu then menu:Hide() end
    if CloseDropDownMenus then CloseDropDownMenus() end
end
function UI.ClearAllFocus()
    local eb=UI.State.activeEditBox
    UI.State.activeEditBox=nil
    if eb then eb:ClearFocus() end
end

function UI.Dropdown(parent,width,value,onSelect,items)
    local data=items or {}
    local selected=value
    local trigger=UI.Frame("Button",nil,parent)
    trigger:SetSize(width,UI.CtrlH())
    local native=UI.Frame("Frame",UI.NextName("Dropdown"),trigger,"UIDropDownMenuTemplate")
    trigger._kuiNative=native
    UIDropDownMenu_SetWidth(native,math.max(20,width-32))
    native:SetPoint("CENTER",trigger,"CENTER",0,0)
    local label=UI.Label(trigger,"",12,nil,"GameFontHighlightSmall")
    label:SetPoint("LEFT",11,0);label:SetWidth(math.max(20,width-37));label:SetJustifyH("LEFT")
    local arrow=trigger:CreateTexture(nil,"OVERLAY")
    arrow:SetSize(12,12);arrow:SetPoint("RIGHT",-10,0)
    local hover=false
    local function paint()
        if UI.IsNative() then
            UI.BoxVisible(trigger,false);trigger:SetBackdrop(nil)
            label:Hide();arrow:Hide();native:Show()
            return
        end
        native:Hide();label:Show();arrow:Show()
        local p=UI.Pal()
        UI.Surface(trigger,7,p.bgInput,hover and p.accentBd or p.bdStrong)
        arrow:SetTexture(UI.MEDIA.."chevron_down")
        arrow:SetVertexColor(p.textMuted[1],p.textMuted[2],p.textMuted[3],1)
    end
    local function find(nodes,key)
        for _,item in ipairs(nodes) do
            if item.children then
                local result=find(item.children,key)
                if result then return result end
            elseif item.value==key then return item.label end
        end
    end
    local function sync()
        local text=find(data,selected) or tostring(selected or T("ui.choose"))
        label:SetText(text);UIDropDownMenu_SetText(native,text)
    end
    local function choose(key)
        selected=key;sync();UI.CloseAllMenus()
        if onSelect then onSelect(key) end
    end
    UIDropDownMenu_Initialize(native,function(_,level,menuList)
        for _,item in ipairs((level or 1)==1 and data or menuList or {}) do
            local info=UIDropDownMenu_CreateInfo()
            info.text=item.label
            if item.children then
                info.hasArrow=true;info.notCheckable=true;info.menuList=item.children
            else
                info.checked=item.value==selected
                local key=item.value
                info.func=function() choose(key) end
            end
            UIDropDownMenu_AddButton(info,level)
        end
    end)
    local root=UI.Frame("Frame",nil,UIParent)
    root:SetFrameStrata("FULLSCREEN_DIALOG");root:SetClampedToScreen(true);root:Hide()
    local sub=UI.Frame("Frame",nil,UIParent)
    sub:SetFrameStrata("FULLSCREEN_DIALOG");sub:SetFrameLevel(root:GetFrameLevel()+5)
    sub:SetClampedToScreen(true);sub:Hide()
    local function setup(popup)
        local scroll=UI.Scroll(popup,200,100)
        scroll:ClearAllPoints();scroll:SetPoint("TOPLEFT",4,-4);scroll:SetPoint("BOTTOMRIGHT",-4,4)
        local content=UI.Frame("Frame",nil,scroll.scroll)
        scroll:SetContent(content)
        popup.scroll=scroll;popup.content=content;popup.rows={}
        UI.OnTheme(popup,function()
            if UI.IsNative() then UI.BoxVisible(popup,false);popup:SetBackdrop(nil)
            else local p=UI.Pal();UI.Surface(popup,7,p.bgDialog,p.bdStrong) end
        end)
    end
    setup(root);setup(sub)
    local function render(popup,nodes,w)
        popup:SetSize(w,math.min(#nodes*26+8,math.max(60,UIParent:GetHeight()-24)))
        popup.content:SetSize(w-8,#nodes*26)
        popup.scroll.scroll:SetVerticalScroll(0)
        for _,r in ipairs(popup.rows) do r:Hide() end
        for i,item in ipairs(nodes) do
            local row=popup.rows[i]
            if not row then
                row=UI.Frame("Button",nil,popup.content)
                row.label=UI.Label(row,"",12,nil,"GameFontHighlightSmall")
                row.label:SetPoint("LEFT",10,0);row.label:SetJustifyH("LEFT")
                row.arrow=row:CreateTexture(nil,"OVERLAY")
                row.arrow:SetSize(11,11);row.arrow:SetPoint("RIGHT",-8,0)
                row:SetScript("OnEnter",function(self)
                    local p=UI.Pal();UI.Surface(self,5,p.accentSoft,nil)
                    if popup==root then
                        if self.item.children then
                            render(sub,self.item.children,210)
                            sub:ClearAllPoints()
                            local right=self:GetRight()
                            if right and right+sub:GetWidth()+4>(UIParent:GetWidth() or 0) then
                                sub:SetPoint("TOPRIGHT",self,"TOPLEFT",-4,0)
                            else sub:SetPoint("TOPLEFT",self,"TOPRIGHT",4,0) end
                            sub:Show()
                        else sub:Hide() end
                    end
                end)
                row:SetScript("OnLeave",function(self) UI.BoxVisible(self,false) end)
                row:SetScript("OnClick",function(self)
                    if not self.item.children then choose(self.item.value) end
                end)
                popup.rows[i]=row
            end
            row.item=item
            row:SetSize(w-8,24);row:ClearAllPoints();row:SetPoint("TOPLEFT",0,-(i-1)*26)
            row.label:SetWidth(w-42);row.label:SetText(item.label)
            local p=UI.Pal()
            local c=item.value==selected and p.gold or p.textMain
            row.label:SetTextColor(c[1],c[2],c[3],1)
            UI.BoxVisible(row,false)
            if item.children then
                row.arrow:SetTexture(UI.IsNative() and "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up" or UI.MEDIA.."arrow_right")
                row.arrow:Show()
            else row.arrow:Hide() end
            row:Show()
        end
        popup.scroll:SyncScroll()
    end
    root:SetScript("OnHide",function() sub:Hide();if UI.State.activePopover==root then UI.State.activePopover=nil end end)
    trigger:SetScript("OnEnter",function() hover=true;paint() end)
    trigger:SetScript("OnLeave",function() hover=false;paint() end)
    trigger:SetScript("OnClick",function(self)
        if UI.IsNative() then return end
        if root:IsShown() then UI.CloseAllMenus();return end
        UI.CloseAllMenus()
        render(root,data,math.max(20,math.min(width,UIParent:GetWidth()-24)))
        root:ClearAllPoints()
        local up=UIParent:GetHeight()-(self:GetTop() or 0)
        local down=self:GetBottom() or 0
        local flip=down<root:GetHeight()+5 and up>down
        local right=(self:GetLeft() or 0)+root:GetWidth()>(UIParent:GetWidth() or 0)
        if flip then
            if right then root:SetPoint("BOTTOMRIGHT",self,"TOPRIGHT",0,4)
            else root:SetPoint("BOTTOMLEFT",self,"TOPLEFT",0,4) end
        else
            if right then root:SetPoint("TOPRIGHT",self,"BOTTOMRIGHT",0,-4)
            else root:SetPoint("TOPLEFT",self,"BOTTOMLEFT",0,-4) end
        end
        root:Show();UI.State.activePopover=root
    end)
    trigger:HookScript("OnHide",function() if UI.State.activePopover==root then UI.CloseAllMenus() end end)
    trigger.SetValue=function(_,v) selected=v;sync() end
    trigger.GetValue=function() return selected end
    trigger.SetItems=function(_,nodes) data=nodes or {};sync();if root:IsShown() then UI.CloseAllMenus() end end
    UI.OnTheme(trigger,paint);sync()
    return trigger
end
UI.UI_Dropdown=UI.Dropdown

end

do
local UI=KikitaUI

-- Dialogs share one Escape entry so only the front window is dismissed.
local dialogs=UI._dialogs or {}
UI._dialogs=dialogs
local escape=UI._escape
local function updateEscape()
    if not escape then return end
    if #dialogs>0 then escape:Show()
    elseif escape:IsShown() then UI._internalHide=true;escape:Hide();UI._internalHide=false end
end
local function removeDialog(f)
    for i=#dialogs,1,-1 do if dialogs[i]==f then table.remove(dialogs,i) end end
end
local function setDialogLevel(dialog,level)
    local children={}
    local function collect(frame)
        children[#children+1]={frame,frame:GetFrameLevel()}
        for _,child in ipairs({frame:GetChildren()}) do collect(child) end
    end
    collect(dialog)
    local delta=level-children[1][2]
    for _,item in ipairs(children) do item[1]:SetFrameLevel(math.max(0,item[2]+delta)) end
end
function UI.FocusDialog(f)
    if not f or not f:IsShown() then return end
    if dialogs[#dialogs]==f then return end
    removeDialog(f);dialogs[#dialogs+1]=f
    for i,d in ipairs(dialogs) do setDialogLevel(d,20+(i-1)*40) end
    updateEscape()
end
local function ensureEscape()
    if escape then return end
    escape=UI.Frame("Frame","KikitaWoWEscapeFrame",UIParent)
    UI._escape=escape
    escape:Hide()
    escape:SetScript("OnHide",function()
        if UI._internalHide then return end
        if UI.State.activePopover then UI.CloseAllMenus()
        elseif UI.cancelCapture then UI.cancelCapture()
        elseif dialogs[#dialogs] then dialogs[#dialogs]:Hide() end
        updateEscape()
    end)
    table.insert(UISpecialFrames,"KikitaWoWEscapeFrame")
end
function UI.Dialog(name,title,width,height,subtitle)
    ensureEscape()
    local f=UI.Frame("Frame",name,UIParent)
    f._kuiDialog=true
    f:SetSize(width or 460,height or 500)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true);f:SetClampedToScreen(true);f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) UI.FocusDialog(self);self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    f:HookScript("OnMouseDown",function(self) UI.FocusDialog(self) end)
    f:HookScript("OnShow",function(self) UI.FocusDialog(self) end)
    f:HookScript("OnHide",function(self)
        removeDialog(self);UI.CloseAllMenus();updateEscape()
    end)
    local heading=UI.Label(f,title,16,nil,"GameFontNormalLarge")
    heading:SetPoint("TOPLEFT",16,-16)
    local sub=UI.Label(f,subtitle or "",12,"textMuted","GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT",16,-38)
    local line=f:CreateTexture(nil,"ARTWORK")
    line:SetHeight(1)
    local function layoutHeader()
        local y=sub:GetText() and sub:GetText()~="" and -59 or -49
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT",16,y);line:SetPoint("TOPRIGHT",-16,y)
    end
    f.SetSubtitle=function(_,s) sub:SetText(s or "");layoutHeader() end
    f.SetTitle=function(_,s) heading:SetText(s or "") end
    local close=UI.CloseButton(f,function() f:Hide() end)
    close:SetPoint("TOPRIGHT",-16,-14)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        if UI.IsNative() then
            UI.BoxVisible(f,false)
            UI.NativeSurface(f,true)
        else
            f:SetBackdrop(nil);UI.DrawRoundedBox(f,10,p.bgDialog,p.bdStrong);UI.BoxVisible(f,true)
        end
        UI.DividerPaint(line)
    end)
    layoutHeader()
    f:Hide()
    return f
end

function UI.CaptureDialog(f)
    if not f or not f:IsShown() then return nil end
    local x,y=f:GetCenter()
    local px,py=UIParent:GetCenter()
    if not x or not y or not px or not py then return nil end
    local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    local order=0
    for i,d in ipairs(dialogs) do if d==f then order=i;break end end
    return {x=x-px/scale,y=y-py/scale,order=order}
end
function UI.RestoreDialog(f,state)
    if not f or type(state)~="table" or type(state.x)~="number" or type(state.y)~="number" then return end
    f:ClearAllPoints();f:SetPoint("CENTER",UIParent,"CENTER",state.x,state.y)
end

-- The store belongs to the registering addon. View state is never exported.
local views=UI._views or {}
UI._views=views
if not UI._sessionEvents then
local events=UI.Frame("Frame")
UI._sessionEvents=events
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_LOGOUT")
events:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LOGOUT" and UI._reloading then return end
    local stores={}
    local pending={}
    for _,view in pairs(views) do
        local store=view.store()
        if type(store)=="table" then
            if stores[store]==nil then
                stores[store]=store.__kikitaView or false
                store.__kikitaView=nil
            end
            local saved=stores[store]
            if event=="PLAYER_ENTERING_WORLD" then
                if type(saved)=="table" and saved.version==1 and saved.states and saved.states[view.id] then
                    pending[#pending+1]={view=view,state=saved.states[view.id]}
                end
            end
        end
    end
    table.sort(pending,function(a,b) return (a.state.order or 0)<(b.state.order or 0) end)
    for _,item in ipairs(pending) do item.view.restore(item.state) end
end)
end
function UI.RegisterView(id,getStore,capture,restore)
    views[id]={id=id,store=getStore,capture=capture,restore=restore}
end
function UI.Reload()
    if InCombatLockdown() then return nil,T("ui.reloadCombat") end
    local stores={}
    for _,view in pairs(views) do
        local store=view.store()
        if type(store)=="table" then
            stores[store]=stores[store] or {}
            local state=view.capture()
            if state then stores[store][view.id]=state end
        end
    end
    for store,states in pairs(stores) do
        store.__kikitaView=next(states) and {version=1,states=states} or nil
    end
    UI._reloading=true
    ReloadUI()
    return true
end

function UI.Keybind(parent, value, onChange, width)
    local current=value or ""
    local button,capture
    local function stop()
        button:EnableKeyboard(false)
        button:UnregisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",nil)
        button:SetText(T("ui.key",tostring(current)))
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
    button=UI.Button(parent,{label=T("ui.key",tostring(current)),width=width or 240,onClick=function()
        if InCombatLockdown() then return end
        if UI.cancelCapture then UI.cancelCapture() end
        UI.cancelCapture=stop
        button:SetText(T("ui.pressKey"))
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

end

-- Generated native fallback from kikita-wow-ui. Do not edit this copy.
if KikitaUI and KikitaUI.apiVersion==1 and (KikitaUI.revision or 1)>=2 then return end

do
local wasFallback=KikitaUI and KikitaUI.hasMedia==false
KikitaUI = KikitaUI or {}
KikitaUI.apiVersion=1
KikitaUI.revision=2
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

local uid = 0
local function NextName(prefix)
    uid = uid + 1
    return "KUI_" .. prefix .. "_" .. uid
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
    local fs = parent:CreateFontString(nil, "OVERLAY", fontObj or "GameFontNormal")
    fs:SetText(text or "")
    if size then
        local font = fs:GetFont()
        fs:SetFont(font, size, "")
    end
    local function paint()
        local p=Pal()
        local c=(type(color)=="string" and (IsNative() and {1,1,1} or Pal()[color])) or color or (IsNative() and {1,0.82,0} or
            (fontObj and fontObj:find("GameFontNormal",1,true) and p.gold or p.textMain))
        fs:SetTextColor(c[1],c[2],c[3],c[4] or 1)
        fs:SetShadowOffset(IsNative() and 1 or 0,IsNative() and -1 or 0)
    end
    UI.OnTheme(fs,paint)
    return fs
end

local function BoxVisible(frame, visible)
    local b=frame._kuiBox
    if not b then return end
    for _,t in pairs(b) do if visible then t:Show() else t:Hide() end end
end

-- The native skin and the Kikita skin share the same frame and anchors.
local function Surface(frame,r,fill,border)
    if IsNative() then
        BoxVisible(frame,false)
        frame:SetBackdrop({bgFile=WHITE,
            edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=12,
            insets={left=3,right=3,top=3,bottom=3}})
        frame:SetBackdropColor(0.06,0.06,0.06,1)
        frame:SetBackdropBorderColor(0.55,0.48,0.30,1)
    else
        frame:SetBackdrop(nil)
        DrawRoundedBox(frame,r,fill,border)
        BoxVisible(frame,true)
        if not border then
            local b=frame._kuiBox
            for _,key in ipairs({"csTL","csTR","csBL","csBR","eTop","eBot","eL","eR"}) do b[key]:Hide() end
        end
    end
end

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

local function color(texture,c)
    texture:SetVertexColor(c[1],c[2],c[3],c[4] or 1)
end

function UI.Button(parent,opts)
    opts=opts or {}
    local h=opts.height or UI.CtrlH(opts.size)
    local btn=UI.Frame("Button",nil,parent)
    btn:SetSize(opts.width or (opts.iconOnly and h or 120),h)
    local nativeTextures={}
    for i=1,3 do nativeTextures[i]=btn:CreateTexture(nil,"BACKGROUND") end
    nativeTextures[1]:SetPoint("TOPLEFT");nativeTextures[1]:SetPoint("BOTTOMLEFT");nativeTextures[1]:SetWidth(12)
    nativeTextures[2]:SetPoint("TOPLEFT",nativeTextures[1],"TOPRIGHT");nativeTextures[2]:SetPoint("BOTTOMRIGHT",nativeTextures[3],"BOTTOMLEFT")
    nativeTextures[3]:SetPoint("TOPRIGHT");nativeTextures[3]:SetPoint("BOTTOMRIGHT");nativeTextures[3]:SetWidth(12)
    nativeTextures[1]:SetTexCoord(0,0.25,0,1)
    nativeTextures[2]:SetTexCoord(0.25,0.75,0,1)
    nativeTextures[3]:SetTexCoord(0.75,1,0,1)
    local label=btn:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER");btn:SetFontString(label)
    btn:SetText(opts.label or "")
    local icon
    if opts.iconTex then
        icon=btn:CreateTexture(nil,"OVERLAY")
        icon:SetTexture(opts.iconTex)
        icon:SetSize(14,14)
        icon:SetPoint("CENTER",opts.iconOnly and 0 or -((label:GetStringWidth() or 0)/2+10),0)
    end
    local hover,pressed=false,false
    local function paint()
        local p=UI.Pal()
        for _,t in ipairs(nativeTextures) do
            if UI.IsNative() then
                local state=not btn:IsEnabled() and "Disabled" or pressed and "Down" or "Up"
                t:SetTexture("Interface\\Buttons\\UI-Panel-Button-"..state);t:Show()
            else t:Hide() end
        end
        if UI.IsNative() then
            UI.BoxVisible(btn,false)
            label:SetTextColor(1,0.82,0,1)
            label:SetShadowOffset(1,-1)
        else
            local fill,bd,fg=p.bgElevated,p.bdStrong,p.textMain
            if opts.variant=="primary" then fill,bd,fg=p.accent,p.accent,{1,1,1}
            elseif opts.variant=="danger" then fill,bd=p.dangerSoft,p.danger
            elseif opts.variant=="ghost" then fill,bd={0,0,0,0},nil end
            if hover then bd=p.accentBd;if opts.variant~="primary" then fill=p.bgPanel end end
            if pressed then fill=p.bgInput end
            UI.DrawRoundedBox(btn,7,fill,bd)
            UI.BoxVisible(btn,true)
            if not bd then
                local b=btn._kuiBox
                for _,k in ipairs({"csTL","csTR","csBL","csBR","eTop","eBot","eL","eR"}) do b[k]:Hide() end
            end
            label:SetTextColor(fg[1],fg[2],fg[3],1)
            label:SetShadowOffset(0,0)
        end
        if icon then color(icon,UI.IsNative() and {1,0.82,0} or p.textMain) end
    end
    UI.OnTheme(btn,paint)
    btn:HookScript("OnEnter",function() hover=true;paint() end)
    btn:HookScript("OnLeave",function() hover=false;pressed=false;paint() end)
    btn:HookScript("OnMouseDown",function() pressed=true;paint() end)
    btn:HookScript("OnMouseUp",function() pressed=false;paint() end)
    btn:HookScript("OnEnable",paint)
    btn:HookScript("OnDisable",paint)
    btn:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if opts.onClick then opts.onClick(self,mouse) end
    end)
    if opts.disabled then btn:Disable();btn:SetAlpha(0.45) end
    if opts.badge then UI.WithBadge(btn,opts.badge,opts.badgeVariant) end
    return btn
end

function UI.CloseButton(parent,onClick)
    local btn=UI.Frame("Button",nil,parent)
    btn:SetSize(28,28)
    local icon=btn:CreateTexture(nil,"OVERLAY")
    icon:SetSize(12,12);icon:SetPoint("CENTER")
    icon:SetTexture(UI.MEDIA.."close_x")
    local hover=false
    local function paint()
        local p=UI.Pal()
        UI.Surface(btn,7,hover and p.bgPanel or p.bgElevated,hover and p.accentBd or p.bdStrong)
        icon:SetTexture(UI.IsNative() and "Interface\\Buttons\\UI-Panel-MinimizeButton-Up" or UI.MEDIA.."close_x")
        color(icon,UI.IsNative() and {1,0.82,0} or p.textMain)
    end
    UI.OnTheme(btn,paint)
    btn:SetScript("OnEnter",function() hover=true;paint() end)
    btn:SetScript("OnLeave",function() hover=false;paint() end)
    btn:SetScript("OnClick",onClick)
    return btn
end

function UI.Segmented(parent,options,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH()
    width=width or 360
    frame:SetSize(width,h)
    local selected=value
    local buttons={}
    local gap,pad=3,3
    local w=(width-pad*2-gap*(#options-1))/#options
    local function paint()
        local p=UI.Pal()
        UI.Surface(frame,7,p.bgInput,p.bdSubtle)
        for i,b in ipairs(buttons) do
            local active=options[i][1]==selected
            UI.Surface(b,5,active and p.accentSoft or {0,0,0,0},active and p.accentBd or nil)
            local c=active and p.textMain or p.textMuted
            if UI.IsNative() then c=active and {1,0.82,0} or {1,1,1} end
            b.label:SetTextColor(c[1],c[2],c[3],1)
        end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=UI.Frame("Button",nil,frame)
        b:SetSize(w,h-pad*2)
        b:SetPoint("TOPLEFT",pad+(i-1)*(w+gap),-pad)
        b.label=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        b.label:SetPoint("CENTER");b.label:SetText(item[2])
        buttons[i]=b
        b:SetScript("OnClick",function()
            UI.CloseAllMenus()
            if selected~=key then selected=key;paint();if onChange then onChange(key) end end
        end)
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
    f:SetSize(math.max(42,(label:GetStringWidth() or 0)+18),22)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        UI.Surface(f,10,p[(variant or "accent").."Soft"] or p.accentSoft,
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
        UI.Surface(f,7,p[v.."Soft"] or p.warnSoft,p[v] or p.warn)
    end)
    return f
end

function UI.WithBadge(target,count,variant)
    local f=UI.Frame("Frame",nil,target)
    f:SetSize(18,18);f:SetPoint("TOPRIGHT",target,"TOPRIGHT",6,6)
    f:SetFrameLevel(target:GetFrameLevel()+5)
    local bg=f:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints();bg:SetTexture(UI.IsNative() and UI.WHITE or UI.MEDIA.."circle")
    local label=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER");label:SetTextColor(1,1,1,1)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        bg:SetTexture(UI.IsNative() and UI.WHITE or UI.MEDIA.."circle")
        color(bg,p[variant or "accent"] or p.accent)
    end)
    f.SetCount=function(self,n)
        label:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    f:SetCount(count)
    return f
end

UI.UI_Button=UI.Button
UI.UI_CloseButton=UI.CloseButton
UI.UI_Segmented=UI.Segmented
UI.UI_Pill=UI.Pill
UI.UI_Alert=UI.Alert
UI.UI_WithBadge=UI.WithBadge

end

do
local UI=KikitaUI

-- A scroll area without Blizzard's arrows or reserved gutter when it fits.
function UI.Scroll(parent,width,height)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width or 200,height or 100)
    local sf=UI.Frame("ScrollFrame",nil,frame)
    sf:SetPoint("TOPLEFT",0,0);sf:SetPoint("BOTTOMRIGHT",0,0)
    local track=UI.Frame("Frame",nil,frame)
    track:SetWidth(7);track:SetPoint("TOPRIGHT",0,-2);track:SetPoint("BOTTOMRIGHT",0,2)
    local thumb=UI.Frame("Button",nil,track)
    thumb:SetWidth(7);thumb:SetHeight(24)
    local content
    local function paint()
        local p=UI.Pal()
        UI.DrawVPill(track,UI.IsNative() and {0.15,0.15,0.15,1} or p.bdSubtle,"BACKGROUND")
        UI.DrawVPill(thumb,UI.IsNative() and {0.65,0.56,0.34,1} or p.bdStrong,"ARTWORK")
    end
    local function sync()
        local max=sf:GetVerticalScrollRange() or 0
        local cur=sf:GetVerticalScroll() or 0
        if max<=1 then
            track:Hide();sf:ClearAllPoints()
            sf:SetPoint("TOPLEFT",0,0);sf:SetPoint("BOTTOMRIGHT",0,0)
            sf:EnableMouseWheel(false)
            if cur>0 then sf:SetVerticalScroll(0) end
        else
            sf:ClearAllPoints()
            sf:SetPoint("TOPLEFT",0,0);sf:SetPoint("BOTTOMRIGHT",-11,0)
            sf:EnableMouseWheel(true);track:Show()
            local h=track:GetHeight() or 0
            local view=sf:GetHeight() or 0
            local th=math.max(20,math.min(h,h*view/(view+max)))
            thumb:SetHeight(th)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOP",track,"TOP",0,-(h-th)*math.max(0,math.min(1,cur/max)))
        end
    end
    frame.scroll=sf;frame.track=track
    frame.SetContent=function(_,child)
        content=child;sf:SetScrollChild(child);sf:UpdateScrollChildRect();sync()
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
    track:Hide()
    return frame
end

function UI.Input(parent,width,text,onChange,numeric,size)
    local box=UI.Frame("Frame",nil,parent)
    box:SetSize(width,UI.CtrlH(size))
    local eb=UI.Frame("EditBox",nil,box)
    eb:SetPoint("TOPLEFT",10,-4);eb:SetPoint("BOTTOMRIGHT",-10,4)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetAutoFocus(false)
    if numeric then eb:SetNumeric(true);eb:SetJustifyH("CENTER") end
    eb:SetText(text or "")
    local function paint()
        local p=UI.Pal()
        UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
        local c=UI.IsNative() and {1,1,1} or p.textMain
        eb:SetTextColor(c[1],c[2],c[3],1)
        eb:SetShadowOffset(0,0)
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
    local scroll=UI.Scroll(box,width-16,minHeight-16)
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
        scroll.scroll:UpdateScrollChildRect()
        scroll:SyncScroll()
        if scroll.track:IsShown() then
            eb:SetWidth(width-33)
            scroll.scroll:UpdateScrollChildRect()
        end
    end
    UI.OnTheme(box,function()
        local p=UI.Pal()
        UI.Surface(box,7,p.bgInput,eb:HasFocus() and p.accentBd or p.bdStrong)
        local c=UI.IsNative() and {1,1,1} or p.textMain
        eb:SetTextColor(c[1],c[2],c[3],1);eb:SetShadowOffset(0,0)
    end)
    eb:SetScript("OnEditFocusGained",function(self)
        UI.State.activeEditBox=self
        local p=UI.Pal();UI.Surface(box,7,p.bgInput,p.accentBd)
    end)
    eb:SetScript("OnEditFocusLost",function(self)
        if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end
        local p=UI.Pal();UI.Surface(box,7,p.bgInput,p.bdStrong)
    end)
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
    box:EnableMouse(true)
    box:SetScript("OnMouseDown",function() eb:SetFocus() end)
    box:HookScript("OnHide",function() eb:ClearFocus() end)
    scroll:SetContent(eb);resize()
    return box
end
UI.UI_Input=UI.Input
UI.UI_TextArea=UI.TextArea

end

do
local UI=KikitaUI

function UI.Check(parent,label,checked,onChange,radio)
    local row=UI.Frame("Frame",nil,parent)
    row:SetSize(300,26)
    local btn=UI.Frame("Button",nil,row)
    btn:SetSize(18,18);btn:SetPoint("LEFT",2,0)
    local icon=btn:CreateTexture(nil,"OVERLAY")
    icon:SetSize(radio and 8 or 14,radio and 8 or 14);icon:SetPoint("CENTER")
    icon:SetTexture(radio and UI.MEDIA.."circle" or "Interface\\Buttons\\UI-CheckBox-Check")
    local text=UI.Label(row,label,12,nil,"GameFontHighlightSmall")
    text:SetPoint("LEFT",btn,"RIGHT",8,0)
    local value=checked and true or false
    local hover=false
    local function paint()
        local p=UI.Pal()
        UI.Surface(btn,radio and 9 or 4,value and p.accent or p.bgInput,hover and p.accentBd or p.bdStrong)
        if radio then icon:SetTexture(UI.IsNative() and UI.WHITE or UI.MEDIA.."circle") end
        if value then icon:Show() else icon:Hide() end
    end
    UI.OnTheme(btn,paint)
    btn:SetHitRectInsets(0,-math.max(80,(text:GetStringWidth() or 0)+14),-3,-3)
    btn:SetScript("OnEnter",function() hover=true;paint() end)
    btn:SetScript("OnLeave",function() hover=false;paint() end)
    btn:SetScript("OnClick",function()
        UI.CloseAllMenus()
        if not radio or not value then
            value=radio and true or not value;paint()
            if onChange then onChange(value) end
        end
    end)
    row.SetChecked=function(_,v) value=v and true or false;paint() end
    row.GetChecked=function() return value end
    return row
end
function UI.Radio(parent,label,checked,onChange)
    return UI.Check(parent,label,checked,onChange,true)
end

local function slider(parent,width,label,minV,maxV,step,lo,hi,onChange)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,48)
    local title=UI.Label(frame,label,13,nil,"GameFontHighlightSmall")
    title:SetPoint("TOPLEFT",0,0)
    local badge=UI.Frame("Frame",nil,frame)
    badge:SetSize(64,20);badge:SetPoint("TOPRIGHT",0,1)
    local value=UI.Label(badge,"",11,nil,"GameFontHighlightSmall")
    value:SetPoint("CENTER")
    local bar=UI.Frame("Frame",nil,frame)
    bar:SetSize(width,28);bar:SetPoint("BOTTOMLEFT",0,0)
    local track=bar:CreateTexture(nil,"BACKGROUND")
    track:SetHeight(5);track:SetPoint("LEFT",8,0);track:SetPoint("RIGHT",-8,0)
    local fill=bar:CreateTexture(nil,"BORDER")
    fill:SetHeight(5)
    local function thumb()
        local b=UI.Frame("Button",nil,bar)
        b:SetSize(16,16)
        local tex=b:CreateTexture(nil,"OVERLAY")
        tex:SetAllPoints();tex:SetTexture(UI.MEDIA.."circle")
        b.tex=tex
        return b
    end
    local lower=thumb()
    local upper=hi and thumb() or nil
    local function clamp(v)
        return math.max(minV,math.min(maxV,math.floor((v-minV)/step+0.5)*step+minV))
    end
    lo=clamp(lo or minV);if hi then hi=math.max(lo,clamp(hi)) end
    local function x(v) return (v-minV)/math.max(1,maxV-minV)*(width-16) end
    local function sync()
        local a=upper and x(lo) or 0
        local b=upper and x(hi) or x(lo)
        lower:ClearAllPoints();lower:SetPoint("LEFT",bar,"LEFT",x(lo),0)
        if upper then upper:ClearAllPoints();upper:SetPoint("LEFT",bar,"LEFT",x(hi),0) end
        fill:ClearAllPoints();fill:SetPoint("LEFT",bar,"LEFT",a+8,0);fill:SetWidth(math.max(1,b-a))
        value:SetText(upper and (tostring(lo).."-"..tostring(hi)) or tostring(lo))
    end
    local function paint()
        local p=UI.Pal()
        UI.Surface(badge,9,p.bgDialog,p.bdSubtle)
        UI.SetSolid(track,p.bdSubtle);UI.SetSolid(fill,p.accent)
        for _,b in ipairs(upper and {lower,upper} or {lower}) do
            b.tex:SetTexture(UI.IsNative() and "Interface\\Buttons\\UI-SliderBar-Button-Horizontal" or UI.MEDIA.."circle")
            b.tex:SetVertexColor(p.accent[1],p.accent[2],p.accent[3],1)
        end
    end
    local function update(which)
        local left=bar:GetLeft()
        if not left then return end
        local cx=GetCursorPosition()/bar:GetEffectiveScale()
        local pct=math.max(0,math.min(1,(cx-left-8)/math.max(1,width-16)))
        local v=clamp(minV+pct*(maxV-minV))
        local a,b=lo,hi
        if upper and lo==hi and v<lo then lo=v
        elseif upper and lo==hi and v>hi then hi=v
        elseif which==upper and upper then hi=math.max(lo,v)
        else lo=upper and math.min(v,hi) or v end
        if lo~=a or hi~=b then
            sync()
            if onChange then if upper then onChange(lo,hi) else onChange(lo) end end
        end
    end
    for _,b in ipairs(upper and {lower,upper} or {lower}) do
        b:SetScript("OnMouseDown",function(self) update(self);self:SetScript("OnUpdate",function() update(self) end) end)
        b:SetScript("OnMouseUp",function(self) self:SetScript("OnUpdate",nil) end)
        b:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    end
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown",function()
        if not upper then update(lower)
        else
            local left=bar:GetLeft()
            if not left then return end
            local cx=GetCursorPosition()/bar:GetEffectiveScale()-left-8
            update(math.abs(cx-x(lo))<math.abs(cx-x(hi)) and lower or upper)
        end
    end)
    UI.OnTheme(frame,paint)
    sync()
    if upper then
        frame.SetValues=function(_,a,b) lo=clamp(a);hi=math.max(lo,clamp(b));sync() end
        frame.GetValues=function() return lo,hi end
    else
        frame.SetValue=function(_,v) lo=clamp(v);sync() end
        frame.GetValue=function() return lo end
    end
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
    local label=UI.Label(trigger,"",12,nil,"GameFontHighlightSmall")
    label:SetPoint("LEFT",10,0);label:SetWidth(math.max(20,width-34));label:SetJustifyH("LEFT")
    local arrow=trigger:CreateTexture(nil,"OVERLAY")
    arrow:SetSize(12,12);arrow:SetPoint("RIGHT",-9,0)
    local hover=false
    local function paint()
        local p=UI.Pal()
        UI.Surface(trigger,7,p.bgInput,hover and p.accentBd or p.bdStrong)
        arrow:SetTexture(UI.IsNative() and "Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up" or UI.MEDIA.."chevron_down")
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
    local function sync() label:SetText(find(data,selected) or tostring(selected or "Выберите")) end
    local function choose(key)
        selected=key;sync();UI.CloseAllMenus()
        if onSelect then onSelect(key) end
    end
    local root=UI.Frame("Frame",nil,UIParent)
    root:SetFrameStrata("FULLSCREEN_DIALOG");root:SetClampedToScreen(true);root:Hide()
    local sub=UI.Frame("Frame",nil,UIParent)
    sub:SetFrameStrata("FULLSCREEN_DIALOG");sub:SetFrameLevel(root:GetFrameLevel()+5)
    sub:SetClampedToScreen(true);sub:Hide()
    local function setup(popup)
        local scroll=UI.Scroll(popup,200,100)
        scroll:ClearAllPoints();scroll:SetPoint("TOPLEFT",5,-5);scroll:SetPoint("BOTTOMRIGHT",-5,5)
        local content=UI.Frame("Frame",nil,scroll.scroll)
        scroll:SetContent(content)
        popup.scroll=scroll;popup.content=content;popup.rows={}
        UI.OnTheme(popup,function()
            local p=UI.Pal();UI.Surface(popup,7,p.bgDialog,p.bdStrong)
        end)
    end
    setup(root);setup(sub)
    local function render(popup,nodes,w)
        popup:SetSize(w,math.min(#nodes*30+10,math.max(60,UIParent:GetHeight()-24)))
        popup.content:SetSize(w-10,#nodes*30)
        popup.scroll.scroll:SetVerticalScroll(0)
        for _,r in ipairs(popup.rows) do r:Hide() end
        for i,item in ipairs(nodes) do
            local row=popup.rows[i]
            if not row then
                row=UI.Frame("Button",nil,popup.content)
                row.label=UI.Label(row,"",12,nil,"GameFontHighlightSmall")
                row.label:SetPoint("LEFT",8,0);row.label:SetJustifyH("LEFT")
                row.arrow=row:CreateTexture(nil,"OVERLAY")
                row.arrow:SetSize(11,11);row.arrow:SetPoint("RIGHT",-8,0)
                row:SetScript("OnEnter",function(self)
                    local p=UI.Pal();UI.Surface(self,5,p.accentSoft,nil)
                    if popup==root then
                        if self.item.children then
                            render(sub,self.item.children,math.max(205,w))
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
            row:SetSize(w-12,28);row:ClearAllPoints();row:SetPoint("TOPLEFT",1,-(i-1)*30)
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
        if root:IsShown() then UI.CloseAllMenus();return end
        UI.CloseAllMenus()
        render(root,data,math.max(205,math.min(360,width)))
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
    local sub=UI.Label(f,subtitle or "",12,nil,"GameFontHighlightSmall")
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
            f:SetBackdrop({bgFile=UI.WHITE,
                edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,
                insets={left=11,right=12,top=12,bottom=11}})
            f:SetBackdropColor(0.06,0.06,0.06,1)
        else
            f:SetBackdrop(nil);UI.DrawRoundedBox(f,10,p.bgDialog,p.bdStrong);UI.BoxVisible(f,true)
        end
        UI.SetSolid(line,UI.IsNative() and {0.55,0.48,0.30,1} or p.bdSubtle)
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
    if InCombatLockdown() then return nil,"Перезагрузка недоступна в бою" end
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

end

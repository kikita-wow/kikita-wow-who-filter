-- Generated native fallback from kikita-wow-ui. Do not edit this copy.
if KikitaUI and KikitaUI.apiVersion==1 and (KikitaUI.revision or 1)>=6 then return end
-- An older standalone addon stays as it is; this copy gets its own table.
if KikitaUI and KikitaUI.hasMedia then KikitaUI=nil end

do
-- Kikita WoW UI. WoW 3.3.5a, Lua 5.1.
--
-- Components (Widgets\*.lua) own behaviour and layout and never look at the theme.
-- Skins (Skins\*.lua) own looks: one painter per role. A new component is one widget
-- file plus one painter in each skin.
local wasFallback=KikitaUI and KikitaUI.hasMedia==false
KikitaUI=KikitaUI or {}
local UI=KikitaUI
UI.apiVersion=1
UI.revision=6
UI.hasMedia=false

UI.ADDON="KikitaWoWUI"
UI.MEDIA="Interface\\AddOns\\"..UI.ADDON.."\\Media\\"
UI.WHITE="Interface\\Buttons\\WHITE8X8"

UI.State={theme="blizzard",density="normal"}
if wasFallback then UI.State.theme="dark" end
UI.Skins=UI.Skins or {}

-- Control heights of the design system. Density is stored for export compatibility only.
UI.SIZE={sm=28,md=34,lg=40}

UI.PALETTES={
    dark={
        bgDialog={29/255,32/255,40/255,1},bgPanel={24/255,27/255,34/255,1},
        bgElevated={37/255,41/255,52/255,1},bgInput={21/255,24/255,32/255,1},
        bdStrong={67/255,73/255,90/255,1},bdSubtle={44/255,49/255,63/255,1},
        textMain={238/255,241/255,247/255},textMuted={154/255,163/255,181/255},
        gold={.941,.753,.353},
        accent={.231,.510,.965,1},accentSoft={.231,.510,.965,.16},accentBd={.376,.647,.980,1},
        ok={.133,.773,.369,1},okSoft={.133,.773,.369,.15},
        warn={.961,.620,.043,1},warnSoft={.961,.620,.043,.16},
        danger={.937,.267,.267,1},dangerSoft={.937,.267,.267,.16},
        accentFill={.145,.388,.922,1},accentText={.376,.647,.980,1},
        dangerFill={.788,.165,.165,1},dangerText={1,.541,.541,1},goldText={.941,.753,.353,1},
        shadowPopover={0,0,0,.42},shadowDialog={0,0,0,.28},checkBg={.231,.231,.231,1},checkBd={.522,.522,.522,1},scrollThumb={.227,.251,.314,1},scrollThumbHover={.345,.376,.459,1},
    },
    light={
        bgDialog={1,1,1,1},bgPanel={.953,.957,.965,1},
        bgElevated={.945,.953,.969,1},bgInput={.973,.976,.988,1},
        bdStrong={.612,.639,.686,1},bdSubtle={.886,.898,.925,1},
        textMain={.067,.094,.153},textMuted={.373,.400,.459},
        gold={.604,.404,0},
        accent={.145,.388,.922,1},accentSoft={.145,.388,.922,.12},accentBd={.231,.510,.965,1},
        ok={.082,.502,.239,1},okSoft={.082,.502,.239,.11},
        warn={.706,.325,.035,1},warnSoft={.706,.325,.035,.11},
        danger={.725,.110,.110,1},dangerSoft={.725,.110,.110,.10},
        accentFill={.145,.388,.922,1},accentText={.114,.306,.847,1},
        dangerFill={.725,.110,.110,1},dangerText={.647,.090,.090,1},goldText={.486,.325,0,1},
        shadowPopover={.067,.094,.153,.16},shadowDialog={.067,.094,.153,.18},checkBg={1,1,1,1},checkBd={.463,.463,.463,1},scrollThumb={.773,.792,.831,1},scrollThumbHover={.553,.584,.647,1},
    },
}

function UI.CtrlH(size) return UI.SIZE[size or "md"] or UI.SIZE.md end

-- The size chosen in /kui. The factor scales whole windows, so controls,
-- spacing and text grow together: md 34 becomes sm 28 or lg 40.
UI.DENSITY={compact=28/34,normal=1,large=40/34}
-- One kit unit is one screen pixel at size M, as in the program and on the site: the game
-- stretches 768 units over the screen height. Screens taller than 1440 pixels
-- grow in proportion. The plain game look uses the same unit, so a window is
-- the same size with and without the kit.
function UI.PixelScale()
    local size=GetCVar and GetCVar("gxResolution")
    local height=size and tonumber(size:match("x(%d+)"))
    if not height or height<=0 then return 1 end
    return (UI.DENSITY[UI.State.density] or 1)*math.max(1,height/1440)*768/(height*UIParent:GetEffectiveScale())
end
local scaled=UI._scaled or setmetatable({},{__mode="k"})
UI._scaled=scaled
-- fit: shrink a window that would not fit on a small screen.
function UI.ApplyScale(frame)
    local s=UI.PixelScale()
    local w,h=frame:GetWidth() or 0,frame:GetHeight() or 0
    if scaled[frame]=="fit" and s~=1 and w>0 and h>0 then
        s=math.min(s,(UIParent:GetWidth()-16)/w,(UIParent:GetHeight()-16)/h)
    end
    frame:SetScale(s)
end
-- Every top-level frame of the kit is registered here.
function UI.Scaled(frame,fit)
    scaled[frame]=fit and "fit" or true
    UI.ApplyScale(frame)
end
function UI.RefreshScale()
    for frame in pairs(scaled) do UI.ApplyScale(frame) end
end
function UI.IsNative() return not UI.hasMedia or UI.State.theme=="blizzard" end
-- Icons by name: ours with the kit, the game's own without it.
-- Every path here exists in the 3.3.5a client files; a missing one draws
-- nothing and keeps whatever the texture showed before. {l,r,t,b} trims art.
local STOCK={
    sort={"Interface\\Buttons\\UI-RotationRight-Button-Up",.18,.82,.18,.82},
    stop={"Interface\\Buttons\\UI-GroupLoot-Pass-Up"},
    grid={"Interface\\Buttons\\UI-GuildButton-PublicNote-Up"},
    gear={"Interface\\Icons\\INV_Misc_Gear_01",.08,.92,.08,.92},
    lock={"Interface\\LFGFrame\\UI-LFG-ICON-LOCK",0,.72,0,.82},
    x={"Interface\\Buttons\\UI-Panel-MinimizeButton-Up",.18,.82,.18,.82},
}
function UI.IconPath(name) return UI.IsNative() and (STOCK[name] and STOCK[name][1]) or UI.MEDIA..name end

function UI.Pal() return UI.PALETTES[UI.State.theme] or UI.PALETTES.dark end
function UI.SkinName() return UI.IsNative() and "native" or "kikita" end
function UI.Skin() return UI.Skins[UI.SkinName()] end

function UI.NextName(prefix)
    local name
    repeat
        UI._uid=(UI._uid or 0)+1
        name="KUI_"..prefix.."_"..UI._uid
    until not _G[name]
    return name
end
-- Puts the named icon on a texture, trimmed as the art needs.
function UI.SetIconTexture(texture,name)
    texture:SetTexture(UI.IconPath(name))
    local art=UI.IsNative() and STOCK[name]
    if art and art[2] then texture:SetTexCoord(art[2],art[3],art[4],art[5]) else texture:SetTexCoord(0,1,0,1) end
end

-- The only CreateFrame of the ecosystem. Clicking any control raises its dialog.
function UI.Frame(kind,name,parent,template)
    local frame=CreateFrame(kind or "Frame",name,parent,template)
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

-- A child that draws above the parent's textures and stock children.
function UI.Overlay(parent,lift)
    local f=UI.Frame("Frame",nil,parent)
    f:SetAllPoints(parent)
    f:SetFrameLevel(parent:GetFrameLevel()+(lift or 2))
    return f
end

-- Repaint existing frames in place: no control is created anew on a theme change.
local painters=UI._painters or setmetatable({},{__mode="k"})
UI._painters=painters
function UI.OnTheme(frame,paint)
    painters[frame]=paint
    paint(frame)
end
-- Every frame that holds skin regions, including children that have no painter of their own.
local owners=UI._owners or setmetatable({},{__mode="k"})
UI._owners=owners
function UI.RefreshTheme()
    if UI.CloseAllMenus then UI.CloseAllMenus() end
    local name=UI.SkinName()
    for frame in pairs(owners) do
        if not frame.kuiSurface then UI.Isolate(frame,name) end
    end
    for frame,paint in pairs(painters) do paint(frame) end
    UI.RefreshScale()
end
-- The client keeps a font, color and shadow set by hand even after SetFontObject
-- with the same object, so copy them back from the font object.
function UI.StockFont(fs,object)
    fs:SetFontObject(object)
    local o=_G[object]
    if o and o.GetFont then
        fs:SetFont(o:GetFont())
        fs:SetTextColor(o:GetTextColor())
        fs:SetShadowColor(o:GetShadowColor())
        fs:SetShadowOffset(o:GetShadowOffset())
    end
end

-- Regions that belong to one skin only (textures, stock template children).
-- They are created on first use and hidden while the other skin is active.
function UI.Part(frame,skin,key,create)
    local parts=frame.kuiParts
    if not parts then parts={kikita={},native={}};frame.kuiParts=parts;owners[frame]=true end
    local part=parts[skin][key]
    if not part then part=create(frame);parts[skin][key]=part end
    return part
end
function UI.Isolate(frame,skin)
    if frame.kuiBackdrop and skin~="native" then frame:SetBackdrop(nil);frame.kuiBackdrop=false end
    local parts=frame.kuiParts
    if not parts then return end
    for _,part in pairs(parts[skin=="native" and "kikita" or "native"]) do part:Hide() end
end

-- Ties a frame to a role. The returned state table is what the painter reads.
function UI.Widget(frame,role,state)
    local s=state or {}
    frame.kui=s
    local function paint()
        local name=UI.SkinName()
        UI.Isolate(frame,name)
        local painter=UI.Skins[name][role]
        if painter then painter(frame,s) end
    end
    frame.Refresh=paint
    return s,paint
end

-- Hover, press and disabled state for anything clickable.
-- 3.3.5a buttons have no SetEnabled, so widgets provide it here.
function UI.Interactive(frame,s,paint)
    frame:HookScript("OnEnter",function() s.hover=true;paint() end)
    frame:HookScript("OnLeave",function() s.hover=false;s.down=false;paint() end)
    frame:HookScript("OnMouseDown",function() s.down=true;paint() end)
    frame:HookScript("OnMouseUp",function() s.down=false;paint() end)
    frame:HookScript("OnHide",function() s.hover=false;s.down=false;paint() end)
    frame:HookScript("OnEnable",function() s.disabled=false;paint() end)
    frame:HookScript("OnDisable",function() s.disabled=true;s.hover=false;s.down=false;paint() end)
    frame.SetEnabled=function(self,enabled)
        s.disabled=not enabled
        if enabled then self:Enable() else self:Disable() end
        paint()
    end
end

-- Text with a palette tone. Stock fonts and colors are kept by the native skin.
function UI.Text(fs,tone,size,object)
    fs.kuiTone=tone
    fs.kuiSize=size or fs.kuiSize
    fs.kuiObject=object or fs.kuiObject or "GameFontHighlightSmall"
    UI.Skin().text(fs)
end

function UI.Label(parent,text,size,color,fontObject)
    local fs=parent:CreateFontString(nil,"OVERLAY",fontObject or "GameFontNormal")
    fs:SetText(text or "")
    fs.kuiTone,fs.kuiSize,fs.kuiObject=color,size,fontObject or "GameFontNormal"
    fs.SetTone=function(self,tone) self.kuiTone=tone;UI.Skin().text(self) end
    UI.OnTheme(fs,function(self) UI.Skin().text(self) end)
    return fs
end

function UI.Surface(frame,radius,fill,border)
    local name=UI.SkinName()
    UI.Isolate(frame,name)
    frame.kuiSurface=true
    UI.Skins[name].surface(frame,radius,fill,border)
end

function UI.SetSolid(texture,c)
    texture:SetTexture(UI.WHITE)
    texture:SetVertexColor(c[1],c[2],c[3],c[4] or 1)
end

function UI.DividerPaint(line) UI.Skin().divider(line) end

function UI.Divider(parent)
    local line=parent:CreateTexture(nil,"ARTWORK")
    line:SetHeight(1)
    UI.OnTheme(line,UI.DividerPaint)
    return line
end

end

do
-- Plain game look: stock 3.3.5a templates and textures only, no addon media.
-- Used when KikitaWoWUI is absent (bundled fallback) or the theme is "blizzard".
local UI=KikitaUI
local S={}
UI.Skins.native=S

S.thumbSize=32
S.nativeScrollbar=true

local TOOLTIP_BG="Interface\\Tooltips\\UI-Tooltip-Background"
local TOOLTIP_EDGE="Interface\\Tooltips\\UI-Tooltip-Border"

local function backdrop(frame,dialog,bg)
    frame:SetBackdrop({
        bgFile=bg or TOOLTIP_BG,
        edgeFile=dialog and "Interface\\DialogFrame\\UI-DialogBox-Border" or TOOLTIP_EDGE,
        tile=true,tileSize=dialog and 32 or 16,edgeSize=dialog and 32 or 12,
        insets=dialog and {left=8,right=8,top=8,bottom=8} or {left=3,right=3,top=3,bottom=3},
    })
    frame:SetBackdropColor(1,1,1,1)
    frame:SetBackdropBorderColor(1,1,1,1)
    frame.kuiBackdrop=true
end
local function dark(frame,alpha)
    backdrop(frame,false)
    frame:SetBackdropColor(0,0,0,alpha or .8)
end

local function texture(frame,key,layer,file)
    local t=UI.Part(frame,"native",key,function()
        local tex=frame:CreateTexture(nil,layer)
        if file then tex:SetTexture(file) end
        return tex
    end)
    t:Show()
    return t
end
-- A stock template child that never takes the mouse: our frame owns input.
local function stock(frame,kind,template,key)
    local child=UI.Part(frame,"native",key or "stock",function()
        local f=UI.Frame(kind,UI.NextName("Stock"),frame,template)
        f:EnableMouse(false)
        f:SetFrameLevel(frame:GetFrameLevel()+1)
        return f
    end)
    child:Show()
    return child
end

local function pressed(child,s)
    if s.disabled then child:Disable() else
        child:Enable()
        child:SetButtonState((s.down or s.selected) and "PUSHED" or "NORMAL")
    end
    if (s.hover or s.selected) and not s.disabled then child:LockHighlight() else child:UnlockHighlight() end
end

function S.text(fs)
    UI.StockFont(fs,fs.kuiObject)
    -- The game's faces at the kit's sizes: its own 10 px would be unreadably
    -- small at one unit per screen pixel.
    local face,_,flags=fs:GetFont()
    if face and fs.kuiSize then fs:SetFont(face,fs.kuiSize,flags) end
    local tone=fs.kuiTone
    if tone=="textMuted" then fs:SetTextColor(.7,.67,.6,1)
    elseif tone=="danger" then fs:SetTextColor(1,.3,.3,1)
    elseif tone=="ok" then fs:SetTextColor(.2,1,.2,1)
    elseif tone=="warn" then fs:SetTextColor(1,.5,.25,1)
    elseif tone=="gold" then fs:SetTextColor(1,.82,0,1) end
end

function S.surface(frame) dark(frame,.6) end
function S.divider(line)
    line:SetTexture("Interface\\FriendsFrame\\UI-FriendsFrame-OnlineDivider")
    line:SetVertexColor(1,1,1,1)
end
-- The stock dialog background is see-through; a dialog must be opaque, so keep only its border.
function S.dialog(f)
    backdrop(f,true,"Interface\\ChatFrame\\ChatFrameBackground")
    f:SetBackdropColor(.07,.06,.05,1)
end
function S.panel(f) dark(f,.6) end
function S.grip(f)
    local t=texture(f,"line","OVERLAY","Interface\\Buttons\\WHITE8X8")
    t:ClearAllPoints();t:SetAllPoints(f)
    t:SetVertexColor(1,.82,0,.9)
end
-- The stock border is only slightly rounded: a short bracket is enough.
function S.gripcorner(f,s)
    for _,part in ipairs({{"across",10,2},{"down",2,10}}) do
        local t=texture(f,part[1],"OVERLAY","Interface\\Buttons\\WHITE8X8")
        t:SetSize(part[2],part[3]);t:ClearAllPoints();t:SetPoint(s.at,f,s.at)
        t:SetVertexColor(1,.82,0,.9)
    end
end
function S.field(f,s)
    backdrop(f,false)
    f:SetBackdropColor(0,0,0,.75)
    if s.error then f:SetBackdropBorderColor(1,.2,.2,1) end
    f:SetAlpha(s.disabled and .5 or 1)
end

function S.button(b,s)
    b:SetAlpha(1)
    local label=b.label
    label:GetParent():ClearAllPoints();label:GetParent():SetAllPoints(b)
    UI.StockFont(label,s.disabled and "GameFontDisableSmall" or (s.hover or s.selected) and "GameFontHighlightSmall" or "GameFontNormalSmall")
    local face,_,flags=label:GetFont()
    if face then label:SetFont(face,12,flags) end
    if b.hint then UI.Text(b.hint,"textMuted",nil,"GameFontDisableSmall") end
    if s.style=="close" then
        local x=stock(b,"Button","UIPanelCloseButton")
        x:SetSize(32,32);x:ClearAllPoints();x:SetPoint("CENTER")
        pressed(x,s)
        return
    end
    local child=stock(b,"Button","UIPanelButtonTemplate")
    local inset=(s.style=="segment" or s.style=="tab" or s.iconOnly) and 0 or 3
    child:ClearAllPoints();child:SetPoint("CENTER")
    child:SetSize(b:GetWidth(),math.max(20,b:GetHeight()-inset*2))
    pressed(child,s)
    if b.icon then
        b.icon:SetVertexColor(1,1,1,s.disabled and .4 or 1)
    end
    if s.error then label:SetTextColor(1,.3,.3,1) end
end

function S.segmented() end
function S.tabbar(f)
    local line=texture(f,"line","BORDER")
    line:ClearAllPoints();line:SetPoint("BOTTOMLEFT",0,0);line:SetPoint("BOTTOMRIGHT",0,0);line:SetHeight(1)
    line:SetTexture(UI.WHITE);line:SetVertexColor(.5,.5,.5,1)
end

function S.check(f,s)
    local mark=f.mark
    local radio=s.type=="radio"
    mark:SetSize(24,24)
    local child=stock(mark,"CheckButton",radio and "UIRadioButtonTemplate" or "UICheckButtonTemplate")
    child:SetSize(radio and 16 or 24,radio and 16 or 24);child:ClearAllPoints();child:SetPoint("CENTER")
    child:SetChecked((s.checked or s.partial) and true or false)
    local tick=child:GetCheckedTexture()
    if tick then tick:SetDesaturated(s.partial and true or false) end
    if s.disabled then child:Disable() else child:Enable() end
    if s.hover and not s.disabled then child:LockHighlight() else child:UnlockHighlight() end
    UI.Text(f.label,s.disabled and "textMuted" or nil,nil,"GameFontHighlightSmall")
    f:SetAlpha(1)
end

local SLIDER={bgFile="Interface\\Buttons\\UI-SliderBar-Background",edgeFile="Interface\\Buttons\\UI-SliderBar-Border",
    tile=true,tileSize=8,edgeSize=8,insets={left=3,right=3,top=6,bottom=6}}
function S.slider(f,s)
    local track=UI.Part(f.bar,"native","track",function()
        local t=UI.Frame("Frame",nil,f.bar)
        t:SetPoint("LEFT",f.bar,"LEFT",0,0);t:SetPoint("RIGHT",f.bar,"RIGHT",0,0);t:SetHeight(17)
        t:SetFrameLevel(f.bar:GetFrameLevel())
        t:SetBackdrop(SLIDER)
        return t
    end)
    track:Show()
    f.value:ClearAllPoints();f.value:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,0)
    for _,thumb in ipairs(f.thumbs) do
        local knob=texture(thumb,"knob","OVERLAY","Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        knob:SetAllPoints(thumb)
    end
    f:SetAlpha(s.disabled and .5 or 1)
end

function S.dropdown(f,s)
    local menu=stock(f,"Frame","UIDropDownMenuTemplate")
    UIDropDownMenu_SetWidth(menu,math.max(20,f:GetWidth()-32))
    menu:ClearAllPoints();menu:SetPoint("CENTER",f,"CENTER",0,-2)
    local arrow=_G[menu:GetName().."Button"]
    if arrow then arrow:EnableMouse(false) end
    UI.Text(f.label,s.disabled and "textMuted" or nil,nil,"GameFontHighlightSmall")
    f.label:ClearAllPoints();f.label:SetPoint("LEFT",f,"LEFT",18,0)
    f:SetAlpha(1)
end

function S.scroll() end

local function highlight(f,s)
    local glow=texture(f,"glow","BACKGROUND","Interface\\QuestFrame\\UI-QuestTitleHighlight")
    glow:SetAllPoints(f);glow:SetBlendMode("ADD")
    if s.selected then glow:SetVertexColor(1,.82,0,1)
    elseif s.hover and not s.disabled then glow:SetVertexColor(.5,.6,1,.8)
    else glow:Hide() end
end
function S.row(f,s)
    highlight(f,s)
    UI.Text(f.label,s.disabled and "textMuted" or s.gold and "gold" or s.danger and "danger" or nil,nil,"GameFontHighlightSmall")
    if f.hint then UI.Text(f.hint,"textMuted",nil,"GameFontHighlightSmall") end
    f:SetAlpha(1)
end

function S.spinner(f)
    local t=texture(f,"ring","ARTWORK","Interface\\Buttons\\UI-RotationRight-Button-Up")
    t:SetAllPoints(f)
end

function S.header(f,s)
    local bg=texture(f,"bg","BACKGROUND","Interface\\FriendsFrame\\WhoFrame-ColumnTabs")
    bg:SetAllPoints(f);bg:SetTexCoord(.078125,.90625,0,.75)
    UI.Text(f.label,nil,nil,s.hover and "GameFontNormalSmall" or "GameFontHighlightSmall")
    if s.sorted then f.label:SetText(f.title..(s.ascending and " ^" or " v")) else f.label:SetText(f.title) end
end

function S.itemslot(f,s)
    local bg=texture(f,"bg","BACKGROUND","Interface\\Buttons\\UI-Quickslot2")
    bg:ClearAllPoints();bg:SetPoint("CENTER");bg:SetSize(f:GetWidth()*1.7,f:GetHeight()*1.7)
    if s.error then bg:SetVertexColor(1,.2,.2,1) else bg:SetVertexColor(1,1,1,1) end
    local glow=texture(f,"glow","OVERLAY","Interface\\Buttons\\ButtonHilight-Square")
    glow:SetAllPoints(f);glow:SetBlendMode("ADD")
    if not s.hover and not s.selected then glow:Hide() end
    local edge=texture(f,"quality","OVERLAY","Interface\\Buttons\\UI-ActionButton-Border")
    edge:ClearAllPoints();edge:SetPoint("CENTER");edge:SetSize(f:GetWidth()*1.7,f:GetHeight()*1.7);edge:SetBlendMode("ADD")
    if s.quality and s.quality>1 then
        local r,g,b=GetItemQualityColor(s.quality)
        edge:SetVertexColor(r,g,b,1)
    else edge:Hide() end
    f:SetAlpha(s.locked and .45 or 1)
end

-- The game's own slot art stays; only quality and the pin are added.
function S.itemframe(f,s)
    for _,get in ipairs({"GetNormalTexture","GetPushedTexture","GetHighlightTexture"}) do
        local own=f[get](f)
        if own then own:SetAlpha(1) end
    end
    local icon=_G[(f:GetName() or "").."IconTexture"]
    if icon then icon:ClearAllPoints();icon:SetAllPoints(f) end
    local mark=UI.Part(f,"native","pin",function()
        local holder=UI.Frame("Frame",nil,f)
        holder:SetAllPoints(f);holder:SetFrameLevel(f:GetFrameLevel()+3)
        holder.edge=holder:CreateTexture(nil,"ARTWORK")
        holder.edge:SetTexture("Interface\\Buttons\\UI-ActionButton-Border");holder.edge:SetBlendMode("ADD")
        holder.edge:SetPoint("CENTER")
        holder.lock=holder:CreateTexture(nil,"OVERLAY")
        UI.SetIconTexture(holder.lock,"lock");holder.lock:SetSize(16,16);holder.lock:SetPoint("TOPLEFT",0,0)
        return holder
    end)
    mark:Show()
    mark.edge:SetSize(f:GetWidth()*1.7,f:GetHeight()*1.7)
    local r,g,b
    if s.selected then r,g,b=1,.82,0
    elseif s.quality and s.quality>1 then r,g,b=GetItemQualityColor(s.quality) end
    if r then mark.edge:SetVertexColor(r,g,b,1);mark.edge:Show() else mark.edge:Hide() end
    if s.pinned then mark.lock:Show() else mark.lock:Hide() end
end

function S.progress(f,s)
    f:SetHeight(18)
    f.label:ClearAllPoints();f.label:SetPoint("CENTER",f,"CENTER",0,0)
    backdrop(f,false)
    f:SetBackdropColor(0,0,0,.8)
    local fill=texture(f,"fill","ARTWORK","Interface\\TargetingFrame\\UI-StatusBar")
    local width,from=(f:GetWidth()-8)*s.value,0
    if s.unknown then
        local room=f:GetWidth()-8
        from=math.max(0,s.start*room)
        width=math.max(0,math.min(room,s.start*room+room*.4)-from)
    end
    fill:ClearAllPoints();fill:SetPoint("LEFT",4+from,0);fill:SetSize(math.max(1,width),f:GetHeight()-8)
    if s.variant=="ok" then fill:SetVertexColor(.1,.8,.1,1)
    elseif s.variant=="danger" then fill:SetVertexColor(.9,.15,.1,1)
    else fill:SetVertexColor(1,.7,0,1) end
    if width<1 then fill:Hide() end
    UI.Text(f.label,nil,nil,"GameFontHighlightSmall")
end

function S.alert(f,s)
    dark(f,.85)
    f.label:ClearAllPoints();f.label:SetPoint("LEFT",f,"LEFT",10,0);f.label:SetWidth(f:GetWidth()-20)
    local v=s.variant or "warn"
    if f.title then
        local room=f:GetWidth()-20-(f.action and f.action:GetWidth()+8 or 0)
        f.title:ClearAllPoints();f.title:SetPoint("TOPLEFT",f,"TOPLEFT",10,-8);f.title:SetWidth(room)
        UI.Text(f.title,"gold",nil,"GameFontNormalSmall")
        f.label:ClearAllPoints();f.label:SetPoint("TOPLEFT",f,"TOPLEFT",10,-26);f.label:SetWidth(room)
    end
    UI.Text(f.label,v=="accent" and "gold" or v,nil,"GameFontHighlightSmall")
end
function S.toast(f,s)
    S.alert(f,s)
    f.label:SetWidth(f:GetWidth()-40)
end
function S.showTooltip(target,title,text)
    local anchor=((target:GetRight() or 0)+220>UIParent:GetWidth()) and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
    GameTooltip:SetOwner(target,anchor)
    GameTooltip:SetText(title,1,.82,0)
    if text then GameTooltip:AddLine(text,1,1,1,true) end
    GameTooltip:Show()
end
function S.hideTooltip() GameTooltip:Hide() end
function S.pill(f,s)
    dark(f,.85)
    UI.Text(f.label,s.variant=="accent" and "gold" or s.variant,nil,"GameFontHighlightSmall")
end
function S.badge(f) UI.Text(f.label,nil,nil,"GameFontHighlightSmall") end
function S.search() end

-- The layout of the game's own MiniMapTracking button (FrameXML/Minimap.xml).
function S.minimap(b,s)
    local back=texture(b,"back","BACKGROUND","Interface\\Minimap\\UI-Minimap-Background")
    back:SetSize(25,25);back:ClearAllPoints();back:SetPoint("TOPLEFT",2,-4);back:SetAlpha(.6)
    local ring=texture(b,"ring","OVERLAY","Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(54,54);ring:ClearAllPoints();ring:SetPoint("TOPLEFT",0,0)
    local glow=texture(b,"glow","HIGHLIGHT","Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    glow:SetAllPoints(b);glow:SetBlendMode("ADD")
    b.icon:SetSize(20,20);b.icon:ClearAllPoints();b.icon:SetPoint("TOPLEFT",s.down and 8 or 6,s.down and -8 or -6)
    b:SetAlpha(s.disabled and .45 or 1)
end

-- Menus use the game's own dropdown lists.
local host
local function convert(items,spec)
    local list={}
    for _,item in ipairs(items) do
        local plain=spec.selected==nil
        local info={text=item.separator and " " or item.label,notCheckable=plain or nil}
        if item.separator or item.title then
            info.isTitle=true
        else
            info.disabled=item.disabled and true or nil
            if item.danger then info.colorCode="|cffff4040" end
            if item.children then
                info.hasArrow=true
                info.menuList=convert(item.children,spec)
            else
                if not plain then info.checked=item.value==spec.selected end
                info.func=function() CloseDropDownMenus();spec.onPick(item) end
            end
        end
        list[#list+1]=info
    end
    return list
end
-- The game's lists do not close on a click elsewhere: an invisible screen-wide
-- button under them does it (a second click on the dropdown included).
local catcher,hooked
local function dismissOnClick()
    local list=DropDownList1
    if not list then return end
    if not catcher then
        catcher=UI.Frame("Button",nil,UIParent)
        catcher:SetAllPoints(UIParent)
        catcher:SetFrameStrata("FULLSCREEN")
        catcher:RegisterForClicks("LeftButtonUp","RightButtonUp")
        catcher:SetScript("OnClick",function() S.closeMenus() end)
    end
    if not hooked then hooked=true;list:HookScript("OnHide",function() catcher:Hide() end) end
    for level=1,(UIDROPDOWNMENU_MAXLEVELS or 2) do
        local frame=_G["DropDownList"..level]
        if frame then frame:SetFrameStrata("FULLSCREEN_DIALOG") end
    end
    catcher:Show()
end
function S.openMenu(spec)
    if not host then host=UI.Frame("Frame",UI.NextName("Menu"),UIParent,"UIDropDownMenuTemplate") end
    local list=convert(spec.items,spec)
    if spec.title then table.insert(list,1,{text=spec.title,isTitle=true,notCheckable=true}) end
    EasyMenu(list,host,spec.cursor and "cursor" or spec.anchor,0,0,"MENU")
    dismissOnClick()
end
function S.closeMenus()
    if CloseDropDownMenus then CloseDropDownMenus() end
    if catcher then catcher:Hide() end
end

-- Confirmations use the game's StaticPopup.
function S.confirm(spec)
    StaticPopupDialogs.KIKITA_CONFIRM={
        text=spec.title and (spec.title.."\n\n"..spec.text) or spec.text,
        button1=spec.acceptLabel,button2=CANCEL,
        OnAccept=spec.onAccept,OnCancel=spec.onCancel,
        timeout=0,whileDead=1,hideOnEscape=1,
    }
    StaticPopup_Show("KIKITA_CONFIRM")
end

end

do
local UI=KikitaUI

-- Every clickable text control is this one. style: button, segment, tab, close, key.
local function newButton(parent,opts)
    local h=opts.height or UI.CtrlH(opts.size)
    local iconName=opts.iconName
    local iconOnly=opts.iconOnly or ((opts.iconTex or iconName) and not opts.label)
    local b=UI.Frame("Button",nil,parent)
    b:SetSize(opts.width or (iconOnly and h or 120),h)
    local s,paint=UI.Widget(b,"button",{style=opts.style or "button",variant=opts.variant,size=opts.size,iconOnly=iconOnly})
    local over=UI.Overlay(b,2)
    b.label=over:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b.label:SetJustifyH("CENTER");b.label:SetJustifyV("MIDDLE");b.label:SetHeight(16)
    if opts.iconTex or iconName then
        b.icon=over:CreateTexture(nil,"OVERLAY")
        if opts.iconTex then b.icon:SetTexture(opts.iconTex) else UI.SetIconTexture(b.icon,iconName) end
        b.icon:SetSize(16,16)
    end
    if s.style=="key" then
        b.hint=over:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
        b.hint.kuiObject="GameFontDisableSmall"
        b.hint:SetPoint("RIGHT",b,"RIGHT",-13,0)
    end
    local text=opts.label or ""
    local function layout()
        local width=b:GetWidth()
        b.label:ClearAllPoints()
        if s.style=="nav" then
            b.label:SetJustifyH("LEFT")
            b.label:SetWidth(math.max(1,width-(b.icon and 48 or 22)))
            b.label:SetPoint("LEFT",b,"LEFT",b.icon and 37 or 11,0);b.label:Show()
            if b.icon then b.icon:ClearAllPoints();b.icon:SetPoint("LEFT",b,"LEFT",11,0);b.icon:SetSize(16,16) end
        elseif b.hint then
            b.label:SetJustifyH("LEFT")
            b.label:SetWidth(math.max(1,width-34-b.hint:GetStringWidth()))
            b.label:SetPoint("LEFT",b,"LEFT",13,0)
        elseif b.icon and (iconOnly or text=="") then
            b.icon:ClearAllPoints();b.icon:SetPoint("CENTER",b,"CENTER",0,0)
            b.label:Hide()
        elseif b.icon then
            -- The client measures inside the width set before: free it first.
            b.label:SetWidth(0)
            b.label:SetWidth(math.min(b.label:GetStringWidth(),math.max(1,width-34)))
            b.label:SetPoint("CENTER",b,"CENTER",10,0);b.label:Show()
            b.icon:ClearAllPoints();b.icon:SetPoint("RIGHT",b.label,"LEFT",-6,0)
        else
            b.label:SetWidth(math.max(1,width-14))
            b.label:SetPoint("CENTER",b,"CENTER",0,0);b.label:Show()
        end
    end
    b.SetText=function(_,value) text=value or "";b.label:SetText(text);layout() end
    b.GetText=function() return text end
    b.SetIcon=function(_,name) iconName=name;UI.SetIconTexture(b.icon,name) end
    b.SetSelected=function(_,v) s.selected=v and true or false;paint() end
    b.SetError=function(_,v) s.error=v and true or false;paint() end
    b:HookScript("OnSizeChanged",function() layout();paint() end)
    UI.Interactive(b,s,paint)
    b:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if opts.onClick then opts.onClick(self,mouse) end
    end)
    b:SetText(text)
    if opts.disabled then s.disabled=true;b:Disable() end
    UI.OnTheme(b,function()
        if iconName then UI.SetIconTexture(b.icon,iconName) end
        paint();layout()
    end)
    if opts.badge then b.badge=UI.WithBadge(b,opts.badge,opts.badgeVariant) end
    return b
end
UI._newButton=newButton

function UI.Button(parent,opts) return newButton(parent,opts or {}) end

function UI.CloseButton(parent,onClick)
    return newButton(parent,{style="close",width=28,height=28,onClick=onClick})
end

-- One row of equal parts; one of them is selected.
function UI.Segmented(parent,options,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH()
    width=width or 360
    frame:SetSize(width,h)
    local _,paint=UI.Widget(frame,"segmented")
    local selected,buttons=value,{}
    local gap,pad=3,4 -- 1px border + 3px padding
    local w=math.floor((width-pad*2-gap*math.max(0,#options-1))/math.max(1,#options))
    local function sync()
        for i,b in ipairs(buttons) do b:SetSelected(options[i][1]==selected) end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=newButton(frame,{style="segment",label=item[2],width=w,height=h-pad*2,onClick=function()
            if selected~=key then selected=key;sync();if onChange then onChange(key) end end
        end})
        b:SetPoint("LEFT",frame,"LEFT",pad+(i-1)*(w+gap),0)
        buttons[i]=b
    end
    frame.buttons=buttons
    frame.SetValue=function(_,v) selected=v;sync() end
    frame.GetValue=function() return selected end
    sync()
    UI.OnTheme(frame,paint)
    return frame
end

-- items: {{value,label,disabled}}. Tabs wrap onto a new line when they do not fit.
function UI.Tabs(parent,items,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    width=width or 360
    local h,gap=UI.CtrlH(),4
    local _,paint=UI.Widget(frame,"tabbar")
    local selected,buttons=value or (items[1] and items[1].value),{}
    local function sync()
        for i,b in ipairs(buttons) do b:SetSelected(items[i].value==selected) end
    end
    local x,y=0,0
    for i,item in ipairs(items) do
        local key=item.value
        local b=newButton(frame,{style="tab",label=item.label,disabled=item.disabled,onClick=function()
            if selected~=key then selected=key;sync();if onChange then onChange(key) end end
        end})
        local w=math.min(width,math.max(60,b.label:GetStringWidth()+28))
        b:SetWidth(w)
        if x>0 and x+w>width then x,y=0,y+h+gap end
        b:SetPoint("TOPLEFT",frame,"TOPLEFT",x,-y)
        x=x+w+gap
        buttons[i]=b
    end
    frame:SetSize(width,y+h+1)
    frame.buttons=buttons
    frame.SetValue=function(_,v) selected=v;sync() end
    frame.GetValue=function() return selected end
    sync()
    UI.OnTheme(frame,paint)
    return frame
end

-- Key binding capture. The consumer checks conflicts and applies the binding.
local function T(...) return KikitaLocale.Shared(...) end
function UI.Keybind(parent,value,onChange,width,title)
    local current=value or ""
    local button,capture
    local function shown() return current~="" and (tostring(current):gsub("(%a)%-","%1 + ")) or T("ui.keyNone") end
    local function describe(key)
        button.hint:SetText(key);button:SetText(title or T("ui.keyTitle"));button.Refresh()
    end
    local function stop()
        button.kui.capturing=false
        button:EnableKeyboard(false)
        button:UnregisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",nil)
        describe(shown())
        if capture then capture:Hide() end
        if UI.cancelCapture==stop then UI.cancelCapture=nil end
    end
    local ignored={LSHIFT=1,RSHIFT=1,LCTRL=1,RCTRL=1,LALT=1,RALT=1,SHIFT=1,CTRL=1,ALT=1,UNKNOWN=1,ENTER=1,NUMPADENTER=1,PRINTSCREEN=1}
    local function captured(key)
        if key=="ESCAPE" then stop();return end
        if ignored[key] then return end
        local prefix=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")
        current=prefix..key
        stop()
        if onChange then onChange(current) end
    end
    button=UI._newButton(parent,{style="key",label=title or T("ui.keyTitle"),width=width or 240,onClick=function()
        if InCombatLockdown() then return end
        if UI.cancelCapture then UI.cancelCapture() end
        UI.cancelCapture=stop
        button.kui.capturing=true;button.kui.error=false
        describe(T("ui.pressKey"))
        button:EnableKeyboard(true)
        button:RegisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",function(_,key) captured(key) end)
        capture:Show()
    end})
    -- Mouse buttons 3-5 are bindable; a left or right click elsewhere cancels.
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
    describe(shown())
    button.SetValue=function(_,key) current=key or "";stop() end
    button.GetValue=function() return current end
    button.CancelCapture=stop
    button:SetScript("OnEvent",stop)
    button:HookScript("OnHide",stop)
    button:EnableKeyboard(false)
    return button
end

-- A sidebar item. opts: {label,icon,badge,active,width,onClick}
function UI.NavItem(parent,opts)
    local b=UI._newButton(parent,{style="nav",label=opts.label,iconTex=opts.icon and UI.hasMedia and UI.MEDIA..opts.icon or nil,
        width=opts.width or 200,onClick=opts.onClick,badge=opts.badge,disabled=opts.disabled})
    if b.badge then
        b.badge:ClearAllPoints();b.badge:SetPoint("RIGHT",b,"RIGHT",-10,0)
        b.label:SetWidth(math.max(1,(opts.width or 200)-(b.icon and 74 or 48)))
    end
    b.SetActive=b.SetSelected
    if opts.active then b:SetActive(true) end
    return b
end

end

do
local UI=KikitaUI

-- The face of the labels; InputBoxTemplate comes with the chat font.
local function labelFace(eb)
    local o=_G.GameFontHighlightSmall
    return (o and o.GetFont and o:GetFont()) or (eb:GetFont())
end

-- Behaviour shared by single and multi line edit boxes.
local function pressed() return IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton") end

local function focusable(box,eb,s,paint)
    -- The client keeps the keyboard in an edit box until Enter or Escape: a
    -- press anywhere else, the game world included, gives it back to the game.
    local held
    eb:SetScript("OnUpdate",function(self)
        if not s.focus then return end
        local down=pressed() and true or false
        if down and not held and not MouseIsOver(box) then self:ClearFocus() end
        held=down
    end)
    eb:SetScript("OnEditFocusGained",function(self) held=true;s.focus=true;UI.State.activeEditBox=self;paint() end)
    eb:SetScript("OnEditFocusLost",function(self)
        s.focus=false
        if UI.State.activeEditBox==self then UI.State.activeEditBox=nil end
        paint()
    end)
    eb:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    box:HookScript("OnHide",function() eb:ClearFocus() end)
end

function UI.ClearAllFocus()
    local eb=UI.State.activeEditBox
    UI.State.activeEditBox=nil
    if eb then eb:ClearFocus() end
end

function UI.Input(parent,width,text,onChange,numeric,size)
    local box=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH(size)
    box:SetSize(width,h)
    local name=UI.NextName("Edit")
    local eb=UI.Frame("EditBox",name,box,"InputBoxTemplate")
    local pieces={_G[name.."Left"],_G[name.."Middle"],_G[name.."Right"]}
    local font,fontSize,flags=eb:GetFont()
    local r,g,b,a=eb:GetTextColor()
    local s={}
    eb:SetAutoFocus(false)
    if numeric then eb:SetNumeric(true);eb:SetJustifyH("CENTER") end
    eb:SetText(text or "")
    local inset=0
    local function paint()
        local native=UI.IsNative()
        for _,piece in pairs(pieces) do if native then piece:Show() else piece:Hide() end end
        eb:ClearAllPoints()
        if native then
            UI.Isolate(box,"native")
            if box.kuiBackdrop then box:SetBackdrop(nil);box.kuiBackdrop=false end
            eb:SetSize(box:GetWidth()-inset,math.max(20,h-8));eb:SetPoint("LEFT",box,"LEFT",inset+4,0)
            eb:SetTextInsets(4,6,0,0)
            eb:SetFont(font,fontSize,flags or "");eb:SetTextColor(r or 1,g or 1,b or 1,s.error and .7 or a or 1)
            eb:SetShadowOffset(1,-1)
            box:SetAlpha(s.disabled and .5 or 1)
        else
            UI.Isolate(box,"kikita")
            UI.Skins.kikita.field(box,s)
            eb:SetPoint("TOPLEFT",box,"TOPLEFT",11+inset,-4);eb:SetPoint("BOTTOMRIGHT",box,"BOTTOMRIGHT",-11,4)
            eb:SetTextInsets(0,0,0,0);eb:SetFontObject("GameFontHighlightSmall")
            UI.Skins.kikita.font(eb,13,false,labelFace(eb))
            local c=UI.Pal().textMain
            eb:SetTextColor(c[1],c[2],c[3],1);eb:SetShadowOffset(0,0)
        end
    end
    box.Refresh=paint
    box:HookScript("OnSizeChanged",paint)
    focusable(box,eb,s,paint)
    eb:SetScript("OnEnterPressed",function(self) self:ClearFocus();if box.onEnter then box.onEnter(self:GetText()) end end)
    eb:SetScript("OnTextChanged",function(self,user)
        if user and onChange then onChange(self:GetText()) end
        if box.onText then box.onText(self:GetText()) end
    end)
    box.editBox=eb
    for _,method in ipairs({"SetText","GetText","SetFocus","ClearFocus","SetMaxLetters","SetNumeric","HighlightText"}) do
        local key=method
        box[key]=function(_,...) return eb[key](eb,...) end
    end
    box.SetError=function(_,v) s.error=v and true or false;paint() end
    box.SetEnabled=function(_,v)
        s.disabled=not v
        if v then eb:EnableMouse(true) else eb:ClearFocus();eb:EnableMouse(false) end
        paint()
    end
    box.SetLeftInset=function(_,v) inset=v;paint() end
    UI.OnTheme(box,paint)
    return box
end

-- Input with a magnifier, a placeholder and a clear button.
function UI.Search(parent,width,placeholder,onChange)
    local box
    box=UI.Input(parent,width,"",onChange)
    local over=UI.Overlay(box,4)
    local hint=UI.Label(over,placeholder or SEARCH,13,"textMuted","GameFontDisableSmall")
    hint:SetPoint("LEFT",box,"LEFT",35,0)
    local clear=UI.Button(over,{label="x",variant="ghost",width=24,height=22,onClick=function()
        box:SetText("");box:SetFocus()
        if onChange then onChange("") end
    end})
    clear:SetPoint("RIGHT",box,"RIGHT",-3,0)
    local function sync(text)
        if (text or box:GetText() or "")=="" then hint:Show();clear:Hide() else hint:Hide();clear:Show() end
    end
    local _,paint=UI.Widget(over,"search")
    box.onText=sync
    box.clear,box.hint=clear,hint
    box:SetLeftInset(24)
    UI.OnTheme(over,paint)
    sync("")
    return box
end

function UI.TextArea(parent,width,minHeight,maxHeight,text,onChange)
    local box=UI.Frame("Frame",nil,parent)
    box:SetSize(width,minHeight)
    local scroll=UI.Scroll(box,width-16,minHeight-16,6)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT",11,-9);scroll:SetPoint("BOTTOMRIGHT",-11,9)
    local eb=UI.Frame("EditBox",nil,scroll.scroll)
    eb:SetMultiLine(true);eb:SetAutoFocus(false)
    eb:SetFontObject("GameFontHighlightSmall")
    eb:SetWidth(width-22);eb:SetText(text or "");eb:SetMaxLetters(65536)
    local function resize()
        local lines=1
        for _ in (eb:GetText() or ""):gmatch("\n") do lines=lines+1 end
        box:SetHeight(math.max(minHeight,math.min(maxHeight,lines*16+18)))
        eb:SetWidth(width-22)
        scroll.scroll:UpdateScrollChildRect();scroll:SyncScroll()
        if (scroll.scroll:GetVerticalScrollRange() or 0)>1 then
            eb:SetWidth(width-(UI.Skin().nativeScrollbar and 46 or 33));scroll.scroll:UpdateScrollChildRect()
        end
    end
    local s,paintField=UI.Widget(box,"field")
    local ready=false
    local function paint()
        paintField()
        UI.StockFont(eb,"GameFontHighlightSmall")
        if not UI.IsNative() then
            UI.Skins.kikita.font(eb,12,false,labelFace(eb))
            local c=UI.Pal().textMain
            eb:SetTextColor(c[1],c[2],c[3],1);eb:SetShadowOffset(0,0)
        end
        if ready then resize() end
    end
    focusable(box,eb,s,paint)
    eb:SetScript("OnTextChanged",function(self,user) if user and onChange then onChange(self:GetText()) end;resize() end)
    eb:SetScript("OnCursorChanged",function(_,_,y,_,h)
        if not y or not h then return end
        local sf=scroll.scroll
        local cur=sf:GetVerticalScroll() or 0
        if -y<cur then sf:SetVerticalScroll(math.max(0,-y))
        elseif -y+h>cur+(sf:GetHeight() or 0) then sf:SetVerticalScroll(-y+h-(sf:GetHeight() or 0)) end
    end)
    box.editBox,box.scroll=eb,scroll
    box:EnableMouse(true);box:SetScript("OnMouseDown",function() eb:SetFocus() end)
    scroll:SetContent(eb)
    UI.OnTheme(box,paint)
    ready=true;resize()
    return box
end

end

do
local UI=KikitaUI

-- Check box, radio button and switch: the whole row is clickable.
local function toggle(parent,label,checked,onChange,kind)
    local row=UI.Frame("Button",nil,parent)
    local gap=kind=="switch" and 44 or 24
    local s,paint=UI.Widget(row,"check",{type=kind,checked=checked and true or false})
    row.mark=UI.Frame("Frame",nil,row)
    row.mark:SetPoint("LEFT",row,"LEFT",0,0)
    row.label=UI.Overlay(row,3):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    row.label.kuiObject="GameFontHighlightSmall"
    row.label:SetText(label or "")
    row.label:SetPoint("LEFT",row,"LEFT",gap,0)
    row:SetSize(gap+math.max(90,row.label:GetStringWidth()+8),24)
    UI.Interactive(row,s,paint)
    row:SetScript("OnClick",function()
        UI.CloseAllMenus()
        local v
        if kind=="radio" then v=true else v=not s.checked end
        if s.checked~=v or s.partial then s.partial=false;s.checked=v;paint();if onChange then onChange(v) end end
    end)
    row.SetChecked=function(_,v) s.checked=v and true or false;s.partial=false;paint() end
    row.SetPartial=function(_,v) s.partial=v and true or false;paint() end
    row.GetChecked=function() return s.checked end
    UI.OnTheme(row,function()
        paint()
        row:SetSize(gap+math.max(90,row.label:GetStringWidth()+8),24)
    end)
    return row
end
function UI.Check(parent,label,checked,onChange,radio) return toggle(parent,label,checked,onChange,radio and "radio" or "check") end
function UI.Radio(parent,label,checked,onChange) return toggle(parent,label,checked,onChange,"radio") end
function UI.Switch(parent,label,checked,onChange) return toggle(parent,label,checked,onChange,"switch") end

-- One and two thumb sliders share geometry; the skin only paints.
local function slider(parent,width,label,minV,maxV,step,lo,hi,onChange)
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,56)
    local title=UI.Label(frame,label,13,"textMain","GameFontNormalSmall")
    title:SetPoint("LEFT",frame,"TOPLEFT",0,-11)
    local value=UI.Label(frame,"",12,"textMain","GameFontHighlightSmall")
    value:SetPoint("TOPRIGHT",frame,"TOPRIGHT",0,0)
    frame.value=value
    local bar=UI.Frame("Frame",nil,frame)
    bar:SetSize(width,28);bar:SetPoint("BOTTOMLEFT",frame,"BOTTOMLEFT",0,0)
    local s,paint=UI.Widget(frame,"slider",{from=0,to=0})
    frame.bar,frame.thumbs=bar,{}
    local function clamp(v)
        v=tonumber(v) or minV
        return math.max(minV,math.min(maxV,math.floor((v-minV)/step+.5)*step+minV))
    end
    lo=clamp(lo);if hi then hi=math.max(lo,clamp(hi)) end
    local function size() return UI.Skin().thumbSize end
    local function x(v) return (v-minV)/math.max(1,maxV-minV)*math.max(0,width-size()) end
    local function sync()
        local n=size()
        for i,t in ipairs(frame.thumbs) do
            t:SetSize(n,n);t:ClearAllPoints();t:SetPoint("LEFT",bar,"LEFT",x(i==1 and lo or hi),0)
        end
        s.from=hi and x(lo)+n/2 or 0
        s.to=(hi and x(hi) or x(lo))+n/2
        value:SetText(hi and (lo.."–"..hi) or tostring(lo))
        paint()
    end
    local function notify() if onChange then onChange(lo,hi) end end
    local dragging
    local function update(which)
        local left=bar:GetLeft()
        if not left or s.disabled then return end
        local n=size()
        local cx=GetCursorPosition()/bar:GetEffectiveScale()
        local v=clamp(minV+math.max(0,math.min(1,(cx-left-n/2)/math.max(1,width-n)))*(maxV-minV))
        local a,b=lo,hi
        -- Both thumbs on one value: the drag direction picks which one moves.
        if dragging=="either" then
            if v<lo then dragging=1 elseif v>hi then dragging=2 else return end
        end
        which=dragging or which
        if which==2 then hi=math.max(lo,v) else lo=hi and math.min(v,hi) or v end
        if lo~=a or hi~=b then sync();notify() end
    end
    local function release(self) dragging=nil;self:SetScript("OnUpdate",nil) end
    for i=1,hi and 2 or 1 do
        local t=UI.Frame("Button",nil,bar)
        t:SetFrameLevel(bar:GetFrameLevel()+3)
        t:HookScript("OnMouseDown",function(self)
            if s.disabled then return end
            dragging=(hi and lo==hi) and "either" or i
            update(i);self:SetScript("OnUpdate",function() update(i) end)
        end)
        t:SetScript("OnMouseUp",release)
        t:HookScript("OnHide",release)
        frame.thumbs[i]=t
    end
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown",function()
        local left=bar:GetLeft()
        if not left then return end
        local cx=GetCursorPosition()/bar:GetEffectiveScale()-left-size()/2
        update(hi and (math.abs(cx-x(lo))>=math.abs(cx-x(hi))) and 2 or 1)
    end)
    -- Mouse wheel moves a single slider by one step.
    if not hi then
        bar:EnableMouseWheel(true)
        bar:SetScript("OnMouseWheel",function(_,delta)
            if s.disabled then return end
            local v=clamp(lo+(delta>0 and step or -step))
            if v~=lo then lo=v;sync();notify() end
        end)
        frame.SetValue=function(_,v) lo=clamp(v);sync() end
        frame.GetValue=function() return lo end
    else
        frame.SetValues=function(_,a,b) lo=clamp(a);hi=math.max(lo,clamp(b));sync() end
        frame.GetValues=function() return lo,hi end
    end
    frame.SetEnabled=function(_,v) s.disabled=not v;paint() end
    UI.OnTheme(frame,sync)
    return frame
end
function UI.Slider(parent,width,label,minV,maxV,step,value,onChange)
    return slider(parent,width,label,minV,maxV,step,value,nil,onChange)
end
function UI.RangeSlider(parent,width,label,minV,maxV,lo,hi,onChange)
    return slider(parent,width,label,minV,maxV,1,lo,hi,onChange)
end

end

do
local UI=KikitaUI
local function T(...) return KikitaLocale.Shared(...) end

function UI.CloseAllMenus()
    for _,skin in pairs(UI.Skins) do skin.closeMenus() end
end

-- items: {label, value, func, disabled, danger, separator, title, children}
-- Opens at the cursor when owner is nil. onPick(item) runs after item.func.
function UI.Menu(owner,title,items,onPick)
    UI.CloseAllMenus()
    UI.Skin().openMenu({
        anchor=owner,cursor=owner==nil,title=title,items=items,
        onPick=function(item)
            if item.func then item.func(item) end
            if onPick then onPick(item) end
        end,
    })
end

local function find(items,value)
    for _,item in ipairs(items) do
        if item.children then
            local label=find(item.children,value)
            if label then return label end
        elseif item.value==value then return item.label end
    end
end

function UI.Dropdown(parent,width,value,onSelect,items)
    local data,selected=items or {},value
    local trigger=UI.Frame("Button",nil,parent)
    trigger:SetSize(width,UI.CtrlH())
    local s,paint=UI.Widget(trigger,"dropdown")
    trigger.label=UI.Overlay(trigger,3):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    trigger.label.kuiObject="GameFontHighlightSmall"
    trigger.label:SetPoint("LEFT",trigger,"LEFT",12,0)
    trigger.label:SetWidth(math.max(20,width-48));trigger.label:SetHeight(16);trigger.label:SetJustifyH("LEFT")
    local function sync() trigger.label:SetText(find(data,selected) or tostring(selected or T("ui.choose"))) end
    UI.Interactive(trigger,s,paint)
    local function pick(item)
        selected=item.value;sync()
        if onSelect then onSelect(item.value) end
    end
    trigger:SetScript("OnClick",function(self)
        local open=UI.State.activePopover and UI.State.popoverOwner==self
        UI.CloseAllMenus()
        if open then return end
        UI.State.popoverOwner=self
        UI.Skin().openMenu({anchor=self,items=data,selected=selected,width=width,onPick=pick})
    end)
    trigger:HookScript("OnHide",function() if UI.State.popoverOwner==trigger then UI.CloseAllMenus() end end)
    trigger.SetValue=function(_,v) selected=v;sync() end
    trigger.GetValue=function() return selected end
    trigger.SetItems=function(_,nodes) data=nodes or {};sync();UI.CloseAllMenus() end
    sync()
    UI.OnTheme(trigger,paint)
    return trigger
end

end

do
local UI=KikitaUI

-- The scroll child stays attached to the same ScrollFrame in every theme.
-- UIPanelScrollFrameTemplate supplies the native arrows, track and thumb.
function UI.Scroll(parent,width,height,trackWidth)
    trackWidth=trackWidth or 8
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width or 200,height or 100)
    local sf=UI.Frame("ScrollFrame",UI.NextName("Scroll"),frame,"UIPanelScrollFrameTemplate")
    local bar=_G[sf:GetName().."ScrollBar"]
    local up=_G[sf:GetName().."ScrollBarScrollUpButton"]
    local down=_G[sf:GetName().."ScrollBarScrollDownButton"]
    local track=UI.Frame("Frame",nil,frame)
    track:SetWidth(trackWidth);track:SetPoint("TOPRIGHT",0,-2);track:SetPoint("BOTTOMRIGHT",0,2)
    local thumb=UI.Frame("Button",nil,track)
    thumb:SetWidth(trackWidth);thumb:SetHeight(24)
    frame.scroll,frame.track,frame.thumb=sf,track,thumb
    local s,paint=UI.Widget(frame,"scroll")
    local syncing,mode=false,nil
    local function sync()
        if syncing then return end
        syncing=true
        local max=sf:GetVerticalScrollRange() or 0
        local cur=math.max(0,math.min(max,sf:GetVerticalScroll() or 0))
        local overflow=max>1
        local nextMode=not overflow and "none" or UI.Skin().nativeScrollbar and "native" or "custom"
        if mode~=nextMode then
            mode=nextMode
            sf:ClearAllPoints();sf:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0)
            sf:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",nextMode=="native" and -24 or nextMode=="custom" and -(trackWidth+4) or 0,0)
        end
        sf:EnableMouseWheel(overflow)
        if cur~=(sf:GetVerticalScroll() or 0) then sf:SetVerticalScroll(cur) end
        if bar then
            if nextMode=="native" then
                bar:Show();bar:SetMinMaxValues(0,max);bar:SetValueStep(14)
                if bar:GetValue()~=cur then bar:SetValue(cur) end
                if up then if cur<=.5 then up:Disable() else up:Enable() end end
                if down then if cur>=max-.5 then down:Disable() else down:Enable() end end
            else bar:Hide() end
        end
        if nextMode=="custom" then
            track:Show()
            local h,view=track:GetHeight() or 0,sf:GetHeight() or 0
            local size=math.max(20,math.min(h,h*view/math.max(1,view+max)))
            thumb:SetHeight(size);thumb:ClearAllPoints()
            thumb:SetPoint("TOP",track,"TOP",0,-(h-size)*math.max(0,math.min(1,cur/max)))
        else track:Hide() end
        syncing=false
    end
    local function to(value) sf:SetVerticalScroll(math.max(0,math.min(sf:GetVerticalScrollRange() or 0,value))) end
    if bar then bar:SetScript("OnValueChanged",function(_,v) if not syncing then sf:SetVerticalScroll(v or 0) end end) end
    frame.SetContent=function(_,child) sf:SetScrollChild(child);sf:UpdateScrollChildRect();sync() end
    frame.SyncScroll=sync
    frame.ScrollTo=function(_,value) to(value);sync() end
    sf:SetScript("OnScrollRangeChanged",sync)
    sf:SetScript("OnVerticalScroll",function() sync();if frame.onScroll then frame.onScroll(sf:GetVerticalScroll()) end end)
    sf:SetScript("OnMouseWheel",function(_,delta) to((sf:GetVerticalScroll() or 0)-delta*28);sync() end)
    local function cursor() local _,y=GetCursorPosition();return y/track:GetEffectiveScale() end
    track:EnableMouse(true)
    track:SetScript("OnMouseDown",function()
        local top,h=track:GetTop(),track:GetHeight()-thumb:GetHeight()
        if not top or h<=0 then return end
        to((top-cursor()-thumb:GetHeight()/2)/h*(sf:GetVerticalScrollRange() or 0))
    end)
    local function release(self) self:SetScript("OnUpdate",nil) end
    thumb:HookScript("OnMouseDown",function(self)
        local start,from=cursor(),sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate",function()
            local h=track:GetHeight()-thumb:GetHeight()
            if h>0 then to(from+(start-cursor())/h*(sf:GetVerticalScrollRange() or 0)) end
        end)
    end)
    thumb:SetScript("OnMouseUp",release)
    thumb:HookScript("OnHide",release)
    thumb:HookScript("OnEnter",function() s.hover=true;paint() end)
    thumb:HookScript("OnLeave",function() s.hover=false;paint() end)
    UI.OnTheme(frame,function() paint();sync() end)
    return frame
end

end

do
local UI=KikitaUI
local ROW=28

-- A scrolling body with only as many row frames as fit: any number of items, bounded frames.
local function virtualRows(parent,width,height,create,update)
    local scroll=UI.Scroll(parent,width,height)
    local content=UI.Frame("Frame",nil,scroll.scroll)
    content:SetSize(width-26,1)
    scroll:SetContent(content)
    local rows,data={},{}
    local visible=math.ceil(height/ROW)+1
    local function render()
        local offset=math.max(0,scroll.scroll:GetVerticalScroll() or 0)
        local first=math.floor(offset/ROW)
        for i=1,visible do
            local index=first+i
            local item=data[index]
            local row=rows[i]
            if item then
                if not row then row=create(content,width-26);rows[i]=row end
                row:ClearAllPoints();row:SetPoint("TOPLEFT",content,"TOPLEFT",0,-(index-1)*ROW)
                update(row,item,index)
                row:Show()
            elseif row then row:Hide() end
        end
    end
    scroll.onScroll=render
    scroll.SetData=function(_,items)
        data=items
        content:SetSize(width-26,math.max(1,#data*ROW))
        scroll.scroll:UpdateScrollChildRect()
        scroll:ScrollTo(scroll.scroll:GetVerticalScroll() or 0)
        render()
    end
    scroll.Render=render
    scroll.Resize=function(_,w,h)
        width,height=w,h
        visible=math.ceil(h/ROW)+1
        scroll:SetSize(w,h)
        content:SetSize(w-26,math.max(1,#data*ROW))
        for i,row in ipairs(rows) do row:SetWidth(w-26);if i>visible then row:Hide() end end
        scroll.scroll:UpdateScrollChildRect()
        scroll:ScrollTo(scroll.scroll:GetVerticalScroll() or 0)
        render()
    end
    scroll.rows=rows
    return scroll
end

-- A row is a button that reports click, double click and right click.
local function newRow(content,width,events)
    local row=UI.Frame("Button",nil,content)
    row:SetSize(width,ROW-1)
    row:RegisterForClicks("LeftButtonUp","RightButtonUp")
    local s,paint=UI.Widget(row,"row")
    row.paint=paint
    row.label=UI.Overlay(row,2):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    row.label.kuiObject="GameFontHighlightSmall"
    UI.Interactive(row,s,paint)
    UI.OnTheme(row,function()
        paint()
        if row.cells then for i=2,#row.cells do UI.Text(row.cells[i]) end end
    end)
    row:SetScript("OnClick",function(self,mouse) UI.CloseAllMenus();events(self,mouse=="RightButton" and "menu" or "select") end)
    row:SetScript("OnDoubleClick",function(self) events(self,"open") end)
    return row
end

-- items: {value,label,hint,disabled}. opts: onMenu(item,row), onOpen(item).
function UI.List(parent,width,height,items,onSelect,opts)
    opts=opts or {}
    local selected,data=opts.value,items or {}
    local list
    local function event(row,what)
        local item=row.item
        if item.disabled then return end
        selected=item.value;list:Render()
        if what=="select" and onSelect then onSelect(item.value,item)
        elseif what=="menu" and opts.onMenu then opts.onMenu(item,row)
        elseif what=="open" and opts.onOpen then opts.onOpen(item) end
    end
    list=virtualRows(parent,width,height,function(content,w)
        local row=newRow(content,w,event)
        row.label:SetPoint("LEFT",row,"LEFT",9,0);row.label:SetJustifyH("LEFT");row.label:SetHeight(14)
        row.hint=UI.Overlay(row,2):CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
        row.hint.kuiObject="GameFontDisableSmall"
        row.hint:SetPoint("RIGHT",row,"RIGHT",-9,0)
        return row
    end,function(row,item)
        row.item=item
        row.hint:SetText(item.hint or "")
        row.label:SetText(item.label or "")
        row.label:SetWidth(math.max(20,row:GetWidth()-26-row.hint:GetStringWidth()))
        row.kui.selected=item.value==selected
        row.kui.disabled=item.disabled and true or false
        row.paint()
    end)
    list.SetItems=function(_,nodes) data=nodes or {};list:SetData(data) end
    list.SetValue=function(_,v) selected=v;list:Render() end
    list.GetValue=function() return selected end
    list:SetData(data)
    return list
end

-- columns: {key,title,width,align,grow,color=function(row) return {r,g,b} end}. grow: share of
-- the extra width after Resize (1 for columns without a width, 0 for the others). rows: {{id,<key>=value}}. Clicking a header sorts.
function UI.Table(parent,width,height,columns,rows,onSelect,opts)
    opts=opts or {}
    local frame=UI.Frame("Frame",nil,parent)
    frame:SetSize(width,height)
    local source=rows or {}
    local sortKey,ascending,selected=opts.sortKey,opts.ascending~=false,nil
    local headers,body={},nil
    local fixed,flexible=0,0
    for _,c in ipairs(columns) do if c.width then fixed=fixed+c.width else flexible=flexible+1 end end
    local base,widths,grow,weight={},{},{},0
    for i,c in ipairs(columns) do
        base[i]=c.width or math.max(40,math.floor((width-26-fixed)/math.max(1,flexible)))
        widths[i],grow[i]=base[i],c.grow or (c.width and 0 or 1)
        weight=weight+grow[i]
    end
    local function place(row)
        local offset=0
        for i=1,#columns do
            local cell=row.cells[i]
            cell:SetPoint("LEFT",row,"LEFT",offset+8,0);cell:SetWidth(widths[i]-12)
            offset=offset+widths[i]
        end
    end
    local function sorted()
        local out={}
        for i,row in ipairs(source) do out[i]=row end
        if sortKey then
            table.sort(out,function(a,b)
                local x,y=a[sortKey],b[sortKey]
                if x==y then return tostring(a.id)<tostring(b.id) end
                if type(x)~=type(y) then x,y=tostring(x),tostring(y) end
                if ascending then return x<y end
                return y<x
            end)
        end
        return out
    end
    local function refresh()
        for i,h in ipairs(headers) do
            h.kui.sorted=columns[i].key==sortKey
            h.kui.ascending=ascending
            h.Refresh()
        end
        body:SetData(sorted())
    end
    local x=0
    for i,column in ipairs(columns) do
        local h=UI.Frame("Button",nil,frame)
        h:SetSize(widths[i],ROW);h:SetPoint("TOPLEFT",frame,"TOPLEFT",x,0)
        h.title=column.title
        local s,paint=UI.Widget(h,"header")
        h.label=UI.Overlay(h,2):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        h.label.kuiObject="GameFontHighlightSmall"
        h.label:SetPoint("LEFT",h,"LEFT",8,0);h.label:SetWidth(widths[i]-22);h.label:SetHeight(14);h.label:SetJustifyH("LEFT")
        h.label:SetText(column.title)
        h.sort=UI.Frame("Frame",nil,h);h.sort:SetSize(10,10);h.sort:SetPoint("RIGHT",h,"RIGHT",-6,0)
        UI.Interactive(h,s,paint)
        h:SetScript("OnClick",function()
            if sortKey==column.key then ascending=not ascending else sortKey,ascending=column.key,true end
            refresh()
        end)
        UI.OnTheme(h,paint)
        headers[i]=h
        x=x+widths[i]
    end
    -- Data colors (a class, a quality) survive repaints and theme changes.
    local function tint(row)
        for i,column in ipairs(columns) do
            local c=column.color and row.item and column.color(row.item)
            if c then row.cells[i]:SetTextColor(c[1],c[2],c[3],1) end
        end
    end
    local function event(row,what)
        selected=row.item.id;body:Render()
        if what=="select" and onSelect then onSelect(row.item)
        elseif what=="menu" and opts.onMenu then opts.onMenu(row.item,row)
        elseif what=="open" and opts.onOpen then opts.onOpen(row.item) end
    end
    body=virtualRows(frame,width,height-ROW,function(content,w)
        local row=newRow(content,w,event)
        row.cells={row.label}
        for i,column in ipairs(columns) do
            local cell=row.cells[i]
            if not cell then
                cell=row.label:GetParent():CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
                cell.kuiObject="GameFontHighlightSmall"
                row.cells[i]=cell
            end
            cell:SetHeight(14)
            cell:SetJustifyH(column.align or "LEFT")
        end
        place(row)
        for _,event in ipairs({"OnEnter","OnLeave","OnMouseDown","OnMouseUp"}) do row:HookScript(event,tint) end
        UI.OnTheme(row,function() tint(row) end)
        return row
    end,function(row,item)
        row.item=item
        for i,column in ipairs(columns) do row.cells[i]:SetText(tostring(item[column.key] or "")) end
        row.kui.selected=item.id==selected
        row.paint()
        for i=2,#columns do UI.Text(row.cells[i],nil,row.label.kuiSize) end
        tint(row)
    end)
    body:SetPoint("TOPLEFT",frame,"TOPLEFT",0,-ROW)
    frame.body,frame.headers=body,headers
    local initial=width
    frame.Resize=function(_,w,h)
        frame:SetSize(w,h)
        local extra,at=math.max(0,w-initial),0
        for i,header in ipairs(headers) do
            widths[i]=base[i]+(weight>0 and math.floor(extra*grow[i]/weight) or 0)
            header:SetWidth(widths[i]);header:ClearAllPoints();header:SetPoint("TOPLEFT",frame,"TOPLEFT",at,0)
            header.label:SetWidth(widths[i]-22)
            header.Refresh()
            at=at+widths[i]
        end
        for _,row in ipairs(body.rows) do place(row) end
        body:Resize(w,h-ROW)
    end
    frame.SetRows=function(_,nodes) source=nodes or {};refresh() end
    frame.GetSelected=function() return selected end
    frame.SetSort=function(_,key,asc) sortKey,ascending=key,asc~=false;refresh() end
    refresh()
    return frame
end

-- Dresses an item button the game itself drives (bag slots), so using, equipping
-- and dragging stay the game's own. Only textures change: no script is replaced.
function UI.ItemFrame(b)
    local s,paint=UI.Widget(b,"itemframe",{empty=true})
    -- state: {empty,quality,selected,pinned}
    b.SetState=function(_,state)
        s.empty,s.quality,s.selected,s.pinned=state.empty,state.quality,state.selected,state.pinned
        paint()
    end
    b:HookScript("OnEnter",function() s.hover=true;paint() end)
    b:HookScript("OnLeave",function() s.hover=false;paint() end)
    b:HookScript("OnHide",function() s.hover=false end)
    UI.OnTheme(b,paint)
    return b
end

-- A bag sized item button. It only shows an item and reports clicks.
function UI.ItemSlot(parent,onClick,onMenu)
    local b=UI.Frame("Button",nil,parent)
    b:SetSize(37,37)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    local s,paint=UI.Widget(b,"itemslot",{empty=true})
    local over=UI.Overlay(b,2)
    local icon=over:CreateTexture(nil,"ARTWORK")
    icon:SetPoint("TOPLEFT",b,"TOPLEFT",3,-3);icon:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-3,3)
    local count=over:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
    count:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-3,3)
    b.icon,b.count=icon,count
    UI.Interactive(b,s,paint)
    -- item: {texture,count,quality,link,locked,error} or nil for an empty slot
    b.SetItem=function(_,item)
        b.item=item
        s.empty=not item
        s.quality=item and item.quality
        s.locked=item and item.locked
        s.error=item and item.error
        if item and item.texture then icon:SetTexture(item.texture);icon:Show() else icon:Hide() end
        count:SetText(item and item.count and item.count>1 and tostring(item.count) or "")
        paint()
    end
    b.SetSelected=function(_,v) s.selected=v and true or false;paint() end
    b:HookScript("OnEnter",function(self)
        local item=self.item
        if item and item.link then
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(item.link)
            GameTooltip:Show()
        end
    end)
    b:HookScript("OnLeave",function() GameTooltip:Hide() end)
    b:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if mouse=="RightButton" then if onMenu then onMenu(self.item,self) end
        elseif onClick then onClick(self.item,self) end
    end)
    b:SetItem(nil)
    UI.OnTheme(b,paint)
    return b
end

end

do
local UI=KikitaUI

local function labelled(parent,role,text,variant)
    local f=UI.Frame("Frame",nil,parent)
    local s,paint=UI.Widget(f,role,{variant=variant})
    f.label=UI.Overlay(f,2):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    f.label.kuiObject="GameFontHighlightSmall"
    f.label:SetText(text or "")
    return f,s,paint
end

function UI.Pill(parent,text,variant)
    local f,s,paint=labelled(parent,"pill",text,variant)
    f.label:SetPoint("CENTER",f,"CENTER",0,0)
    local function fit() f:SetSize(math.max(24,math.ceil(f.label:GetStringWidth())+20),24) end
    f.Set=function(_,t,v) f.label:SetText(t or "");s.variant=v or s.variant;fit();paint() end
    UI.OnTheme(f,function() paint();fit() end)
    return f
end

-- A message block that grows with its wrapped text.
function UI.Alert(parent,width,text,variant,opts)
    local f,s,paint=labelled(parent,"alert",text,variant)
    f.label:SetJustifyH("LEFT")
    opts=opts or {}
    if opts.title then
        f.title=UI.Overlay(f,2):CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        f.title.kuiObject="GameFontNormalSmall"
        f.title:SetJustifyH("LEFT");f.title:SetText(opts.title)
    end
    if opts.action then
        f.action=UI.Button(f,{label=opts.action.label,size="sm",width=90,onClick=opts.action.onClick})
        f.action:SetPoint("RIGHT",f,"RIGHT",-8,0)
    end
    local function fit()
        f:SetSize(f:GetWidth(),math.max(opts.action and 44 or 36,(f.label:GetStringHeight() or 12)+(f.title and 42 or 24)))
    end
    f.Set=function(_,t,v) f.label:SetText(t or "");s.variant=v or s.variant;paint();fit() end
    f:SetSize(width,36)
    UI.OnTheme(f,function() paint();fit() end)
    return f
end

function UI.WithBadge(target,count,variant)
    local f,_,paint=labelled(target,"badge","",variant)
    f:SetSize(18,18);f:SetPoint("TOPRIGHT",target,"TOPRIGHT",6,6)
    f:SetFrameLevel(target:GetFrameLevel()+5)
    f.inline=target.kui and target.kui.style=="nav" -- sidebar counters have no ring
    f.label:SetPoint("CENTER",f,"CENTER",0,0)
    f.SetCount=function(self,n)
        self.label:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    f:SetCount(count)
    UI.OnTheme(f,paint)
    return f
end

-- value is 0..1.
function UI.Progress(parent,width,value,text,variant)
    local f,s,paint=labelled(parent,"progress",text,variant)
    f:SetSize(width,18)
    f.label:SetPoint("CENTER",f,"CENTER",0,0)
    local travel=0
    local function move(_,elapsed)
        travel=(travel+elapsed/1.2)%1
        s.start=travel*1.4-.4
        paint()
    end
    local function clamp(v) return math.max(0,math.min(1,tonumber(v) or 0)) end
    s.value=clamp(value)
    f.SetValue=function(_,v,t,kind)
        if v==nil then
            s.unknown,s.start=true,0
            f:SetScript("OnUpdate",move)
        else
            s.unknown,s.start=false,nil
            f:SetScript("OnUpdate",nil)
        end
        s.value=clamp(v)
        if t then f.label:SetText(t) end
        s.variant=kind or s.variant
        paint()
    end
    f.GetValue=function() return s.value end
    UI.OnTheme(f,paint)
    return f
end

-- Shown while something runs. It turns only when the client has rotation animations.
function UI.Spinner(parent,size)
    local f=UI.Frame("Frame",nil,parent)
    f:SetSize(size or 18,size or 18)
    local _,paint=UI.Widget(f,"spinner")
    UI.OnTheme(f,paint)
    local spin=f:CreateAnimationGroup()
    local turn=spin:CreateAnimation("Rotation")
    turn:SetDegrees(-360);turn:SetDuration(.8)
    spin:SetLooping("REPEAT")
    f.spin=spin
    f:HookScript("OnShow",function() spin:Play() end)
    f:HookScript("OnHide",function() spin:Stop() end)
    spin:Play()
    return f
end

-- Transient messages stack in the corner, three at most; the oldest is reused.
local toasts,turn={},0
local function toastFrame()
    for _,t in ipairs(toasts) do if not t:IsShown() then return t end end
    if #toasts>=3 then
        turn=turn%3+1
        return toasts[turn]
    end
    local t,s,paint=labelled(UIParent,"toast","","ok")
    t:SetFrameStrata("FULLSCREEN_DIALOG")
    t:SetSize(320,40)
    UI.Scaled(t)
    t.label:SetJustifyH("LEFT")
    t.close=UI._newButton(t,{style="dismiss",width=20,height=20,onClick=function() t:Hide() end})
    t.close:SetPoint("TOPRIGHT",t,"TOPRIGHT",-11,-10)
    t.paint,t.state=paint,s
    t:Hide()
    t:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil);UI.LayoutToasts() end)
    UI.OnTheme(t,function() paint() end)
    toasts[#toasts+1]=t
    return t
end
function UI.LayoutToasts()
    local y
    for _,t in ipairs(toasts) do
        if t:IsShown() then
            y=y or 190/UI.PixelScale() -- above the action bars at any scale
            t:ClearAllPoints();t:SetPoint("BOTTOMRIGHT",UIParent,"BOTTOMRIGHT",-12,y)
            y=y+t:GetHeight()+8
        end
    end
end
function UI.Toast(text,variant,seconds)
    local t=toastFrame()
    t.label:SetText(text or "")
    t.state.variant=variant or "ok"
    t.paint()
    t:SetHeight(math.max(40,(t.label:GetStringHeight() or 13)+27))
    local left=seconds or 4.5
    t:SetScript("OnUpdate",function(self,elapsed)
        left=left-elapsed
        if left<=0 then self:Hide() elseif left<.2 then self:SetAlpha(left/.2) end
    end)
    t:Show()
    t:SetAlpha(1)
    UI.LayoutToasts()
    local appear=UI.Skin().appear;if appear then appear(t,6) end
    return t
end

function UI.Empty(parent,width,title,text,actionLabel,onAction,icon)
    local f=UI.Frame("Frame",nil,parent)
    local top=32
    if icon and UI.hasMedia then
        f.icon=f:CreateTexture(nil,"ARTWORK")
        f.icon:SetTexture(UI.MEDIA..icon);f.icon:SetSize(40,40);f.icon:SetPoint("TOP",f,"TOP",0,-32)
        UI.OnTheme(f.icon,function(t) local c=UI.Pal().textMuted;t:SetVertexColor(c[1],c[2],c[3],1) end)
        top=80
    end
    local head=UI.Label(f,title,16,"textMain","GameFontNormal")
    head:SetPoint("TOP",f,"TOP",0,-top);head:SetWidth(width-32)
    local body=UI.Label(f,text,13,"textMuted","GameFontHighlightSmall")
    body:SetPoint("TOP",head,"BOTTOM",0,-8);body:SetWidth(math.min(360,width-32))
    local function fit()
        f:SetSize(width,top+32+(head:GetStringHeight() or 16)+8+(body:GetStringHeight() or 13)+(f.action and 50 or 0))
    end
    if actionLabel then
        f.action=UI.Button(f,{label=actionLabel,variant="primary",width=math.min(width-32,180),onClick=onAction})
        f.action:SetPoint("TOP",body,"BOTTOM",0,-16)
    end
    f.Set=function(_,a,b) head:SetText(a or "");body:SetText(b or "");fit() end
    fit()
    return f
end

-- Which tooltip is drawn is the skin's choice.
-- text may be a function: it is asked each time the tooltip opens.
function UI.Tooltip(target,title,text)
    target:HookScript("OnEnter",function(self)
        local body=text
        if type(body)=="function" then body=body() end
        UI.Skin().showTooltip(self,title,body)
    end)
    local function hide() for _,skin in pairs(UI.Skins) do skin.hideTooltip() end end
    target:HookScript("OnLeave",hide)
    target:HookScript("OnMouseDown",hide)
    target:HookScript("OnHide",hide)
end

-- Confirmation, for deletion and passwords only.
-- spec: {title,text,acceptLabel,onAccept,onCancel}
local dialog
function UI.Confirm(spec)
    spec.acceptLabel=spec.acceptLabel or ACCEPT
    UI.CloseAllMenus()
    local skin=UI.Skin()
    if skin.confirm then skin.confirm(spec);return end
    if not dialog then
        local f=UI.Dialog(nil,"",340,170)
        f.text=UI.Label(f,"",12,nil,"GameFontHighlightSmall")
        f.text:SetPoint("TOPLEFT",f,"TOPLEFT",16,-67);f.text:SetWidth(308);f.text:SetJustifyH("LEFT")
        f.cancel=UI.Button(f,{label=CANCEL,width=100,onClick=function() f:Hide() end})
        f.accept=UI.Button(f,{label="",width=120,variant="danger",onClick=function()
            local s=f.spec;f.spec=nil;f:Hide()
            if s and s.onAccept then s.onAccept() end
        end})
        f.accept:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-16,16)
        f.cancel:SetPoint("RIGHT",f.accept,"LEFT",-8,0)
        -- Closing by button, cross or Escape cancels exactly once.
        f:HookScript("OnHide",function()
            local s=f.spec;f.spec=nil
            if s and s.onCancel then s.onCancel() end
        end)
        dialog=f
    end
    local f=dialog
    if f:IsShown() then f:Hide() end
    f.spec=spec
    f:SetTitle(spec.title or "")
    f.text:SetText(spec.text or "")
    f.accept:SetText(spec.acceptLabel)
    f:SetHeight(math.max(150,67+(f.text:GetStringHeight() or 14)+64))
    f:Show()
end

-- A button on the minimap edge. One per id; the caller stores the angle and shows it.
-- opts: {icon,title,text,angle,onClick(mouse),onMove(angle)}
local minimap={}
function UI.MinimapButton(id,opts)
    if minimap[id] then return minimap[id] end
    local b=UI.Frame("Button","KikitaMinimap_"..id,Minimap)
    b:SetSize(32,32);b:SetFrameStrata("MEDIUM")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:RegisterForDrag("LeftButton")
    local s,paint=UI.Widget(b,"minimap")
    b.icon=UI.Overlay(b,1):CreateTexture(nil,"ARTWORK")
    b.icon:SetTexture(opts.icon or (UI.hasMedia and UI.MEDIA.."Kikita-logo") or "Interface\\Icons\\INV_Misc_Gear_01")
    local angle=opts.angle or 220
    local function place()
        local rad=math.rad(angle)
        local r=(Minimap:GetWidth() or 140)/2+5
        b:ClearAllPoints();b:SetPoint("CENTER",Minimap,"CENTER",math.cos(rad)*r,math.sin(rad)*r)
    end
    UI.Interactive(b,s,paint)
    b:SetScript("OnClick",function(_,mouse) UI.CloseAllMenus();if opts.onClick then opts.onClick(mouse) end end)
    local function stop(self)
        if not self.dragging then return end
        self.dragging=false;self:SetScript("OnUpdate",nil)
        if opts.onMove then opts.onMove(angle) end
    end
    b:SetScript("OnDragStart",function(self)
        self.dragging=true
        self:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local scale=Minimap:GetEffectiveScale()
            local mx,my=Minimap:GetCenter()
            angle=math.deg(math.atan2(y/scale-my,x/scale-mx))%360
            place()
        end)
    end)
    b:SetScript("OnDragStop",stop)
    b:HookScript("OnHide",stop)
    if opts.title then UI.Tooltip(b,opts.title,opts.text) end
    b.SetAngle=function(_,a) angle=a or angle;place() end
    b.GetAngle=function() return angle end
    b.SetError=function(_,v) s.error=v and true or false;paint() end
    place()
    UI.OnTheme(b,paint)
    minimap[id]=b
    return b
end

end

do
local UI=KikitaUI
local function T(...) return KikitaLocale.Shared(...) end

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
-- The game has about 128 frame levels, and past the last one a window's shadow
-- lands on its own face. So windows are stacked tightly, each taking only the
-- levels its parts need. Returns the first level free above this window.
local function setDialogLevel(dialog,base)
    local frames={}
    local function collect(frame)
        frames[#frames+1]={frame,frame:GetFrameLevel()}
        for _,child in ipairs({frame:GetChildren()}) do collect(child) end
    end
    collect(dialog)
    local low,high=frames[1][2],frames[1][2]
    for _,item in ipairs(frames) do low,high=math.min(low,item[2]),math.max(high,item[2]) end
    local delta=base-low
    for _,item in ipairs(frames) do item[1]:SetFrameLevel(item[2]+delta) end
    return high+delta+1
end
function UI.FocusDialog(f)
    if not f or not f:IsShown() or dialogs[#dialogs]==f then return end
    removeDialog(f);dialogs[#dialogs+1]=f
    local base=1
    for _,d in ipairs(dialogs) do base=setDialogLevel(d,base) end
    updateEscape()
end
local function ensureEscape()
    if escape then return end
    local name="KikitaWoWEscapeFrame"
    if _G[name] then name=UI.NextName("Escape") end
    escape=UI.Frame("Frame",name,UIParent)
    UI._escape=escape
    escape:Hide()
    escape:SetScript("OnHide",function()
        if UI._internalHide then return end
        if UI.State.activePopover then UI.CloseAllMenus()
        elseif UI.cancelCapture then UI.cancelCapture()
        elseif dialogs[#dialogs] then dialogs[#dialogs]:Hide() end
        updateEscape()
    end)
    table.insert(UISpecialFrames,name)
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
    f:HookScript("OnHide",function(self) removeDialog(self);UI.CloseAllMenus();updateEscape() end)
    local heading=UI.Label(f,title,16,nil,"GameFontNormalLarge")
    heading:SetPoint("LEFT",f,"TOPLEFT",17,-27)
    local sub=UI.Label(f,subtitle or "",12,"textMuted","GameFontHighlightSmall")
    sub:SetPoint("LEFT",f,"TOPLEFT",17,-47)
    local line=UI.Divider(f)
    local function layoutHeader()
        local y=sub:GetText() and sub:GetText()~="" and -66 or -55
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT",16,y);line:SetPoint("TOPRIGHT",-16,y)
    end
    f.SetSubtitle=function(_,s) sub:SetText(s or "");layoutHeader() end
    f.SetTitle=function(_,s) heading:SetText(s or "") end
    local close=UI.CloseButton(f,function() f:Hide() end)
    close:SetPoint("TOPRIGHT",-17,-17)
    f.close=close
    local _,paint=UI.Widget(f,"dialog")
    UI.OnTheme(f,paint)
    layoutHeader()
    UI.Scaled(f,true)
    f:HookScript("OnShow",UI.ApplyScale)
    f:HookScript("OnShow",function() local appear=UI.Skin().appear;if appear then appear(f,6) end end)
    f:Hide()
    return f
end

if not UI._scaleEvents then
    local events=UI.Frame("Frame")
    UI._scaleEvents=events
    events:RegisterEvent("DISPLAY_SIZE_CHANGED")
    events:RegisterEvent("UI_SCALE_CHANGED")
    events:SetScript("OnEvent",function() UI.RefreshScale() end)
end

-- Edges and corners that stretch a window. Each lights the sides it moves.
local GRIPS={
    {"TOP",{"TOP"}},{"BOTTOM",{"BOTTOM"}},{"LEFT",{"LEFT"}},{"RIGHT",{"RIGHT"}},
    {"TOPLEFT",{"TOP","LEFT"}},{"BOTTOMRIGHT",{"BOTTOM","RIGHT"}},
    {"TOPRIGHT",{"TOP","RIGHT"}},{"BOTTOMLEFT",{"BOTTOM","LEFT"}},
}
local EDGE,CORNER,ROUND=6,12,10 -- ROUND: the radius of a dialog corner

-- opts: store() -> the addon's own table for width and height, onResize(w,h),
-- minWidth, minHeight (the size the window was built with by default),
-- horizontal (only the width stretches: the height follows the contents),
-- onStop() after the player releases a side.
function UI.Resizable(f,opts)
    opts=opts or {}
    local minW,minH=opts.minWidth or f:GetWidth(),opts.minHeight or f:GetHeight()
    local function screen(scale)
        return math.max(minW,math.floor(UIParent:GetWidth()/scale)-16),
            math.max(minH,math.floor(UIParent:GetHeight()/scale)-16)
    end
    local function clamp(v,low,high) return math.max(low,math.min(high,tonumber(v) or low)) end
    -- Takes the size from the store: at build and after an import. A size made
    -- on a bigger screen is cut to this one; the store keeps what it had.
    local function load()
        local store=opts.store and opts.store()
        local maxW,maxH=screen(UI.PixelScale())
        if opts.horizontal then f:SetWidth(clamp(store and store.width,minW,maxW))
        else f:SetSize(clamp(store and store.width,minW,maxW),clamp(store and store.height,minH,maxH)) end
        UI.ApplyScale(f)
    end
    load()
    f.LoadSize=load
    local lines={}
    for _,side in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
        local line=UI.Frame("Frame",nil,f)
        line:SetFrameLevel(f:GetFrameLevel()+14)
        if side=="TOP" or side=="BOTTOM" then
            line:SetHeight(2)
            line:SetPoint(side.."LEFT",f,side.."LEFT",ROUND,0);line:SetPoint(side.."RIGHT",f,side.."RIGHT",-ROUND,0)
        else
            line:SetWidth(2)
            line:SetPoint("TOP"..side,f,"TOP"..side,0,-ROUND);line:SetPoint("BOTTOM"..side,f,"BOTTOM"..side,0,ROUND)
        end
        local _,paint=UI.Widget(line,"grip")
        UI.OnTheme(line,paint)
        line:Hide()
        lines[side]=line
    end

    -- The bend that joins the two lit sides of a corner.
    local bends={}
    for _,at in ipairs({"TOPLEFT","TOPRIGHT","BOTTOMLEFT","BOTTOMRIGHT"}) do
        local bend=UI.Frame("Frame",nil,f)
        bend:SetFrameLevel(f:GetFrameLevel()+14)
        bend:SetSize(ROUND,ROUND);bend:SetPoint(at,f,at)
        local s,paint=UI.Widget(bend,"gripcorner")
        s.at=at
        UI.OnTheme(bend,paint)
        bend:Hide()
        bends[at]=bend
    end

    -- The client's own StartSizing jumps when it misses the release of the
    -- button (focus lost while dragging), so the size follows the cursor here.
    local grips,sizing={},nil
    -- A lit side includes the bends at both of its ends.
    local function light(grip,on)
        for _,side in ipairs(grip.sides) do if on then lines[side]:Show() else lines[side]:Hide() end end
        for at,bend in pairs(bends) do
            for _,side in ipairs(grip.sides) do
                if at:find(side) then if on then bend:Show() else bend:Hide() end end
            end
        end
    end
    local function cursor()
        local x,y=GetCursorPosition()
        local scale=f:GetEffectiveScale()
        return x/scale,y/scale
    end
    local function stop()
        local grip=sizing
        if not grip then return end
        sizing=nil
        grip:SetScript("OnUpdate",nil)
        local saved=opts.store and opts.store()
        if saved then saved.width,saved.height=math.floor(f:GetWidth()+.5),math.floor(f:GetHeight()+.5) end
        if not MouseIsOver(grip) then light(grip,false) end
        if opts.onStop then opts.onStop() end
    end
    local function start(grip,point)
        local left,top,w,h=f:GetLeft(),f:GetTop(),f:GetWidth(),f:GetHeight()
        if not left or not top then return end
        local x,y=cursor()
        local maxW,maxH=screen(f:GetScale() or 1)
        -- Anchored by the corner, the untouched sides stay where they are.
        f:ClearAllPoints();f:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",left,top)
        local lastW,lastH=w,h
        sizing=grip;light(grip,true)
        grip:SetScript("OnUpdate",function()
            if not IsMouseButtonDown("LeftButton") then return stop() end
            local nowX,nowY=cursor()
            local dx,dy=nowX-x,nowY-y
            local width,height=w,h
            if point:find("RIGHT") then width=clamp(w+dx,minW,maxW) elseif point:find("LEFT") then width=clamp(w-dx,minW,maxW) end
            if point:find("TOP") then height=clamp(h+dy,minH,maxH) elseif point:find("BOTTOM") then height=clamp(h-dy,minH,maxH) end
            -- A grid window keeps to whole columns while it is dragged.
            if opts.snapWidth then width=opts.snapWidth(width) end
            if width==lastW and height==lastH then return end
            lastW,lastH=width,height
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",
                point:find("LEFT") and left+w-width or left,point:find("TOP") and top+height-h or top)
            if opts.horizontal then f:SetWidth(width) else f:SetSize(width,height) end
        end)
    end
    for _,def in ipairs(GRIPS) do
        local point=def[1]
        if not opts.horizontal or point=="LEFT" or point=="RIGHT" then
        local grip=UI.Frame("Frame",nil,f)
        grip.sides=def[2]
        grip:SetFrameLevel(f:GetFrameLevel()+(#def[2]==2 and 16 or 15))
        if #def[2]==2 then
            grip:SetSize(CORNER,CORNER);grip:SetPoint(point,f,point)
        elseif point=="TOP" or point=="BOTTOM" then
            grip:SetHeight(EDGE)
            grip:SetPoint(point.."LEFT",f,point.."LEFT",CORNER,0);grip:SetPoint(point.."RIGHT",f,point.."RIGHT",-CORNER,0)
        else
            grip:SetWidth(EDGE)
            grip:SetPoint("TOP"..point,f,"TOP"..point,0,-CORNER);grip:SetPoint("BOTTOM"..point,f,"BOTTOM"..point,0,CORNER)
        end
        grip:EnableMouse(true)
        grip:SetScript("OnEnter",function(self) if not sizing then light(self,true) end end)
        grip:SetScript("OnLeave",function(self) if not sizing then light(self,false) end end)
        grip:SetScript("OnMouseDown",function(self,button)
            if button~="LeftButton" then return end
            UI.FocusDialog(f)
            start(self,point)
        end)
        grip:SetScript("OnMouseUp",stop)
        grips[point]=grip
        end
    end
    f:HookScript("OnHide",function()
        stop()
        for _,line in pairs(lines) do line:Hide() end
        for _,bend in pairs(bends) do bend:Hide() end
    end)
    f.grips,f.bends=grips,bends
    -- True while the player holds an edge. OnSizeChanged also comes, a frame
    -- late, after the addon's own SetSize.
    f.IsSizing=function() return sizing~=nil end
    if opts.onResize then
        f:HookScript("OnSizeChanged",function() opts.onResize(f:GetWidth(),f:GetHeight()) end)
        opts.onResize(f:GetWidth(),f:GetHeight())
    end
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
        local stores,pending={},{}
        for _,view in pairs(views) do
            local store=view.store()
            if type(store)=="table" then
                if stores[store]==nil then
                    stores[store]=store.__kikitaView or false
                    store.__kikitaView=nil
                end
                local saved=stores[store]
                if event=="PLAYER_ENTERING_WORLD" and type(saved)=="table" and saved.version==1
                    and saved.states and saved.states[view.id] then
                    pending[#pending+1]={view=view,state=saved.states[view.id]}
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

-- Older names of the same components, kept for addons written against them.
for _,name in ipairs({"Button","CloseButton","Segmented","Pill","Alert","WithBadge","Dropdown","Input","TextArea","Check","Slider","RangeSlider"}) do
    UI["UI_"..name]=UI[name]
end

end

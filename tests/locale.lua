-- Localisation checks (Lua 5.1): python tools/check.py . --test tests/locale.lua
local root=(arg and arg[1]) or '.'
local function read(path)
    local file=assert(io.open(root..'/'..path,'rb'),'missing '..path)
    local text=file:read('*a');file:close();return text
end
local files={}
for line in read('KikitaWoWWhoFilter.toc'):gmatch('[^\r\n]+') do
    if not line:find('^#') and line:find('%.lua%s*$') then
        assert(not line:find('/'),'TOC paths use backslashes: '..line)
        files[#files+1]=(line:gsub('\\','/'):gsub('%s+$',''))
    end
end

-- Permissive frame model: any method exists, only what the addon reads back works.
local function object(name)
    local o={name=name,scripts={},shown=true}
    local special={
        SetScript=function(self,k,f) self.scripts[k]=f end,
        HookScript=function(self,k,f) local old=self.scripts[k];self.scripts[k]=old and function(...) old(...);f(...) end or f end,
        GetScript=function(self,k) return self.scripts[k] end,
        SetText=function(self,v) self.text=v end,GetText=function(self) return self.text or '' end,
        Show=function(self) self.shown=true end,Hide=function(self) self.shown=false end,
        IsShown=function(self) return self.shown end,
        GetName=function(self) return self.name end,GetChildren=function() end,
        GetParent=function(self) self.parent=self.parent or object();return self.parent end,
        GetFontString=function(self) self.font=self.font or object();return self.font end,
    }
    return setmetatable(o,{__index=function(_,key)
        if type(key)~='string' or not key:find('^%u') then return nil end
        if special[key] then return special[key] end
        if key:find('^Create') or key:find('Texture$') and key:find('^Get') then return function() return object() end end
        if key:find('^Get') then return function() return 0 end end
        return function() end
    end})
end

local function environment(locale)
    local env={}
    setmetatable(env,{__index=_G});env._G=env
    local events={}
    env.CreateFrame=function(_,name,_,template)
        local frame=object(name);events[#events+1]=frame
        if name then
            env[name]=frame
            for _,suffix in ipairs({'Low','High','Text','ScrollBar','Button','Left','Middle','Right'}) do env[name..suffix]=object(name..suffix) end
        end
        return frame
    end
    env.GetLocale=function() return locale end
    env.UIParent=object('UIParent');env.UISpecialFrames={};env.SlashCmdList={}
    for _,name in ipairs({'WhoFrame','FriendsFrame','WhoListScrollFrame','WhoListScrollFrameScrollBar','WhoFrameDropDown',
        'WhoFrameTotals','WhoFrameGroupInviteButton','WhoFrameAddFriendButton','WhoFrameWhoButton','WhoFrameEditBox','GameTooltip'}) do env[name]=object(name) end
    for _,name in ipairs({'UIDropDownMenu_Initialize','UIDropDownMenu_SetWidth','UIDropDownMenu_SetText','FauxScrollFrame_SetOffset',
        'FauxScrollFrame_Update','WhoFrameColumn_SetWidth','CloseDropDownMenus','hooksecurefunc','PlaySound','SendWho','SetWhoToUI'}) do env[name]=function() end end
    env.UIDropDownMenu_GetSelectedID=function() return 1 end
    env.FauxScrollFrame_GetOffset=function() return 0 end
    env.GetMapContinents=function() return 'Continent' end
    env.GetMapZones=function() return 'Zone' end
    env.GetRealZoneText=function() return 'Zone' end
    env.GetTime=function() return 0 end
    env.InCombatLockdown=function() return false end
    env.IsAddOnLoaded=function() return true end
    env.GetAddOnMetadata=function() return '1' end
    local UF={}
    for _,file in ipairs(files) do
        local chunk=assert(loadfile(root..'/'..file));setfenv(chunk,env);chunk('KikitaWoWWhoFilter',UF)
    end
    for _,frame in ipairs(events) do
        if frame.scripts.OnEvent then frame.scripts.OnEvent(frame,'PLAYER_LOGIN') end
    end
    UF.Open();UF.Render()
    env.KikitaSettingsIO.OpenTransfer(false,'who-filter')
    return env,UF
end

local function title(env) return env.KikitaAddonsRegistry['who-filter'].description end
local ru,ruUF=environment('ruRU')
local en,enUF=environment('enUS')
local de,deUF=environment('deDE')
assert(title(ru)==ruUF.L('addon.description') and title(ru)~=title(en),'ruRU is Russian')
assert(title(de)==title(en) and deUF.L('button.apply')=='Apply','other clients fall back to English')
assert(enUF.L('no.such.key')=='no.such.key','unknown key is not an error')
assert(ruUF.L('time.minutes',3)=='3 мин' and enUF.L('time.minutes',3)=='3 min','time left')
assert(ruUF.L('status.progress',1,2,3)=='Найдено 1 из 2, показано 3','progress line')
-- The game's ruRU fonts draw "?" for signs they lack (seen in game with the middle dot).
for _,file in ipairs({'Locales/ruRU.lua','Locales/enUS.lua','Window.lua'}) do
    local handle=assert(io.open(file,'rb'));local text=handle:read('*a');handle:close()
    for _,sign in ipairs({'\194\183','\226\128\162','\226\134\146','\226\136\146'}) do
        assert(not text:find(sign,1,true),file..': sign missing in game fonts')
    end
end
ruUF.L.languages.ruRU.strings['button.apply']=nil
assert(ruUF.L('button.apply')=='Apply','missing string comes from English')

local function holders(value)
    local result={}
    for item in value:gmatch('%%[%d%.]*%a') do result[#result+1]=item end
    return table.concat(result,' ')
end
local function compare(set,label)
    local english,russian=set.languages.enUS.strings,set.languages.ruRU.strings
    for key in pairs(russian) do assert(english[key]~=nil,label..' no English: '..key) end
    for key,value in pairs(english) do
        local other=russian[key]
        assert(other~=nil,label..' no Russian: '..key)
        assert(type(value)==type(other),label..' plural mismatch: '..key)
        local expected=holders(type(value)=='table' and value[1] or value)
        for _,forms in ipairs({value,other}) do
            for _,form in ipairs(type(forms)=='table' and forms or {forms}) do
                assert(holders(form)==expected,label..' placeholders: '..key)
            end
        end
    end
end
compare(en.KikitaLocale.Shared,'shared')
local fresh=select(2,environment('enUS'))
compare(fresh.L,'Who Filter')

for _,file in ipairs(files) do
    local code=read(file):gsub('%-%-[^\n]*','')
    if not file:find('ruRU') then assert(not code:find('[\208-\211][\128-\191]'),'Cyrillic outside language files: '..file) end
    for prefix,key in code:gmatch('%f[%w]([LT])%("([%w%.]+)"%s*[,%)]') do
        local set=prefix=='L' and fresh.L or en.KikitaLocale.Shared
        assert(set.languages.enUS.strings[key]~=nil,file..': unknown key '..key)
    end
end
print('PASS: localisation (ruRU, enUS, deDE)')

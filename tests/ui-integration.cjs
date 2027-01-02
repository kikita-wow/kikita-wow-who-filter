const fs=require('fs'),path=require('path');
const {lua,lauxlib,lualib,to_luastring}=require('fengari');
const ui=path.resolve(process.argv[2] || path.join(__dirname,'../../kikita-wow-ui/KikitaWoWUI'));
const root=path.resolve(__dirname,'..');
const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
function run(source) {
    if(lauxlib.luaL_dostring(L,to_luastring(source))!==lua.LUA_OK) throw Error(lua.lua_tojsstring(L,-1));
}
run(fs.readFileSync(path.join(ui,'../../kikita-wow-ui/tests/mock.lua'),'utf8'));
run("function UIDropDownMenu_Initialize(f,fn) f.initialize=fn end; function UIDropDownMenu_SetWidth() end; function UIDropDownMenu_SetText(f,t) f.text=t end; function UIDropDownMenu_CreateInfo() return {} end; function UIDropDownMenu_AddButton() end; function GetMapContinents() return 'Калимдор' end; function GetMapZones() return 'Оргриммар','Танарис' end; function GetRealZoneText() return 'Танарис' end; GameTooltip={IsShown=function() return false end}; function GetLocale() return 'ruRU' end; WhoFrame=CreateFrame('Frame','WhoFrame')");
const toc=fs.readFileSync(path.join(ui,'KikitaWoWUI.toc'),'utf8').split(/\r?\n/);
for(const file of toc.filter(x=>x.endsWith('.lua') && !['Gallery.lua','Transfer.lua','Settings.lua'].includes(x))) run(fs.readFileSync(path.join(ui,file),'utf8'));
const consumers=['Lib/Locale.lua','Lib/Locale-enUS.lua','Lib/Locale-ruRU.lua','Locales/enUS.lua','Locales/ruRU.lua','Filters.lua','Settings.lua'].map(file=>"loadConsumer("+JSON.stringify(fs.readFileSync(path.join(root,file),'utf8'))+")").join("\n");
for(const theme of ['blizzard','dark','light']) {
    run("KikitaUI.State.theme='"+theme+"'; local UF={}; local function loadConsumer(source) return assert(load(source))('KikitaWoWWhoFilter',UF) end; "+consumers+
    "; UF.current=UF.Copy(); UF.scan={rows={},status='idle',queries=0}; UF.Who={Stats=function() return {interval=2.5,retries=0} end}; UF.Apply=function() error('unexpected apply') end; UF.BuildSettings(); UF.OpenSettings(); assert(KikitaWoWUsersFilterWindow:IsShown()); UF.OpenSettings(); UF.UpdateBadge(); "+
    "local dd=KikitaUI.Dropdown(UIParent,200,'old',nil,{{value='old',label='Old'}}); dd:SetItems({{value='new',label='New'}}); dd:SetValue('new'); assert(dd:GetValue()=='new'); "+
    "local seg=KikitaUI.Segmented(UIParent,{{'a','A'},{'b','B'}},'a',nil,200);seg:SetValue('b');assert(seg:GetValue()=='b'); "+
    "local range=KikitaUI.RangeSlider(UIParent,200,'Level',1,80,1,80);range:SetValues(10,50);local lo,hi=range:GetValues();assert(lo==10 and hi==50);KikitaWoWUsersFilterWindow:Hide(); UF.OpenSettings()");
}
console.log('PASS: Who consumer and UI setters in all three themes');
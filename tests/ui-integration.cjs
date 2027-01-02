// The window against the strict 3.3.5 frame model of the UI kit, with and without
// KikitaWoWUI. A model, not the game client: looks must still be checked in WoW.
const fs=require('fs'),path=require('path');
const ui=path.resolve(process.argv[2]||path.join(__dirname,'../../kikita-wow-ui'));
const {lua,lauxlib,lualib,to_luastring}=require(path.join(ui,'node_modules/fengari'));
const root=path.resolve(__dirname,'..');
const lines=file=>fs.readFileSync(file,'utf8').split(/\r?\n/).filter(x=>x.endsWith('.lua')&&!x.startsWith('#')).map(x=>x.replace(/\\/g,'/'));
for(const installed of [false,true]) for(const theme of installed?['dark','light','blizzard']:['blizzard']) {
    const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
    const run=(code,name)=>{
        if(lauxlib.luaL_loadbuffer(L,to_luastring(code),null,to_luastring('@'+name))!==lua.LUA_OK||lua.lua_pcall(L,0,0,0)!==lua.LUA_OK)
            throw Error(lua.lua_tojsstring(L,-1));
    };
    const load=file=>run('local chunk=assert(load('+lua51(fs.readFileSync(file,'utf8'))+',"@'+path.basename(file)+'"));chunk("KikitaWoWWhoFilter",UF)',path.basename(file));
    const lua51=text=>{let eq='=';while(text.includes(']'+eq+']'))eq+='=';return '['+eq+'[\n'+text+']'+eq+']';};
    run(fs.readFileSync(path.join(ui,'tests/mock.lua'),'utf8'),'mock.lua');
    run(fs.readFileSync(path.join(__dirname,'window.lua'),'utf8').split('--[[split]]')[0],'client');
    if(installed) {
        const kit=path.join(ui,'KikitaWoWUI');
        for(const file of lines(path.join(kit,'KikitaWoWUI.toc')).filter(x=>!['Gallery.lua','SettingsWindow.lua','Transfer.lua','Settings.lua'].includes(x))) run(fs.readFileSync(path.join(kit,file),'utf8'),file);
        run('KikitaUI.State.theme="'+theme+'"','theme');
    }
    for(const file of lines(path.join(root,'KikitaWoWWhoFilter.toc'))) load(path.join(root,file));
    run(fs.readFileSync(path.join(__dirname,'window.lua'),'utf8').split('--[[split]]')[1],'window states');
    console.log('PASS: window states, '+(installed?'KikitaWoWUI '+theme:'native fallback'));
}

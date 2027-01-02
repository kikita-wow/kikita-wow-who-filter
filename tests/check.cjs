const fs = require('fs');
const path = require('path');
const {lua, lauxlib, lualib, to_luastring, to_jsstring} = require('fengari');
const parse = require('luaparse');
const root = path.resolve(__dirname, '..');
for (const name of ['Client.lua','Core.lua','Filters.lua','Who.lua','Scanner.lua','Settings.lua','Window.lua','Locales/enUS.lua','Locales/ruRU.lua','Lib/Locale.lua','Lib/Locale-enUS.lua','Lib/Locale-ruRU.lua']) {
    parse.parse(fs.readFileSync(path.join(root,name),'utf8'), {luaVersion:'5.1'});
}
const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
lua.lua_pushjsfunction(L, function(state) {
    const file = to_jsstring(lua.lua_tostring(state,1));
    try {
        const bytes = fs.readFileSync(file);
        const status = lauxlib.luaL_loadbuffer(state, bytes, bytes.length, to_luastring('@'+file));
        if (status === lua.LUA_OK) return 1;
        lua.lua_pushnil(state);lua.lua_insert(state,-2);return 2;
    } catch (error) {
        lua.lua_pushnil(state);lua.lua_pushstring(state,to_luastring(error.message));return 2;
    }
});
lua.lua_setglobal(L,to_luastring('loadfile'));
lua.lua_newtable(L);
lua.lua_pushstring(L,to_luastring(root));lua.lua_rawseti(L,-2,1);
lua.lua_setglobal(L,to_luastring('arg'));
const source = 'unpack=table.unpack; '+fs.readFileSync(path.join(__dirname,'scanner.lua'),'utf8');
if (lauxlib.luaL_dostring(L,to_luastring(source)) !== lua.LUA_OK) {
    throw Error(lua.lua_tojsstring(L,-1));
}
if KikitaSettingsJSON and KikitaSettingsJSON.apiVersion==1 and (KikitaSettingsJSON.revision or 1)>=2 then return end
local J=KikitaSettingsJSON or {}
J.apiVersion=1;J.revision=2;J.null=J.null or {}
KikitaSettingsJSON=J
local function utf8(code)
    if code<128 then return string.char(code)
    elseif code<2048 then return string.char(192+math.floor(code/64),128+code%64)
    elseif code<65536 then return string.char(224+math.floor(code/4096),128+math.floor(code/64)%64,128+code%64)
    else return string.char(240+math.floor(code/262144),128+math.floor(code/4096)%64,128+math.floor(code/64)%64,128+code%64) end
end
local escape={['"']='\\"',['\\']='\\\\',['\b']='\\b',['\f']='\\f',['\n']='\\n',['\r']='\\r',['\t']='\\t'}
local function quote(value)
    return '"'..value:gsub('[%z\1-\31\\"]',function(char) return escape[char] or string.format('\\u%04x',char:byte()) end)..'"'
end
function J.Encode(value)
    local seen={}
    local function encode(item,depth)
        if depth>16 then error("Слишком глубокие данные") end
        local kind=type(item)
        if item==J.null then return "null"
        elseif kind=="boolean" then return tostring(item)
        elseif kind=="number" then
            if item~=item or item==math.huge or item==-math.huge then error("Некорректное число") end
            return (string.format("%.17g",item):gsub(",","."))
        elseif kind=="string" then return quote(item)
        elseif kind~="table" then error("Неподдерживаемый тип настроек: "..kind) end
        if seen[item] then error("Циклические данные") end
        seen[item]=true
        local count,array=0,true
        for key in pairs(item) do count=count+1; if type(key)~="number" or key<1 or key%1~=0 then array=false end end
        if array and count~=#item then error("Разреженный массив") end
        local parts={}
        if array then
            for index=1,#item do parts[#parts+1]=encode(item[index],depth+1) end
        else
            local keys={}
            for key in pairs(item) do if type(key)~="string" then error("Ключ объекта должен быть строкой") end; keys[#keys+1]=key end
            table.sort(keys)
            for _,key in ipairs(keys) do parts[#parts+1]=quote(key)..":"..encode(item[key],depth+1) end
        end
        seen[item]=nil
        return (array and "[" or "{")..table.concat(parts,",")..(array and "]" or "}")
    end
    local ok,result=pcall(encode,value,0)
    if not ok then return nil,tostring(result) end
    if #result>65536 then return nil,"Экспорт больше 64 КиБ" end
    return result
end
function J.Decode(source)
    if type(source)~="string" or #source>65536 then return nil,"Допустимо до 64 КиБ текста" end
    local at,nodes=1,0
    local function fail(text) error(text.." (позиция "..at..")",0) end
    local function space() local _,last=source:find("^%s*",at); at=(last or at-1)+1 end
    local function char() return source:sub(at,at) end
    local function stringValue()
        at=at+1
        local parts={}
        while at<=#source do
            local c=char();at=at+1
            if c=='"' then return table.concat(parts) end
            if c=="\\" then
                local e=char();at=at+1
                local known={['"']='"',['\\']='\\',['/']='/',b='\b',f='\f',n='\n',r='\r',t='\t'}
                if known[e] then c=known[e]
                elseif e=='u' then
                    local h=source:sub(at,at+3)
                    if #h~=4 or h:find('[^%da-fA-F]') then fail("Неверная Unicode-последовательность") end
                    local code=tonumber(h,16);at=at+4
                    if code>=55296 and code<=56319 then
                        if source:sub(at,at+1)~="\\u" then fail("Неполная Unicode-пара") end
                        local h2=source:sub(at+2,at+5)
                        local second=#h2==4 and not h2:find('[^%da-fA-F]') and tonumber(h2,16)
                        if not second or second<56320 or second>57343 then fail("Неверная Unicode-пара") end
                        code=65536+(code-55296)*1024+second-56320;at=at+6
                    elseif code>=56320 and code<=57343 then fail("Лишняя Unicode-полупара") end
                    c=utf8(code)
                else fail("Неверный escape") end
            elseif c:byte()<32 then fail("Управляющий символ в строке") end
            parts[#parts+1]=c
        end
        fail("Незакрытая строка")
    end
    local parse
    parse=function(depth)
        nodes=nodes+1
        if nodes>10000 or depth>16 then fail("Слишком сложные данные") end
        space();local c=char()
        if c=='"' then return stringValue()
        elseif c=='{' or c=='[' then
            local object=c=='{';local result,keys={},{};at=at+1;space()
            local closing=object and '}' or ']'
            if char()==closing then at=at+1;return result end
            while true do
                local key
                if object then
                    space();if char()~='"' then fail("Ожидается ключ объекта") end
                    key=stringValue();if keys[key] then fail("Повторяющийся ключ") end;keys[key]=true
                    space();if char()~=':' then fail("Ожидается двоеточие") end;at=at+1
                else key=#result+1 end
                result[key]=parse(depth+1);space();local nextChar=char();at=at+1
                if nextChar==closing then return result end
                if nextChar~=',' then fail("Ожидается запятая") end
            end
        elseif source:sub(at,at+3)=='true' then at=at+4;return true
        elseif source:sub(at,at+4)=='false' then at=at+5;return false
        elseif source:sub(at,at+3)=='null' then at=at+4;return J.null
        else
            local start=at
            if char()=='-' then at=at+1 end
            if char()=='0' then at=at+1
            elseif char():match('[1-9]') then repeat at=at+1 until not char():match('%d')
            else fail("Ожидается значение JSON") end
            if char()=='.' then
                at=at+1;if not char():match('%d') then fail("Неверная дробь") end
                repeat at=at+1 until not char():match('%d')
            end
            if char()=='e' or char()=='E' then
                at=at+1;if char()=='+' or char()=='-' then at=at+1 end
                if not char():match('%d') then fail("Неверная степень") end
                repeat at=at+1 until not char():match('%d')
            end
            local number=tonumber(source:sub(start,at-1))
            if not number or number~=number or number==math.huge or number==-math.huge then fail("Число вне допустимого диапазона") end
            return number
        end
    end
    local ok,value=pcall(function() local result=parse(0);space();if at<=#source then fail("Лишний текст после JSON") end;return result end)
    if not ok then return nil,tostring(value) end
    return value
end

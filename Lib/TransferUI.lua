local UI=KikitaUI
if UI.transferRevision and UI.transferRevision>=5 then return end
UI.transferRevision=5
local window
local function pretty(raw)
    if not raw then return "" end
    local out,depth,quoted,escaped={},0,false,false
    local function newline() out[#out+1]="\n"..string.rep("  ",depth) end
    for i=1,#raw do
        local c=raw:sub(i,i)
        if quoted then
            out[#out+1]=c
            if escaped then escaped=false elseif c=="\\" then escaped=true elseif c=='"' then quoted=false end
        elseif c=='"' then quoted=true;out[#out+1]=c
        elseif c=="{" or c=="[" then
            depth=depth+1;out[#out+1]=c
            if raw:sub(i+1,i+1)~="}" and raw:sub(i+1,i+1)~="]" then newline() end
        elseif c=="}" or c=="]" then
            depth=math.max(0,depth-1)
            if raw:sub(i-1,i-1)~="{" and raw:sub(i-1,i-1)~="[" then newline() end
            out[#out+1]=c
        elseif c=="," then out[#out+1]=c;newline()
        elseif c==":" then out[#out+1]=": "
        elseif not c:match("%s") then out[#out+1]=c end
    end
    local result=table.concat(out)
    return #result<=65536 and result or raw
end
function UI.OpenTransferWindow(importing,onlyId)
    if not window then
        local f=UI.Dialog("KikitaWoWTransferWindow","Перенос настроек",540,300)
        window=f
        local note=UI.Label(f,"",13,nil,"GameFontHighlightSmall")
        note:SetPoint("TOPLEFT",16,-66);note:SetWidth(508);note:SetJustifyH("LEFT")
        note:SetJustifyV("TOP");note:SetHeight(32)
        local area=UI.TextArea(f,508,140,240,"")
        area:SetPoint("TOPLEFT",16,-104)
        f.box=area.editBox
        f.box:SetMaxLetters(65536)
        local report=UI.Label(f,"",12,nil,"GameFontHighlightSmall")
        report:SetWidth(508);report:SetJustifyH("LEFT");report:SetJustifyV("TOP")
        report:SetPoint("TOPLEFT",area,"BOTTOMLEFT",0,-8)
        local apply=UI.Button(f,{label="Импортировать",width=160,variant="primary",onClick=function()
            if not f.importing then f.box:SetFocus();f.box:HighlightText();return end
            f.reload:Hide()
            local batch,reason=KikitaSettingsIO.Prepare(f.box:GetText(),f.onlyId)
            if not batch then f.Status(reason,true);return end
            local ok,err=KikitaSettingsIO.Commit(batch)
            if not ok then f.Status(err,true);return end
            f.Status("Настройки импортированы.\n"..batch.summary,false)
            local needsReload=false
            for _,plan in ipairs(batch.plans) do if plan.requiresReload then needsReload=true end end
            if needsReload then
                f.Status("Настройки импортированы. Перезагрузите UI для передачи настроек программе.\n"..batch.summary,false)
                f.reload:Show()
            else f.reload:Hide() end
        end})
        local reload=UI.Button(f,{label="Перезагрузить UI",width=160,onClick=function()
            local ok,reason=UI.Reload()
            if not ok then f.Status(reason,true) end
        end})
        f.reload=reload
        local function layout()
            local statusHeight=report:IsShown() and math.min(72,math.max(22,report:GetStringHeight() or 22))+8 or 0
            local y=104+area:GetHeight()+statusHeight+12
            apply:ClearAllPoints();apply:SetPoint("TOPLEFT",16,-y)
            reload:ClearAllPoints();reload:SetPoint("LEFT",apply,"RIGHT",8,0)
            f:SetHeight(y+34+16)
        end
        f.Status=function(text,isError)
            text=tostring(text or "")
            local lines={}
            for line in text:gmatch("[^\n]+") do
                lines[#lines+1]=line
                if #lines==3 then break end
            end
            report:SetText(table.concat(lines,"\n"))
            if report.SetTone then report:SetTone(isError and "danger" or "textMuted")
            else
                local c=UI.Pal()[isError and "danger" or "textMuted"]
                report:SetTextColor(c[1],c[2],c[3],1)
            end
            if text and text~="" then report:Show() else report:Hide() end
            layout()
        end
        f.note=note;f.area=area;f.apply=apply;f.layout=layout
        area:HookScript("OnSizeChanged",layout)
        f:HookScript("OnHide",function() f.box:ClearFocus() end)
        f.box:HookScript("OnEditFocusGained",function(self) if not f.importing then self:HighlightText() end end)
    end
    local f=window
    f.importing=importing;f.onlyId=onlyId
    local entry=onlyId and KikitaAddonsRegistry and KikitaAddonsRegistry[onlyId]
    f:SetTitle(importing and "Импорт настроек" or "Экспорт настроек")
    f:SetSubtitle(entry and entry.title or "Все аддоны Kikita")
    f.note:SetText(importing and "Вставьте JSON через Ctrl+V и нажмите «Импортировать»." or
        ("Нажмите Ctrl+C, чтобы скопировать выделенный JSON."..
            (onlyId=="voice-input" and " Микрофон и пути компьютера не экспортируются." or "")))
    f.apply:SetText(importing and "Импортировать" or "Выделить всё")
    f.reload:Hide()
    f.apply:SetWidth(importing and 160 or 508)
    local raw,reason
    if not importing then raw,reason=KikitaSettingsIO.Export(onlyId) end
    f.box:SetText(pretty(raw))
    f.Status(reason,reason~=nil)
    f.layout()
    f:Show();UI.FocusDialog(f)
    f.box:SetFocus()
    if not importing then f.box:HighlightText() end
end

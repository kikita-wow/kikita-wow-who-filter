local UI=KikitaUI
if UI.transferRevision and UI.transferRevision>=3 then return end
UI.transferRevision=3
local window
function UI.OpenTransferWindow(importing,onlyId)
    if not window then
        local f=UI.Dialog("KikitaWoWTransferWindow","Перенос настроек",590,490)
        window=f
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        f.scope=UI.Label(f,"",12,nil,"GameFontHighlightSmall")
        f.scope:SetPoint("TOPLEFT",22,-58)
        f.scope:SetWidth(540)
        local container=UI.TextArea(f,540,230,230,"",function() f.batch=nil end)
        container:SetPoint("TOPLEFT",22,-90)
        f.box=container.editBox
        f.box:SetMaxLetters(65536)
        f.report=UI.Label(f,"",12,nil,"GameFontHighlightSmall")
        f.report:SetPoint("TOPLEFT",22,-338)
        f.report:SetWidth(540)
        f.report:SetHeight(72)
        f.report:SetJustifyH("LEFT")
        f.apply=UI.Button(f,{label="Импортировать",width=180,onClick=function()
            if not f.importing then f.box:SetFocus();f.box:HighlightText();return end
            local batch,reason=KikitaSettingsIO.Prepare(f.box:GetText(),f.onlyId)
            if not batch then f.report:SetText(reason);return end
            local ok,errorText=KikitaSettingsIO.Commit(batch)
            if not ok then f.report:SetText(errorText);return end
            f.report:SetText("Настройки импортированы.\n"..batch.summary)
            f.reload:Show()
        end})
        f.apply:SetPoint("BOTTOMLEFT",22,24)
        f.select=UI.Button(f,{label="Выделить всё",width=150,onClick=function() f.box:SetFocus();f.box:HighlightText() end})
        f.select:SetPoint("LEFT",f.apply,"RIGHT",10,0)
        f.reload=UI.Button(f,{label="Перезагрузить UI",width=165,onClick=function() ReloadUI() end})
        f.reload:SetPoint("BOTTOMRIGHT",-22,24)
        f.reload:Hide()
        f.box:HookScript("OnEditFocusGained",function(self) if not f.importing then self:HighlightText() end end)
        f:HookScript("OnHide",function() f.box:ClearFocus();f.batch=nil end)
    end
    local f=window
    f.importing=importing;f.onlyId=onlyId;f.batch=nil
    local entry=onlyId and KikitaAddonsRegistry and KikitaAddonsRegistry[onlyId]
    f.scope:SetText((entry and entry.title or "Все установленные аддоны Kikita")..(importing and " — Ctrl+V, затем импорт" or " — Ctrl+C копирует выделенный текст"))
    local text,reason
    if not importing then text,reason=KikitaSettingsIO.Export(onlyId) end
    f.box:SetText(text or "")
    f.report:SetText(reason or (importing and "Данные проверяются перед применением. Ошибка отменяет импорт с откатом." or "Для копирования используйте Ctrl+C."))
    f.apply:SetText(importing and "Импортировать" or "Выделить всё")
    if importing then f.select:Show() else f.select:Hide() end
    f.reload:Hide()
    f:Show();f:Raise();f.box:SetFocus()
    if not importing then f.box:HighlightText() end
end

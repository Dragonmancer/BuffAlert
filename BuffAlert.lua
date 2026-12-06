local catalog = {
 DRUID={'Mark of the Wild','Gift of the Wild','Thorns','Innervate','Rebirth','Revive','Abolish Poison','Cure Poison','Remove Curse'},
 PRIEST={'Power Word: Fortitude','Prayer of Fortitude','Divine Spirit','Prayer of Spirit','Shadow Protection','Prayer of Shadow Protection','Power Infusion','Fear Ward','Resurrection','Power Word: Shield','Pain Suppression','Guardian Spirit','Abolish Disease','Cure Disease'},
 PALADIN={'Blessing of Might','Blessing of Wisdom','Blessing of Kings','Blessing of Salvation','Blessing of Light','Blessing of Sanctuary','Greater Blessing of Might','Greater Blessing of Wisdom','Greater Blessing of Kings','Greater Blessing of Salvation','Greater Blessing of Light','Greater Blessing of Sanctuary','Blessing of Protection','Blessing of Freedom','Blessing of Sacrifice','Lay on Hands','Redemption','Cleanse','Purify'},
 SHAMAN={'Ancestral Spirit','Water Walking','Water Breathing','Earth Shield','Cure Poison','Cure Disease','Cleanse Spirit'},
 WARLOCK={'Soulstone','Soulstone Resurrection','Unending Breath','Detect Invisibility','Detect Lesser Invisibility','Detect Greater Invisibility','Ritual of Summoning'},
 MAGE={'Arcane Intellect','Arcane Brilliance','Amplify Magic','Dampen Magic','Remove Lesser Curse','Remove Curse','Focus Magic'},
 WARRIOR={'Intervene','Vigilance'}, HUNTER={'Misdirection','Master\'s Call'}, ROGUE={'Tricks of the Trade'},
}
local _, class = UnitClass('player')
local spells = catalog[class] or {}
local allowed = {}; for _,name in ipairs(spells) do allowed[name]=true end
local pending, db, window, emotePrompt = {}, nil, nil, nil
local frame=CreateFrame('Frame')
local function readable(v) return not issecretvalue or not issecretvalue(v) end
local function debugPrint(...) if db and db.debug then print('|cff99ccffBuff Alert:|r',...) end end
local function info(id)
 if C_Spell and C_Spell.GetSpellInfo then local s=C_Spell.GetSpellInfo(id); if s then return s.name,s.iconID end end
 if GetSpellInfo then local n,_,i=GetSpellInfo(id); return n,i end
end
local function setting(name)
 if not db.spells[name] then db.spells[name]={enabled=false,message='',channel='WHISPER'} end
 local entry=db.spells[name]
 if entry.channel~='EMOTE' then entry.channel='WHISPER' end -- Migrate existing settings without changing their behavior.
 return entry
end
local function learned()
 local found={}
 if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and Enum and Enum.SpellBookSpellBank then
  local bank=Enum.SpellBookSpellBank.Player
  for i=1,C_SpellBook.GetNumSpellBookSkillLines() do
   local line=C_SpellBook.GetSpellBookSkillLineInfo(i)
   if line and (not line.offSpecID or line.offSpecID==0) then
    for j=line.itemIndexOffset+1,line.itemIndexOffset+line.numSpellBookItems do
     local item=C_SpellBook.GetSpellBookItemInfo(j,bank)
     if item and not item.isPassive then local id=item.spellID or item.actionID; if id then local n,icon=info(id); if n then found[n]=icon or 134400 end end end
    end
   end
  end
 elseif GetNumSpellTabs and GetSpellTabInfo and GetSpellBookItemName then
  for i=1,GetNumSpellTabs() do local _,_,offset,count=GetSpellTabInfo(i); for j=offset+1,offset+count do local n=GetSpellBookItemName(j,BOOKTYPE_SPELL or 'spell'); if n then found[n]=GetSpellBookItemTexture(j,BOOKTYPE_SPELL or 'spell') or 134400 end end end
 else return nil end
 return found
end
local function expand(message,name,target,selfName)
 local vars={spell=name,target=target,player=selfName}
 return (message:gsub('%%([%a]+)%%',function(k) return vars[k] or '%'..k..'%' end))
end
local icons={star=1,circle=2,diamond=3,triangle=4,moon=5,square=6,cross=7,skull=8,
 rt1=1,rt2=2,rt3=3,rt4=4,rt5=5,rt6=6,rt7=7,rt8=8}
local function previewMarkers(message)
 return (message:gsub('{([^{}]+)}',function(mark)
  local n=icons[mark:lower()]
  if n then return '|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_'..n..':14:14|t' end
  return '{'..mark..'}'
 end))
end
-- Custom emotes require a hardware click on modern WoW clients.
-- Queue the most recent emote instead of sending a protected chat action from a spellcast event.
local function queueEmote(message,name)
 if not emotePrompt then
  local b=CreateFrame('Button','BuffAlertSendEmote',UIParent,'UIPanelButtonTemplate')
  b:SetSize(230,30); b:SetPoint('CENTER',UIParent,'CENTER',0,-160)
  b:SetFrameStrata('DIALOG'); b:SetMovable(true); b:EnableMouse(true)
  b:RegisterForDrag('LeftButton')
  b:SetScript('OnDragStart',b.StartMoving); b:SetScript('OnDragStop',b.StopMovingOrSizing)
  b:SetScript('OnClick',function(self)
   local payload=self.message
   self.message=nil; self:Hide()
   if payload then
    -- Custom EMOTE is protected even when sent from an addon button.
    -- Let the player send it through Blizzard's own chat edit box.
    local chatText='/e '..payload
    if ChatFrame_OpenChat then
     ChatFrame_OpenChat(chatText)
    elseif ChatFrameUtil and ChatFrameUtil.OpenChat then
     ChatFrameUtil.OpenChat(chatText)
    else
     print('|cffff0000Buff Alert:|r Could not open chat. Type: '..chatText)
    end
   end
  end)
  emotePrompt=b
 end
 emotePrompt.message=message
 emotePrompt:SetText('Prepare emote: '..name)
 emotePrompt:Show()
 local saved=message
 C_Timer.After(20,function()
  if emotePrompt and emotePrompt.message==saved then
   emotePrompt.message=nil
   emotePrompt:Hide()
  end
 end)
end
local function check(parent,label,x,y,value,callback)
 local b=CreateFrame('CheckButton',nil,parent,'UICheckButtonTemplate'); b:SetPoint('TOPLEFT',x,y); b:SetChecked(value)
 local t=b:CreateFontString(nil,'OVERLAY','GameFontNormal'); t:SetPoint('LEFT',b,'RIGHT',2,0); t:SetText(label)
 b:SetScript('OnClick',function(self) callback(self:GetChecked() and true or false) end); return b
end
local function button(parent,label,w,x,y,callback)
 local b=CreateFrame('Button',nil,parent,'UIPanelButtonTemplate'); b:SetSize(w,24); b:SetPoint('TOPLEFT',x,y); b:SetText(label); b:SetScript('OnClick',callback); return b
end
local function refresh()
 if not window then return end
 for _,r in pairs(window.rows) do r:Hide() end
 local ok,known=pcall(learned); if not ok or not known then known=nil end
 local y=0; local count=0
 for i,name in ipairs(spells) do
  if window.showAll or not known or known[name] then
   count=count+1; local s=setting(name); local r=window.rows[i]
   if not r then
    r=CreateFrame('Frame',nil,window.content); r:SetWidth(530); window.rows[i]=r
    r.icon=r:CreateTexture(nil,'ARTWORK'); r.icon:SetSize(24,24); r.icon:SetPoint('TOPLEFT',4,-4)
    r.check=check(r,name,32,0,s.enabled,function(v) s.enabled=v; refresh() end)
    r.channel=CreateFrame('Frame',nil,r,'UIDropDownMenuTemplate')
    r.channel:SetPoint('TOPRIGHT',r,'TOPRIGHT',9,5)
    UIDropDownMenu_SetWidth(r.channel,94)
    UIDropDownMenu_Initialize(r.channel,function(self)
     for _,option in ipairs({{'Whisper','WHISPER'},{'Emote','EMOTE'}}) do
      local label,value=option[1],option[2]
      local item=UIDropDownMenu_CreateInfo()
      item.text=label; item.value=value; item.checked=(s.channel==value)
      item.func=function()
       s.channel=value
       UIDropDownMenu_SetSelectedValue(self,value)
       UIDropDownMenu_SetText(self,label)
      end
      UIDropDownMenu_AddButton(item)
     end
    end)
    r.edit=CreateFrame('EditBox',nil,r,'InputBoxTemplate'); r.edit:SetSize(405,26); r.edit:SetPoint('TOPLEFT',48,-34); r.edit:SetAutoFocus(false); r.edit:SetMaxBytes(255)
    r.edit:SetScript('OnTextChanged',function(self,user) if user then s.message=self:GetText() end end)
    r.edit:SetScript('OnEscapePressed',function(self) self:ClearFocus() end); r.edit:SetScript('OnEnterPressed',function(self) self:ClearFocus() end)
    r.preview=button(r,'Preview',65,458,-35,function()
     local me=GetUnitName('player',true) or 'Player'
     local msg=previewMarkers(expand(s.message,name,'Example Player',me))
     if s.channel=='EMOTE' then
      print('|cffff8040Buff Alert emote preview: '..me..' '..msg..'|r')
     else
      print('|cffff80ffBuff Alert whisper preview: To Example Player: '..msg..'|r')
     end
    end)
   end
   r:ClearAllPoints(); r:SetPoint('TOPLEFT',0,-y); r:SetHeight(s.enabled and 70 or 34); r.icon:SetTexture(known and known[name] or 134400); r.check:SetChecked(s.enabled); UIDropDownMenu_SetSelectedValue(r.channel,s.channel); UIDropDownMenu_SetText(r.channel,s.channel=='EMOTE' and 'Emote' or 'Whisper'); r.channel:Show(); r.edit:SetText(s.message); r.edit:SetShown(s.enabled); r.preview:SetShown(s.enabled); r:Show(); y=y+r:GetHeight()
  end
 end
 window.content:SetHeight(math.max(y,1)); window.status:SetText(count==0 and 'No matching learned spells. Try Include unlearned spells.' or (known and '' or 'Spellbook unavailable; showing all listed spells.'))
end
local function open()
 if not window then
  local w=CreateFrame('Frame','BuffAlertWindow',UIParent,'BasicFrameTemplateWithInset'); window=w; w:SetSize(590,510); w:SetPoint('CENTER'); w:SetFrameStrata('DIALOG'); w:SetMovable(true); w:EnableMouse(true); w:RegisterForDrag('LeftButton'); w:SetScript('OnDragStart',w.StartMoving); w:SetScript('OnDragStop',w.StopMovingOrSizing); w.TitleText:SetText('Buff Alert - '..class); tinsert(UISpecialFrames,'BuffAlertWindow')
  check(w,'Debug',410,-32,db.debug,function(v) db.debug=v end)
  check(w,'Include unlearned spells',12,-32,false,function(v) w.showAll=v; refresh() end)
  local hint=w:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); hint:SetPoint('TOPLEFT',16,-70); hint:SetWidth(550); hint:SetJustifyH('LEFT'); hint:SetText('Select spell(s) below to add a custom target whisper or emote. Empty messages never send.')
  local scroll=CreateFrame('ScrollFrame',nil,w,'UIPanelScrollFrameTemplate'); scroll:SetPoint('TOPLEFT',16,-96); scroll:SetPoint('BOTTOMRIGHT',-34,100); w.content=CreateFrame('Frame',nil,scroll); w.content:SetSize(530,1); scroll:SetScrollChild(w.content); w.rows={}
  w.status=w:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); w.status:SetPoint('BOTTOMLEFT',16,82)
  local foot=w:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); foot:SetPoint('BOTTOMLEFT',16,15); foot:SetWidth(550); foot:SetJustifyH('LEFT'); foot:SetText('Available custom variables: %spell%  %target%  %player%\n\nExample (Mark of the Wild): %player% casts %spell% on %target%\nResult: (Your Name) casts Mark of the Wild on (Target Name)')
 end
 refresh(); window:Show()
end
frame:RegisterEvent('ADDON_LOADED'); frame:RegisterEvent('SPELLS_CHANGED'); frame:RegisterEvent('PLAYER_LOGIN')
for _,e in ipairs({'UNIT_SPELLCAST_SENT','UNIT_SPELLCAST_SUCCEEDED','UNIT_SPELLCAST_FAILED','UNIT_SPELLCAST_INTERRUPTED'}) do frame:RegisterUnitEvent(e,'player') end
frame:SetScript('OnEvent',function(_,event,unit,a,b,c)
 if event=='ADDON_LOADED' then if unit=='BuffAlert' then BuffAlertDB=BuffAlertDB or {debug=false,spells={}}; db=BuffAlertDB; db.enabled=nil; db.spells=db.spells or {} end; return end
 if event=='PLAYER_LOGIN' then
  print('|cffff0000Buff Alert|r|cffffffff: Type |r|cffff0000/ba|r|cffffffff for options!|r')
  return
 end
 if not db then return end
 if event=='SPELLS_CHANGED' then if window and window:IsShown() then refresh() end; return end
 if event=='UNIT_SPELLCAST_SENT' then
  if not readable(a) or not readable(b) or not readable(c) or type(a)~='string' or a=='' or type(b)~='string' or type(c)~='number' then return end
  local name=info(c); if not readable(name) or type(name)~='string' or not allowed[name] then return end
  local s=setting(name); if not s.enabled or not s.message:find('%S') then return end
  local entry={target=a,id=c,name=name}; pending[b]=entry; C_Timer.After(120,function() if pending[b]==entry then pending[b]=nil end end); debugPrint('Captured',name,a); return
 end
 if not readable(a) or type(a)~='string' then return end
 local entry=pending[a]; pending[a]=nil
 if not entry or event~='UNIT_SPELLCAST_SUCCEEDED' or not readable(b) or b~=entry.id then return end
 local s=setting(entry.name); if not s.enabled or not s.message:find('%S') then return end
 local me=GetUnitName('player',true); if not readable(me) or type(me)~='string' or entry.target:lower()==me:lower() then return end
 -- Reject known non-player recipients; unknown recipients are left to chat API validation.
 for _,u in ipairs({'target','mouseover','focus','pet'}) do if UnitExists(u) then local n=GetUnitName(u,true); if readable(n) and n==entry.target and readable(UnitIsPlayer(u)) and not UnitIsPlayer(u) then debugPrint('Non-player recipient'); return end end end
 local message=expand(s.message,entry.name,entry.target,me); if #message>255 then debugPrint('Expanded message exceeds 255 bytes'); return end
 local send=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage; if not send then return end
 if s.channel=='EMOTE' then
  queueEmote(message,entry.name)
  debugPrint('Emote queued (click Send emote)',entry.name)
 else
  local ok,err=pcall(send,message,'WHISPER',nil,entry.target)
  if ok then debugPrint('Whisper requested for',entry.target) else debugPrint('Whisper failed',err) end
 end
end)
SLASH_BUFFALERT1='/ba'; SLASH_BUFFALERT2='/buffalert'; SlashCmdList.BUFFALERT=function(msg) if not db then return end; if msg:lower():match('^%s*debug%s*$') then db.debug=not db.debug; print('Buff Alert debug: '..(db.debug and 'ON' or 'OFF')) else open() end end

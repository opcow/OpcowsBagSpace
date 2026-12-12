-- Opcow's Bag Space: a movable number showing your free bag slots.
--   Drag to move, Shift-click to lock or unlock, click to open your bags.
--   Profession bags (herb, soul, quiver ...) only take some items, so their free slots get their
--   own icon and number; /obs special adds them to the main number instead.
--   Drop an item on it to also show how many of that item you carry (per character);
--   right-click an item's icon to stop (asks first).

local PREFIX = "|cff66ccffBag Space:|r "
local ICON = "Interface\\Icons\\INV_Misc_Bag_08"
-- at or under this many free slots the number turns yellow, at 0 red
local DEFAULTS = {
    point = "CENTER", relPoint = "CENTER", x = 0, y = -200,
    scale = 1, locked = false, special = false, warn = 5,
}

local db
-- this character's tracked item IDs, in the order they were added
local items

local function Print(msg)
    print(PREFIX .. msg)
end

local GetFree = (C_Container and C_Container.GetContainerNumFreeSlots) or GetContainerNumFreeSlots
local GetSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
local GetCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local GetIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
local issecret = issecretvalue or function() return false end

local function ItemName(id)
    local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
    if not name and GetItemInfo then
        name = GetItemInfo(id)
    end
    return name or ("item " .. id)
end

-- a separate reagent bag slot, in clients that have one; Forever's reagent bags are profession
-- bags in the normal bag slots
local REAGENT = Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag
local SPECIAL_ICON = "Interface\\Icons\\INV_Misc_Bag_10_Green"
local ToInventoryID = (C_Container and C_Container.ContainerIDToInventoryID) or ContainerIDToInventoryID

-- the icon of the bag in a bag slot
local function BagIcon(bag)
    local slot = bag and bag > 0 and ToInventoryID and ToInventoryID(bag)
    return slot and GetInventoryItemTexture and GetInventoryItemTexture("player", slot) or SPECIAL_ICON
end

-- free and total slots in general bags, and in profession (reagent) bags, plus the first
-- profession bag, for its icon (sTotal is 0 when there are none)
local function Count()
    local free, total, sFree, sTotal, sBag = 0, 0, 0, 0, nil
    local bags = {}
    for bag = 0, NUM_BAG_SLOTS or 4 do
        bags[#bags + 1] = bag
    end
    if REAGENT and REAGENT > (NUM_BAG_SLOTS or 4) then
        bags[#bags + 1] = REAGENT
    end
    for _, bag in ipairs(bags) do
        local size = GetSlots(bag) or 0
        if size > 0 then
            local n, kind = GetFree(bag)
            n = n or 0
            if (kind or 0) == 0 and bag ~= REAGENT then
                free, total = free + n, total + size
            else
                sFree, sTotal = sFree + n, sTotal + size
                sBag = sBag or bag
            end
        end
    end
    return free, total, sFree, sTotal, sBag
end

-- the frame ------------------------------------------------------------------------------------------

local f = CreateFrame("Button", "OpcowsBagSpaceFrame", UIParent)
f:SetSize(60, 26)
f:SetFrameStrata("MEDIUM")
f:SetMovable(true)
f:SetClampedToScreen(true)
f:RegisterForDrag("LeftButton")
f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
f:Hide()

local bg = f:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0, 0, 0, 0.4)

local icon = f:CreateTexture(nil, "ARTWORK")
icon:SetSize(20, 20)
icon:SetPoint("LEFT", 3, 0)
icon:SetTexture(ICON)
icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local text = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
text:SetPoint("LEFT", icon, "RIGHT", 4, 0)

-- profession (reagent) bags' own icon and free slot count, shown while you have one, unless
-- /obs special adds them to the main number
local rIcon = f:CreateTexture(nil, "ARTWORK")
rIcon:SetSize(20, 20)
rIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
local rText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
rText:SetPoint("LEFT", rIcon, "RIGHT", 4, 0)

local buttons = {}
local ItemButton -- made below, once the frame's own scripts exist

-- white, yellow at db.warn or less, red at 0
local function ColourFree(fs, n)
    if n == 0 then
        fs:SetTextColor(1, 0.25, 0.25)
    elseif n <= db.warn then
        fs:SetTextColor(1, 0.82, 0)
    else
        fs:SetTextColor(1, 1, 1)
    end
end

local function Update()
    if not db then
        return
    end
    local free, _, sFree, sTotal, sBag = Count()
    local n = db.special and free + sFree or free
    text:SetText(n)
    ColourFree(text, n)
    local x = 3 + 20 + 4 + text:GetStringWidth()
    if sTotal > 0 and not db.special then
        rIcon:SetTexture(BagIcon(sBag))
        rIcon:ClearAllPoints()
        rIcon:SetPoint("LEFT", f, "LEFT", x + 10, 0)
        rText:SetText(sFree)
        ColourFree(rText, sFree)
        rIcon:Show()
        rText:Show()
        x = x + 10 + 20 + 4 + rText:GetStringWidth()
    else
        rIcon:Hide()
        rText:Hide()
    end
    for i, id in ipairs(items or {}) do
        local b = ItemButton(i)
        b.id = id
        b.icon:SetTexture(GetIcon(id) or "Interface\\Icons\\INV_Misc_QuestionMark")
        local c = GetCount(id) or 0
        b.count:SetText(c)
        if not issecret(c) and c == 0 then
            b.count:SetTextColor(1, 0.25, 0.25)
        else
            b.count:SetTextColor(1, 1, 1)
        end
        local w = 20 + 4 + b.count:GetStringWidth()
        b:SetWidth(w)
        b.index = i
        if not b.dragging then -- a dragged icon follows the cursor instead
            b:ClearAllPoints()
            b:SetPoint("LEFT", f, "LEFT", x + 10, 0)
        end
        b:Show()
        x = x + 10 + w
    end
    for i = #(items or {}) + 1, #buttons do
        buttons[i]:Hide()
        buttons[i].id = nil
    end
    f:SetWidth(x + 6)
end

-- the item on the cursor (picked up from your bags) becomes a tracked item
local function AddFromCursor()
    local kind, id, link = GetCursorInfo()
    if kind ~= "item" or not id then
        return false
    end
    ClearCursor()
    for _, v in ipairs(items) do
        if v == id then
            Print((link or ItemName(id)) .. " is already counted.")
            return true
        end
    end
    items[#items + 1] = id
    Update()
    Print("counting " .. (link or ItemName(id)) .. ". Right-click its icon to stop.")
    return true
end

local function Remove(id)
    for i, v in ipairs(items) do
        if v == id then
            table.remove(items, i)
            Update()
            Print("stopped counting " .. ItemName(id) .. ".")
            return
        end
    end
end

StaticPopupDialogs.OPCOWSBAGSPACE_REMOVE = {
    text = "Stop counting %s?",
    button1 = YES or "Yes",
    button2 = NO or "No",
    OnAccept = function(_, id)
        Remove(id)
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

local function Place()
    f:ClearAllPoints()
    f:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
    f:SetScale(db.scale)
end

local function ShowTip(self)
    local free, total, sFree, sTotal = Count()
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText("Bag Space")
    GameTooltip:AddDoubleLine("Free", free .. " / " .. total, 1, 1, 1, 1, 1, 1)
    if sTotal > 0 then
        GameTooltip:AddDoubleLine("Profession bags" .. (db.special and " (in the number)" or ""),
            sFree .. " / " .. sTotal, 1, 1, 1, 1, 1, 1)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Click: open bags", 0.5, 0.5, 0.5)
    GameTooltip:AddLine(db.locked and "Shift-click: unlock to move" or "Drag: move. Shift-click: lock",
        0.5, 0.5, 0.5)
    GameTooltip:AddLine("Drop an item here: count it", 0.5, 0.5, 0.5)
    GameTooltip:Show()
end

local function DragStart()
    if not db.locked then
        GameTooltip:Hide()
        f:StartMoving()
    end
end
local function DragStop()
    f:StopMovingOrSizing()
    local point, _, relPoint, x, y = f:GetPoint()
    db.point, db.relPoint, db.x, db.y = point, relPoint, x, y
end
-- a click with an item on the cursor adds it; otherwise left-click opens bags, Shift-click locks
local function Clicked(tipOwner, button)
    if AddFromCursor() then
        return
    end
    if button == "RightButton" then
        return
    end
    if IsShiftKeyDown() then
        db.locked = not db.locked
        Print(db.locked and "locked." or "unlocked: drag to move.")
        if tipOwner then
            tipOwner:GetScript("OnEnter")(tipOwner)
        end
    elseif ToggleAllBags then
        ToggleAllBags()
    end
end

f:SetScript("OnDragStart", DragStart)
f:SetScript("OnDragStop", DragStop)
f:SetScript("OnReceiveDrag", AddFromCursor)
f:SetScript("OnClick", function(self, button) Clicked(self, button) end)
f:SetScript("OnEnter", ShowTip)
f:SetScript("OnLeave", function() GameTooltip:Hide() end)

local function ShowItemTip(self)
    if not self.id then
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetItemByID(self.id)
    local bags, all = GetCount(self.id) or 0, GetCount(self.id, true) or 0
    if not issecret(bags) and not issecret(all) and all > bags then
        GameTooltip:AddLine(" ")
        GameTooltip:AddDoubleLine("In your bags", bags, 1, 1, 1, 1, 1, 1)
        GameTooltip:AddDoubleLine("With your bank", all, 1, 1, 1, 1, 1, 1)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Drag: change its place", 0.5, 0.5, 0.5)
    GameTooltip:AddLine("Right-click: stop counting it", 0.5, 0.5, 0.5)
    GameTooltip:AddLine("Click: open bags. Drop an item here: count it", 0.5, 0.5, 0.5)
    GameTooltip:Show()
end

-- dragging an item icon changes its place in the row --------------------------------------------------

-- a gold line where the dragged icon will land
local marker = f:CreateTexture(nil, "OVERLAY")
marker:SetSize(2, 22)
marker:SetColorTexture(1, 0.82, 0, 1)
marker:Hide()

-- the cursor's x in the frame's coordinates
local function CursorX()
    local x = GetCursorPosition()
    return x / f:GetEffectiveScale()
end

-- where the dragged button would go among the other shown icons: 1 = first
local function DropIndex(dragged, cx)
    local k = 1
    for i = 1, #items do
        local b = buttons[i]
        if b ~= dragged and b:IsShown() then
            local bx = b:GetCenter()
            if bx and bx < cx then
                k = k + 1
            end
        end
    end
    return k
end

-- the other shown icons, in order
local function Others(dragged)
    local list = {}
    for i = 1, #items do
        if buttons[i] ~= dragged and buttons[i]:IsShown() then
            list[#list + 1] = buttons[i]
        end
    end
    return list
end

local function FollowCursor(b)
    local cx = CursorX()
    local _, cy = f:GetCenter()
    b:ClearAllPoints()
    b:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx, cy)
    local others = Others(b)
    local k = DropIndex(b, cx)
    marker:ClearAllPoints()
    if others[k] then
        marker:SetPoint("RIGHT", others[k], "LEFT", -4, 0)
    elseif others[#others] then
        marker:SetPoint("LEFT", others[#others], "RIGHT", 4, 0)
    else
        marker:Hide()
        return
    end
    marker:Show()
end

local function ItemDragStart(b)
    -- lock only keeps the window in place: reordering works either way
    if not b.id then
        return
    end
    GameTooltip:Hide()
    b.dragging = true
    b:SetAlpha(0.7)
    b:SetFrameLevel(f:GetFrameLevel() + 5)
    b:SetScript("OnUpdate", FollowCursor)
    FollowCursor(b)
end

local function ItemDragStop(b)
    if not b.dragging then
        return
    end
    b.dragging = nil
    b:SetScript("OnUpdate", nil)
    b:SetAlpha(1)
    b:SetFrameLevel(f:GetFrameLevel() + 1)
    marker:Hide()
    local k = DropIndex(b, CursorX())
    local from = b.index
    if from and items[from] then
        local id = table.remove(items, from)
        table.insert(items, math.min(k, #items + 1), id)
    end
    Update()
end

ItemButton = function(i)
    local b = buttons[i]
    if b then
        return b
    end
    b = CreateFrame("Button", nil, f)
    b:SetHeight(26)
    b:RegisterForDrag("LeftButton")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(20, 20)
    b.icon:SetPoint("LEFT")
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.count = b:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    b.count:SetPoint("LEFT", b.icon, "RIGHT", 4, 0)
    b:SetScript("OnDragStart", ItemDragStart)
    b:SetScript("OnDragStop", ItemDragStop)
    b:SetScript("OnReceiveDrag", AddFromCursor)
    b:SetScript("OnClick", function(self, button)
        if button == "RightButton" and self.id and GetCursorInfo() == nil then
            GameTooltip:Hide()
            StaticPopup_Show("OPCOWSBAGSPACE_REMOVE", ItemName(self.id), nil, self.id)
        else
            Clicked(self, button)
        end
    end)
    b:SetScript("OnEnter", ShowItemTip)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    buttons[i] = b
    return b
end

-- events ----------------------------------------------------------------------------------------------

-- BAG_UPDATE fires once per bag, often several at a time: count once after them
local pending
local function Schedule()
    if not pending then
        pending = true
        C_Timer.After(0.1, function()
            pending = nil
            Update()
        end)
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("BAG_UPDATE")
-- an item's icon or name may arrive from the server after we first ask
events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
-- newer clients send this when a bag is put in or taken out of a bag slot; older ones don't have it,
-- and registering an unknown event is an error there
pcall(events.RegisterEvent, events, "BAG_CONTAINER_UPDATE")
events:SetScript("OnEvent", function(self, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= "OpcowsBagSpace" then
            return
        end
        OpcowsBagSpaceDB = OpcowsBagSpaceDB or {}
        db = OpcowsBagSpaceDB
        OpcowsBagSpaceCharDB = OpcowsBagSpaceCharDB or {}
        OpcowsBagSpaceCharDB.items = OpcowsBagSpaceCharDB.items or {}
        items = OpcowsBagSpaceCharDB.items
        for k, v in pairs(DEFAULTS) do
            if db[k] == nil then
                db[k] = v
            end
        end
        self:UnregisterEvent("ADDON_LOADED")
        Place()
        f:SetShown(not db.hidden)
    elseif db then
        Schedule()
    end
end)

-- slash command -----------------------------------------------------------------------------------------

SLASH_OPCOWSBAGSPACE1 = "/obs"
SlashCmdList.OPCOWSBAGSPACE = function(msg)
    local cmd, rest = strtrim(msg or ""):lower():match("^(%S*)%s*(.-)$")
    if cmd == "lock" or cmd == "unlock" then
        db.locked = cmd == "lock"
        Print(db.locked and "locked." or "unlocked: drag to move.")
    elseif cmd == "scale" and tonumber(rest) then
        db.scale = math.max(0.5, math.min(3, tonumber(rest)))
        Place()
        Print("scale " .. db.scale .. ".")
    elseif cmd == "warn" and tonumber(rest) then
        db.warn = math.max(0, math.floor(tonumber(rest)))
        Update()
        Print("yellow at " .. db.warn .. " free or less.")
    elseif cmd == "special" then
        db.special = not db.special
        Update()
        Print(db.special and "profession bags added to the main number."
            or "profession bags shown on their own.")
    elseif cmd == "show" or cmd == "hide" then
        db.hidden = cmd == "hide"
        f:SetShown(not db.hidden)
    elseif cmd == "reset" then
        for _, k in ipairs({ "point", "relPoint", "x", "y", "scale" }) do
            db[k] = DEFAULTS[k]
        end
        Place()
        Print("position reset.")
    else
        Print("/obs lock | unlock | scale <0.5-3> | warn <n> | special | show | hide | reset")
        Print("Drop an item on it to count it; right-click its icon to stop.")
    end
end

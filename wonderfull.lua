-- wonderfull by rafovv
-- Xeno / Voxel Wars

local Services = setmetatable({}, { __index = function(t, k)
    local s = game:GetService(k); rawset(t, k, s); return s
end })
local Players = Services.Players
local RunService = Services.RunService
local UIS = Services.UserInputService
local TweenService = Services.TweenService
local CoreGui = Services.CoreGui
local HttpService = Services.HttpService

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

if getgenv()._wonderfull_unload then pcall(getgenv()._wonderfull_unload) end

local Connections = {}
local UIConnections = {}
local function conn(sig, fn)
    local c = sig:Connect(fn); table.insert(Connections, c); return c
end
local function uiConn(sig, fn)
    local c = sig:Connect(fn); table.insert(UIConnections, c); return c
end
local guiParent = (gethui and gethui()) or CoreGui

local function safeNew(cls, props)
    local ok, inst = pcall(Instance.new, cls)
    if not ok then return nil end
    if props then for k, v in pairs(props) do pcall(function() inst[k] = v end) end end
    return inst
end
local function newcclosure_safe(fn)
    if newcclosure then
        local ok, res = pcall(newcclosure, fn)
        if ok then return res end
    end
    return fn
end
local function isCaller()
    if not checkcaller then return true end
    local ok, res = pcall(checkcaller)
    return ok and res
end
local function log(...) if print then pcall(print, ...) end end

-- AntiDetect
local AntiDetect = { unloaders = {} }
function AntiDetect.addCleanup(fn) table.insert(AntiDetect.unloaders, fn) end
function AntiDetect.run()
    for i = #AntiDetect.unloaders, 1, -1 do pcall(AntiDetect.unloaders[i]) end
    table.clear(AntiDetect.unloaders)
end

-- Config
local Config = {
    Aim = {
        Enabled = false, Key = Enum.KeyCode.Q, Activation = "Hold",
        AimMode = "Camera",
        Method = "Crosshair", FOV = 120, Smoothness = 30, Bone = "Head",
        TeamCheck = true, FriendCheck = true, AliveCheck = true,
        Prediction = true, PredictionLead = 0.15,
        ShowFOV = true, FOVColor = Color3.fromRGB(255, 90, 90), FOVThickness = 1.5,
    },
    Silent = {
        Enabled = false, Key = Enum.KeyCode.E, Activation = "Always",
        FOV = 150, HitChance = 100, VisibleOnly = true,
        HookMouse = true, HookNamecall = true, HookRemotes = true, Debug = false,
    },
    Trigger = {
        Enabled = false, Key = Enum.KeyCode.R, Activation = "Hold",
        FOV = 30, Delay = 0.05, MaxDist = 500, VisibleOnly = true,
    },
    ESP = {
        Enabled = true, Boxes = true, BoxStyle = "Corners", CornerSize = 0.25,
        BoxFill = false, BoxFillAlpha = 0.15,
        Names = true, Health = true, Distance = true, Weapon = true,
        Skeleton = true, Tracers = true, TracerFrom = "Bottom",
        TeamColor = true, Rainbow = false, RainbowSpeed = 1,
        VisibleColor = Color3.fromRGB(80, 255, 120),
        HiddenColor = Color3.fromRGB(255, 60, 60),
        TeamColorValue = Color3.fromRGB(0, 190, 255),
        TextSize = 14, BoxThickness = 1.5,
        AspectRatio = 0.45,
        MaxRenderDist = 1500,
    },
    Chams = {
        Enabled = false,
        VisibleFill = Color3.fromRGB(0, 220, 100),
        HiddenFill = Color3.fromRGB(255, 50, 50),
        FillTransparency = 0.5,
        OutlineColor = Color3.fromRGB(255, 255, 255),
        OutlineTransparency = 0.3,
    },
    Vehicle = {
        AimEnabled = true, AimMode = "Center", AimLead = 0.25, AimPriority = false,
        SilentEnabled = true, SilentMode = "Center",
        TriggerEnabled = true,
        ESPEnabled = true, ESPBoxes = true, ESPType = true, ESPHP = true,
        ESPSpeed = true, ESPDirection = true, ESPDriver = true,
        ESPMaxDist = 2500, ESPColor = Color3.fromRGB(255, 180, 60),
        ChamsEnabled = true,
        ChamsVisible = Color3.fromRGB(0, 220, 100),
        ChamsHidden = Color3.fromRGB(255, 50, 50),
        ChamsFillTransparency = 0.5,
        ChamsOutline = Color3.fromRGB(255, 255, 255),
        ChamsOutlineTransparency = 0.3,
    },
    Misc = {
        Watermark = true,
        Crosshair = false, CrosshairColor = Color3.fromRGB(255, 255, 255),
        CrosshairSize = 10, CrosshairGap = 4, CrosshairThickness = 1.5,
        UnloadKey = Enum.KeyCode.F10, ToggleMenuKey = Enum.KeyCode.F9,
        Language = "en",
        ShowAvatar = true,
        AvatarInWatermark = true,
        AvatarAssetId = "",
    },
}

local function getCfg(path)
    local cur = Config
    for i = 1, #path do cur = cur[path[i]] end
    return cur
end
local function setCfg(path, value)
    local cur = Config
    for i = 1, #path - 1 do cur = cur[path[i]] end
    cur[path[#path]] = value
end

-- Localisation
local EN_TO_RU = {
    ["Aimbot"]="Аимбот", ["Visuals"]="Визуалы", ["Vehicle"]="Транспорт",
    ["Trigger"]="Триггер", ["Misc"]="Разное", ["Settings"]="Настройки", ["Config"]="Конфиг",
    ["Enable"]="Включить", ["Aimbot Key"]="Кнопка аимбота", ["Activation"]="Активация",
    ["Aim Mode"]="Режим прицела", ["Target Method"]="Метод выбора цели",
    ["FOV"]="FOV", ["Smoothness"]="Плавность", ["Bone"]="Кость",
    ["Team Check"]="Проверка команды", ["Friend Check"]="Проверка друзей",
    ["Alive Check"]="Проверка жизни", ["Prediction"]="Предсказание",
    ["Prediction Lead"]="Упреждение", ["Show FOV Circle"]="Показывать круг FOV",
    ["FOV Color"]="Цвет FOV", ["FOV Thickness"]="Толщина FOV",
    ["Enable Silent"]="Включить Silent", ["Silent Key"]="Кнопка Silent",
    ["Hit Chance"]="Шанс попадания", ["Visible Only"]="Только видимые",
    ["Hook Mouse"]="Хук мыши", ["Hook Namecall"]="Хук Namecall",
    ["Hook Remotes"]="Хук Remote", ["Debug Log"]="Лог отладки",
    ["Enable ESP"]="Включить ESP", ["Boxes"]="Боксы", ["Box Style"]="Стиль бокса",
    ["Corner Size"]="Размер углов", ["Box Fill"]="Заливка бокса",
    ["Box Fill Alpha"]="Прозрачность заливки", ["Names"]="Имена",
    ["Health"]="Здоровье", ["Distance"]="Дистанция", ["Weapon"]="Оружие",
    ["Skeleton"]="Скелет", ["Tracers"]="Трейсеры", ["Tracer From"]="Трейсер из",
    ["Team Color"]="Цвет команды", ["Rainbow"]="Радуга",
    ["Rainbow Speed"]="Скорость радуги", ["Visible Color"]="Видимый цвет",
    ["Hidden Color"]="Скрытый цвет", ["Text Size"]="Размер текста",
    ["Box Thickness"]="Толщина бокса", ["Aspect Ratio"]="Соотношение сторон",
    ["Max Render Dist"]="Макс. дистанция рендера",
    ["Enable Chams"]="Включить Chams", ["Visible Fill"]="Видимая заливка",
    ["Hidden Fill"]="Скрытая заливка", ["Fill Transparency"]="Прозрачность заливки",
    ["Outline Color"]="Цвет обводки", ["Outline Transparency"]="Прозрачность обводки",
    ["Target Vehicles"]="Целиться в транспорт", ["Aim Point"]="Точка прицела",
    ["Vehicle Lead"]="Упреждение транспорта", ["Vehicle Priority"]="Приоритет транспорта",
    ["Silent Target Vehicles"]="Silent в транспорт", ["Silent Aim Point"]="Точка Silent",
    ["Trigger Target Vehicles"]="Триггер в транспорт", ["Vehicle ESP"]="ESP транспорта",
    ["Vehicle Boxes"]="Боксы транспорта", ["Vehicle Type"]="Тип транспорта",
    ["Vehicle HP"]="HP транспорта", ["Vehicle Speed"]="Скорость транспорта",
    ["Vehicle Direction"]="Направление транспорта", ["Vehicle Driver"]="Водитель",
    ["ESP Max Dist"]="Макс. дист. ESP", ["Vehicle Color"]="Цвет транспорта",
    ["Vehicle Chams"]="Chams транспорта", ["Chams Visible"]="Chams видимый",
    ["Chams Hidden"]="Chams скрытый",
    ["Chams Fill Transparency"]="Прозрачность заливки Chams",
    ["Chams Outline"]="Обводка Chams",
    ["Chams Outline Transparency"]="Прозрачность обводки Chams",
    ["Enable Trigger"]="Включить триггер", ["Trigger Key"]="Кнопка триггера",
    ["Delay"]="Задержка", ["Max Distance"]="Макс. дистанция",
    ["Watermark"]="Водяной знак", ["Crosshair"]="Прицел",
    ["Crosshair Color"]="Цвет прицела", ["Crosshair Size"]="Размер прицела",
    ["Crosshair Gap"]="Зазор прицела", ["Crosshair Thickness"]="Толщина прицела",
    ["Menu Toggle Key"]="Кнопка меню", ["Unload Key"]="Кнопка выгрузки",
    ["Language"]="Язык", ["Save Config"]="Сохранить конфиг",
    ["Load Config"]="Загрузить конфиг", ["Search..."]="Поиск...",
    ["Hold"]="Удержание", ["Toggle"]="Переключение", ["Always"]="Всегда",
    ["Camera"]="Камера", ["Mouse"]="Мышь", ["Crosshair"]="Прицел",
    ["Player"]="Игрок", ["Visible"]="Видимые", ["Head"]="Голова",
    ["UpperTorso"]="Верх туловища", ["Torso"]="Туловище",
    ["Corners"]="Углы", ["Full"]="Полный", ["Bottom"]="Снизу",
    ["Center"]="Центр", ["Seat"]="Сиденье", ["Engine"]="Двигатель",
    ["Aim"]="Аим", ["Silent Aim"]="Silent Aim", ["Chams"]="Chams", ["ESP"]="ESP",
    ["Avatar"]="Аватарка", ["Avatar Asset ID"]="ID аватарки",
    ["Show Avatar"]="Показывать аватарку",
    ["Avatar In Watermark"]="Аватарка в водяном знаке",
}

local function L(str)
    if Config.Misc.Language == "ru" then
        local t = EN_TO_RU[str]
        if t then return t end
    end
    return str
end

-- FrameState
local FrameState = {
    frame = 0, clock = 0, dt = 0,
    cameraPos = Vector3.zero,
    cameraCF = CFrame.new(),
    viewport = Vector2.new(1280, 720),
    center = Vector2.new(640, 360),
    mousePos = Vector2.new(640, 360),
    exclude = { Camera },
    excludeBuiltFrame = -1,
    excludeChar = nil,
}

local sharedRayParams = RaycastParams.new()
sharedRayParams.FilterType = Enum.RaycastFilterType.Exclude

local function updateFrameState(dt)
    FrameState.frame = FrameState.frame + 1
    FrameState.clock = os.clock()
    FrameState.dt = dt
    FrameState.cameraCF = Camera.CFrame
    FrameState.cameraPos = FrameState.cameraCF.Position
    FrameState.viewport = Camera.ViewportSize
    FrameState.center = Vector2.new(FrameState.viewport.X * 0.5, FrameState.viewport.Y * 0.5)
    local ml = UIS:GetMouseLocation()
    FrameState.mousePos = Vector2.new(ml.X, ml.Y)
    local curChar = LP.Character
    if FrameState.excludeBuiltFrame == -1
        or FrameState.frame - FrameState.excludeBuiltFrame >= 30
        or FrameState.excludeChar ~= curChar then
        local ex = { Camera }
        if curChar then table.insert(ex, curChar) end
        FrameState.exclude = ex
        FrameState.excludeBuiltFrame = FrameState.frame
        FrameState.excludeChar = curChar
        sharedRayParams.FilterDescendantsInstances = ex
    end
end

-- Vehicle detection
local VehicleTypes = {
    Tank = {"tank","armor","apc","ifv","mbt","artillery","btr","bmp","t72","t90","abrams","panzer"},
    Plane = {"plane","jet","fighter","bomber","aircraft","f16","f22","f35","su-","mig"},
    Heli = {"heli","chopper","helicopter","mi24","uh60","ka-"},
    Car = {"car","truck","jeep","suv","sedan","pickup","van","bus","bike","motorcycle"},
    Boat = {"boat","ship","barge","vessel","yacht","raft"},
}
local VehiclePartHints = {
    Plane = {"aileron","propeller","jetengine","wings","fuselage","wing"},
    Heli = {"rotor","rotorblade","tailrotor"},
    Tank = {"turret","cannon","tread","track","gunbarrel"},
}
local VTypeShort = { Tank="TANK", Plane="PLANE", Heli="HELI", Car="CAR", Boat="BOAT", Vehicle="VEH" }

local function classifyVehicle(model)
    if not model then return "Vehicle" end
    local text = model.Name:lower()
    local ok, attrs = pcall(function() return model:GetAttributes() end)
    if ok and attrs then
        for _, v in pairs(attrs) do
            if type(v) == "string" then text = text .. " " .. v:lower() end
        end
    end
    for _, vtype in ipairs({"Tank","Plane","Heli","Boat","Car"}) do
        for _, pat in ipairs(VehicleTypes[vtype]) do
            if text:find(pat, 1, true) then return vtype end
        end
    end
    local ok2, desc = pcall(function() return model:GetDescendants() end)
    if ok2 and desc then
        local found = {}
        local scanned = 0
        for _, d in ipairs(desc) do
            if scanned >= 60 then break end
            if d:IsA("BasePart") then
                scanned = scanned + 1
                local n = d.Name:lower()
                for vtype, pats in pairs(VehiclePartHints) do
                    for _, pat in ipairs(pats) do
                        if n:find(pat, 1, true) then
                            found[vtype] = (found[vtype] or 0) + 1
                        end
                    end
                end
            end
        end
        local best, bestN = nil, 0
        for vtype, n in pairs(found) do
            if n > bestN then best, bestN = vtype, n end
        end
        if best then return best end
    end
    return "Vehicle"
end

local function findVehicleModel(seatPart)
    if not seatPart then return nil end
    local p = seatPart.Parent
    if p and p:IsA("Model") then
        local count = 0
        pcall(function()
            for _, d in ipairs(p:GetDescendants()) do
                if d:IsA("BasePart") then count = count + 1; if count >= 2 then break end end
            end
        end)
        if count >= 2 then return p end
    end
    local cur = seatPart
    for _ = 1, 6 do
        local anc = cur:FindFirstAncestorOfClass("Model")
        if not anc then break end
        local count = 0
        pcall(function()
            for _, d in ipairs(anc:GetDescendants()) do
                if d:IsA("BasePart") then count = count + 1; if count >= 3 then break end end
            end
        end)
        if count >= 3 then return anc end
        cur = anc
    end
    return nil
end

local function findVehicleHPObjects(model)
    local hpObj, maxHPObj
    local attrsHP, attrsMax
    local ok, attrs = pcall(function() return model:GetAttributes() end)
    if ok and attrs then
        attrsHP = attrs.Health or attrs.HP or attrs.health or attrs.hp
        attrsMax = attrs.MaxHealth or attrs.MaxHP or attrs.maxHealth or attrs.maxHP
    end
    local ok2, desc = pcall(function() return model:GetDescendants() end)
    if ok2 and desc then
        for _, d in ipairs(desc) do
            if d:IsA("ValueBase") then
                local n = d.Name:lower()
                if not hpObj and (n == "health" or n == "hp" or n == "currenthp" or n == "curhealth") then
                    hpObj = d
                elseif not maxHPObj and (n == "maxhealth" or n == "maxhp" or n == "maximumhealth") then
                    maxHPObj = d
                end
                if hpObj and maxHPObj then break end
            end
        end
    end
    return hpObj, maxHPObj, attrsHP, attrsMax
end

local function detectVehicle(seatPart)
    if not seatPart then return nil, nil end
    if not (seatPart:IsA("VehicleSeat") or seatPart:IsA("Seat")) then return nil, nil end
    local model = findVehicleModel(seatPart)
    if not model then return nil, nil end
    local vtype = classifyVehicle(model)
    local hpObj, maxHPObj, attrsHP, attrsMax = findVehicleHPObjects(model)
    local info = {
        model = model, seat = seatPart,
        type = vtype, typeShort = VTypeShort[vtype] or "VEH",
        hpObj = hpObj, maxHPObj = maxHPObj,
        attrsHP = attrsHP, attrsMax = attrsMax,
        primaryPart = model.PrimaryPart,
    }
    return model, info
end

-- Targeting
local Targeting = {}
local CharCache = setmetatable({}, { __mode = "k" })
local BoneCache = setmetatable({}, { __mode = "k" })
local visibilityCache = setmetatable({}, { __mode = "k" })
local friendCache = setmetatable({}, { __mode = "k" })

local function getCharInfo(plr)
    local char = plr.Character
    if not char or char.Parent == nil then return nil end
    local cached = CharCache[char]
    if cached then
        if not cached.hum or cached.hum.Parent == nil then
            cached.hum = char:FindFirstChildOfClass("Humanoid")
        end
        if not cached.head or cached.head.Parent == nil then
            cached.head = char:FindFirstChild("Head")
        end
        if not cached.root or cached.root.Parent == nil then
            cached.root = char:FindFirstChild("HumanoidRootPart")
                or char:FindFirstChild("Torso")
                or char:FindFirstChild("UpperTorso")
        end
    else
        cached = {
            char = char,
            hum = char:FindFirstChildOfClass("Humanoid"),
            head = char:FindFirstChild("Head"),
            root = char:FindFirstChild("HumanoidRootPart")
                or char:FindFirstChild("Torso")
                or char:FindFirstChild("UpperTorso"),
            seatPart = nil, vehicle = nil, vehicleInfo = nil, lastSeatCheck = 0,
        }
        CharCache[char] = cached
    end
    if FrameState.frame - cached.lastSeatCheck >= 5 then
        cached.lastSeatCheck = FrameState.frame
        local seatPart = cached.hum and cached.hum.SeatPart or nil
        if seatPart ~= cached.seatPart then
            cached.seatPart = seatPart
            if seatPart then
                local model, info = detectVehicle(seatPart)
                cached.vehicle = model
                cached.vehicleInfo = info
            else
                cached.vehicle = nil
                cached.vehicleInfo = nil
            end
        end
    end
    return cached
end

local function getBoneDict(char)
    local b = BoneCache[char]
    if b then return b end
    local dict = {}
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then dict[d.Name] = d end
    end
    BoneCache[char] = dict
    return dict
end

local function isAlive(plr)
    local ci = getCharInfo(plr)
    return ci ~= nil and ci.hum ~= nil and ci.hum.Health > 0
end
local function getHealth(plr)
    local ci = getCharInfo(plr)
    return ci and ci.hum and ci.hum.Health or 0
end
local function isFriend(plr)
    local cached = friendCache[plr]
    if cached ~= nil then return cached end
    local ok, res = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
    local val = ok and res or false
    friendCache[plr] = val
    return val
end
local function isTeammate(plr)
    local t1, t2 = LP.Team, plr.Team
    return t1 ~= nil and t2 ~= nil and t1 == t2
end

local VIS_THROTTLE = 12
local function raycastVisible(ci)
    local targetPart = ci.head
    if not targetPart and ci.vehicleInfo then
        targetPart = ci.vehicleInfo.primaryPart or ci.vehicleInfo.seat
    end
    if not targetPart then return false end
    local origin = FrameState.cameraPos
    local dir = targetPart.Position - origin
    local res = workspace:Raycast(origin, dir, sharedRayParams)
    if not res then return true end
    if res.Instance:IsDescendantOf(ci.char) then return true end
    if ci.vehicle and res.Instance:IsDescendantOf(ci.vehicle) then return true end
    return false
end

function Targeting.isVisible(plr)
    local ci = getCharInfo(plr)
    if not ci then return false end
    if not ci.head and not ci.vehicle then return false end
    local c = visibilityCache[plr]
    if c and FrameState.frame - c.frame < VIS_THROTTLE then return c.val end
    local val = raycastVisible(ci)
    visibilityCache[plr] = { val = val, frame = FrameState.frame }
    return val
end

function Targeting.getPartFromCache(plr, boneName)
    local ci = getCharInfo(plr)
    if not ci then return nil end
    local dict = getBoneDict(ci.char)
    local p = dict[boneName]
    if p then return p end
    return ci.head or ci.root
end

local function getVehicleAimPart(ci, mode)
    if not ci.vehicleInfo then return nil end
    local info = ci.vehicleInfo
    if mode == "Seat" or mode == "Driver" then return info.seat end
    if mode == "Engine" then
        local ok, desc = pcall(function() return info.model:GetDescendants() end)
        if ok and desc then
            for _, d in ipairs(desc) do
                if d:IsA("BasePart") then
                    local n = d.Name:lower()
                    if n:find("engine") or n:find("motor") or n:find("reactor") then return d end
                end
            end
        end
    end
    return info.primaryPart or info.seat
end

function Targeting.getAimPart(plr, boneName, targetVehicles, vehicleMode)
    local ci = getCharInfo(plr)
    if not ci then return nil end
    if targetVehicles and ci.vehicleInfo then
        return getVehicleAimPart(ci, vehicleMode or "Center")
    end
    return Targeting.getPartFromCache(plr, boneName)
end

local function buildPlayersList(opts)
    opts = opts or {}
    local teamCheck = opts.teamCheck
    local friendCheck = opts.friendCheck
    local aliveCheck = opts.aliveCheck ~= false
    local list = {}
    local players = Players:GetPlayers()
    for i = 1, #players do
        local p = players[i]
        if p ~= LP then
            local ok = true
            if teamCheck and isTeammate(p) then ok = false end
            if ok and friendCheck and isFriend(p) then ok = false end
            if ok and aliveCheck and not isAlive(p) then ok = false end
            if ok then table.insert(list, p) end
        end
    end
    return list
end

function Targeting.select(method, players, maxFOV, boneName, targetVehicles, vehicleMode, vehiclePriority)
    if vehiclePriority and targetVehicles then
        local vehicles = {}
        for i = 1, #players do
            local ci = getCharInfo(players[i])
            if ci and ci.vehicleInfo then table.insert(vehicles, players[i]) end
        end
        if #vehicles > 0 then
            local v = Targeting.select(method, vehicles, maxFOV, boneName, targetVehicles, vehicleMode, false)
            if v then return v end
        end
    end
    if method == "Player" then
        local ci = getCharInfo(LP)
        local myPos = ci and ci.root and ci.root.Position or FrameState.cameraPos
        local best, bestDist = nil, math.huge
        for i = 1, #players do
            local plr = players[i]
            local part = Targeting.getAimPart(plr, boneName, targetVehicles, vehicleMode)
            if part then
                local d = (part.Position - myPos).Magnitude
                if d < bestDist then bestDist = d; best = plr end
            end
        end
        return best
    elseif method == "Health" then
        local best, bestHP = nil, math.huge
        for i = 1, #players do
            local plr = players[i]
            local hp = getHealth(plr)
            if hp > 0 and hp < bestHP then bestHP = hp; best = plr end
        end
        return best
    end
    local center = FrameState.center
    local best, bestDist = nil, math.huge
    for i = 1, #players do
        local plr = players[i]
        local part = Targeting.getAimPart(plr, boneName, targetVehicles, vehicleMode)
        if part then
            local v, on = Camera:WorldToViewportPoint(part.Position)
            if on then
                local sp = Vector2.new(v.X, v.Y)
                local d = (sp - center).Magnitude
                if d <= maxFOV and d < bestDist then
                    if method == "Visible" then
                        if Targeting.isVisible(plr) then bestDist = d; best = plr end
                    else
                        bestDist = d; best = plr
                    end
                end
            end
        end
    end
    return best
end

-- Input
local Held = {}
local KeybindHooks = {}
local function registerKeybind(name, path) KeybindHooks[name] = path end
local function keyActive(kc) return Held[kc] == true end

conn(UIS.InputBegan, function(input, gp)
    if gp then return end
    local k = input.KeyCode
    Held[k] = true
    for _, path in pairs(KeybindHooks) do
        local cfg = getCfg(path)
        if cfg and cfg.Key == k and cfg.Activation == "Toggle" then
            cfg.Enabled = not cfg.Enabled
        end
    end
end)
conn(UIS.InputEnded, function(input) Held[input.KeyCode] = nil end)
conn(UIS.WindowFocusReleased, function() for k in pairs(Held) do Held[k] = nil end end)

local function featureActive(cfg)
    if not cfg.Enabled then return false end
    local act = cfg.Activation
    if act == "Always" or act == "Toggle" then return true end
    return keyActive(cfg.Key)
end

-- Drawing
local DrawingOK = pcall(function() Drawing.new("Line") end)
local function newDraw(class)
    if not DrawingOK then return nil end
    local ok, d = pcall(Drawing.new, class)
    if not ok or not d then return nil end
    pcall(function() d.Visible = true end)
    return d
end
local function killDraw(d) if d then pcall(function() d:Destroy() end) end end
local function rainbow(t, offset, speed)
    local h = ((t * speed + offset) % 5) / 5
    return Color3.fromHSV(h, 1, 1)
end

-- Aim
local Aim = {}

local function computeAimTarget(plr, ci, cfg)
    local vcfg = Config.Vehicle
    local part = Targeting.getAimPart(plr, cfg.Bone, vcfg.AimEnabled, vcfg.AimMode)
    if not part then return nil end
    local pos = part.Position
    local lead = cfg.PredictionLead
    if ci and ci.vehicleInfo and vcfg.AimLead > lead then lead = vcfg.AimLead end
    if cfg.Prediction then
        local ok, vel = pcall(function() return part.AssemblyLinearVelocity end)
        if ok and vel then pos = pos + vel * lead end
    end
    return pos
end

function Aim.runMouse(dt)
    local cfg = Config.Aim
    if cfg.AimMode ~= "Mouse" or not featureActive(cfg) then return end
    local vcfg = Config.Vehicle
    local players = buildPlayersList({
        teamCheck = cfg.TeamCheck, friendCheck = cfg.FriendCheck, aliveCheck = cfg.AliveCheck,
    })
    if #players == 0 then return end
    local target = Targeting.select(cfg.Method, players, cfg.FOV, cfg.Bone,
        vcfg.AimEnabled, vcfg.AimMode, vcfg.AimPriority)
    if not target then return end
    local ci = getCharInfo(target)
    local pos = computeAimTarget(target, ci, cfg)
    if not pos then return end
    local v, on = Camera:WorldToViewportPoint(pos)
    if not on then return end
    local sp = Vector2.new(v.X, v.Y)
    local delta = sp - FrameState.center
    if delta.Magnitude < 0.5 then return end
    local speed = math.clamp(cfg.Smoothness, 1, 100) / 100
    if mousemoverel then pcall(mousemoverel, delta.X * speed, delta.Y * speed) end
end

function Aim.runCamera(dt)
    local cfg = Config.Aim
    if cfg.AimMode ~= "Camera" or not featureActive(cfg) then return end
    local vcfg = Config.Vehicle
    local players = buildPlayersList({
        teamCheck = cfg.TeamCheck, friendCheck = cfg.FriendCheck, aliveCheck = cfg.AliveCheck,
    })
    if #players == 0 then return end
    local target = Targeting.select(cfg.Method, players, cfg.FOV, cfg.Bone,
        vcfg.AimEnabled, vcfg.AimMode, vcfg.AimPriority)
    if not target then return end
    local ci = getCharInfo(target)
    local pos = computeAimTarget(target, ci, cfg)
    if not pos then return end
    local camPos = Camera.CFrame.Position
    if (pos - camPos).Magnitude < 0.1 then return end
    local desiredCF = CFrame.lookAt(camPos, pos)
    local maxAngSpeed = math.rad(math.clamp(cfg.Smoothness, 1, 100) * 5)
    local dot = math.clamp(Camera.CFrame.LookVector:Dot(desiredCF.LookVector), -1, 1)
    local angle = math.acos(dot)
    if angle < 0.0001 then return end
    local alpha = math.min(1, (maxAngSpeed * (dt or FrameState.dt)) / angle)
    Camera.CFrame = Camera.CFrame:Lerp(desiredCF, alpha)
end

-- SilentAim
local SilentAim = { active = false, target = nil, lastSelect = 0, bypass = false }
local SilentHooks = { mouse = false, namecall = false }
local cachedMouse = LP:GetMouse()

function SilentAim.getTargetPart()
    if not SilentAim.target then return nil end
    return Targeting.getAimPart(SilentAim.target, Config.Aim.Bone,
        Config.Vehicle.SilentEnabled, Config.Vehicle.SilentMode)
end

function SilentAim.select()
    local cfg = Config.Silent
    local vcfg = Config.Vehicle
    local players = buildPlayersList({
        teamCheck = Config.Aim.TeamCheck,
        friendCheck = Config.Aim.FriendCheck,
        aliveCheck = true,
    })
    local center = FrameState.center
    local best, bestDist = nil, math.huge
    for i = 1, #players do
        local plr = players[i]
        if (not cfg.VisibleOnly) or Targeting.isVisible(plr) then
            local part = Targeting.getAimPart(plr, Config.Aim.Bone, vcfg.SilentEnabled, vcfg.SilentMode)
            if part then
                local v, on = Camera:WorldToViewportPoint(part.Position)
                if on then
                    local sp = Vector2.new(v.X, v.Y)
                    local d = (sp - center).Magnitude
                    if d <= cfg.FOV and d < bestDist then bestDist = d; best = plr end
                end
            end
        end
    end
    return best
end

function SilentAim.update()
    local cfg = Config.Silent
    if not featureActive(cfg) then
        SilentAim.active = false
        SilentAim.target = nil
        return
    end
    if FrameState.frame - SilentAim.lastSelect < 2 then
        SilentAim.active = SilentAim.target ~= nil
        return
    end
    SilentAim.lastSelect = FrameState.frame
    local t = SilentAim.select()
    if t and math.random(100) <= math.clamp(cfg.HitChance, 0, 100) then
        SilentAim.target = t
        SilentAim.active = true
    else
        SilentAim.target = nil
        SilentAim.active = false
    end
end

local function silentAimResolve(key)
    if SilentAim.bypass then return nil end
    local part = SilentAim.getTargetPart()
    if not part then return nil end
    if key == "Target" then return part end
    if key == "Hit" then return part.CFrame end
    if key == "UnitRay" or key == "Ray" then
        local origin = FrameState.cameraPos
        local dir = (part.Position - origin).Unit * 1000
        return Ray.new(origin, dir)
    end
    return nil
end

local function captureOrigMouse()
    if not cachedMouse then return nil end
    SilentAim.bypass = true
    local orig = {}
    pcall(function()
        orig.hit = cachedMouse.Hit
        orig.target = cachedMouse.Target
        orig.unitRay = cachedMouse.UnitRay
        orig.hitPos = orig.hit and orig.hit.Position or nil
        orig.rayDir = orig.unitRay and orig.unitRay.Direction or nil
        orig.rayOrigin = orig.unitRay and orig.unitRay.Origin or FrameState.cameraPos
    end)
    SilentAim.bypass = false
    return orig
end

local function replaceArg(arg, orig, targetPart, strongMatch)
    local t = typeof(arg)
    local camPos = FrameState.cameraPos
    local targetPos = targetPart.Position
    local targetDir = (targetPos - camPos).Unit
    if t == "Vector3" then
        local isHit = orig and orig.hitPos and (arg - orig.hitPos).Magnitude < 3
        local isDir = orig and orig.rayDir and (arg - orig.rayDir).Magnitude < 0.15
        local isCamLook = (arg - FrameState.cameraCF.LookVector).Magnitude < 0.15
        local isUnit = arg.Magnitude > 0.01 and arg.Magnitude < 1.5
        if isHit then
            return targetPos, true
        elseif isDir or isCamLook or (isUnit and (strongMatch or isDir or isCamLook)) then
            return targetDir * math.max(arg.Magnitude, 0.001), true
        elseif isUnit and strongMatch then
            return targetDir, true
        elseif strongMatch and arg.Magnitude >= 1.5 then
            return targetPos, true
        end
        return arg, false
    elseif t == "CFrame" then
        local isHitCF = orig and orig.hitPos and (arg.Position - orig.hitPos).Magnitude < 3
        local isLook = orig and orig.hit and (arg.LookVector - orig.hit.LookVector).Magnitude < 0.2
        if isHitCF or isLook or strongMatch then
            return CFrame.lookAt(orig and orig.rayOrigin or camPos, targetPos), true
        end
        return arg, false
    elseif t == "Ray" then
        local nearOrigin = (arg.Origin - camPos).Magnitude < 5
            or (orig and orig.rayOrigin and (arg.Origin - orig.rayOrigin).Magnitude < 5)
        local dirMatch = orig and orig.rayDir and (arg.Direction.Unit - orig.rayDir.Unit).Magnitude < 0.2
        if nearOrigin or dirMatch or strongMatch then
            return Ray.new(arg.Origin, targetDir * arg.Direction.Magnitude), true
        end
        return arg, false
    elseif t == "Instance" then
        if (orig and arg == orig.target) or (arg:IsA("BasePart") and (arg.Position - camPos).Magnitude < 500 and strongMatch) then
            return targetPart, true
        end
        return arg, false
    end
    return arg, false
end

local function installMouseHook()
    if SilentHooks.mouse then return true end
    if not Config.Silent.HookMouse then return false end
    if not cachedMouse then cachedMouse = LP:GetMouse() end
    if not cachedMouse then return false end
    if hookmetamethod then
        local ok = pcall(function()
            local oldFn
            oldFn = hookmetamethod(cachedMouse, "__index", newcclosure_safe(function(self, key)
                if not isCaller() and self == cachedMouse and SilentAim.active and not SilentAim.bypass then
                    local r = silentAimResolve(key)
                    if r ~= nil then
                        if Config.Silent.Debug then log("[silent] mouse." .. tostring(key) .. " -> target") end
                        return r
                    end
                end
                if oldFn then return oldFn(self, key) end
            end))
        end)
        if ok then
            SilentHooks.mouse = true
            log("[wonderfull] mouse hook: OK")
            return true
        end
    end
    return false
end

local remoteNameWords = {
    "shoot","fire","attack","bullet","damage","projectile","shot",
    "blast","explode","missile","rocket","bomb","hit","weapon",
    "fireweapon","firegun","shootweapon","shootgun","aim","aimshoot",
    "cast","swing","strike","trigger","click","shootat","shootto",
}
local function isRemoteName(name)
    name = name:lower()
    for _, w in ipairs(remoteNameWords) do
        if name:find(w, 1, true) then return true end
    end
    return false
end

local function installNamecallHook()
    if SilentHooks.namecall then return true end
    if not Config.Silent.HookNamecall then return false end
    if not hookmetamethod or not getnamecallmethod then return false end
    local oldNamecall
    local ok = pcall(function()
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure_safe(function(self, ...)
            if isCaller() or not SilentAim.active or not SilentAim.target then
                if oldNamecall then return oldNamecall(self, ...) end
                return
            end
            local method = getnamecallmethod()
            if not method then
                if oldNamecall then return oldNamecall(self, ...) end
                return
            end
            local targetPart = SilentAim.getTargetPart()
            if not targetPart then
                if oldNamecall then return oldNamecall(self, ...) end
                return
            end
            if self == workspace then
                if method == "Raycast" then
                    local o, d, p = ...
                    if d then
                        local newDir = (targetPart.Position - o).Unit * d.Magnitude
                        if Config.Silent.Debug then log("[silent] workspace.Raycast -> target") end
                        return oldNamecall(self, o, newDir, p)
                    end
                elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
                    local ray, list = ...
                    if typeof(ray) == "Ray" then
                        local newDir = (targetPart.Position - ray.Origin).Unit * ray.Direction.Magnitude
                        local newRay = Ray.new(ray.Origin, newDir)
                        if Config.Silent.Debug then log("[silent] workspace." .. method .. " -> target") end
                        if list ~= nil then return oldNamecall(self, newRay, list) end
                        return oldNamecall(self, newRay)
                    end
                end
            end
            if self == Camera and (method == "ViewportPointToRay" or method == "ScreenPointToRay") then
                local origin = Camera.CFrame.Position
                local dir = (targetPart.Position - origin).Unit * 1000
                return Ray.new(origin, dir)
            end
            if Config.Silent.HookRemotes and (method == "FireServer" or method == "InvokeServer")
                and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
                local strong = isRemoteName(self.Name)
                local args = {...}
                local orig = captureOrigMouse()
                local replacedAny = false
                for i = 1, #args do
                    local newArg, changed = replaceArg(args[i], orig, targetPart, strong)
                    if changed then
                        args[i] = newArg
                        replacedAny = true
                    elseif type(args[i]) == "table" and strong then
                        local sub = args[i]
                        for k, v in pairs(sub) do
                            local newV, ch = replaceArg(v, orig, targetPart, true)
                            if ch then sub[k] = newV; replacedAny = true end
                        end
                    end
                end
                if replacedAny then
                    if Config.Silent.Debug then log("[silent] " .. self.Name .. ":" .. method .. " -> target") end
                    return oldNamecall(self, table.unpack(args))
                end
            end
            if oldNamecall then return oldNamecall(self, ...) end
        end))
    end)
    if ok and oldNamecall then
        SilentHooks.namecall = true
        log("[wonderfull] namecall hook: OK")
        return true
    end
    return false
end

local function installSilentHooksNow()
    pcall(installMouseHook)
    pcall(installNamecallHook)
end

AntiDetect.addCleanup(function()
    SilentAim.active = false
    SilentAim.target = nil
end)

-- Trigger
local Trigger = { lastFire = 0, lastScan = 0 }

function Trigger.findTarget()
    local cfg = Config.Trigger
    local vcfg = Config.Vehicle
    local players = buildPlayersList({
        teamCheck = Config.Aim.TeamCheck,
        friendCheck = Config.Aim.FriendCheck,
        aliveCheck = true,
    })
    local center = FrameState.center
    local ci = getCharInfo(LP)
    local myPos = ci and ci.root and ci.root.Position or FrameState.cameraPos
    local best, bestDist = nil, math.huge
    for i = 1, #players do
        local plr = players[i]
        local part = Targeting.getAimPart(plr, "Head", vcfg.TriggerEnabled, "Center")
        if part then
            local dist = (part.Position - myPos).Magnitude
            if dist <= cfg.MaxDist then
                if (not cfg.VisibleOnly) or Targeting.isVisible(plr) then
                    local v, on = Camera:WorldToViewportPoint(part.Position)
                    if on then
                        local sp = Vector2.new(v.X, v.Y)
                        local sd = (sp - center).Magnitude
                        if sd <= cfg.FOV and sd < bestDist then bestDist = sd; best = plr end
                    end
                end
            end
        end
    end
    return best
end

function Trigger.update()
    local cfg = Config.Trigger
    if not featureActive(cfg) then return end
    if FrameState.frame - Trigger.lastScan < 3 then return end
    Trigger.lastScan = FrameState.frame
    local t = Trigger.findTarget()
    if not t then return end
    local now = FrameState.clock
    if now - Trigger.lastFire < cfg.Delay then return end
    Trigger.lastFire = now
    task.spawn(function()
        pcall(function()
            if mouse1click then mouse1click()
            elseif mouse1down and mouse1up then
                mouse1down(); task.wait(0.01); mouse1up()
            end
        end)
    end)
end

-- ESP
local ESP = { cache = {} }

local SKELETON_R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
}
local SKELETON_R6 = {
    {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},
    {"Torso","Left Leg"},{"Torso","Right Leg"},
}
local function skeletonForDict(dict)
    if dict and dict["UpperTorso"] then return SKELETON_R15 end
    return SKELETON_R6
end

local function espDestroy(obj)
    if not obj then return end
    for _, d in pairs(obj.draws) do
        if typeof(d) == "table" then
            for _, dd in ipairs(d) do killDraw(dd) end
        else killDraw(d) end
    end
    obj.draws = {}
end

local function espCreate()
    local obj = { draws = {} }
    local d = obj.draws
    d.corners = {}
    for i = 1, 8 do d.corners[i] = newDraw("Line") end
    d.fill = newDraw("Square")
    d.name = newDraw("Text")
    d.healthBg = newDraw("Square")
    d.healthFg = newDraw("Square")
    d.dist = newDraw("Text")
    d.weapon = newDraw("Text")
    d.tracer = newDraw("Line")
    d.skel = {}
    for i = 1, 15 do d.skel[i] = newDraw("Line") end
    d.vtype = newDraw("Text")
    d.vhpBg = newDraw("Square")
    d.vhpFg = newDraw("Square")
    d.vspeed = newDraw("Text")
    d.vdir = newDraw("Line")
    d.vdriver = newDraw("Text")

    for _, t in ipairs({d.name, d.dist, d.weapon, d.vtype, d.vspeed, d.vdriver}) do
        if t then t.Outline = true; t.OutlineColor = Color3.new(0, 0, 0); t.Font = 2 end
    end
    if d.healthBg then d.healthBg.Color = Color3.fromRGB(0, 0, 0); d.healthBg.Filled = true; d.healthBg.Transparency = 0.6 end
    if d.healthFg then d.healthFg.Filled = true; d.healthFg.Transparency = 0 end
    if d.vhpBg then d.vhpBg.Color = Color3.fromRGB(0, 0, 0); d.vhpBg.Filled = true; d.vhpBg.Transparency = 0.6 end
    if d.vhpFg then d.vhpFg.Filled = true; d.vhpFg.Transparency = 0 end

    obj.char = nil; obj.bones = nil
    obj.lastCol = nil; obj.lastTh = nil
    obj.lastHPInt = -1; obj.lastDistInt = -1
    obj.lastWep = ""; obj.lastTool = nil; obj.lastToolFrame = 0
    obj.lastVType = ""; obj.lastVSpeed = -1; obj.lastVHPInt = -1; obj.lastDriver = ""
    return obj
end

local function setESPVisible(d, cfg, flag)
    for i = 1, 8 do d.corners[i].Visible = flag and cfg.Boxes end
    d.fill.Visible = flag and cfg.Boxes and cfg.BoxFill
    d.name.Visible = flag and cfg.Names
    d.healthBg.Visible = flag and cfg.Health
    d.healthFg.Visible = flag and cfg.Health
    d.dist.Visible = flag and cfg.Distance
    d.weapon.Visible = flag and cfg.Weapon
    d.tracer.Visible = flag and cfg.Tracers
    for i = 1, 15 do d.skel[i].Visible = flag and cfg.Skeleton end
    local vcfg = Config.Vehicle
    if d.vtype then d.vtype.Visible = flag and vcfg.ESPEnabled and vcfg.ESPType end
    if d.vhpBg then d.vhpBg.Visible = flag and vcfg.ESPEnabled and vcfg.ESPHP end
    if d.vhpFg then d.vhpFg.Visible = flag and vcfg.ESPEnabled and vcfg.ESPHP end
    if d.vspeed then d.vspeed.Visible = flag and vcfg.ESPEnabled and vcfg.ESPSpeed end
    if d.vdir then d.vdir.Visible = flag and vcfg.ESPEnabled and vcfg.ESPDirection end
    if d.vdriver then d.vdriver.Visible = flag and vcfg.ESPEnabled and vcfg.ESPDriver end
end

local function espColorFor(plr, visible, rainbowT)
    local cfg = Config.ESP
    if cfg.Rainbow then return rainbow(rainbowT, 0, cfg.RainbowSpeed) end
    if cfg.TeamColor and LP.Team and plr.Team and LP.Team == plr.Team then
        return cfg.TeamColorValue
    end
    return visible and cfg.VisibleColor or cfg.HiddenColor
end

local function espColorForVehicle(plr, visible, rainbowT)
    if Config.ESP.Rainbow then return rainbow(rainbowT, 0, Config.ESP.RainbowSpeed) end
    if Config.ESP.TeamColor and LP.Team and plr.Team and LP.Team == plr.Team then
        return Config.ESP.TeamColorValue
    end
    return Config.Vehicle.ESPColor
end

local function estTextWidth(text, fontSize)
    return #text * (fontSize * 0.55)
end

local function espUpdatePlayer(plr, obj, ci, rainbowT)
    local cfg = Config.ESP
    local vcfg = Config.Vehicle
    local char = ci.char
    local vinfo = ci.vehicleInfo
    local isVehicle = vcfg.ESPEnabled and ci.vehicle ~= nil and vinfo ~= nil

    if obj.char ~= char then
        obj.char = char
        obj.bones = getBoneDict(char)
        obj.lastTool = nil
        obj.lastCol = nil
    end

    local topY, botY, boxTLx, width, height, centerX, dist
    if isVehicle then
        local cf, size = ci.vehicle:GetBoundingBox()
        dist = (cf.Position - FrameState.cameraPos).Magnitude
        if dist > vcfg.ESPMaxDist then setESPVisible(obj.draws, cfg, false); return end
        local topV = Camera:WorldToViewportPoint(cf.Position + Vector3.new(0, size.Y * 0.5, 0))
        local botV = Camera:WorldToViewportPoint(cf.Position - Vector3.new(0, size.Y * 0.5, 0))
        local leftV = Camera:WorldToViewportPoint(cf.Position - cf.RightVector * (size.X * 0.5))
        local rightV = Camera:WorldToViewportPoint(cf.Position + cf.RightVector * (size.X * 0.5))
        if topV.Z <= 0 or botV.Z <= 0 or leftV.Z <= 0 or rightV.Z <= 0 then
            setESPVisible(obj.draws, cfg, false); return
        end
        topY = math.min(topV.Y, botV.Y); botY = math.max(topV.Y, botV.Y)
        height = botY - topY
        if height < 2 then setESPVisible(obj.draws, cfg, false); return end
        local minX = math.min(leftV.X, rightV.X); local maxX = math.max(leftV.X, rightV.X)
        width = maxX - minX
        if width < 2 then setESPVisible(obj.draws, cfg, false); return end
        boxTLx = minX; centerX = (minX + maxX) * 0.5
    else
        local head, root = ci.head, ci.root
        if not head or not root then setESPVisible(obj.draws, cfg, false); return end
        local headPos = head.Position
        local dx, dy, dz = headPos.X - FrameState.cameraPos.X, headPos.Y - FrameState.cameraPos.Y, headPos.Z - FrameState.cameraPos.Z
        dist = math.sqrt(dx*dx + dy*dy + dz*dz)
        if dist > cfg.MaxRenderDist then setESPVisible(obj.draws, cfg, false); return end
        local topV = Camera:WorldToViewportPoint(headPos + Vector3.new(0, 1.5, 0))
        local botV = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
        if topV.Z <= 0 or botV.Z <= 0 then setESPVisible(obj.draws, cfg, false); return end
        topY = math.min(topV.Y, botV.Y); botY = math.max(topV.Y, botV.Y)
        height = botY - topY
        if height < 2 then setESPVisible(obj.draws, cfg, false); return end
        centerX = (topV.X + botV.X) * 0.5
        width = height * (cfg.AspectRatio or 0.45)
        if width < 2 then setESPVisible(obj.draws, cfg, false); return end
        boxTLx = centerX - width * 0.5
    end

    local vp = FrameState.viewport
    if boxTLx > vp.X or boxTLx + width < 0 or topY > vp.Y or botY < 0 then
        setESPVisible(obj.draws, cfg, false); return
    end

    local visible = Targeting.isVisible(plr)
    local col = isVehicle and espColorForVehicle(plr, visible, rainbowT) or espColorFor(plr, visible, rainbowT)
    local d = obj.draws
    setESPVisible(d, cfg, true)

    local colChanged = obj.lastCol ~= col
    local th = cfg.BoxThickness
    local thChanged = obj.lastTh ~= th
    if colChanged then obj.lastCol = col end
    if thChanged then obj.lastTh = th end

    local drawBox = cfg.Boxes and (not isVehicle or vcfg.ESPBoxes)
    if drawBox then
        local cl = math.min(width, height) * cfg.CornerSize
        if cfg.BoxStyle == "Full" then cl = math.min(width, height) * 0.5 end
        local x, y, w, h = boxTLx, topY, width, height
        local c1 = d.corners[1]; c1.From = Vector2.new(x, y); c1.To = Vector2.new(x + cl, y)
        local c2 = d.corners[2]; c2.From = Vector2.new(x, y); c2.To = Vector2.new(x, y + cl)
        local c3 = d.corners[3]; c3.From = Vector2.new(x + w, y); c3.To = Vector2.new(x + w - cl, y)
        local c4 = d.corners[4]; c4.From = Vector2.new(x + w, y); c4.To = Vector2.new(x + w, y + cl)
        local c5 = d.corners[5]; c5.From = Vector2.new(x, y + h); c5.To = Vector2.new(x + cl, y + h)
        local c6 = d.corners[6]; c6.From = Vector2.new(x, y + h); c6.To = Vector2.new(x, y + h - cl)
        local c7 = d.corners[7]; c7.From = Vector2.new(x + w, y + h); c7.To = Vector2.new(x + w - cl, y + h)
        local c8 = d.corners[8]; c8.From = Vector2.new(x + w, y + h); c8.To = Vector2.new(x + w, y + h - cl)
        if colChanged or thChanged then
            for i = 1, 8 do d.corners[i].Color = col; d.corners[i].Thickness = th end
        end
        if cfg.BoxFill then
            d.fill.Position = Vector2.new(x, y); d.fill.Size = Vector2.new(w, h)
            if colChanged then d.fill.Color = col; d.fill.Transparency = 1 - cfg.BoxFillAlpha end
            d.fill.Visible = true
        end
    else
        for i = 1, 8 do d.corners[i].Visible = false end
        d.fill.Visible = false
    end

    local fontSize = cfg.TextSize

    if cfg.Names then
        local nameText = plr.DisplayName or plr.Name
        local nw = estTextWidth(nameText, fontSize)
        d.name.Text = nameText
        d.name.Position = Vector2.new(centerX - nw * 0.5, topY - fontSize - 3)
        d.name.Size = fontSize
        if colChanged then d.name.Color = col end
    end

    if cfg.Health and ci.hum then
        local hpRatio = math.clamp(ci.hum.Health / math.max(ci.hum.MaxHealth, 1), 0, 1)
        local hpInt = math.floor(hpRatio * 100)
        local barX = boxTLx - 6
        d.healthBg.Position = Vector2.new(barX, topY)
        d.healthBg.Size = Vector2.new(3, height)
        d.healthFg.Position = Vector2.new(barX, topY + height * (1 - hpRatio))
        d.healthFg.Size = Vector2.new(3, height * hpRatio)
        if hpInt ~= obj.lastHPInt then
            obj.lastHPInt = hpInt
            d.healthFg.Color = Color3.fromRGB(math.floor(255 * (1 - hpRatio)), math.floor(255 * hpRatio), 40)
        end
    end

    if cfg.Distance then
        local distInt = math.floor(dist)
        if distInt ~= obj.lastDistInt then obj.lastDistInt = distInt; d.dist.Text = tostring(distInt) end
        local dw = estTextWidth(d.dist.Text, fontSize)
        d.dist.Position = Vector2.new(centerX - dw * 0.5, botY + 3)
        d.dist.Size = fontSize
        if colChanged then d.dist.Color = col end
    end

    if cfg.Weapon then
        local wep
        if isVehicle then
            wep = ci.vehicle.Name
        else
            if FrameState.frame - obj.lastToolFrame >= 15 then
                obj.lastToolFrame = FrameState.frame
                obj.lastTool = char:FindFirstChildOfClass("Tool")
            end
            wep = (obj.lastTool and obj.lastTool.Name) or "-"
        end
        if wep ~= obj.lastWep then obj.lastWep = wep; d.weapon.Text = wep end
        local ww = estTextWidth(d.weapon.Text, fontSize)
        d.weapon.Position = Vector2.new(centerX - ww * 0.5, botY + 3 + fontSize + 2)
        d.weapon.Size = fontSize
        if colChanged then d.weapon.Color = col end
    end

    if cfg.Tracers then
        local from
        if cfg.TracerFrom == "Mouse" then from = FrameState.mousePos
        else from = Vector2.new(vp.X * 0.5, vp.Y) end
        d.tracer.From = from
        d.tracer.To = Vector2.new(centerX, topY + height * 0.5)
        if colChanged then d.tracer.Color = col; d.tracer.Thickness = 1 end
    end

    if isVehicle then
        if vcfg.ESPType and d.vtype then
            if obj.lastVType ~= vinfo.typeShort then
                obj.lastVType = vinfo.typeShort; d.vtype.Text = vinfo.typeShort
            end
            local tw = estTextWidth(vinfo.typeShort, fontSize)
            d.vtype.Position = Vector2.new(centerX - tw * 0.5, topY - fontSize * 2 - 4)
            d.vtype.Size = fontSize; d.vtype.Color = col
        end
        if vcfg.ESPHP and d.vhpBg then
            local hp = vinfo.hpObj and vinfo.hpObj.Value or vinfo.attrsHP
            local maxHP = vinfo.maxHPObj and vinfo.maxHPObj.Value or vinfo.attrsMax
            if hp and maxHP and maxHP > 0 then
                local vRatio = math.clamp(hp / maxHP, 0, 1)
                local vHPInt = math.floor(vRatio * 100)
                local barX = boxTLx + width + 3
                d.vhpBg.Position = Vector2.new(barX, topY); d.vhpBg.Size = Vector2.new(3, height)
                d.vhpFg.Position = Vector2.new(barX, topY + height * (1 - vRatio)); d.vhpFg.Size = Vector2.new(3, height * vRatio)
                if vHPInt ~= obj.lastVHPInt then
                    obj.lastVHPInt = vHPInt
                    d.vhpFg.Color = Color3.fromRGB(math.floor(255 * (1 - vRatio)), math.floor(255 * vRatio), 120)
                end
                d.vhpBg.Visible = true; d.vhpFg.Visible = true
            else
                d.vhpBg.Visible = false; d.vhpFg.Visible = false
            end
        end
        if vcfg.ESPSpeed and d.vspeed then
            local primary = vinfo.primaryPart or vinfo.seat
            local speed = 0
            if primary then
                local ok, vel = pcall(function() return primary.AssemblyLinearVelocity end)
                if ok and vel then speed = math.floor(vel.Magnitude + 0.5) end
            end
            if speed ~= obj.lastVSpeed then obj.lastVSpeed = speed; d.vspeed.Text = tostring(speed) .. " km/h" end
            local sw = estTextWidth(d.vspeed.Text, fontSize)
            d.vspeed.Position = Vector2.new(centerX - sw * 0.5, botY + 3 + fontSize * 2 + 4)
            d.vspeed.Size = fontSize; d.vspeed.Color = col
        end
        if vcfg.ESPDirection and d.vdir then
            local primary = vinfo.primaryPart or vinfo.seat
            local drawn = false
            if primary then
                local ok, vel = pcall(function() return primary.AssemblyLinearVelocity end)
                if ok and vel and vel.Magnitude > 1 then
                    local aheadPos = primary.Position + vel.Unit * 10
                    local v1 = Camera:WorldToViewportPoint(primary.Position)
                    local v2 = Camera:WorldToViewportPoint(aheadPos)
                    if v1.Z > 0 and v2.Z > 0 then
                        d.vdir.From = Vector2.new(v1.X, v1.Y); d.vdir.To = Vector2.new(v2.X, v2.Y)
                        d.vdir.Color = col; d.vdir.Thickness = 2; d.vdir.Visible = true; drawn = true
                    end
                end
            end
            if not drawn then d.vdir.Visible = false end
        end
        if vcfg.ESPDriver and d.vdriver and ci.hum then
            local drvName = plr.DisplayName or plr.Name
            local drvText = drvName .. " [" .. math.floor(ci.hum.Health) .. "/" .. math.floor(ci.hum.MaxHealth) .. "]"
            if obj.lastDriver ~= drvText then obj.lastDriver = drvText; d.vdriver.Text = drvText end
            local dw = estTextWidth(drvText, fontSize)
            d.vdriver.Position = Vector2.new(centerX - dw * 0.5, botY + 3 + fontSize * 3 + 6)
            d.vdriver.Size = fontSize; d.vdriver.Color = col
        end
    else
        if d.vtype then d.vtype.Visible = false end
        if d.vhpBg then d.vhpBg.Visible = false end
        if d.vhpFg then d.vhpFg.Visible = false end
        if d.vspeed then d.vspeed.Visible = false end
        if d.vdir then d.vdir.Visible = false end
        if d.vdriver then d.vdriver.Visible = false end
    end

    if cfg.Skeleton and not isVehicle then
        if height >= 24 then
            local dict = obj.bones or getBoneDict(char)
            local bones = skeletonForDict(dict)
            for i = 1, #bones do
                local pair = bones[i]
                local a, b = dict[pair[1]], dict[pair[2]]
                local sd = d.skel[i]
                if a and b and sd then
                    local av = Camera:WorldToViewportPoint(a.Position)
                    local bv = Camera:WorldToViewportPoint(b.Position)
                    if av.Z > 0 and bv.Z > 0 then
                        sd.From = Vector2.new(av.X, av.Y); sd.To = Vector2.new(bv.X, bv.Y)
                        if colChanged then sd.Color = col; sd.Thickness = 1 end
                        sd.Visible = true
                    else sd.Visible = false end
                elseif sd then sd.Visible = false end
            end
            for i = #bones + 1, 15 do d.skel[i].Visible = false end
        else
            for i = 1, 15 do d.skel[i].Visible = false end
        end
    elseif isVehicle then
        for i = 1, 15 do d.skel[i].Visible = false end
    end
end

function ESP.update()
    if not Config.ESP.Enabled then
        for _, obj in pairs(ESP.cache) do setESPVisible(obj.draws, Config.ESP, false) end
        return
    end
    if FrameState.frame % 2 ~= 0 then return end
    local rainbowT = FrameState.clock
    local seen = {}
    local players = Players:GetPlayers()
    for i = 1, #players do
        local plr = players[i]
        if plr ~= LP then
            local ci = getCharInfo(plr)
            if ci then
                local hasBody = ci.head and ci.root
                local hasVeh = ci.vehicle ~= nil and ci.vehicleInfo ~= nil
                local alive = (ci.hum and ci.hum.Health > 0) or (not ci.hum)
                if alive and (hasBody or hasVeh) then
                    seen[plr] = true
                    local obj = ESP.cache[plr]
                    if not obj then obj = espCreate(); ESP.cache[plr] = obj end
                    pcall(espUpdatePlayer, plr, obj, ci, rainbowT)
                end
            end
        end
    end
    for plr, obj in pairs(ESP.cache) do
        if not seen[plr] then setESPVisible(obj.draws, Config.ESP, false) end
    end
end

conn(Players.PlayerRemoving, function(plr)
    local obj = ESP.cache[plr]
    if obj then espDestroy(obj); ESP.cache[plr] = nil end
    visibilityCache[plr] = nil
    friendCache[plr] = nil
end)

-- Chams
local Chams = { highlights = {}, lastState = setmetatable({}, { __mode = "k" }) }

local function getChamsAdornee(ci)
    if Config.Vehicle.ChamsEnabled and ci.vehicle then return ci.vehicle end
    return ci.char
end

local function applyHighlight(plr, adornee)
    local existing = Chams.highlights[plr]
    if existing and existing.Parent then
        if existing.Adornee ~= adornee then existing.Adornee = adornee end
        return existing
    end
    local hl = safeNew("Highlight")
    if not hl then return nil end
    hl.Name = "wf_hl"
    hl.Adornee = adornee
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillColor = Config.Chams.VisibleFill
    hl.FillTransparency = Config.Chams.FillTransparency
    hl.OutlineColor = Config.Chams.OutlineColor
    hl.OutlineTransparency = Config.Chams.OutlineTransparency
    hl.Parent = guiParent
    Chams.highlights[plr] = hl
    Chams.lastState[plr] = nil
    return hl
end

function Chams.update()
    if not Config.Chams.Enabled then
        if next(Chams.highlights) then
            for plr, hl in pairs(Chams.highlights) do
                if hl then pcall(function() hl:Destroy() end) end
            end
            table.clear(Chams.highlights)
            table.clear(Chams.lastState)
        end
        return
    end
    if FrameState.frame % 2 ~= 0 then return end
    local vcfg = Config.Vehicle
    local seen = {}
    local players = Players:GetPlayers()
    for i = 1, #players do
        local plr = players[i]
        if plr ~= LP then
            pcall(function()
                local ci = getCharInfo(plr)
                if ci then
                    local alive = (ci.hum and ci.hum.Health > 0) or (not ci.hum and ci.vehicle)
                    if alive then
                        seen[plr] = true
                        local adornee = getChamsAdornee(ci)
                        local isVehAdornee = (adornee == ci.vehicle)
                        local hl = applyHighlight(plr, adornee)
                        if hl then
                            local visible = Targeting.isVisible(plr)
                            local fill, fillTrans, outlineCol, outlineTrans
                            if Config.ESP.Rainbow then
                                fill = rainbow(FrameState.clock, 0, Config.ESP.RainbowSpeed)
                            elseif Config.ESP.TeamColor and LP.Team and plr.Team and LP.Team == plr.Team then
                                fill = Config.ESP.TeamColorValue
                            elseif isVehAdornee then
                                fill = visible and vcfg.ChamsVisible or vcfg.ChamsHidden
                            else
                                fill = visible and Config.Chams.VisibleFill or Config.Chams.HiddenFill
                            end
                            if isVehAdornee then
                                fillTrans = vcfg.ChamsFillTransparency
                                outlineCol = vcfg.ChamsOutline
                                outlineTrans = vcfg.ChamsOutlineTransparency
                            else
                                fillTrans = Config.Chams.FillTransparency
                                outlineCol = Config.Chams.OutlineColor
                                outlineTrans = Config.Chams.OutlineTransparency
                            end
                            local st = Chams.lastState[plr]
                            if not st then st = {}; Chams.lastState[plr] = st end
                            if st.fill ~= fill then st.fill = fill; hl.FillColor = fill end
                            if st.fillTrans ~= fillTrans then st.fillTrans = fillTrans; hl.FillTransparency = fillTrans end
                            if st.outlineCol ~= outlineCol then st.outlineCol = outlineCol; hl.OutlineColor = outlineCol end
                            if st.outlineTrans ~= outlineTrans then st.outlineTrans = outlineTrans; hl.OutlineTransparency = outlineTrans end
                        end
                    end
                end
            end)
        end
    end
    for plr, hl in pairs(Chams.highlights) do
        if not seen[plr] then
            if hl then pcall(function() hl:Destroy() end) end
            Chams.highlights[plr] = nil
            Chams.lastState[plr] = nil
        end
    end
end

-- Visuals
local Visuals = { fps = 0, fpsAcc = 0, fpsFrames = 0, lastFOVCol = nil, lastFOVTh = nil, lastCrossCol = nil, lastCrossTh = nil }

function Visuals.initDrawings()
    Visuals.fovCircle = newDraw("Circle")
    Visuals.crossH = newDraw("Line")
    Visuals.crossV = newDraw("Line")
    Visuals.crossH2 = newDraw("Line")
    Visuals.crossV2 = newDraw("Line")
    if Visuals.fovCircle then Visuals.fovCircle.Filled = false end
end

function Visuals.update(dt)
    local center = FrameState.center
    if Config.Aim.ShowFOV then
        local fc = Visuals.fovCircle
        if fc then
            fc.Position = center
            if fc.Radius ~= Config.Aim.FOV then fc.Radius = Config.Aim.FOV end
            if Visuals.lastFOVCol ~= Config.Aim.FOVColor then
                Visuals.lastFOVCol = Config.Aim.FOVColor; fc.Color = Config.Aim.FOVColor
            end
            if Visuals.lastFOVTh ~= Config.Aim.FOVThickness then
                Visuals.lastFOVTh = Config.Aim.FOVThickness; fc.Thickness = Config.Aim.FOVThickness
            end
            fc.Visible = true
        end
    elseif Visuals.fovCircle and Visuals.fovCircle.Visible then
        Visuals.fovCircle.Visible = false
    end
    local cfgMisc = Config.Misc
    if cfgMisc.Crosshair then
        local cx, cy = center.X, center.Y
        local g, s, c, th = cfgMisc.CrosshairGap, cfgMisc.CrosshairSize,
            cfgMisc.CrosshairColor, cfgMisc.CrosshairThickness
        local h1, h2, v1, v2 = Visuals.crossH, Visuals.crossH2, Visuals.crossV, Visuals.crossV2
        h1.From = Vector2.new(cx + g, cy); h1.To = Vector2.new(cx + g + s, cy)
        h2.From = Vector2.new(cx - g - s, cy); h2.To = Vector2.new(cx - g, cy)
        v1.From = Vector2.new(cx, cy - g - s); v1.To = Vector2.new(cx, cy - g)
        v2.From = Vector2.new(cx, cy + g); v2.To = Vector2.new(cx, cy + g + s)
        h1.Visible = true; h2.Visible = true; v1.Visible = true; v2.Visible = true
        if Visuals.lastCrossCol ~= c then
            Visuals.lastCrossCol = c
            h1.Color = c; h2.Color = c; v1.Color = c; v2.Color = c
        end
        if Visuals.lastCrossTh ~= th then
            Visuals.lastCrossTh = th
            h1.Thickness = th; h2.Thickness = th; v1.Thickness = th; v2.Thickness = th
        end
    else
        if Visuals.crossH and Visuals.crossH.Visible then
            Visuals.crossH.Visible = false; Visuals.crossV.Visible = false
            Visuals.crossH2.Visible = false; Visuals.crossV2.Visible = false
        end
    end
    Visuals.fpsAcc = Visuals.fpsAcc + dt
    Visuals.fpsFrames = Visuals.fpsFrames + 1
    if Visuals.fpsAcc >= 1 then
        Visuals.fps = Visuals.fpsFrames
        Visuals.fpsAcc = 0
        Visuals.fpsFrames = 0
    end
end

-- ============================================================
-- THEME
-- ============================================================
local THEME = {
    bg           = Color3.fromRGB(14, 13, 18),
    bg2          = Color3.fromRGB(22, 20, 28),
    bg3          = Color3.fromRGB(32, 29, 40),
    bg4          = Color3.fromRGB(46, 42, 56),
    accent       = Color3.fromRGB(255, 138, 115),
    accentPink   = Color3.fromRGB(255, 95, 162),
    accentOrange = Color3.fromRGB(255, 168, 92),
    accentDim    = Color3.fromRGB(60, 42, 55),
    accent2      = Color3.fromRGB(255, 168, 92),
    text         = Color3.fromRGB(244, 242, 246),
    subtext      = Color3.fromRGB(160, 156, 168),
    border       = Color3.fromRGB(52, 48, 62),
    glow         = Color3.fromRGB(255, 110, 95),
    good         = Color3.fromRGB(120, 230, 140),
    bad          = Color3.fromRGB(255, 95, 110),
}

local ACCENT_SEQUENCE = ColorSequence.new({
    ColorSequenceKeypoint.new(0, THEME.accentPink),
    ColorSequenceKeypoint.new(0.5, THEME.accent),
    ColorSequenceKeypoint.new(1, THEME.accentOrange),
})

local function applyAccentGradient(parent, rotation)
    local g = safeNew("UIGradient")
    if not g then return nil end
    g.Rotation = rotation or 0
    g.Color = ACCENT_SEQUENCE
    g.Parent = parent
    return g
end

-- ============================================================
-- UI table — MUST be declared before UI_SCHEMA so closures capture it
-- ============================================================
local UI = {
    screen = nil,
    main = nil,
    open = true,
    tabButtons = {},
    tabStrokes = {},
    pages = {},
    searchBox = nil,
    currentTab = "Aimbot",
}

-- ============================================================
-- UI helpers
-- ============================================================
local function corner(parent, r)
    local c = safeNew("UICorner", {CornerRadius = UDim.new(0, r)}); c.Parent = parent; return c
end
local function stroke(parent, color, th)
    local s = safeNew("UIStroke", {Color = color, Thickness = th or 1}); s.Parent = parent; return s
end
local function mkFrame(parent, props)
    local f = safeNew("Frame"); f.Parent = parent
    f.BackgroundColor3 = THEME.bg; f.BorderSizePixel = 0
    if props then for k, v in pairs(props) do f[k] = v end end
    return f
end
local function mkLabel(parent, text, props)
    local l = safeNew("TextLabel"); l.Parent = parent
    l.Text = text; l.BackgroundTransparency = 1; l.TextColor3 = THEME.text
    l.Font = Enum.Font.GothamMedium; l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    if props then for k, v in pairs(props) do l[k] = v end end
    return l
end
local function mkBtn(parent, text, props)
    local b = safeNew("TextButton"); b.Parent = parent
    b.Text = text; b.BackgroundColor3 = THEME.bg3; b.TextColor3 = THEME.text
    b.BorderSizePixel = 0; b.Font = Enum.Font.GothamMedium; b.TextSize = 14
    b.AutoButtonColor = false; corner(b, 6)
    if props then for k, v in pairs(props) do b[k] = v end end
    return b
end

-- Procedural avatar (W logo / optional image asset)
local function buildAvatar(parent, size, opts)
    opts = opts or {}
    size = size or 32
    local container = mkFrame(parent, {
        Size = UDim2.new(0, size, 0, size),
        BackgroundTransparency = 1,
        ZIndex = opts.zindex or 3,
    })
    local glow = mkFrame(container, {
        Size = UDim2.new(1, 14, 1, 14),
        Position = UDim2.new(0, -7, 0, -7),
        BackgroundColor3 = THEME.glow,
        BackgroundTransparency = 0.86,
        ZIndex = 0,
    })
    corner(glow, (size + 14) * 0.5)
    local bg = mkFrame(container, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(11, 10, 16),
        ZIndex = 1,
    })
    corner(bg, size * 0.5)
    if opts.stars then
        local stars = {
            {0.14,0.22},{0.82,0.20},{0.26,0.78},{0.72,0.72},
            {0.50,0.10},{0.10,0.55},{0.90,0.50},{0.42,0.88},
        }
        for _, sp in ipairs(stars) do
            mkFrame(container, {
                Size = UDim2.new(0, 1, 0, 1),
                Position = UDim2.new(sp[1], 0, sp[2], 0),
                BackgroundColor3 = Color3.fromRGB(230, 225, 240),
                BackgroundTransparency = 0.7,
                ZIndex = 2,
            })
        end
    end
    local ring = mkFrame(container, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 3,
    })
    corner(ring, size * 0.5)
    stroke(ring, Color3.fromRGB(74, 70, 86), 1)

    local assetId = opts.assetId or ""
    local rendered = false
    if assetId ~= "" then
        local img = safeNew("ImageLabel")
        if img then
            img.Parent = container
            img.Size = UDim2.new(1, -8, 1, -8)
            img.Position = UDim2.new(0, 4, 0, 4)
            img.BackgroundTransparency = 1
            img.ZIndex = 4
            img.ScaleType = Enum.ScaleType.Crop
            if assetId:sub(1, 6) == "local:" then
                if getcustomasset then
                    local ok, asset = pcall(getcustomasset, assetId:sub(7))
                    if ok and asset then img.Image = asset; rendered = true end
                end
            elseif tonumber(assetId) then
                img.Image = "rbxassetid://" .. assetId
                rendered = true
            elseif assetId:sub(1, 7) == "http://" or assetId:sub(1, 8) == "https://" then
                img.Image = assetId
                rendered = true
            end
            if not rendered then pcall(function() img:Destroy() end) end
        end
    end
    if not rendered then
        local wg = safeNew("TextLabel")
        wg.Parent = container
        wg.Size = UDim2.new(1, 0, 1, 0)
        wg.BackgroundTransparency = 1
        wg.Text = "W"
        wg.Font = Enum.Font.GothamBlack
        wg.TextSize = math.floor(size * 0.72)
        wg.TextColor3 = THEME.glow
        wg.TextTransparency = 0.55
        wg.TextXAlignment = Enum.TextXAlignment.Center
        wg.TextYAlignment = Enum.TextYAlignment.Center
        wg.ZIndex = 4
        local wl = safeNew("TextLabel")
        wl.Parent = container
        wl.Size = UDim2.new(1, 0, 1, 0)
        wl.BackgroundTransparency = 1
        wl.Text = "W"
        wl.Font = Enum.Font.GothamBlack
        wl.TextSize = math.floor(size * 0.72)
        wl.TextColor3 = Color3.fromRGB(255, 255, 255)
        wl.TextXAlignment = Enum.TextXAlignment.Center
        wl.TextYAlignment = Enum.TextYAlignment.Center
        wl.ZIndex = 5
        applyAccentGradient(wl, 20)
    end
    return container
end

local function defaultFormat(v)
    if v == math.floor(v) then return tostring(math.floor(v)) end
    return string.format("%.2f", v)
end

local function mkSlider(parent, label, minV, maxV, getV, setV)
    local holder = mkFrame(parent, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48)})
    mkLabel(holder, L(label), {Size = UDim2.new(1, -90, 0, 20), Position = UDim2.new(0, 0, 0, 0)})
    local val = mkLabel(holder, "", {Size = UDim2.new(0, 80, 0, 20), Position = UDim2.new(1, -80, 0, 0), TextXAlignment = Enum.TextXAlignment.Right})
    local track = mkFrame(holder, {BackgroundColor3 = THEME.bg3, Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, 0, 28), Active = true})
    corner(track, 4)
    local fill = mkFrame(track, {BackgroundColor3 = Color3.fromRGB(255, 255, 255), Size = UDim2.new(0, 0, 1, 0)}); corner(fill, 4)
    applyAccentGradient(fill)
    local knob = mkFrame(track, {BackgroundColor3 = THEME.text, Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5)}); corner(knob, 7)
    local isInt = (math.floor(minV) == minV) and (math.floor(maxV) == maxV)
    local function refresh()
        local v = getV()
        local pct = math.clamp((v - minV) / math.max(maxV - minV, 0.0001), 0, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        val.Text = defaultFormat(v)
    end
    refresh()
    local dragging = false
    local function setFromX(x)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local v = minV + (maxV - minV) * pct
        if isInt then v = math.floor(v + 0.5) end
        setV(v); refresh()
    end
    track.InputBegan:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; setFromX(io.Position.X) end
    end)
    uiConn(UIS.InputChanged, function(io)
        if dragging and io.UserInputType == Enum.UserInputType.MouseMovement then setFromX(io.Position.X) end
    end)
    uiConn(UIS.InputEnded, function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    return holder, refresh
end

local function mkToggle(parent, label, getV, setV)
    local holder = mkFrame(parent, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), Active = true})
    mkLabel(holder, L(label), {Size = UDim2.new(1, -50, 1, 0)})
    local bg = mkFrame(holder, {BackgroundColor3 = THEME.bg3, Size = UDim2.new(0, 40, 0, 22), Position = UDim2.new(1, -40, 0.5, -11)}); corner(bg, 11)
    local knob = mkFrame(bg, {BackgroundColor3 = THEME.subtext, Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 2, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5)}); corner(knob, 9)
    local function refresh()
        local on = getV()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
            BackgroundColor3 = on and THEME.accent or THEME.subtext,
        }):Play()
        TweenService:Create(bg, TweenInfo.new(0.15), {
            BackgroundColor3 = on and THEME.accentDim or THEME.bg3,
        }):Play()
    end
    refresh()
    holder.InputBegan:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 then setV(not getV()); refresh() end
    end)
    return holder, refresh
end

local function mkKeybind(parent, label, getV, setV)
    local holder = mkFrame(parent, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32)})
    mkLabel(holder, L(label), {Size = UDim2.new(1, -120, 1, 0)})
    local btn = mkBtn(holder, "", {Size = UDim2.new(0, 110, 0, 24), Position = UDim2.new(1, -110, 0.5, -12)})
    local listening = false
    local function show() btn.Text = getV() and getV().Name or "-" end
    show()
    btn.Activated:Connect(function() listening = true; btn.Text = "... press key" end)
    uiConn(UIS.InputBegan, function(input, gp)
        if listening and not gp and input.KeyCode ~= Enum.KeyCode.Unknown then
            setV(input.KeyCode); listening = false; show()
        end
    end)
    return holder, show
end

local function mkColor(parent, label, getV, setV)
    local holder = mkFrame(parent, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32)})
    mkLabel(holder, L(label), {Size = UDim2.new(1, -60, 1, 0)})
    local swatch = mkBtn(holder, "", {Size = UDim2.new(0, 50, 0, 22), Position = UDim2.new(1, -50, 0.5, -11), BackgroundColor3 = getV()}); corner(swatch, 4)
    local popup = mkFrame(UI.main, {BackgroundColor3 = THEME.bg2, Size = UDim2.new(0, 220, 0, 160), Visible = false, ZIndex = 50}); corner(popup, 8); stroke(popup, THEME.border, 1)
    popup.Position = UDim2.new(0, 200, 0, 200)
    local preview = mkFrame(popup, {Size = UDim2.new(0, 60, 0, 30), Position = UDim2.new(0, 12, 0, 12), BackgroundColor3 = getV()}); corner(preview, 4)
    local rVal, gVal, bVal = getV().R * 255, getV().G * 255, getV().B * 255
    local function apply()
        setV(Color3.fromRGB(math.floor(rVal), math.floor(gVal), math.floor(bVal)))
        preview.BackgroundColor3 = getV(); swatch.BackgroundColor3 = getV()
    end
    local function addRow(y, name, getter, setter)
        mkLabel(popup, name, {Size = UDim2.new(0, 30, 0, 20), Position = UDim2.new(0, 12, 0, y), TextColor3 = THEME.subtext})
        local track = mkFrame(popup, {BackgroundColor3 = THEME.bg3, Size = UDim2.new(1, -60, 0, 8), Position = UDim2.new(0, 48, 0, y + 6), Active = true}); corner(track, 4)
        local fill = mkFrame(track, {BackgroundColor3 = THEME.accent, Size = UDim2.new(getter() / 255, 0, 1, 0)})
        local knob = mkFrame(track, {BackgroundColor3 = THEME.text, Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(getter() / 255, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5)}); corner(knob, 5)
        local dragging = false
        track.InputBegan:Connect(function(io)
            if io.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
        end)
        uiConn(UIS.InputChanged, function(io)
            if dragging and io.UserInputType == Enum.UserInputType.MouseMovement then
                local pct = math.clamp((io.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                setter(pct * 255); fill.Size = UDim2.new(pct, 0, 1, 0); knob.Position = UDim2.new(pct, 0, 0.5, 0); apply()
            end
        end)
        uiConn(UIS.InputEnded, function(io)
            if io.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)
    end
    addRow(60, "R", function() return rVal end, function(v) rVal = v end)
    addRow(90, "G", function() return gVal end, function(v) gVal = v end)
    addRow(120, "B", function() return bVal end, function(v) bVal = v end)
    local closeBtn = mkBtn(popup, "Done", {Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -70, 1, -30), BackgroundColor3 = THEME.accent})
    closeBtn.Activated:Connect(function() popup.Visible = false end)
    swatch.Activated:Connect(function()
        popup.Visible = not popup.Visible
        preview.BackgroundColor3 = getV()
        rVal = getV().R * 255; gVal = getV().G * 255; bVal = getV().B * 255
    end)
    return holder, function()
        swatch.BackgroundColor3 = getV()
        rVal = getV().R * 255; gVal = getV().G * 255; bVal = getV().B * 255
        preview.BackgroundColor3 = getV()
    end
end

local function mkDropdown(parent, label, getV, setV, options, labelMap)
    local holder = mkFrame(parent, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32)})
    mkLabel(holder, L(label), {Size = UDim2.new(1, -150, 1, 0)})
    local function dispVal(v)
        if labelMap and labelMap[v] then return labelMap[v] end
        return L(tostring(v))
    end
    local btn = mkBtn(holder, dispVal(getV()), {Size = UDim2.new(0, 140, 0, 24), Position = UDim2.new(1, -140, 0.5, -12)})
    local open = false
    local list = mkFrame(holder, {BackgroundColor3 = THEME.bg2, Size = UDim2.new(0, 140, 0, #options * 26), Position = UDim2.new(1, -140, 0, 30), Visible = false}); corner(list, 6); stroke(list, THEME.border, 1)
    for i, opt in ipairs(options) do
        local b = mkBtn(list, dispVal(opt), {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 0, (i-1) * 26), BackgroundColor3 = THEME.bg2})
        b.Activated:Connect(function() setV(opt); btn.Text = dispVal(opt); list.Visible = false; open = false end)
    end
    btn.Activated:Connect(function() open = not open; list.Visible = open end)
    return holder, function() btn.Text = dispVal(getV()) end
end

local function mkTextInput(parent, label, getV, setV, placeholder, onBlur)
    local holder = mkFrame(parent, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32)})
    mkLabel(holder, L(label), {Size = UDim2.new(1, -160, 1, 0)})
    local box = mkFrame(holder, {BackgroundColor3 = THEME.bg3, Size = UDim2.new(0, 150, 0, 24), Position = UDim2.new(1, -150, 0.5, -12)})
    corner(box, 4)
    local tb = safeNew("TextBox")
    tb.Parent = box
    tb.Size = UDim2.new(1, -12, 1, 0)
    tb.Position = UDim2.new(0, 6, 0, 0)
    tb.BackgroundTransparency = 1
    tb.Text = getV() or ""
    tb.PlaceholderText = placeholder or ""
    tb.TextColor3 = THEME.text
    tb.PlaceholderColor3 = THEME.subtext
    tb.Font = Enum.Font.GothamMedium
    tb.TextSize = 12
    tb.ClearTextOnFocus = false
    tb:GetPropertyChangedSignal("Text"):Connect(function()
        setV(tb.Text)
    end)
    tb.FocusLost:Connect(function()
        if onBlur then task.defer(onBlur) end
    end)
    return holder, function() tb.Text = getV() or "" end
end

-- ============================================================
-- UI schema
-- ============================================================
local UI_SCHEMA = {
    Aimbot = {
        {type="toggle", label="Enable", path={"Aim","Enabled"}},
        {type="keybind", label="Aimbot Key", path={"Aim","Key"}},
        {type="dropdown", label="Activation", path={"Aim","Activation"}, options={"Hold","Toggle","Always"}},
        {type="dropdown", label="Aim Mode", path={"Aim","AimMode"}, options={"Camera","Mouse"}},
        {type="dropdown", label="Target Method", path={"Aim","Method"}, options={"Crosshair","Player","Health","Visible"}},
        {type="slider", label="FOV", path={"Aim","FOV"}, min=10, max=500},
        {type="slider", label="Smoothness", path={"Aim","Smoothness"}, min=1, max=100},
        {type="dropdown", label="Bone", path={"Aim","Bone"}, options={"Head","UpperTorso","Torso","HumanoidRootPart"}},
        {type="toggle", label="Team Check", path={"Aim","TeamCheck"}},
        {type="toggle", label="Friend Check", path={"Aim","FriendCheck"}},
        {type="toggle", label="Alive Check", path={"Aim","AliveCheck"}},
        {type="toggle", label="Prediction", path={"Aim","Prediction"}},
        {type="slider", label="Prediction Lead", path={"Aim","PredictionLead"}, min=0, max=0.5},
        {type="toggle", label="Show FOV Circle", path={"Aim","ShowFOV"}},
        {type="color", label="FOV Color", path={"Aim","FOVColor"}},
        {type="slider", label="FOV Thickness", path={"Aim","FOVThickness"}, min=1, max=10},
        {type="section", label="Silent Aim"},
        {type="toggle", label="Enable Silent", path={"Silent","Enabled"}},
        {type="keybind", label="Silent Key", path={"Silent","Key"}},
        {type="dropdown", label="Activation", path={"Silent","Activation"}, options={"Hold","Toggle","Always"}},
        {type="slider", label="FOV", path={"Silent","FOV"}, min=10, max=500},
        {type="slider", label="Hit Chance", path={"Silent","HitChance"}, min=0, max=100},
        {type="toggle", label="Visible Only", path={"Silent","VisibleOnly"}},
        {type="toggle", label="Hook Mouse", path={"Silent","HookMouse"}},
        {type="toggle", label="Hook Namecall", path={"Silent","HookNamecall"}},
        {type="toggle", label="Hook Remotes", path={"Silent","HookRemotes"}},
        {type="toggle", label="Debug Log", path={"Silent","Debug"}},
    },
    Visuals = {
        {type="toggle", label="Enable ESP", path={"ESP","Enabled"}},
        {type="toggle", label="Boxes", path={"ESP","Boxes"}},
        {type="dropdown", label="Box Style", path={"ESP","BoxStyle"}, options={"Corners","Full"}},
        {type="slider", label="Corner Size", path={"ESP","CornerSize"}, min=0.1, max=0.5},
        {type="toggle", label="Box Fill", path={"ESP","BoxFill"}},
        {type="slider", label="Box Fill Alpha", path={"ESP","BoxFillAlpha"}, min=0, max=1},
        {type="toggle", label="Names", path={"ESP","Names"}},
        {type="toggle", label="Health", path={"ESP","Health"}},
        {type="toggle", label="Distance", path={"ESP","Distance"}},
        {type="toggle", label="Weapon", path={"ESP","Weapon"}},
        {type="toggle", label="Skeleton", path={"ESP","Skeleton"}},
        {type="toggle", label="Tracers", path={"ESP","Tracers"}},
        {type="dropdown", label="Tracer From", path={"ESP","TracerFrom"}, options={"Bottom","Mouse"}},
        {type="toggle", label="Team Color", path={"ESP","TeamColor"}},
        {type="toggle", label="Rainbow", path={"ESP","Rainbow"}},
        {type="slider", label="Rainbow Speed", path={"ESP","RainbowSpeed"}, min=0.1, max=5},
        {type="color", label="Visible Color", path={"ESP","VisibleColor"}},
        {type="color", label="Hidden Color", path={"ESP","HiddenColor"}},
        {type="color", label="Team Color", path={"ESP","TeamColorValue"}},
        {type="slider", label="Text Size", path={"ESP","TextSize"}, min=8, max=24},
        {type="slider", label="Box Thickness", path={"ESP","BoxThickness"}, min=1, max=5},
        {type="slider", label="Aspect Ratio", path={"ESP","AspectRatio"}, min=0.3, max=0.7},
        {type="slider", label="Max Render Dist", path={"ESP","MaxRenderDist"}, min=100, max=3000},
        {type="section", label="Chams"},
        {type="toggle", label="Enable Chams", path={"Chams","Enabled"}},
        {type="color", label="Visible Fill", path={"Chams","VisibleFill"}},
        {type="color", label="Hidden Fill", path={"Chams","HiddenFill"}},
        {type="slider", label="Fill Transparency", path={"Chams","FillTransparency"}, min=0, max=1},
        {type="color", label="Outline Color", path={"Chams","OutlineColor"}},
        {type="slider", label="Outline Transparency", path={"Chams","OutlineTransparency"}, min=0, max=1},
    },
    Vehicle = {
        {type="section", label="Aim"},
        {type="toggle", label="Target Vehicles", path={"Vehicle","AimEnabled"}},
        {type="dropdown", label="Aim Point", path={"Vehicle","AimMode"}, options={"Center","Seat","Engine"}},
        {type="slider", label="Vehicle Lead", path={"Vehicle","AimLead"}, min=0, max=1},
        {type="toggle", label="Vehicle Priority", path={"Vehicle","AimPriority"}},
        {type="section", label="Silent Aim"},
        {type="toggle", label="Silent Target Vehicles", path={"Vehicle","SilentEnabled"}},
        {type="dropdown", label="Silent Aim Point", path={"Vehicle","SilentMode"}, options={"Center","Seat","Engine"}},
        {type="section", label="Trigger"},
        {type="toggle", label="Trigger Target Vehicles", path={"Vehicle","TriggerEnabled"}},
        {type="section", label="ESP"},
        {type="toggle", label="Vehicle ESP", path={"Vehicle","ESPEnabled"}},
        {type="toggle", label="Vehicle Boxes", path={"Vehicle","ESPBoxes"}},
        {type="toggle", label="Vehicle Type", path={"Vehicle","ESPType"}},
        {type="toggle", label="Vehicle HP", path={"Vehicle","ESPHP"}},
        {type="toggle", label="Vehicle Speed", path={"Vehicle","ESPSpeed"}},
        {type="toggle", label="Vehicle Direction", path={"Vehicle","ESPDirection"}},
        {type="toggle", label="Vehicle Driver", path={"Vehicle","ESPDriver"}},
        {type="slider", label="ESP Max Dist", path={"Vehicle","ESPMaxDist"}, min=100, max=5000},
        {type="color", label="Vehicle Color", path={"Vehicle","ESPColor"}},
        {type="section", label="Chams"},
        {type="toggle", label="Vehicle Chams", path={"Vehicle","ChamsEnabled"}},
        {type="color", label="Chams Visible", path={"Vehicle","ChamsVisible"}},
        {type="color", label="Chams Hidden", path={"Vehicle","ChamsHidden"}},
        {type="slider", label="Chams Fill Transparency", path={"Vehicle","ChamsFillTransparency"}, min=0, max=1},
        {type="color", label="Chams Outline", path={"Vehicle","ChamsOutline"}},
        {type="slider", label="Chams Outline Transparency", path={"Vehicle","ChamsOutlineTransparency"}, min=0, max=1},
    },
    Trigger = {
        {type="toggle", label="Enable Trigger", path={"Trigger","Enabled"}},
        {type="keybind", label="Trigger Key", path={"Trigger","Key"}},
        {type="dropdown", label="Activation", path={"Trigger","Activation"}, options={"Hold","Toggle","Always"}},
        {type="slider", label="FOV", path={"Trigger","FOV"}, min=5, max=300},
        {type="slider", label="Delay", path={"Trigger","Delay"}, min=0.01, max=1},
        {type="slider", label="Max Distance", path={"Trigger","MaxDist"}, min=10, max=2000},
        {type="toggle", label="Visible Only", path={"Trigger","VisibleOnly"}},
    },
    Misc = {
        {type="toggle", label="Watermark", path={"Misc","Watermark"}},
        {type="toggle", label="Crosshair", path={"Misc","Crosshair"}},
        {type="color", label="Crosshair Color", path={"Misc","CrosshairColor"}},
        {type="slider", label="Crosshair Size", path={"Misc","CrosshairSize"}, min=4, max=30},
        {type="slider", label="Crosshair Gap", path={"Misc","CrosshairGap"}, min=0, max=20},
        {type="slider", label="Crosshair Thickness", path={"Misc","CrosshairThickness"}, min=1, max=5},
    },
    Settings = {
        {type="keybind", label="Menu Toggle Key", path={"Misc","ToggleMenuKey"}},
        {type="keybind", label="Unload Key", path={"Misc","UnloadKey"}},
        {type="dropdown", label="Language", path={"Misc","Language"},
            options={"en","ru"},
            labelMap={en="English", ru="Русский"},
            onChange=function() UI.rebuild() end},
        {type="section", label="Avatar"},
        {type="toggle", label="Show Avatar", path={"Misc","ShowAvatar"},
            onChange=function() UI.rebuild() end},
        {type="toggle", label="Avatar In Watermark", path={"Misc","AvatarInWatermark"},
            onChange=function() UI.rebuild() end},
        {type="textinput", label="Avatar Asset ID", path={"Misc","AvatarAssetId"},
            placeholder="123456789 or local:avatar.png",
            onChange=function() UI.rebuild() end},
    },
    Config = {},
}

local TAB_ORDER = {"Aimbot","Visuals","Vehicle","Trigger","Misc","Settings","Config"}

local function buildControl(parent, spec, refreshers)
    local getV = function() return getCfg(spec.path) end
    local setV = function(v)
        setCfg(spec.path, v)
        if spec.onChange then task.defer(spec.onChange) end
    end
    local el, refresh
    if spec.type == "toggle" then el, refresh = mkToggle(parent, spec.label, getV, setV)
    elseif spec.type == "slider" then el, refresh = mkSlider(parent, spec.label, spec.min or 0, spec.max or 100, getV, setV)
    elseif spec.type == "keybind" then el, refresh = mkKeybind(parent, spec.label, getV, setV)
    elseif spec.type == "color" then el, refresh = mkColor(parent, spec.label, getV, setV)
    elseif spec.type == "dropdown" then el, refresh = mkDropdown(parent, spec.label, getV, setV, spec.options, spec.labelMap)
    elseif spec.type == "textinput" then
        local setOnly = function(v) setCfg(spec.path, v) end
        el, refresh = mkTextInput(parent, spec.label, getV, setOnly, spec.placeholder, function()
            if spec.onChange then task.defer(spec.onChange) end
        end)
    end
    if el then
        el.Name = spec.label or spec.type
        el:SetAttribute("WFLabel", L(spec.label or ""))
    end
    if refresh then table.insert(refreshers, refresh) end
end

function UI.build()
    if UI.screen then UI.screen:Destroy() end
    local screen = safeNew("ScreenGui")
    screen.Name = "wonderfull_ui"; screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true; screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screen.DisplayOrder = 999; screen.Parent = guiParent
    UI.screen = screen

    local main = mkFrame(screen, {Size = UDim2.new(0, 720, 0, 500), Position = UDim2.new(0.5, -360, 0.5, -250), BackgroundColor3 = THEME.bg, ClipsDescendants = true})
    corner(main, 12); stroke(main, THEME.border, 1); UI.main = main

    local header = mkFrame(main, {Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = THEME.bg2, Active = true})
    local titleX = 16
    if Config.Misc.ShowAvatar then
        local av = buildAvatar(header, 30, {assetId = Config.Misc.AvatarAssetId, stars = true, zindex = 5})
        av.Position = UDim2.new(0, 10, 0.5, -15)
        titleX = 50
    end
    local titleLbl = mkLabel(header, "wonderfull by rafovv", {
        Size = UDim2.new(1, -titleX - 40, 1, 0),
        Position = UDim2.new(0, titleX, 0, 0),
        TextColor3 = THEME.text, Font = Enum.Font.GothamBold, TextSize = 16,
    })
    applyAccentGradient(titleLbl, 15)
    local closeBtn = mkBtn(header, "x", {Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -38, 0, 8), BackgroundTransparency = 1, TextSize = 18})
    closeBtn.Activated:Connect(function() main.Visible = false; UI.open = false end)

    local sep = mkFrame(main, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, 46), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.4, ZIndex = 2})
    applyAccentGradient(sep, 0)

    do
        local dragging = false; local dragStart, startPos
        header.InputBegan:Connect(function(io)
            if io.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true; dragStart = io.Position; startPos = main.Position
            end
        end)
        uiConn(UIS.InputChanged, function(io)
            if dragging and io.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = io.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
        uiConn(UIS.InputEnded, function(io)
            if io.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)
    end

    local sidebar = mkFrame(main, {Size = UDim2.new(0, 130, 1, -47), Position = UDim2.new(0, 0, 0, 47), BackgroundColor3 = THEME.bg2})
    local tabHolder = mkFrame(sidebar, {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1})
    local y = 10
    UI.tabButtons = {}
    UI.tabStrokes = {}
    for _, tabName in ipairs(TAB_ORDER) do
        -- FIX: no UIPadding, no child indicator Frame — just TextButton with UIStroke
        local b = mkBtn(tabHolder, L(tabName), {
            Size = UDim2.new(1, -16, 0, 32),
            Position = UDim2.new(0, 8, 0, y),
            BackgroundColor3 = THEME.bg2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextSize = 14,
            TextColor3 = THEME.text,
        })
        local st = safeNew("UIStroke", {Color = THEME.accent, Thickness = 0, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
        if st then st.Parent = b end
        UI.tabStrokes[tabName] = st
        -- FIX: Activated instead of MouseButton1Click (also fires on touch)
        b.Activated:Connect(function() UI.showTab(tabName) end)
        UI.tabButtons[tabName] = b
        y = y + 36
    end

    local content = mkFrame(main, {Size = UDim2.new(1, -130, 1, -47), Position = UDim2.new(0, 130, 0, 47), BackgroundColor3 = THEME.bg, ClipsDescendants = true})
    local searchBar = mkFrame(content, {Size = UDim2.new(1, -24, 0, 30), Position = UDim2.new(0, 12, 0, 8), BackgroundColor3 = THEME.bg3}); corner(searchBar, 6)
    local searchInput = safeNew("TextBox"); searchInput.Parent = searchBar
    searchInput.Size = UDim2.new(1, -16, 1, 0); searchInput.Position = UDim2.new(0, 8, 0, 0)
    searchInput.BackgroundTransparency = 1; searchInput.Text = ""; searchInput.PlaceholderText = L("Search...")
    searchInput.TextColor3 = THEME.text; searchInput.PlaceholderColor3 = THEME.subtext
    searchInput.Font = Enum.Font.GothamMedium; searchInput.TextSize = 13; searchInput.ClearTextOnFocus = false
    UI.searchBox = searchInput

    local pagesHolder = mkFrame(content, {Size = UDim2.new(1, 0, 1, -46), Position = UDim2.new(0, 0, 0, 46), BackgroundTransparency = 1})
    local scroller = safeNew("ScrollingFrame"); scroller.Parent = pagesHolder
    scroller.Size = UDim2.new(1, -12, 1, 0); scroller.Position = UDim2.new(0, 12, 0, 0)
    scroller.BackgroundTransparency = 1; scroller.BorderSizePixel = 0
    scroller.CanvasSize = UDim2.new(0, 0, 0, 0); scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroller.ScrollBarThickness = 4; scroller.ScrollBarImageColor3 = THEME.accent
    UI.pages = {}

    local layout = safeNew("UIListLayout"); layout.Parent = scroller
    layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder

    local refreshers = {}
    for _, tabName in ipairs(TAB_ORDER) do
        local specs = UI_SCHEMA[tabName] or {}
        local page = mkFrame(scroller, {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y})
        page.Name = tabName
        local pageLayout = safeNew("UIListLayout"); pageLayout.Parent = page
        pageLayout.Padding = UDim.new(0, 6); pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
        UI.pages[tabName] = page
        for _, spec in ipairs(specs) do
            if spec.type ~= "section" then buildControl(page, spec, refreshers)
            else
                local section = mkFrame(page, {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1})
                mkLabel(section, L(spec.label), {Size = UDim2.new(1, 0, 1, 0), TextColor3 = THEME.accent2, Font = Enum.Font.GothamBold, TextSize = 13})
            end
        end
    end

    local configPage = UI.pages.Config
    local saveBtn = mkBtn(configPage, L("Save Config"), {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
    applyAccentGradient(saveBtn, 0)
    saveBtn.Activated:Connect(function() if UI.save then pcall(UI.save) end end)
    local loadBtn = mkBtn(configPage, L("Load Config"), {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.bg3})
    loadBtn.Activated:Connect(function() if UI.load then pcall(UI.load) end end)
    UI.refreshers = refreshers

    searchInput:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(searchInput.Text)
        for _, page in pairs(UI.pages) do
            for _, child in ipairs(page:GetChildren()) do
                if child:IsA("Frame") then
                    local lbl = child:GetAttribute("WFLabel") or ""
                    child.Visible = (q == "") or (string.find(string.lower(lbl), q, 1, true) ~= nil)
                end
            end
        end
    end)

    UI.showTab(UI.currentTab or "Aimbot")
end

function UI.showTab(name)
    if not UI.pages[name] then name = "Aimbot" end
    UI.currentTab = name
    for tabName, page in pairs(UI.pages) do
        page.Visible = (tabName == name)
    end
    for tabName, btn in pairs(UI.tabButtons) do
        local isActive = (tabName == name)
        TweenService:Create(btn, TweenInfo.new(0.12), {
            BackgroundColor3 = isActive and THEME.bg3 or THEME.bg2,
            TextColor3 = isActive and THEME.accent or THEME.text,
        }):Play()
        local st = UI.tabStrokes[tabName]
        if st then
            TweenService:Create(st, TweenInfo.new(0.12), {
                Thickness = isActive and 1.5 or 0,
                Transparency = isActive and 0 or 1,
            }):Play()
        end
    end
end

function UI.toggle()
    UI.open = not UI.open
    if UI.main then UI.main.Visible = UI.open end
end

-- Config save/load
local CONFIG_FILE = "wonderfull_config.json"
local function ser(v)
    if typeof(v) == "Color3" then return {__t = "c3", r = v.R, g = v.G, b = v.B}
    elseif typeof(v) == "EnumItem" then return {__t = "enum", e = tostring(v.EnumType), n = v.Name}
    elseif type(v) == "table" then
        local r = {}
        for k, vv in pairs(v) do r[tostring(k)] = ser(vv) end
        return r
    end
    return v
end
local function deser(v)
    if type(v) == "table" then
        if v.__t == "c3" then return Color3.new(v.r, v.g, v.b)
        elseif v.__t == "enum" then
            local ok, res = pcall(function() return Enum[v.e][v.n] end)
            return ok and res or Enum.KeyCode.Q
        else
            local r = {}
            for k, vv in pairs(v) do r[k] = deser(vv) end
            return r
        end
    end
    return v
end
local function deepMerge(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" then deepMerge(dst[k], v)
        else dst[k] = v end
    end
end

UI.save = function()
    if not writefile then return end
    local ok, data = pcall(function() return HttpService:JSONEncode(ser(Config)) end)
    if ok then pcall(writefile, CONFIG_FILE, data) end
end
UI.load = function()
    if not isfile or not readfile or not isfile(CONFIG_FILE) then return end
    local ok, content = pcall(readfile, CONFIG_FILE)
    if not ok then return end
    local ok2, parsed = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok2 then return end
    local cfg = deser(parsed)
    if type(cfg) == "table" then
        local oldLang = Config.Misc.Language
        deepMerge(Config, cfg)
        if oldLang ~= Config.Misc.Language then
            UI.rebuild()
        else
            for _, r in ipairs(UI.refreshers or {}) do pcall(r) end
        end
    end
end

-- Watermark
local Watermark = { lastFPS = -1 }
function Watermark.init()
    local hasAvatar = Config.Misc.AvatarInWatermark
    local textX = hasAvatar and 34 or 10
    local wmW = hasAvatar and 272 or 216
    local frame = mkFrame(UI.screen, {
        Size = UDim2.new(0, wmW, 0, 32),
        Position = UDim2.new(1, -wmW - 10, 0, 12),
        BackgroundColor3 = THEME.bg2,
        ZIndex = 100,
    })
    corner(frame, 8); stroke(frame, THEME.border, 1)
    local line = mkFrame(frame, {Size = UDim2.new(1, -4, 0, 1), Position = UDim2.new(0, 2, 1, -1), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.5, ZIndex = 102})
    applyAccentGradient(line, 0)
    if hasAvatar then
        local av = buildAvatar(frame, 22, {assetId = Config.Misc.AvatarAssetId, stars = false, zindex = 105})
        av.Position = UDim2.new(0, 5, 0.5, -11)
    end
    Watermark.label = mkLabel(frame, "wonderfull by rafovv", {
        Size = UDim2.new(1, -textX - 6, 1, 0),
        Position = UDim2.new(0, textX, 0, 0),
        TextColor3 = THEME.text,
        TextSize = 12,
        ZIndex = 101,
    })
    applyAccentGradient(Watermark.label, 20)
    Watermark.parent = frame
end
function Watermark.update()
    if not Watermark.label then return end
    if not Config.Misc.Watermark then Watermark.parent.Visible = false; return end
    Watermark.parent.Visible = true
    if Watermark.lastFPS ~= Visuals.fps then
        Watermark.lastFPS = Visuals.fps
        Watermark.label.Text = string.format("wonderfull by rafovv | FPS %d", Visuals.fps)
    end
end

function UI.rebuild()
    local curTab = UI.currentTab or "Aimbot"
    for _, c in ipairs(UIConnections) do pcall(function() c:Disconnect() end) end
    table.clear(UIConnections)
    UI.build()
    Watermark.init()
    UI.showTab(curTab)
end

-- ============================================================
-- Injection animation
-- ============================================================
local Injection = {}
function Injection.play(onComplete)
    local screen = safeNew("ScreenGui")
    if not screen then
        if onComplete then pcall(onComplete) end
        return
    end
    screen.Name = "wf_inject"
    screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true
    screen.DisplayOrder = 9999
    screen.Parent = guiParent

    local backdrop = safeNew("Frame")
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(8, 7, 12)
    backdrop.BackgroundTransparency = 1
    backdrop.BorderSizePixel = 0
    backdrop.Parent = screen

    local glow = safeNew("Frame")
    glow.Size = UDim2.new(0, 700, 0, 700)
    glow.Position = UDim2.new(0.5, -350, 0.5, -350)
    glow.BackgroundColor3 = Color3.fromRGB(255, 110, 95)
    glow.BackgroundTransparency = 1
    glow.BorderSizePixel = 0
    glow.Parent = backdrop
    local gc = safeNew("UICorner", {CornerRadius = UDim.new(1, 0)})
    if gc then gc.Parent = glow end

    local stars = {}
    for i = 1, 28 do
        local s = safeNew("Frame")
        s.Size = UDim2.new(0, 2, 0, 2)
        s.Position = UDim2.new(math.random(), 0, math.random(), 0)
        s.BackgroundColor3 = Color3.fromRGB(230, 225, 245)
        s.BackgroundTransparency = 1
        s.BorderSizePixel = 0
        s.Parent = backdrop
        table.insert(stars, s)
    end

    local av = buildAvatar(backdrop, 130, {stars = true})
    av.AnchorPoint = Vector2.new(0.5, 0.5)
    av.Position = UDim2.new(0.5, 0, 0.42, 0)
    local avScale = safeNew("UIScale")
    if avScale then avScale.Scale = 0.2; avScale.Parent = av end

    local ring = safeNew("Frame")
    ring.Size = UDim2.new(0, 130, 0, 130)
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.Position = UDim2.new(0.5, 0, 0.42, 0)
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.Parent = backdrop
    local rc = safeNew("UICorner", {CornerRadius = UDim.new(1, 0)})
    if rc then rc.Parent = ring end
    local rs = safeNew("UIStroke", {Color = THEME.accent, Thickness = 2, Transparency = 1})
    if rs then rs.Parent = ring end

    local title = safeNew("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 60)
    title.Position = UDim2.new(0, 0, 0.58, 0)
    title.BackgroundTransparency = 1
    title.Text = "wonderfull"
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 46
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextTransparency = 1
    title.TextXAlignment = Enum.TextXAlignment.Center
    title.Parent = backdrop
    applyAccentGradient(title, 20)

    local sub = safeNew("TextLabel")
    sub.Size = UDim2.new(1, 0, 0, 24)
    sub.Position = UDim2.new(0, 0, 0.58, 58)
    sub.BackgroundTransparency = 1
    sub.Text = "by rafovv"
    sub.Font = Enum.Font.GothamMedium
    sub.TextSize = 16
    sub.TextColor3 = Color3.fromRGB(180, 175, 190)
    sub.TextTransparency = 1
    sub.TextXAlignment = Enum.TextXAlignment.Center
    sub.Parent = backdrop

    local barW = 260
    local barBg = safeNew("Frame")
    barBg.Size = UDim2.new(0, barW, 0, 3)
    barBg.Position = UDim2.new(0.5, -barW/2, 0.78, 0)
    barBg.BackgroundColor3 = Color3.fromRGB(40, 38, 50)
    barBg.BackgroundTransparency = 1
    barBg.BorderSizePixel = 0
    barBg.Parent = backdrop
    local bbgc = safeNew("UICorner", {CornerRadius = UDim.new(0, 2)})
    if bbgc then bbgc.Parent = barBg end

    local barFill = safeNew("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    barFill.BackgroundTransparency = 1
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    applyAccentGradient(barFill, 0)
    local bfc = safeNew("UICorner", {CornerRadius = UDim.new(0, 2)})
    if bfc then bfc.Parent = barFill end

    local status = safeNew("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 16)
    status.Position = UDim2.new(0, 0, 0.78, 14)
    status.BackgroundTransparency = 1
    status.Text = "initializing..."
    status.Font = Enum.Font.GothamMedium
    status.TextSize = 11
    status.TextColor3 = Color3.fromRGB(140, 135, 150)
    status.TextTransparency = 1
    status.TextXAlignment = Enum.TextXAlignment.Center
    status.Parent = backdrop

    local TS = TweenService
    local TI = TweenInfo

    TS:Create(backdrop, TI.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()

    task.delay(0.2, function()
        TS:Create(glow, TI.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.72}):Play()
    end)

    task.delay(0.2, function()
        for _, s in ipairs(stars) do
            task.delay(math.random() * 0.7, function()
                pcall(function()
                    TS:Create(s, TI.new(0.4), {BackgroundTransparency = 0.15}):Play()
                end)
            end)
        end
    end)

    task.delay(0.3, function()
        if avScale then
            TS:Create(avScale, TI.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        end
    end)

    task.delay(0.7, function()
        if rs then TS:Create(rs, TI.new(0.3), {Transparency = 0}):Play() end
        TS:Create(ring, TI.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 260, 0, 260),
        }):Play()
        task.delay(0.4, function()
            if rs then TS:Create(rs, TI.new(0.5), {Transparency = 1}):Play() end
        end)
    end)

    task.delay(0.9, function()
        TS:Create(title, TI.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
    end)

    task.delay(1.1, function()
        TS:Create(sub, TI.new(0.5), {TextTransparency = 0.15}):Play()
    end)

    task.delay(1.2, function()
        TS:Create(barBg, TI.new(0.3), {BackgroundTransparency = 0.35}):Play()
        TS:Create(barFill, TI.new(0.3), {BackgroundTransparency = 0}):Play()
        TS:Create(status, TI.new(0.3), {TextTransparency = 0.3}):Play()
    end)

    task.delay(1.4, function()
        TS:Create(barFill, TI.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
    end)

    task.delay(1.6, function() if status.Parent then status.Text = "loading..." end end)
    task.delay(2.3, function() if status.Parent then status.Text = "ready" end end)

    task.delay(2.6, function()
        TS:Create(backdrop, TI.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()
        TS:Create(title, TI.new(0.5), {TextTransparency = 1}):Play()
        TS:Create(sub, TI.new(0.5), {TextTransparency = 1}):Play()
        TS:Create(barBg, TI.new(0.5), {BackgroundTransparency = 1}):Play()
        TS:Create(barFill, TI.new(0.5), {BackgroundTransparency = 1}):Play()
        TS:Create(status, TI.new(0.5), {TextTransparency = 1}):Play()
        for _, d in ipairs(av:GetDescendants()) do
            pcall(function()
                if d:IsA("Frame") then
                    TS:Create(d, TI.new(0.5), {BackgroundTransparency = 1}):Play()
                elseif d:IsA("TextLabel") then
                    TS:Create(d, TI.new(0.5), {TextTransparency = 1}):Play()
                elseif d:IsA("UIStroke") then
                    TS:Create(d, TI.new(0.5), {Transparency = 1}):Play()
                end
            end)
        end
        if rs then TS:Create(rs, TI.new(0.5), {Transparency = 1}):Play() end
    end)

    task.delay(3.2, function()
        pcall(function() screen:Destroy() end)
        if onComplete then pcall(onComplete) end
    end)
end

-- Main loop
local function startLoop()
    RunService:BindToRenderStep("WF_AimCamera", Enum.RenderPriority.Camera.Value + 50, function(dt)
        pcall(updateFrameState, dt)
        pcall(Aim.runCamera, dt)
    end)
    local renderConn = RunService.RenderStepped:Connect(function(dt)
        pcall(Aim.runMouse, dt)
        pcall(SilentAim.update)
        pcall(Trigger.update)
        pcall(ESP.update)
        pcall(Chams.update)
        pcall(Visuals.update, dt)
        pcall(Watermark.update)
    end)
    table.insert(Connections, renderConn)
end

-- Unload
local function Unload()
    pcall(function() RunService:UnbindFromRenderStep("WF_AimCamera") end)
    SilentAim.active = false
    SilentAim.target = nil
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    for _, c in ipairs(UIConnections) do pcall(function() c:Disconnect() end) end
    table.clear(UIConnections)
    for plr, obj in pairs(ESP.cache) do espDestroy(obj) end
    table.clear(ESP.cache)
    for plr, hl in pairs(Chams.highlights) do
        if hl then pcall(function() hl:Destroy() end) end
    end
    table.clear(Chams.highlights); table.clear(Chams.lastState)
    for _, d in pairs({Visuals.fovCircle, Visuals.crossH, Visuals.crossV, Visuals.crossH2, Visuals.crossV2}) do
        if d then pcall(function() d:Destroy() end) end
    end
    if UI.screen then pcall(function() UI.screen:Destroy() end); UI.screen = nil end
    table.clear(CharCache); table.clear(BoneCache); table.clear(friendCache); table.clear(visibilityCache)
    AntiDetect.run()
    if getgenv() then getgenv()._wonderfull_unload = nil end
end
if getgenv() then getgenv()._wonderfull_unload = Unload end

conn(UIS.InputBegan, function(input, gp)
    if gp then return end
    if input.KeyCode == Config.Misc.UnloadKey then pcall(Unload)
    elseif input.KeyCode == Config.Misc.ToggleMenuKey then UI.toggle() end
end)

-- ============================================================
-- Boot
-- ============================================================
Visuals.initDrawings()
UI.build()
Watermark.init()
registerKeybind("Aim", {"Aim"})
registerKeybind("Silent", {"Silent"})
registerKeybind("Trigger", {"Trigger"})
installSilentHooksNow()
startLoop()

-- Hide UI during injection
if UI.screen then UI.screen.Enabled = false end

Injection.play(function()
    if UI.screen then UI.screen.Enabled = true end
    UI.showTab("Aimbot")
end)

log("[wonderfull by rafovv] loaded")
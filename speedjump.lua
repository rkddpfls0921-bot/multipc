local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local p = Players.LocalPlayer
while not p do task.wait() p = Players.LocalPlayer end

local env = (getgenv and getgenv()) or {}
if env.MC_SpeedJump_Cleanup then pcall(env.MC_SpeedJump_Cleanup) end

local parent = (gethui and gethui()) or p:WaitForChild("PlayerGui")
local conns = {}

-- 단축키
local SPEED_KEY = Enum.KeyCode.R
local JUMP_KEY = Enum.KeyCode.T

local gui = Instance.new("ScreenGui")
gui.Name = "MultiControl_SpeedJump"
gui.ResetOnSpawn = false
gui.Parent = parent

local function makeSlider(y, min, max, step, default, fmt, onChange)
    local track = Instance.new("Frame", gui)
    track.Size = UDim2.new(0, 110, 0, 40)
    track.Position = UDim2.new(1, -280, 0, y)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    track.BorderSizePixel = 0
    track.Active = true

    local fill = Instance.new("Frame", track)
    fill.BackgroundColor3 = Color3.fromRGB(70, 130, 70)
    fill.BorderSizePixel = 0

    local label = Instance.new("TextLabel", track)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.SourceSansBold
    label.TextSize = 14

    local function set(v)
        v = min + math.floor((v - min) / step + 0.5) * step
        v = math.clamp(math.floor(v * 1000 + 0.5) / 1000, min, max)
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        label.Text = string.format(fmt, v)
        onChange(v)
    end

    local function fromInput(input)
        local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        set(min + rel * (max - min))
    end

    local dragging = false
    table.insert(conns, track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            fromInput(input)
        end
    end))
    table.insert(conns, UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
    table.insert(conns, UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            fromInput(input)
        end
    end))

    set(default)
end

local function makeBtn(text, key, y)
    local b = Instance.new("TextButton", gui)
    b.Size = UDim2.new(0, 140, 0, 40)
    b.Position = UDim2.new(1, -160, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = text .. "(" .. key.Name .. ")"
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 13
    return b
end

local speedBtn = makeBtn("스피드업", SPEED_KEY, 120)
local jumpBtn = makeBtn("점프높이", JUMP_KEY, 170)

local speedOn, jumpOn = false, false
local speedMult, jumpMult = 2, 2

makeSlider(120, 0.1, 3, 0.1, speedMult, "%.1f배", function(v) speedMult = v end)
makeSlider(170, 0.1, 3, 0.1, jumpMult, "%.1f배", function(v) jumpMult = v end)

-- 속성별 원래 값 저장: hum -> {orig, set}
local wsStore = setmetatable({}, {__mode = "k"})
local jpStore = setmetatable({}, {__mode = "k"})
local jhStore = setmetatable({}, {__mode = "k"})
local EPS = 0.001

local function scale(store, hum, prop, mult)
    local cur = hum[prop]
    local st = store[hum]
    if not st then
        st = {orig = cur, set = cur}
        store[hum] = st
    elseif math.abs(cur - st.set) > EPS then
        st.orig = cur -- 게임이 값을 바꾼 경우 새 값을 기준으로
    end
    local v = st.orig * mult
    if math.abs(cur - v) > EPS then hum[prop] = v end
    st.set = v
end

local function restoreProp(store, hum, prop)
    local st = store[hum]
    if st then
        hum[prop] = st.orig
        store[hum] = nil
    end
end

local function setState(b, on)
    b.BackgroundColor3 = on and Color3.fromRGB(30, 100, 30) or Color3.fromRGB(45, 45, 45)
end

local function update()
    local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if speedOn then
        scale(wsStore, hum, "WalkSpeed", speedMult)
    else
        restoreProp(wsStore, hum, "WalkSpeed")
    end

    if jumpOn then
        if hum.UseJumpPower then
            restoreProp(jhStore, hum, "JumpHeight")
            scale(jpStore, hum, "JumpPower", jumpMult)
        else
            restoreProp(jpStore, hum, "JumpPower")
            scale(jhStore, hum, "JumpHeight", jumpMult)
        end
    else
        restoreProp(jpStore, hum, "JumpPower")
        restoreProp(jhStore, hum, "JumpHeight")
    end
end

local function toggleSpeed()
    speedOn = not speedOn
    setState(speedBtn, speedOn)
end

local function toggleJump()
    jumpOn = not jumpOn
    setState(jumpBtn, jumpOn)
end

table.insert(conns, speedBtn.Activated:Connect(toggleSpeed))
table.insert(conns, jumpBtn.Activated:Connect(toggleJump))
table.insert(conns, UIS.InputBegan:Connect(function(input, gpe)
    if gpe or UIS:GetFocusedTextBox() then return end
    if input.KeyCode == SPEED_KEY then toggleSpeed()
    elseif input.KeyCode == JUMP_KEY then toggleJump() end
end))

table.insert(conns, rs.RenderStepped:Connect(update))

env.MC_SpeedJump_Cleanup = function()
    speedOn, jumpOn = false, false
    update()
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local p = Players.LocalPlayer
while not p do task.wait() p = Players.LocalPlayer end

local env = (getgenv and getgenv()) or {}
if env.MC_Motion_Cleanup then pcall(env.MC_Motion_Cleanup) end

local parent = (gethui and gethui()) or p:WaitForChild("PlayerGui")
local conns = {}

local gui = Instance.new("ScreenGui")
gui.Name = "MultiControl_Motion"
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

    -- PC: 마우스 좌표는 UIS:GetMouseLocation() 기준으로 계산 (GUI 인셋 보정)
    local function fromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        set(min + rel * (max - min))
    end

    local dragging = false
    table.insert(conns, track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromX(UIS:GetMouseLocation().X)
        end
    end))
    table.insert(conns, UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            fromX(UIS:GetMouseLocation().X)
        end
    end))
    table.insert(conns, UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    set(default)
end

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(1, -160, 0, 20)
btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "모션가속 : OFF"
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 13

local TARGET = 3
makeSlider(20, 0.1, 3, 0.1, TARGET, "%.1f배", function(v) TARGET = v end)

local motionOn = false
local touched = setmetatable({}, {__mode = "k"})

local function restore()
    for t, orig in pairs(touched) do
        pcall(function() t:AdjustSpeed(orig) end)
    end
    table.clear(touched)
end

table.insert(conns, btn.Activated:Connect(function()
    motionOn = not motionOn
    btn.Text = motionOn and "모션가속 : ON" or "모션가속 : OFF"
    btn.BackgroundColor3 = motionOn and Color3.fromRGB(30, 100, 30) or Color3.fromRGB(45, 45, 45)
    if not motionOn then restore() end
end))

table.insert(conns, rs.RenderStepped:Connect(function()
    if not motionOn then return end
    local c = p.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local anim = h and h:FindFirstChildOfClass("Animator")
    if not anim then return end
    for _, t in ipairs(anim:GetPlayingAnimationTracks()) do
        if t.Speed > 0 and t.Speed ~= TARGET then
            if not touched[t] then touched[t] = t.Speed end
            t:AdjustSpeed(TARGET)
        end
    end
end))

env.MC_Motion_Cleanup = function()
    motionOn = false
    restore()
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local p = Players.LocalPlayer
while not p do task.wait() p = Players.LocalPlayer end

local env = (getgenv and getgenv()) or {}
if env.MC_AirWalk_Cleanup then pcall(env.MC_AirWalk_Cleanup) end

local parent = (gethui and gethui()) or p:WaitForChild("PlayerGui")
local conns = {}

local KEY = Enum.KeyCode.X                -- 켜기/끄기
local DESCEND_KEY = Enum.KeyCode.C        -- 누르고 있으면 발판이 내려감
local NAME = "공중걷기"

local gui = Instance.new("ScreenGui")
gui.Name = "MultiControl_AirWalk"
gui.ResetOnSpawn = false
gui.Parent = parent

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(1, -160, 0, 320)
btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = NAME .. "(" .. KEY.Name .. ")"
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 13

local CLIMB_MARGIN = 2.5     -- 점프로 이만큼 넘게 올라가면 발판이 따라 올라감
local DESCEND_SPEED = 5      -- 하강 속도 (낮을수록 느림)
local DESCEND_LOOK = -0.9    -- 이 값보다 더 아래를 보면 하강 (-1 = 바로 아래)

local airOn = false
local platform
local platformTop = 0
local lastChar

local function feetOffset(hum, hrp)
    if hum.RigType == Enum.HumanoidRigType.R6 then return 3 end
    return hum.HipHeight + hrp.Size.Y / 2
end

local function makePlatform()
    if platform then platform:Destroy() end
    platform = Instance.new("Part")
    platform.Name = "MC_AirPlatform"
    platform.Size = Vector3.new(6, 1, 6)
    platform.Anchored = true
    platform.CanCollide = true
    platform.CanTouch = false
    platform.Transparency = 1
    platform.Parent = workspace
end

local function removePlatform()
    if platform then platform:Destroy() platform = nil end
end

local function toggle()
    airOn = not airOn
    btn.BackgroundColor3 = airOn and Color3.fromRGB(30, 100, 30) or Color3.fromRGB(45, 45, 45)
    lastChar = nil -- 켤 때 현재 발 높이로 다시 맞춤
    if not airOn then removePlatform() end
end

table.insert(conns, btn.Activated:Connect(toggle))
table.insert(conns, UIS.InputBegan:Connect(function(input, gpe)
    if gpe or UIS:GetFocusedTextBox() then return end
    if input.KeyCode == KEY then toggle() end
end))

table.insert(conns, rs.Stepped:Connect(function(_, dt)
    if not airOn then return end
    local c = p.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local feetY = hrp.Position.Y - feetOffset(hum, hrp)
    if c ~= lastChar then
        lastChar = c
        platformTop = feetY
    end
    if not platform or not platform.Parent then makePlatform() end

    local cam = workspace.CurrentCamera
    local descending = (not UIS:GetFocusedTextBox() and UIS:IsKeyDown(DESCEND_KEY))
        or (cam and cam.CFrame.LookVector.Y < DESCEND_LOOK)
    if descending then
        platformTop -= DESCEND_SPEED * dt           -- C키 또는 아래를 보면 하강
    elseif feetY - CLIMB_MARGIN > platformTop then
        platformTop = feetY - CLIMB_MARGIN          -- 점프하면 상승
    end

    platform.CFrame = CFrame.new(hrp.Position.X, platformTop - 0.5, hrp.Position.Z)
end))

env.MC_AirWalk_Cleanup = function()
    airOn = false
    removePlatform()
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end

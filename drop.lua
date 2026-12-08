local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local p = Players.LocalPlayer
while not p do task.wait() p = Players.LocalPlayer end

local env = (getgenv and getgenv()) or {}
if env.MC_Drop_Cleanup then pcall(env.MC_Drop_Cleanup) end
if env.MC_Backspace_Cleanup then pcall(env.MC_Backspace_Cleanup) end

local parent = (gethui and gethui()) or p:WaitForChild("PlayerGui")
local conns = {}

local KEY = Enum.KeyCode.Z
local NAME = "아이템드롭"

local BTN_X = 20        -- 버튼의 왼쪽 여백
local BTN_BOTTOM = 60   -- 화면 아래에서 버튼까지의 거리

local gui = Instance.new("ScreenGui")
gui.Name = "MultiControl_Drop"
gui.ResetOnSpawn = false
gui.Parent = parent

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(0, BTN_X, 1, -BTN_BOTTOM)
btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = NAME .. "(" .. KEY.Name .. ")"
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 13

local busy = false

-- 들고 있는 도구를 한 번 내려놓기 (게임이 드롭을 허용한 도구만)
local function dropHeldTool()
    local char = p.Character
    if not char then return false end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return false end
    if not tool.CanBeDropped then return false end
    tool.Parent = workspace
    return true
end

local function doDrop()
    if busy then return end
    busy = true
    task.spawn(function()
        local ok = dropHeldTool()
        btn.BackgroundColor3 = ok and Color3.fromRGB(30, 100, 30) or Color3.fromRGB(120, 40, 40)
        task.wait(0.15)
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        busy = false
    end)
end

table.insert(conns, btn.Activated:Connect(doDrop))
table.insert(conns, UIS.InputBegan:Connect(function(input, gpe)
    if gpe or UIS:GetFocusedTextBox() then return end
    if input.KeyCode == KEY then doDrop() end
end))

env.MC_Drop_Cleanup = function()
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end

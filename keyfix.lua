local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local p = Players.LocalPlayer
while not p do task.wait() p = Players.LocalPlayer end

local env = (getgenv and getgenv()) or {}
if env.MC_KeyFix_Cleanup then pcall(env.MC_KeyFix_Cleanup) end

local parent = (gethui and gethui()) or p:WaitForChild("PlayerGui")
local conns = {}
local HOTKEY = Enum.KeyCode.K -- 단축키 (바꾸려면 여기만 수정)

-- 위치: 연속배트 버튼(아래에서 110) 바로 아래 칸
local BTN_X = 20
local BTN_BOTTOM = 60

local gui = Instance.new("ScreenGui")
gui.Name = "MultiControl_KeyFix"
gui.ResetOnSpawn = false
gui.Parent = parent

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 140, 0, 40)
btn.Position = UDim2.new(0, BTN_X, 1, -BTN_BOTTOM)
btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "키끼임해제(" .. HOTKEY.Name .. ")"
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 13

-- 한글 입력 상태에서 WASD를 누르면 '뗐다'는 신호가 게임에 안 가서
-- 이동 키가 계속 눌린 것으로 남는 문제를 초기화한다.
-- 로블록스 기본 조작 모듈(PlayerModule)을 껐다 켜면 눌린 키 기록이 0으로 지워진다.
local function resetControls()
    local ok = pcall(function()
        local ps = p:FindFirstChildOfClass("PlayerScripts") or p:WaitForChild("PlayerScripts", 3)
        local pm = require(ps:WaitForChild("PlayerModule", 3))
        local controls = pm:GetControls()
        controls:Disable()
        controls:Enable()
    end)

    -- 보조: 캐릭터에 남아 있는 이동 입력도 멈춤
    local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum:Move(Vector3.zero)
            hum.Jump = false
        end)
    end
    return ok
end

local busy = false
local function doFix()
    if busy then return end
    busy = true
    task.spawn(function()
        local ok = resetControls()
        btn.BackgroundColor3 = ok and Color3.fromRGB(30, 100, 30) or Color3.fromRGB(120, 40, 40)
        task.wait(0.15)
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        busy = false
    end)
end

table.insert(conns, btn.Activated:Connect(doFix))
table.insert(conns, UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == HOTKEY then doFix() end
end))

env.MC_KeyFix_Cleanup = function()
    for _, c in ipairs(conns) do c:Disconnect() end
    gui:Destroy()
end

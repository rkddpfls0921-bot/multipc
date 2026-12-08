-- MultiControl PC 버전 로더
local BASE = "https://raw.githubusercontent.com/rkddpfls0921-bot/multipc/main/"

local files = {
    "fly.lua",          -- 플라잉(F)  / 비행 중 Space 위, 왼쪽 Ctrl 아래
    "speedjump.lua",    -- 스피드업(R) + 점프높이(T)
    "bright.lua",       -- 필터제거(L)
    "noclip.lua",       -- 노클립(N)
    "airwalk.lua",      -- 공중걷기(X) / C 누르고 있으면 하강
    "drop.lua",         -- 아이템드롭(Z)
    "motionsearch.lua", -- 모션검색(M)
}

for _, name in ipairs(files) do
    task.spawn(function()
        local ok, err = pcall(function()
            loadstring(game:HttpGet(BASE .. name .. "?t=" .. os.time()))()
        end)
        if not ok then
            warn("[MultiControl] " .. name .. " 로드 실패: " .. tostring(err))
        end
    end)
end

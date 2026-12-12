local BASE = "https://raw.githubusercontent.com/rkddpfls0921-bot/multipc/main/"

local files = {
    "airwalk.lua",          -- 플라잉(F)  / 비행 중 Space 위, 왼쪽 Ctrl 아래
    "batcombo.lua",    -- 스피드업(R) + 점프높이(T)
    "bright.lua",       -- 필터제거(L)
    "bringhitbox.lua",       -- 노클립(N)
    "fling.lua",      -- 공중걷기(X) / C 누르고 있으면 하강
    "fly.lua",         -- 아이템드롭(Z)
    "follow.lua", -- 모션검색(M)
    "motion.lua",
    "motionsearch.lua",
    "noclip.lua",
    "speedjump.lua",
    "autochat.lua",     -- 자동채팅(J)
    "antiafk.lua",      -- 잠수방지(H)
    "respawn.lua",      -- 리스폰고정(P)
    "tryon.lua",        -- 입어보기(K)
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

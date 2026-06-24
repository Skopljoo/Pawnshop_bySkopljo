-- Funkcija za provjeru posla (Izvršava se dinamički na zahtjev)
function IsPlayerJobAllowed(source, allowedJobs)
    if not allowedJobs or #allowedJobs == 0 then return true end
    
    local playerJob = nil
    
    if IsDuplicityVersion() then -- Server strana
        if GetResourceState('qbx_core') == 'started' then
            local player = exports.qbx_core:GetPlayer(source)
            if player then playerJob = player.PlayerData.job.name end
        elseif GetResourceState('qb-core') == 'started' then
            local QB = exports['qb-core']:GetCoreObject()
            local player = QB.Functions.GetPlayer(source)
            if player then playerJob = player.PlayerData.job.name end
        end
    else -- Klijent strana
        if GetResourceState('qbx_core') == 'started' then
            playerJob = exports.qbx_core:GetPlayerData().job.name
        elseif GetResourceState('qb-core') == 'started' then
            local QB = exports['qb-core']:GetCoreObject()
            playerJob = QB.Functions.GetPlayerData().job.name
        end
    end

    if not playerJob then return false end

    for _, job in ipairs(allowedJobs) do
        if playerJob == job then return true end
    end
    return false
end
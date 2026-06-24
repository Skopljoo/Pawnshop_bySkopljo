-- Log na startupu da znamo da je sve u redu
CreateThread(function()
    local currentVersion = GetResourceMetadata(GetCurrentResourceName(), 'version', 0) or "1.0.0"
    print(string.format("^3[pawnshop] Skopljak Development | Verzija %s uspjesno pokrenuta bez callbacka.^7", currentVersion))
end)

-- Native Event za hvatanje inventara i slanje klijentu
RegisterNetEvent('pawnshop:server:requestInventory', function()
    local src = source
    local sellablePayload = {}

    if not Config or not Config.SellableItems then 
        TriggerClientEvent('pawnshop:client:openMenu', src, sellablePayload)
        return 
    end

    local activeInventory = nil
    if GetResourceState('ox_inventory') == 'started' or GetResourceState('qbx_inventory') == 'started' then
        activeInventory = 'ox'
    elseif GetResourceState('qb-inventory') == 'started' then
        activeInventory = 'qb'
    end

    for itemName, data in pairs(Config.SellableItems) do
        if not Config.Blacklist or not Config.Blacklist[itemName] then
            local count = 0

            if activeInventory == 'ox' then
                count = exports.ox_inventory:Search(src, 'count', itemName) or 0
            elseif activeInventory == 'qb' then
                if GetResourceState('qb-core') == 'started' then
                    local QB = exports['qb-core']:GetCoreObject()
                    local Player = QB.Functions.GetPlayer(src)
                    if Player then
                        local item = Player.Functions.GetItemByName(itemName)
                        count = item and item.amount or 0
                    end
                elseif GetResourceState('qbx_core') == 'started' then
                    local Player = exports.qbx_core:GetPlayer(src)
                    if Player then
                        local item = Player.Functions.GetItemByName(itemName)
                        count = item and item.amount or 0
                    end
                end
            end

            if count > 0 then
                table.insert(sellablePayload, {
                    name = itemName,
                    label = data.label,
                    count = count,
                    price = data.price
                })
            end
        end
    end

    -- Vraćamo podatke klijentu preko nativnog eventa
    TriggerClientEvent('pawnshop:client:openMenu', src, sellablePayload)
end)

-- Procesuiranje prodaje artikala
RegisterNetEvent('pawnshop:server:processSale', function(itemName, amount)
    local src = source
    amount = math.floor(tonumber(amount) or 0)

    if amount <= 0 then
        if Config.EnableLogs then SendDiscordLog(src, "EXPLOIT WARNING", "Pokusaj prodaje negativne kolicine.", 16711680) end
        DropPlayer(src, Config.Locale.exploit_kick or "Exploit detected.")
        return
    end

    local itemConfig = Config.SellableItems[itemName]
    if not itemConfig or (Config.Blacklist and Config.Blacklist[itemName]) then return end

    local QB = nil
    local Player = nil
    local activeInventory = nil

    if GetResourceState('qbx_core') == 'started' then
        Player = exports.qbx_core:GetPlayer(src)
    elseif GetResourceState('qb-core') == 'started' then
        QB = exports['qb-core']:GetCoreObject()
        Player = QB.Functions.GetPlayer(src)
    end

    if GetResourceState('ox_inventory') == 'started' or GetResourceState('qbx_inventory') == 'started' then
        activeInventory = 'ox'
    elseif GetResourceState('qb-inventory') == 'started' then
        activeInventory = 'qb'
    end

    if not Player then return end

    local currentCount = 0
    if activeInventory == 'ox' then
        currentCount = exports.ox_inventory:Search(src, 'count', itemName) or 0
    elseif activeInventory == 'qb' then
        local item = Player.Functions.GetItemByName(itemName)
        currentCount = item and item.amount or 0
    end

    if currentCount < amount then
        TriggerClientEvent('ox_lib:notify', src, { title = Config.Locale.pawn_shop_label, description = Config.Locale.insufficient_items, type = 'error' })
        return
    end

    local localizedTotalPayout = amount * itemConfig.price
    local removedSuccess = false

    if activeInventory == 'ox' then
        removedSuccess = exports.ox_inventory:RemoveItem(src, itemName, amount)
    elseif activeInventory == 'qb' then
        removedSuccess = Player.Functions.RemoveItem(itemName, amount)
        if QB then
            TriggerClientEvent('inventory:client:ItemBox', src, QB.Shared.Items[itemName], "remove", amount)
        end
    end

    if removedSuccess then
        Player.Functions.AddMoney(Config.Currency, localizedTotalPayout, "pawnshop-sold-items")

        TriggerClientEvent('ox_lib:notify', src, {
            title = Config.Locale.pawn_shop_label,
            description = string.format(Config.Locale.sold_items, amount, itemConfig.label, localizedTotalPayout),
            type = 'success'
        })

        if Config.EnableLogs then
            local citizenId = Player.PlayerData.citizenid or "UNKNOWN"
            local logMsg = string.format("**Igrac:** %s\n**CitizenID:** %s\n**Item:** %s\n**Kolicina:** %sx\n**Zarada:** $%s", GetPlayerName(src), citizenId, itemConfig.label, amount, localizedTotalPayout)
            SendDiscordLog(src, "Pawn Shop Prodaja", logMsg, 3447003)
        end
    end
end)

-- Discord Webhook Logger
function SendDiscordLog(source, title, message, color)
    if not Config.Webhook or Config.Webhook == "" or Config.Webhook == "YOUR_DISCORD_WEBHOOK_HERE" then return end

    local embed = {
        {
            ["title"] = title,
            ["description"] = message,
            ["color"] = color,
            ["footer"] = { ["text"] = "Pawn Shop Logovi | " .. os.date("%Y-%m-%d %H:%M:%S") },
        }
    }
    PerformHttpRequest(Config.Webhook, function(statusCode, text, headers) end, 'POST', json.encode({username = "Pawn Shop Monitor", embeds = embed}), { ['Content-Type'] = 'application/json' })
end
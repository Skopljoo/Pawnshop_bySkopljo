local spawnedPeds = {}
local blips = {}

-- Čišćenje entiteta prilikom restarta skripte
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for _, ped in ipairs(spawnedPeds) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    for _, blip in ipairs(blips) do
        RemoveBlip(blip)
    end
end)

-- Stvaranje Blipova i Pedova
CreateThread(function()
    for _, location in ipairs(Config.PawnShopLocations) do
        if location.blip and location.blip.enabled then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, location.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, location.blip.scale)
            SetBlipColour(blip, location.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(location.label)
            EndTextCommandSetBlipName(blip)
            table.insert(blips, blip)
        end

        if location.pedModel then
            local modelHash = GetHashKey(location.pedModel)
            lib.requestModel(modelHash)
            local ped = CreatePed(0, modelHash, location.coords.x, location.coords.y, location.coords.z - 1.0, location.coords.w, false, false)
            SetEntityAsMissionEntity(ped, true, true)
            SetPedFleeAttributes(ped, 0, false)
            SetBlockingOfNonTemporaryEvents(ped, true)
            SetEntityInvincible(ped, true)
            FreezeEntityPosition(ped, true)
            table.insert(spawnedPeds, ped)

            if Config.UseTarget then
                if Config.TargetType == "ox" then
                    exports.ox_target:addLocalEntity(ped, {
                        {
                            name = 'pawnshop_ped_'.._,
                            icon = 'fa-solid fa-shop',
                            label = Config.Locale.talk_to_pawn,
                            onSelect = function()
                                OpenPawnMainMenu(location.jobs)
                            end,
                            distance = 2.5
                        }
                    })
                elseif Config.TargetType == "qb" then
                    exports['qb-target']:AddTargetEntity(ped, {
                        options = {
                            {
                                type = "client",
                                icon = "fas fa-shopping-bag",
                                label = Config.Locale.talk_to_pawn,
                                action = function()
                                    OpenPawnMainMenu(location.jobs)
                                end,
                            },
                        },
                        distance = 2.5,
                    })
                end
            end
        end
    end
end)

-- Fallback za Marker/TextUI interakciju (Ako je UseTarget ugašen)
if not Config.UseTarget then
    CreateThread(function()
        while true do
            local sleep = 1000
            local playerCoords = GetEntityCoords(cache.ped or PlayerPedId())

            for _, location in ipairs(Config.PawnShopLocations) do
                local distance = #(playerCoords - vec3(location.coords.x, location.coords.y, location.coords.z))
                
                if distance < 10.0 then
                    sleep = 0
                    if Config.UseMarkers then
                        DrawMarker(27, location.coords.x, location.coords.y, location.coords.z - 0.99, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 215, 0, 100, false, false, 2, false, nil, nil, false)
                    end
                    
                    if distance <= Config.InteractionDistance then
                        lib.showTextUI('[E] - ' .. Config.Locale.talk_to_pawn, { position = "right-center" })
                        if IsControlJustPressed(0, 38) then
                            OpenPawnMainMenu(location.jobs)
                        end
                    else
                        lib.hideTextUI()
                    end
                end
            end
            Wait(sleep)
        end
    end)
end

-- Slanje zahtjeva serveru za provjeru stvari
function OpenPawnMainMenu(allowedJobs)
    if not IsPlayerJobAllowed(nil, allowedJobs) then
        lib.notify({ title = Config.Locale.pawn_shop_label, description = Config.Locale.wrong_job, type = 'error' })
        return
    end

    -- Umjesto callback-a, koristimo brzi i sigurni FiveM nativni event
    TriggerServerEvent('pawnshop:server:requestInventory')
end

-- Event koji prima podatke sa servera i prikazuje meni igraču
RegisterNetEvent('pawnshop:client:openMenu', function(ownedItems)
    if not ownedItems or #ownedItems == 0 then
        lib.notify({ title = Config.Locale.pawn_shop_label, description = Config.Locale.insufficient_items, type = 'inform' })
        return
    end

    local menuOptions = {}
    for _, item in ipairs(ownedItems) do
        table.insert(menuOptions, {
            title = item.label,
            description = string.format(Config.Locale.owned_count.."\n"..Config.Locale.price_per, item.count, item.price),
            metadata = {
                { label = 'Totalna vrijednost', value = '$'..(item.count * item.price) }
            },
            onSelect = function()
                OpenSaleSubMenu(item)
            end
        })
    end

    lib.registerContext({
        id = 'pawn_main_menu',
        title = Config.Locale.pawn_menu_title,
        options = menuOptions
    })
    lib.showContext('pawn_main_menu')
end)

-- Podmeni za opcije prodaje
function OpenSaleSubMenu(item)
    lib.registerContext({
        id = 'pawn_sale_submenu',
        title = string.format(Config.Locale.sell_options_title, item.label),
        menu = 'pawn_main_menu',
        options = {
            {
                title = Config.Locale.sell_1,
                description = string.format(Config.Locale.total_val, item.price),
                onSelect = function()
                    TriggerServerEvent('pawnshop:server:processSale', item.name, 1)
                end
            },
            {
                title = Config.Locale.sell_x,
                description = "Izaberi tačnu količinu artikala za prodaju.",
                onSelect = function()
                    local input = lib.inputDialog(Config.Locale.input_amount_title, {
                        { type = 'number', label = Config.Locale.input_amount_label, min = 1, max = item.count, default = 1 }
                    })
                    if not input or not input[1] then return end
                    TriggerServerEvent('pawnshop:server:processSale', item.name, math.floor(input[1]))
                end
            },
            {
                title = Config.Locale.sell_all,
                description = string.format(Config.Locale.total_val, item.count * item.price),
                onSelect = function()
                    TriggerServerEvent('pawnshop:server:processSale', item.name, item.count)
                end
            }
        }
    })
    lib.showContext('pawn_sale_submenu')
end
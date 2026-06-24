Config = {}

Config.Debug = false 
Config.VersionCheck = true 

-- Localization
Config.Locale = {
    pawn_shop_label = "Pawn Shop",
    talk_to_pawn = "Talk to Pawnbroker",
    pawn_menu_title = "Pawn Shop Menu",
    owned_count = "Owned: %s",
    price_per = "Price per unit: $%s",
    total_val = "Total value: $%s",
    sell_options_title = "Sale Options: %s",
    sell_1 = "Sell 1 unit",
    sell_all = "Sell all units",
    sell_x = "Sell custom amount",
    input_amount_title = "Enter Amount",
    input_amount_label = "Quantity to sell",
    invalid_amount = "Invalid amount specified.",
    insufficient_items = "You do not have enough items to complete this sale.",
    sold_items = "You sold %sx %s for $%s.",
    wrong_job = "You are not authorized to use the pawn shop.",
    exploit_kick = "Exploit detected: Negative or invalid quantity processing."
}

Config.Currency = "cash"
Config.UseTarget = true      
Config.TargetType = "ox"     -- "ox" ili "qb"

Config.InteractionDistance = 2.0
Config.UseMarkers = true
Config.Use3DText = true

Config.EnableLogs = true
Config.Webhook = "YOUR_DISCORD_WEBHOOK_HERE" 

Config.PawnShopLocations = {
    {
        coords = vector4(-53.6, -1214.65, 28.71, 119.29), 
        label = "Downtown Pawn & Gold",
        pedModel = "G_M_Y_Korean_01", 
        blip = {
            enabled = false,
            sprite = 431,
            color = 5,
            scale = 0.8
        },
        jobs = {} 
    }
}

Config.SellableItems = {
    ["goldchain"] = {
        label = "Gold Chain",
        price = 250
    },
    ["rolex"] = {
        label = "Rolex Watch",
        price = 750
    },
    ["lighter"] = {
        label = "Lighter",
        price = 2
    },
    ["lockpick"] = {
        label = "Lockpick",
        price = 50
    },
    ["phone"] = {
        label = "Phone",
        price = 250
    },
    ["diamond_ring"] = {
        label = "Diamond Ring",
        price = 500
    },
    ["goldbar"] = { -- ISPRAVLJENO: Malo 'g' da se savršeno poklapa sa ox_inventory stavkom
        label = "Gold Bar",
        price = 2000
    },
    ["screwdriverset"] = {
        label = "Screwdriver Set",
        price = 200
    },
    ["trojan_usb"] = {
        label = "Trojan USB",
        price = 250
    },
    ["cryptostick"] = {
        label = "Crypto Stick",
        price = 200
    }
}

Config.Blacklist = {
    ["weapon_pistol"] = true
}
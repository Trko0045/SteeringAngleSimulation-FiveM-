fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'SteeringAngleSimulation'
author 'cmdrGreen & Nameless for EESFivePD'
description 'StickyWheels - realistic steering angle hold and self-centering'
version '2.0.0'

client_scripts {
    'config.lua',
    'client.lua',
}

-- Stays readable after Cfx escrow so buyers can configure the script
escrow_ignore {
    'config.lua',
}

dependency '/assetpacks'
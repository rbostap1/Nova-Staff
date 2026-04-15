fx_version 'cerulean'
game 'gta5'

author 'Nova-Staff'
description 'Online staff HUD and incident reporting for FiveM'
version '1.0.0'

ui_page 'web/index.html'

shared_script 'config.lua'

dependency 'Badger_Discord_API'

client_script 'client/main.lua'
server_script 'server/main.lua'

files {
    'web/index.html',
    'web/styles.css',
    'web/app.js'
}
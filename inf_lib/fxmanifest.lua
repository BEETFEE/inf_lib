fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'inf_lib'
description 'Custom shared library (grey and yellow NUI)'
version '0.2.1'

shared_script 'init.lua'
server_script 'server/main.lua'
client_script 'client/main.lua'

ui_page 'html/index.html'

files {
    'init.lua',
    'imports/*.lua',
    'html/index.html',
    'html/theme.css',
    'html/style.css',
    'html/script.js',
}

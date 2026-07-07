fx_version 'cerulean'
game 'gta5'
version '1.0.0'
author 'Gustavera Mods discord.gg/vR9XebukrG'
description 'Mechanic Pit Stop Auto Center'

lua54 'yes'
this_is_a_map "yes"

ui_page 'html/index.html'

data_file 'TIMECYCLEMOD_FILE' 'gustavera_timecycle_pitstop.xml'
data_file 'AUDIO_GAMEDATA' 'audio/848A7531_game.dat'
data_file 'DLC_ITYP_REQUEST' 'ex_int_office_03b_dlc.ytyp'
data_file 'DLC_ITYP_REQUEST' 'm25_2_prop_m25_2_trophies.ytyp'
data_file 'DLC_ITYP_REQUEST' 'int_corporate.ytyp'
data_file 'DLC_ITYP_REQUEST' 'int_club.ytyp'
data_file 'DLC_ITYP_REQUEST' 'bkr_biker_dlc_int_ware05.ytyp'
data_file 'DLC_ITYP_REQUEST' 'hei_dlc_heist_police.ytyp'
data_file 'DLC_ITYP_REQUEST' 'mp_residential.ytyp'
data_file 'DLC_ITYP_REQUEST' 'bkr_biker_dlc_int_01.ytyp'
data_file 'DLC_ITYP_REQUEST' 'm23_1_dlc_int_03_m23_1.ytyp'
data_file 'DLC_ITYP_REQUEST' 'tr_dlc_int_01_tr.ytyp'
data_file 'DLC_ITYP_REQUEST' 'm24_2_int_01.ytyp'
data_file 'DLC_ITYP_REQUEST' 'reh_dlc_int_04_sum2.ytyp'
data_file 'DLC_ITYP_REQUEST' 'v_int_metro_subway6.ytyp'
data_file 'DLC_ITYP_REQUEST' 'm25_2_prop_m25_2_interiors.ytyp'
data_file 'DLC_ITYP_REQUEST' 'm25_2_int_02.ytyp'
data_file 'DLC_ITYP_REQUEST' 'imp_impexp_intwaremed.ytyp'
data_file 'DLC_ITYP_REQUEST' 'int_services.ytyp'
data_file 'DLC_ITYP_REQUEST' 'hei_dlc_garage_high_new.ytyp'
data_file 'DLC_ITYP_REQUEST' 'ch_dlc_int_09_ch.ytyp'

files {
    'stream/*',
    'audio/848A7531_game.dat151.rel',
    'gustavera_timecycle_pitstop.xml',
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'data/config.lua',
    'data/client.lua',
    'data/client_elevador.lua',
    'data/server.lua'
}

escrow_ignore {
    'html/index.html',
    'html/script.js',
    'html/style.css',
    'data/client_elevador.lua',
    'data/config.lua',
    'data/server.lua',
    'stream/gustavera_pitstop_ext_txt.ytd',
    'stream/gustavera_pitstop_int_txt.ytd',
    'stream/gustavera_pitstop_props_txt.ytd',
}

shared_script 'data/config.lua'
client_script 'data/client.lua'
client_script 'data/client_elevador.lua'
server_script 'data/server.lua'
dependency '/assetpacks'
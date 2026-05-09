fx_version "cerulean"
game "gta5"
lua54 "yes"

this_is_a_map "yes"

files {
	"stream/**/*",
	"audio/*.dat151.rel",
	"interiorproxies.meta",
	"gabz_timecycle_mods_1.xml"
}

client_script "preload.lua"

data_file "DLC_ITYP_REQUEST" "stream/**/*.ytyp"
data_file "INTERIOR_PROXY_ORDER_FILE" "interiorproxies.meta"
data_file "AUDIO_GAMEDATA" "audio/5d_bahamamamas_col_game.dat"

data_file 'TIMECYCLEMOD_FILE' 'gabz_timecycle_mods_1.xml'
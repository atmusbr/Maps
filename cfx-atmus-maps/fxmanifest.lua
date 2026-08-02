fx_version "cerulean"
game "gta5"
lua54 "yes"

this_is_a_map "yes"

files {
	"stream/**/*",
	"audio/*.dat151.rel",
	"interiorproxies.meta",
	"timecycle.xml",
}

client_script "main.lua"

data_file "DLC_ITYP_REQUEST" "stream/**/*.ytyp"
data_file "INTERIOR_PROXY_ORDER_FILE" "interiorproxies.meta"
data_file 'TIMECYCLEMOD_FILE' 'timecycle.xml'
data_file "AUDIO_GAMEDATA" "audio/5d_bahamamamas_col_game.dat"

fx_version "cerulean"
game "gta5"
lua54 "yes"

this_is_a_map "yes"

files {
	"audio/*.dat151.rel",
	"metas/**/*",
	"stream/**/*",
	"atmus_timecycle.xml",
}

client_script "client.lua"

data_file "DLC_ITYP_REQUEST" "stream/**/*.ytyp"
data_file "GTXD_PARENTING_DATA" "metas/gtxd.meta"
data_file "INTERIOR_PROXY_ORDER_FILE" "metas/interiorproxies.meta"
data_file "TIMECYCLEMOD_FILE" "atmus_timecycle.xml"
data_file "AUDIO_GAMEDATA" "audio/5d_bahamamamas_col_game.dat"

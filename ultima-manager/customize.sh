SKIPUNZIP=0
. "$MODPATH/common.sh"
defaults
if [ -e "$P/gpu_oc" ] || [ -e "$P/ps_mode" ]; then
	ui_print "- Ultima kernel found: $(uname -r)"
else
	ui_print "! This kernel has no Ultima switches (/sys/module/ultima)"
	ui_print "! The module installs, but the switches stay unavailable"
fi
ui_print "- Settings: $CONF (kept across module updates)"
ui_print "- Change them in the module's WebUI"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/bin/pstool" 0 0 0755
set_perm "$MODPATH/bin/freezelog" 0 0 0755
set_perm "$MODPATH/bin/bootguard" 0 0 0755

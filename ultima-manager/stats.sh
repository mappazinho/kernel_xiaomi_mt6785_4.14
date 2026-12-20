#!/system/bin/sh
# One stats sample for the WebUI, "key value" lines; optional arg: cpu|gpu|bat|etc
D=/data/adb/poxa
CAT=${1:-all}
if [ "$CAT" = all ] || [ "$CAT" = cpu ]; then
	head -n 1 /proc/stat
	for p in /sys/devices/system/cpu/cpufreq/policy*; do
		echo "pol ${p##*policy} $(cat $p/scaling_cur_freq) $(cat $p/cpuinfo_max_freq) $(cat $p/related_cpus)"
	done
	[ -s $D/cpuzone ] || for z in /sys/class/thermal/thermal_zone*; do
		[ "$(cat $z/type 2>/dev/null)" = mtktscpu ] && { mkdir -p $D; echo $z/temp > $D/cpuzone; break; }
	done
	[ -s $D/cpuzone ] && echo "cputemp $(cat $(cat $D/cpuzone))"
fi
if [ "$CAT" = all ] || [ "$CAT" = gpu ]; then
	grep -E "g_cur_opp_freq|gpu_loading" /proc/gpufreq/gpufreq_var_dump 2>/dev/null
	[ -e /sys/module/ultima/parameters/gpu_oc ] && echo "gpuoc $(cat /sys/module/ultima/parameters/gpu_oc)"
	[ -e /sys/module/ultima/parameters/gpu_save ] && echo "gpusave $(cat /sys/module/ultima/parameters/gpu_save)"
	t=$(stat -c %Y $D/oc_trial 2>/dev/null) && [ $(($(date +%s) - t)) -ge 120 ] && rm -f $D/oc_trial
fi
if [ "$CAT" = all ] || [ "$CAT" = bat ]; then
	B=/sys/class/power_supply/battery
	for f in capacity status temp current_now voltage_now charge_full charge_full_design cycle_count health; do
		[ -r $B/$f ] && echo "bat_$f $(cat $B/$f)"
	done
fi
if [ "$CAT" = all ] || [ "$CAT" = etc ]; then
	echo "uptime $(cut -d' ' -f1 /proc/uptime)"
	awk '/^(MemTotal|MemAvailable|SwapTotal|SwapFree):/{sub(":","",$1); print tolower($1), $2}' /proc/meminfo 2>/dev/null
	[ -r /sys/block/zram0/mm_stat ] && echo "zram $(cat /sys/block/zram0/mm_stat)"
fi

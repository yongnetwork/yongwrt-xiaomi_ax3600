. /lib/functions/system.sh

preinit_set_mac_address() {
	local wan_mac lan_mac port

	case $(board_name) in
	linksys,homewrk)
		# U-Boot drops the device tree cells of the devinfo partition and
		# knows no address for lan1 and lan2, which then take the WAN's
		wan_mac=$(mtd_get_mac_ascii devinfo mac_address)
		[ -n "$wan_mac" ] || return 0
		lan_mac=$(macaddr_add "$wan_mac" 1)
		ip link set dev wan address "$wan_mac"
		for port in lan1 lan2 lan3; do
			ip link set dev "$port" address "$lan_mac"
		done
		;;
	esac
}

boot_hook_add preinit_main preinit_set_mac_address

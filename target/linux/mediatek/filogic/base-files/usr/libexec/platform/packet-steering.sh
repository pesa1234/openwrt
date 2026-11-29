#!/bin/sh

# /etc/init.d/packet_steering runs this in place of
# /usr/libexec/network/packet-steering.uc, at boot and on every network,
# firewall or interface event, with network.globals.packet_steering in $1.
#
# With that off, the generic script turns RPS off on the devices it knows,
# which undid advanced_setup's own steering (Advanced > Packet Steering) at
# the first interface event after boot. While that is on, set it again
# instead; otherwise do what the generic script does.

if [ "$1" = 0 ]; then
	mode="$(uci -q get advanced.@advanced_packet_steering[0].advanced_packet_steering_enable)"
	if [ "${mode:-0}" != 0 ]; then
		# advanced_setup's deferred setup sets it the first time
		[ -f /tmp/smp_affinity_started ] && /etc/init.d/advanced_setup rps_apply
		exit 0
	fi
fi

flows="$(uci -q get network.@globals[0].steering_flows)"
[ "${flows:-0}" -gt 0 ] && opts="-l $flows"
exec /usr/libexec/network/packet-steering.uc $opts "$1"

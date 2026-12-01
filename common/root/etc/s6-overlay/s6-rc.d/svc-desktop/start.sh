#!/usr/bin/env bash

set -e

# wait for X to be running
while true; do
	if xset q &>/dev/null; then
		break
	fi
	sleep .5
done

if [ "${REMOTE_PROTOCOL}" != "dcv" ]; then
	echo "Waiting for Selkies process to start..."
	while true; do
		if pgrep -f selkies >/dev/null; then
			echo "Selkies process detected."
			break
		fi
		sleep 0.25
	done
fi

# set sane resolution before starting apps. Xvfb (Selkies) only: its single
# output is named "screen". In DCV mode the Xorg dummy config already starts at
# 1024x768 and DCV owns the RandR layout from then on.
if [ "${REMOTE_PROTOCOL}" != "dcv" ]; then
	s6-setuidgid ${USER} xrandr --newmode "1024x768" 63.50 1024 1072 1176 1328 768 771 775 798 -hsync +vsync
	s6-setuidgid ${USER} xrandr --addmode screen "1024x768"
	s6-setuidgid ${USER} xrandr --output screen --mode "1024x768" --dpi 96
fi

# set xresources
if [ -f "${HOME}/.Xresources" ]; then
	xrdb "${HOME}/.Xresources"
else
	echo "Xcursor.theme: breeze" >"${HOME}/.Xresources"
	xrdb "${HOME}/.Xresources"
fi
chown ${USER}:${USER} "${HOME}/.Xresources"

# run
cd $HOME
exec s6-setuidgid ${USER} \
	/bin/bash /opt/helios/startwm.sh

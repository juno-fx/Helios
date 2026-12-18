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

# set sane resolution before starting apps. Xvfb only: its single output is
# named "screen". Under Xdcv (DCV mode) DCV sizes the outputs to the client.
# Checks the running server rather than REMOTE_PROTOCOL so a DCV image that
# fell back to Xvfb still gets a sane size.
if ! pgrep -x Xdcv >/dev/null; then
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
chown "${USER}:${GID:-${UID}}" "${HOME}/.Xresources"

# run
cd $HOME
exec s6-setuidgid ${USER} \
	/bin/bash /opt/helios/startwm.sh

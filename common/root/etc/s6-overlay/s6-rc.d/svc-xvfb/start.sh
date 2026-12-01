#!/usr/bin/env bash

set -e

# handle a restart if needed (either X server may own ${DISPLAY})
for XSERVER in Xvfb Xdcv; do
	XSERVER_PIDS=$(pgrep -x "$XSERVER" || true)
	if [ -n "$XSERVER_PIDS" ]; then
		echo "$XSERVER is running with PID(s): $XSERVER_PIDS"
		echo "Stopping $XSERVER..."
		kill $XSERVER_PIDS

		# Optional: Wait a bit and ensure they are killed
		sleep 1
		if pgrep -x "$XSERVER" >/dev/null; then
			echo "$XSERVER still running. Forcing termination..."
			pkill -9 -x "$XSERVER"
		else
			echo "$XSERVER stopped successfully."
		fi
	fi
done

# DCV mode: Xdcv instead of Xvfb.
#
# DCV console sessions attach to an existing X server and add client monitors
# by enabling RandR outputs on it. Xvfb has a single fixed output, so DCV
# multi-monitor layouts have nowhere to go. Xdcv is DCV's own X server (shipped
# with DCV on every distro DCV is installed on) and exposes multiple outputs.
#
# Four outputs are pre-created (DCV's limit is 4 heads) with only the first
# enabled; DCV enables and resizes the rest as clients add monitors. The sizes
# here are only starting values.
if [ "${REMOTE_PROTOCOL}" = "dcv" ] && [ -x /usr/bin/Xdcv ]; then
	echo "Starting Xdcv..."

	exec s6-setuidgid "${USER}" \
		/usr/bin/Xdcv \
		"${DISPLAY}" \
		-output 2560x1440+0+0 \
		-output 1920x1080+2560+0 \
		-output 1920x1080+4480+0 \
		-output 1920x1080+6400+0 \
		-enabledoutputs 1 \
		-dpi "${DISPLAY_DPI}" \
		+extension "COMPOSITE" \
		+extension "DAMAGE" \
		+extension "GLX" \
		+extension "RANDR" \
		+extension "RENDER" \
		+extension "MIT-SHM" \
		+extension "XFIXES" \
		+extension "XTEST" \
		+iglx \
		-nolisten "tcp" \
		-ac \
		-noreset \
		-shmem >/var/log/helios/xdcv.log 2>&1
fi

# Enable DRI3 support if detected
VFBCOMMAND=""
if ! which nvidia-smi && [ -e "/dev/dri/renderD128" ]; then
	VFBCOMMAND="-vfbdevice /dev/dri/renderD128"
fi
if [ ! -z ${DRINODE+x} ]; then
	VFBCOMMAND="-vfbdevice ${DRINODE}"
fi
DEFAULT_RES="15360x8640"
if [ ! -z ${MAX_RES+x} ]; then
	DEFAULT_RES="${MAX_RES}"
fi

echo "Starting Xvfb..."

# Run Xvfb server with required extensions
exec s6-setuidgid "${USER}" \
	/usr/bin/Xvfb \
	"${DISPLAY}" \
	-screen 0 "${DEFAULT_RES}x${DISPLAY_CDEPTH}" \
	-dpi "${DISPLAY_DPI}" \
	+extension "COMPOSITE" \
	+extension "DAMAGE" \
	+extension "GLX" \
	+extension "RANDR" \
	+extension "RENDER" \
	+extension "MIT-SHM" \
	+extension "XFIXES" \
	+extension "XTEST" \
	+iglx \
	+render \
	-nolisten "tcp" \
	-ac \
	-noreset \
	-shmem \
	${VFBCOMMAND} >/var/log/helios/xvfb.log

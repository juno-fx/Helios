# Run DaVinci Resolve

In this example, we run DaVinci Resolve in a Helios workstation by keeping Resolve itself **outside** the image:
it is installed once on a shared software mount, and the image adds only the libraries Resolve needs at run time
and a menu entry. Tested on a `jammy` image (Helios `v1.2.1-jammy`) with an NVIDIA Tesla T4, running
DaVinci Resolve 20.3.2.

---

## Why not run the installer in the image

Blackmagic's Linux installer is a self-extracting `.run` file that expects FUSE, root access, `/opt/resolve` and
desktop/udev setup. A container build (and an unprivileged workstation container) does not provide those, which
is the usual reason Resolve "will not even start" in a container. Run the installer once on a normal Linux
machine or VM instead, and put the installed tree on a mount that your workstations share (NFS, for example),
mounted into the workstation at a fixed path such as `/sw`:

```
/sw/resolve/20.3.2/bin/resolve
```

Keeping the application on the shared mount also keeps the image small, and lets you add Resolve versions without
rebuilding the image.

## Add the runtime libraries

Resolve loads these libraries at run time (`ldd` on the main binary alone does not show all of them). On `jammy`:

```dockerfile
FROM junoinnovations/helios:v1.2.1-jammy
RUN apt-get update \
 && apt-get install -y --no-install-recommends libapr1 libaprutil1 libfuse2 libxcb-cursor0 \
 && rm -rf /var/lib/apt/lists/*
```

`libxcb-cursor0` is also needed by any Qt 6.5+ application; without it the Qt `xcb` platform plugin does not load.

## Add a menu entry

Add `/usr/share/applications/com.blackmagicdesign.resolve.desktop` to the image (for example in `jammy/root/` or `common/root/`, see [Root Filesystem](rootfs.md), or with a `COPY` in your own Dockerfile):

```ini
[Desktop Entry]
Version=1.0
Type=Application
Name=DaVinci Resolve
Path=/sw/resolve/20.3.2
Exec=/sw/resolve/20.3.2/bin/resolve %u
MimeType=application/x-resolveproj;
Icon=/sw/resolve/20.3.2/graphics/DV_Resolve.png
Categories=AudioVideo;
Terminal=false
StartupNotify=true
```

and run `update-desktop-database /usr/share/applications` in the image build.

## GPU and home

- Give the workstation a GPU. Helios sets `NVIDIA_DRIVER_CAPABILITIES=all`; Resolve needs its `compute` (CUDA)
  and `video` parts, so do not narrow it.
- Resolve keeps its settings and project database under `~/.local/share/DaVinciResolve`, so the user's home must
  be writable (and persistent, if projects should survive a restart; see [Persistence](deploy-session.md)).

## Not covered here

Resolve Studio licensing and heavy GPU work (playback and render of large projects) were not part of this test.

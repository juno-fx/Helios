# Custom Logo

The Helios "Start Menu" button uses the `helios-start` icon, shipped as a standard Linux icon theme entry in
`common/root/usr/share/icons/hicolor/`:

| Path | Used for |
|---|---|
| `32x32/apps/helios-start.png` | The start-menu button (Whisker Menu and Applications Menu) |
| `16x16` … `256x256/apps/helios-start.png` | Any other place that asks for the `helios-start` icon by name |
| `scalable/apps/helios-start.svg` | Full-colour vector version |
| `symbolic/apps/helios-start-symbolic.svg` | One-colour version that the desktop theme recolours |

---

# Update Default Logo

Replace the `helios-start` files in `common/root/usr/share/icons/hicolor/` with your own, keeping the same names
and pixel sizes. The 32×32 PNG is the one on the panel, so draw it to the pixel grid. To use a different file,
change `button-icon` in:

- `common/root/etc/xdg/xfce4/panel/whiskermenu-1.rc`
- `common/root/etc/xdg/xfce4/panel/default.xml`

# Build the Image

To build the image with your custom logo included, you can run the following command:

```shell
make noble
```

This command will build the Ubuntu Noble image with your custom logo. You can replace `noble` with any other distro supported by Helios to build those images with your custom logo as well.

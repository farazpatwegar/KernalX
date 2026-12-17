"""GTK styling and small widgets shared by the KernelX apps."""
import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
from gi.repository import Gdk, Gtk, Pango  # noqa: E402

CSS = b"""
.kx-window { background-color: #0f1115; color: #e6e9ef; }
.kx-sidebar { background-color: #14171d; border-right: 1px solid #222831; padding: 14px 10px; }
.kx-sidebar list, .kx-sidebar row { background: transparent; }
.kx-sidebar row { border-radius: 8px; padding: 9px 12px; margin: 1px 0; color: #8b94a7; }
.kx-sidebar row:hover { background-color: #1d222b; color: #e6e9ef; }
.kx-sidebar row:selected { background-color: rgba(198, 242, 78, 0.12); color: #c6f24e; }
.kx-brand { font-family: "JetBrains Mono", monospace; font-weight: bold; font-size: 15px; padding: 2px 12px 16px 12px; }
.kx-h1 { font-size: 24px; font-weight: bold; }
.kx-h2 { font-size: 13px; font-weight: bold; color: #8b94a7; }
.kx-muted { color: #8b94a7; }
.kx-mono { font-family: "JetBrains Mono", monospace; }
.kx-card { background-color: #171b22; border: 1px solid #262d38; border-radius: 12px; padding: 14px 16px; }
.kx-value { font-size: 20px; font-weight: bold; }
.kx-ok { color: #c6f24e; font-size: 12px; font-weight: bold; }
.kx-list, .kx-list row { background: transparent; }
.kx-list row { border-radius: 10px; }
.kx-wall { padding: 4px; border-radius: 12px; }
.kx-wall.current { border: 2px solid #c6f24e; }
.kx-window flowboxchild { padding: 0; background: transparent; }
.kx-window progressbar > trough, .kx-window progressbar > trough > progress { min-height: 5px; border-radius: 4px; }
.kx-palette { background-color: #14171d; border: 1px solid #3a4352; }
.kx-palette entry { font-size: 17px; min-height: 48px; border: none; border-bottom: 1px solid #262d38; border-radius: 0; background: transparent; box-shadow: none; }
.kx-palette list { background: transparent; }
.kx-palette row { border-radius: 8px; margin: 1px 8px; padding: 6px 10px; }
.kx-palette row:selected { background-color: #252c37; color: #e6e9ef; border-left: 3px solid #c6f24e; }
.kx-hint { font-size: 11px; color: #5c6576; padding: 8px 16px; border-top: 1px solid #222831; }
"""


def install_css():
    provider = Gtk.CssProvider()
    provider.load_from_data(CSS)
    Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), provider,
                                             Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)


def styled(widget, *classes):
    for name in classes:
        widget.get_style_context().add_class(name)
    return widget


def label(text="", *classes, wrap=False, ellipsize=False, **kwargs):
    kwargs.setdefault("xalign", 0)
    widget = Gtk.Label(label=text, **kwargs)
    if wrap:
        widget.set_line_wrap(True)
    if ellipsize:
        widget.set_ellipsize(Pango.EllipsizeMode.END)
    return styled(widget, *classes)


def button(text, on_click, *classes):
    widget = Gtk.Button(label=text, valign=Gtk.Align.CENTER)
    widget.connect("clicked", on_click)
    return styled(widget, *classes)


def vbox(spacing=8, **kwargs):
    return Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=spacing, **kwargs)


def card(*children, spacing=4):
    box = styled(vbox(spacing), "kx-card")
    for child in children:
        box.pack_start(child, False, False, 0)
    return box

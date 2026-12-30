#!/usr/bin/env python3
# Archeron Settings - dark purple glass theme
import gi
gi.require_version('Gtk', '4.0')
gi.require_version('Adw', '1')
from gi.repository import Gtk, Adw, Gio, Gdk
import os, subprocess

class ArcheronSettings(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="org.archeron.Settings")

    def do_activate(self):
        self.win = Adw.ApplicationWindow(application=self)
        self.win.set_title("Archeron Settings")
        self.win.set_default_size(900, 650)

        nav = Adw.NavigationView()
        self.win.set_content(nav)

        page = self.main_page()
        nav.push(page)

        # Glass style
        css = b"""
        window { background: rgba(20, 10, 30, 0.92); }
        .glass { background: rgba(40, 30, 60, 0.7); border-radius: 12px; border: 1px solid rgba(140, 60, 220, 0.35); }
        .heading { font-size: 1.1rem; font-weight: 600; color: #d8b4fe; }
        """
        provider = Gtk.CssProvider()
        provider.load_from_data(css)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

        self.win.present()

    def section_box(self, title):
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        box.set_margin_top(16); box.set_margin_bottom(16)
        box.set_margin_start(16); box.set_margin_end(16)
        box.add_css_class("glass")
        h = Gtk.Label(label=title, xalign=0)
        h.add_css_class("heading")
        box.append(h)
        return box

    def row(self, label_text, widget):
        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        row.set_hexpand(True)
        row.set_margin_top(6); row.set_margin_bottom(6)
        lbl = Gtk.Label(label=label_text, xalign=0, hexpand=True)
        row.append(lbl)
        row.append(widget)
        return row

    def main_page(self):
        page = Adw.NavigationPage()
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        sw = Gtk.ScrolledWindow()
        sw.set_child(box)
        sw.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        page.set_child(sw)

        # Modes
        modes = self.section_box("Mode")
        mode_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        for mode, desc in [("Normal", "Balanced"), ("Gaming", "Performance profile + gamemode"),
                           ("Graphics", "Performance profile + GPU compute drivers")]:
            b = Gtk.Button(label=f"{mode} — {desc}", xalign=0, hexpand=True)
            mode_box.append(b)
        modes.append(mode_box)

        # Appearance
        app = self.section_box("Appearance")
        wall = Gtk.Button(label="Choose wallpaper", hexpand=True)
        up = Gtk.Button(label="Upload wallpaper", hexpand=True)
        app.append(self.row("Wallpaper", wall))
        app.append(self.row("Upload", up))

        # Default apps
        da = self.section_box("Default apps")
        browser = Gtk.DropDown.new_from_strings(["Firefox", "Chromium", "Brave"])
        terminal = Gtk.DropDown.new_from_strings(["Kitty", "Alacritty", "WezTerm"])
        player = Gtk.DropDown.new_from_strings(["VLC", "mpv", "Totem"])
        da.append(self.row("Browser", browser))
        da.append(self.row("Terminal", terminal))
        da.append(self.row("Video player", player))

        box.append(modes)
        box.append(app)
        box.append(da)
        return page

app = ArcheronSettings()
app.run()

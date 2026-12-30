#!/usr/bin/env python3
# Super Package Installer - Archeron custom app
import gi
gi.require_version('Gtk', '4.0')
from gi.repository import Gtk, Gio, Gdk
import subprocess, shlex

PACKAGES = {
    "Browsers": [
        ("firefox", "pacman -S firefox", "pacman"),
        ("chromium", "pacman -S chromium", "pacman"),
        ("brave", "yay -S brave-bin", "AUR"),
    ],
    "Terminals": [
        ("kitty", "pacman -S kitty", "pacman"),
        ("alacritty", "pacman -S alacritty", "pacman"),
        ("wezterm", "pacman -S wezterm", "pacman"),
    ],
    "Editors": [
        ("zed", "pacman -S zed", "pacman"),
        ("code", "pacman -S code", "pacman"),
        ("vim", "pacman -S vim", "pacman"),
    ],
    "Media": [
        ("vlc", "pacman -S vlc", "pacman"),
        ("mpv", "pacman -S mpv", "pacman"),
        ("obs-studio", "pacman -S obs-studio", "pacman"),
    ],
    "Dev": [
        ("git", "pacman -S git", "pacman"),
        ("python", "pacman -S python", "pacman"),
        ("rustup", "pacman -S rustup && rustup default stable", "pacman"),
        ("gcc", "pacman -S gcc", "pacman"),
        ("dart", "pacman -S dart", "pacman"),
    ],
}

class SuperPackageInstaller(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="org.archeron.SuperPackageInstaller")

    def do_activate(self):
        win = Gtk.ApplicationWindow(application=self)
        win.set_title("Super Package Installer")
        win.set_default_size(900, 650)

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        win.set_child(box)

        search = Gtk.SearchEntry(placeholder_text="Search packages...")
        box.append(search)

        scroll = Gtk.ScrolledWindow()
        box.append(scroll)

        listbox = Gtk.ListBox()
        scroll.set_child(listbox)

        self.rows = []
        for cat, pkgs in PACKAGES.items():
            header = Gtk.Label(label=cat, xalign=0)
            header.add_css_class("heading")
            listbox.append(header)
            for name, cmd, src in pkgs:
                row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
                chk = Gtk.CheckButton()
                row.append(chk)
                lbl = Gtk.Label(label=f"{name}  ({src})", xalign=0, hexpand=True)
                row.append(lbl)
                cmdlbl = Gtk.Label(label=cmd, xalign=0)
                cmdlbl.add_css_class("dim-label")
                row.append(cmdlbl)
                listbox.append(row)
                self.rows.append((chk, name, cmd))

        btnbox = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        box.append(btnbox)

        install_btn = Gtk.Button(label="Install (show commands)")
        install_btn.connect("clicked", self.on_install)
        btnbox.append(install_btn)

        self.cmd_view = Gtk.TextView(editable=False, monospace=True)
        self.cmd_view.set_size_request(-1, 120)
        scroll2 = Gtk.ScrolledWindow()
        scroll2.set_child(self.cmd_view)
        box.append(scroll2)

        copy_btn = Gtk.Button(label="Copy")
        copy_btn.connect("clicked", self.on_copy)
        btnbox.append(copy_btn)

        run_btn = Gtk.Button(label="Run in terminal")
        run_btn.connect("clicked", self.on_run)
        btnbox.append(run_btn)

        win.present()

    def selected_commands(self):
        cmds = []
        for chk, name, cmd in self.rows:
            if chk.get_active():
                cmds.append(cmd)
        return cmds

    def on_install(self, btn):
        cmds = self.selected_commands()
        text = "\n".join(cmds) if cmds else "# select packages above"
        buf = self.cmd_view.get_buffer()
        buf.set_text(text)

    def on_copy(self, btn):
        buf = self.cmd_view.get_buffer()
        start, end = buf.get_bounds()
        text = buf.get_text(start, end, False)
        Gdk.Display.get_default().get_clipboard().set_text(text)

    def on_run(self, btn):
        buf = self.cmd_view.get_buffer()
        start, end = buf.get_bounds()
        text = buf.get_text(start, end, False)
        subprocess.Popen(["kitty", "-e", "bash", "-c", text + "; read -p 'done'"])

app = SuperPackageInstaller()
app.run()

"""Tests for the KernelX desktop tools. Run: python3 -m unittest discover tests"""
import configparser
import importlib.machinery
import importlib.util
import pathlib
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent / "config/includes.chroot"
sys.path.insert(0, str(ROOT / "usr/local/lib/kernelx"))
sys.dont_write_bytecode = True
import kxcore  # noqa: E402


class Projects(unittest.TestCase):
    def test_every_template_creates_a_project(self):
        with tempfile.TemporaryDirectory() as base:
            for template in kxcore.TEMPLATES:
                path = kxcore.create_project(template, f"demo-{template}", base)
                self.assertTrue((path / "README.md").is_file())
                self.assertNotIn("{name}", "".join(f.read_text() for f in path.rglob("*")
                                                   if f.is_file() and ".git" not in f.parts))

    def test_rejects_paths_and_existing_folders(self):
        with tempfile.TemporaryDirectory() as base:
            for bad in ("../x", "a/b", "", "-x", "a b", ".hidden"):
                with self.assertRaises(ValueError):
                    kxcore.create_project("python", bad, base)
            kxcore.create_project("python", "once", base)
            with self.assertRaises(ValueError):
                kxcore.create_project("python", "once", base)


class Palette(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        loader = importlib.machinery.SourceFileLoader("palette", str(ROOT / "usr/local/bin/kernelx-palette"))
        cls.palette = importlib.util.module_from_spec(importlib.util.spec_from_loader("palette", loader))
        try:
            loader.exec_module(cls.palette)
        except (ImportError, ValueError) as error:
            raise unittest.SkipTest(f"GTK bindings unavailable: {error}")

    def test_calculator(self):
        self.assertEqual(self.palette.calculate("2*(3+4)"), 14)
        for unsafe in ("__import__('os')", "a+1", "9**9**9", "1/0", "42", "-" * 90 + "1"):
            value = self.palette.calculate(unsafe)
            self.assertTrue(value is None or isinstance(value, (int, float)), unsafe)
        self.assertIsNone(self.palette.calculate("9**9**9"))
        self.assertIsNone(self.palette.calculate("__import__('os').system('id')"))


class Defaults(unittest.TestCase):
    def test_xfce_xml_parses_and_panel_ids_exist(self):
        base = ROOT / "etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml"
        for path in base.glob("*.xml"):
            ET.parse(path)
        panel = ET.parse(base / "xfce4-panel.xml")
        defined = {p.get("name") for p in panel.iter("property")}
        for ids in panel.iter("property"):
            if ids.get("name") == "plugin-ids":
                for value in ids:
                    self.assertIn(f"plugin-{value.get('value')}", defined)

    def test_desktop_entries_point_at_shipped_programs_and_icons(self):
        for path in (ROOT / "usr/share/applications").glob("kernelx-*.desktop"):
            entry = configparser.ConfigParser(interpolation=None)
            entry.read(path)
            program = entry["Desktop Entry"]["Exec"].split()[0]
            self.assertTrue((ROOT / "usr/local/bin" / pathlib.Path(program).name).is_file(), path.name)

    def test_theme_names_match(self):
        skel = ROOT / "etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml"
        self.assertIn('value="KernelX"', (skel / "xsettings.xml").read_text())
        for part in ("gtk-3.0/gtk.css", "xfwm4/themerc", "xfwm4/close-active.png"):
            self.assertTrue((ROOT / "usr/share/themes/KernelX" / part).is_file(), part)


if __name__ == "__main__":
    unittest.main()

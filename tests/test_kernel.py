"""Tests for the kernel source changes and developer checks."""
import pathlib
import subprocess
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "config/includes.chroot/usr/local/lib/kernelx"))
sys.dont_write_bytecode = True
import kxdev  # noqa: E402


class Kernel(unittest.TestCase):
    def test_apply_is_idempotent(self):
        with tempfile.TemporaryDirectory() as src:
            misc = pathlib.Path(src, "drivers/misc")
            misc.mkdir(parents=True)
            (misc / "Makefile").write_text("")
            (misc / "Kconfig").write_text("menu \"Misc\"\nendmenu\n")
            for _ in range(2):
                subprocess.run([str(ROOT / "kernel/apply.sh"), src], check=True)
            self.assertEqual((misc / "Makefile").read_text().count("kernelx_info.o"), 1)
            kconfig = (misc / "Kconfig").read_text()
            self.assertEqual(kconfig.count("config KERNELX_INFO"), 1)
            self.assertTrue(kconfig.rstrip().endswith("endmenu"))

    def test_doctor_rows(self):
        for name, ok, hint in kxdev.doctor():
            self.assertTrue(name and hint)
            self.assertIsInstance(ok, bool)


if __name__ == "__main__":
    unittest.main()

import importlib.util
import os
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("verify_archive", ROOT / "workflow/scripts/verify_archive.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
ARCHIVE = Path(os.environ.get("CGM_ARCHIVE", ROOT / "data/raw/cgmacros(1).zip"))
EXPECTED = "9279358e4084a56a27ccb2ab75e9dc3e46033ca381300fc51d2c9f0db3d2a30a"

class IntegrityTests(unittest.TestCase):
    @unittest.skipUnless(ARCHIVE.is_file(), "Authorized archive not available")
    def test_actual_archive(self):
        result = module.verify(ARCHIVE, EXPECTED)
        self.assertTrue(result["crc_passed"])
        self.assertFalse(result["extracted"])

    @unittest.skipUnless(ARCHIVE.is_file(), "Authorized archive not available")
    def test_wrong_checksum_rejected(self):
        with self.assertRaises(ValueError):
            module.verify(ARCHIVE, "0" * 64)

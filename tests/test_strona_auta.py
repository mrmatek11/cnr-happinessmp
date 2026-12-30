import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from strona_auta import outputs


class DealershipTest(unittest.TestCase):
    def test_published_catalogue(self):
        for path, expected in outputs():
            with self.subTest(path=path):
                self.assertEqual(path.read_text(encoding="utf-8"), expected,
                                 "Run python tools/strona_auta.py")


if __name__ == "__main__":
    unittest.main()

"""貼紙素材檢查：只用標準函式庫，不開模擬器。"""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from content_rules import check_summon_assets


EPISODES = [
    {
        "episode_id": "ep_06",
        "words": [{"id": "w_bashi", "text": "巴士", "zhuyin": "ㄅㄚㄕˋ"}],
        "stages": {"merge_cars": {"rounds": [{"id": "m1", "word": "w_bashi"}]}},
    }
]


def write_swift(folder: Path, available_line: str | None) -> Path:
    path = folder / "SummonCatalog.swift"
    body = "enum SummonCatalog {\n"
    if available_line is not None:
        body += f"    {available_line}\n"
    body += "}\n"
    path.write_text(body, encoding="utf-8")
    return path


def write_imageset(asset_dir: Path, sticker_id: str, *, contents: str | None, filename: str | None, write_file: bool) -> None:
    imageset = asset_dir / f"{sticker_id}.imageset"
    imageset.mkdir(parents=True)
    if contents is not None:
        (imageset / "Contents.json").write_text(contents, encoding="utf-8")
    if write_file and filename:
        (imageset / filename).write_bytes(b"png")


class SummonAssetTests(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        self.assets = self.root / "Assets.xcassets"
        self.assets.mkdir()

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def check(self, swift: Path) -> list:
        return check_summon_assets(EPISODES, self.assets, swift)

    def test_empty_available_and_no_stickers_pass(self) -> None:
        swift = write_swift(self.root, "static let available: Set<String> = []")
        self.assertEqual(self.check(swift), [])

    def test_registered_sticker_with_contents_and_file_passes(self) -> None:
        swift = write_swift(self.root, 'static let available: Set<String> = ["sticker_bashi"]')
        write_imageset(
            self.assets,
            "sticker_bashi",
            contents=json.dumps({"images": [{"filename": "sticker_bashi.png", "idiom": "universal"}]}),
            filename="sticker_bashi.png",
            write_file=True,
        )
        self.assertEqual(self.check(swift), [])

    def test_registered_without_imageset_names_missing_sticker(self) -> None:
        swift = write_swift(self.root, 'static let available: Set<String> = ["sticker_bashi"]')
        issues = self.check(swift)
        self.assertTrue(issues)
        self.assertTrue(any("sticker_bashi" in issue.message for issue in issues))

    def test_unregistered_imageset_fails(self) -> None:
        swift = write_swift(self.root, "static let available: Set<String> = []")
        write_imageset(
            self.assets,
            "sticker_bashi",
            contents=json.dumps({"images": [{"filename": "sticker_bashi.png"}]}),
            filename="sticker_bashi.png",
            write_file=True,
        )
        issues = self.check(swift)
        self.assertTrue(any(issue.code == "R-EP-SUMMON-ASSET" for issue in issues))
        self.assertTrue(any("sticker_bashi" in issue.message for issue in issues))

    def test_missing_or_broken_contents_or_file_fails(self) -> None:
        swift = write_swift(self.root, 'static let available: Set<String> = ["sticker_bashi"]')
        write_imageset(self.assets, "sticker_bashi", contents=None, filename=None, write_file=False)
        self.assertTrue(self.check(swift))

        (self.assets / "sticker_bashi.imageset" / "Contents.json").write_text("{", encoding="utf-8")
        self.assertTrue(self.check(swift))

        (self.assets / "sticker_bashi.imageset" / "Contents.json").write_text(
            json.dumps({"images": [{"filename": "sticker_bashi.png"}]}), encoding="utf-8"
        )
        self.assertTrue(self.check(swift))

    def test_duplicate_or_unknown_available_id_fails(self) -> None:
        duplicate = write_swift(
            self.root, 'static let available: Set<String> = ["sticker_bashi", "sticker_bashi"]'
        )
        write_imageset(
            self.assets,
            "sticker_bashi",
            contents=json.dumps({"images": [{"filename": "sticker_bashi.png"}]}),
            filename="sticker_bashi.png",
            write_file=True,
        )
        self.assertTrue(any("重複" in issue.message for issue in self.check(duplicate)))

        unknown = write_swift(self.root, 'static let available: Set<String> = ["sticker_unknown"]')
        issues = self.check(unknown)
        self.assertTrue(any("sticker_unknown" in issue.message for issue in issues))

    def test_missing_available_line_fails(self) -> None:
        swift = write_swift(self.root, None)
        issues = self.check(swift)
        self.assertTrue(issues)
        self.assertTrue(all(issue.code == "R-EP-SUMMON-ASSET" for issue in issues))


if __name__ == "__main__":
    unittest.main()

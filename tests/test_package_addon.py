import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

from scripts.package_addon import package_addon


class PackageAddonTest(unittest.TestCase):
    def setUp(self):
        workspace = tempfile.TemporaryDirectory()
        self.addCleanup(workspace.cleanup)
        self.repo = Path(workspace.name)
        self.output = self.repo / "dist"
        self.addon = self.repo / "addon" / "LootGlance"
        self.sources = self.addon / "Core"
        self.sources.mkdir(parents=True)
        self.lua = self.sources / "Init.lua"
        self.lua.write_text("local fixture = true\n", encoding="utf-8")
        (self.repo / "LICENSE").write_text("Fixture license\n", encoding="utf-8")
        self.manifest = self.addon / "LootGlance.toc"
        self.write_manifest()

    def write_manifest(self, entries="Core\\Init.lua", version="0.1.0-beta.1"):
        self.manifest.write_text(
            f"## Interface: 16001\n## Version: {version}\n{entries}\n",
            encoding="utf-8",
        )

    def test_builds_reproducible_zip_with_only_declared_files_and_license(self):
        (self.addon / "Scratch.lua").write_text("-- Exclude me", encoding="utf-8")
        output = package_addon(self.repo, self.output)
        self.assertEqual(output.name, "LootGlance-v0.1.0-beta.1.zip")
        self.assertEqual(
            output.read_bytes(),
            package_addon(self.repo, self.repo / "second-build").read_bytes(),
        )
        with ZipFile(output) as archive:
            self.assertEqual(
                set(archive.namelist()),
                {"LootGlance/LootGlance.toc", "LootGlance/Core/Init.lua", "LootGlance/LICENSE"},
            )
            self.assertIsNone(archive.testzip())
            self.assertEqual(archive.read("LootGlance/LootGlance.toc"), self.manifest.read_bytes())
            self.assertEqual(archive.read("LootGlance/Core/Init.lua"), self.lua.read_bytes())

    def test_rejects_missing_manifest(self):
        self.manifest.unlink()
        with self.assertRaisesRegex(ValueError, "No installable addon"):
            package_addon(self.repo, self.output)

    def test_rejects_missing_source(self):
        self.lua.unlink()
        with self.assertRaisesRegex(ValueError, "Missing TOC source"):
            package_addon(self.repo, self.output)

    def test_rejects_traversal_and_absolute_paths(self):
        for entry in ("../Init.lua", "Core\\..\\Init.lua", "/Init.lua", "C:\\Init.lua"):
            with self.subTest(entry=entry):
                self.write_manifest(entries=entry)
                with self.assertRaisesRegex(ValueError, "Unsafe TOC entry"):
                    package_addon(self.repo, self.output)

    def test_rejects_symlinked_source(self):
        target = self.repo / "private.lua"
        target.touch()
        self.lua.unlink()
        self.lua.symlink_to(target)
        with self.assertRaisesRegex(ValueError, "Symlink"):
            package_addon(self.repo, self.output)

    def test_rejects_duplicate_entries(self):
        self.write_manifest(entries="Core/Init.lua\nCore\\Init.lua")
        with self.assertRaisesRegex(ValueError, "Duplicate TOC entry"):
            package_addon(self.repo, self.output)

    def test_rejects_invalid_semantic_versions(self):
        for version in ("01.1.0", "0.1", "0.1.0-dev.01", "v0.1.0"):
            with self.subTest(version=version):
                self.write_manifest(version=version)
                with self.assertRaisesRegex(ValueError, "Invalid Semantic Version"):
                    package_addon(self.repo, self.output)


if __name__ == "__main__":
    unittest.main()

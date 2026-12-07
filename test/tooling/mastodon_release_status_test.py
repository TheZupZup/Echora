import json
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FILTER = ROOT / "scripts" / "mastodon_release_status.jq"
WORKFLOW = ROOT / ".github" / "workflows" / "mastodon-release-announcement.yml"
URL = "https://github.com/TheZupZup/Linthra/releases/tag/v0.2.13"


def _release(**overrides):
    data = {
        "tag_name": "v0.2.13",
        "name": "Linthra v0.2.13",
        "html_url": URL,
        "body": (
            "# Linthra v0.2.13\n\n"
            "Linthra 0.2.13 adds **CUE sheet** support and a cleaner "
            "[Settings](https://example.invalid) layout.\n\n"
            "## Improvements\n\n"
            "- Added CUE sheets.\n"
        ),
    }
    data.update(overrides)
    return data


def _status(release):
    with tempfile.NamedTemporaryFile("w", suffix=".json") as f:
        json.dump(release, f)
        f.flush()
        return subprocess.run(
            ["jq", "-r", "-f", str(FILTER), f.name],
            check=True,
            capture_output=True,
            text=True,
        ).stdout.rstrip("\n")


class StatusTest(unittest.TestCase):
    def test_uses_first_paragraph_and_strips_markdown(self):
        status = _status(_release())
        self.assertTrue(status.startswith("Linthra v0.2.13 is out!\n\n"))
        self.assertIn(
            "adds CUE sheet support and a cleaner Settings layout.", status
        )
        self.assertNotIn("**", status)
        self.assertNotIn("example.invalid", status)
        self.assertNotIn("Added CUE sheets", status)
        self.assertIn(URL, status)

    def test_long_notes_fit_the_limit(self):
        body = "word " * 400
        status = _status(_release(body=body))
        self.assertLessEqual(len(status), 500)
        self.assertIn("…", status)
        self.assertIn(URL, status)

    def test_empty_body(self):
        status = _status(_release(body=None))
        self.assertEqual(
            status,
            f"Linthra v0.2.13 is out!\n\n{URL}\n\n#Linthra #OpenSource #Music",
        )

    def test_bullets_only_body(self):
        status = _status(_release(body="## What's new\n\n- One\n- Two\n"))
        self.assertIn("• One\n• Two", status)

    def test_missing_name_falls_back_to_tag(self):
        status = _status(_release(name=""))
        self.assertTrue(status.startswith("Linthra v0.2.13 is out!"))

    def test_html_comments_are_dropped(self):
        status = _status(_release(body="<!-- internal\nnote -->\nHello there."))
        self.assertNotIn("internal", status)
        self.assertIn("Hello there.", status)


class WorkflowTest(unittest.TestCase):
    def setUp(self):
        self.workflow = WORKFLOW.read_text()

    def test_only_release_event_posts(self):
        self.assertIn("if: ${{ github.event_name == 'release' }}", self.workflow)

    def test_skips_forks_and_prereleases(self):
        self.assertIn("github.repository == 'TheZupZup/Linthra'", self.workflow)
        self.assertIn("github.event.release.prerelease == false", self.workflow)

    def test_token_stays_out_of_argv_and_logs(self):
        self.assertNotIn("set -x", self.workflow)
        self.assertIn("--header @<(printf", self.workflow)
        self.assertNotIn('-H "Authorization', self.workflow)

    def test_missing_secrets_skip(self):
        self.assertIn("skipping the announcement", self.workflow)


if __name__ == "__main__":
    unittest.main()

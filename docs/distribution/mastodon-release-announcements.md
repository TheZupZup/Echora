# Mastodon release announcements

When a stable GitHub Release is published,
`.github/workflows/mastodon-release-announcement.yml` posts a short status to
Mastodon: the release name, the first paragraph of the release notes and the
release link. Drafts, prereleases and forks never post.

The text comes from `scripts/mastodon_release_status.jq` and stays under
Mastodon's 500 character limit, trimming the excerpt when needed.

## Setup

Create a Mastodon application on the account that should post (Preferences,
Development, New application) with only the `write:statuses` scope, then add
these repository Actions secrets:

- `MASTODON_INSTANCE_URL`, e.g. `https://mastodon.social`
- `MASTODON_ACCESS_TOKEN`, the application's access token

If either secret is missing the workflow logs a notice and skips the post. To
turn it off, delete one of the secrets or disable the workflow.

## Preview and reruns

Run the workflow manually with a release tag to see the exact status in the job
summary. Manual runs never post.

Each post sends an `Idempotency-Key` tied to the release, so rerunning a
failed job shortly after does not create a second status.

Locally:

```bash
gh api repos/TheZupZup/Linthra/releases/tags/v0.2.13 > release.json
jq -r -f scripts/mastodon_release_status.jq release.json
python3 test/tooling/mastodon_release_status_test.py
```

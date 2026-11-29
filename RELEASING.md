# Releasing

Releases use annotated semantic-version tags (`vMAJOR.MINOR.PATCH`). The
`Publish release` workflow creates a GitHub Release and generated release notes
when a valid version tag is pushed. It does not build or upload extra files;
GitHub provides source archives for the tag.

## Before tagging

1. Merge the release changes into `main` after required CI and security checks
   pass.
2. Run the local checks listed in `CONTRIBUTING.md` and review `CHANGELOG.md`.
3. Choose the next version: increment MAJOR for incompatible changes, MINOR for
   backward-compatible features, or PATCH for fixes and documentation updates.
4. Confirm that the version tag does not already exist.

## Create a release

From a clean checkout of the updated `main` branch:

```bash
git switch main
git pull --ff-only
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

Replace `v1.0.0` with the selected version. The tag push starts the release
workflow; check its run and the Releases page before announcing the release.

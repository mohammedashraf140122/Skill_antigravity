# Contributing

Thanks for helping improve the Gemini CLI and Antigravity skill library.

## Before opening a pull request

- Keep changes focused and explain the user-visible behavior they improve.
- Do not change or remove a vendored skill's license. Record its source repository, pinned commit, and license in `manifest.tsv`, `manifest.json`, `ATTRIBUTION.md`, and `SOURCE.txt` when adding or updating a skill.
- Only vendor skills whose license permits redistribution. Review `SELECTION.md` and `THIRD_PARTY.md` before changing the library contents.
- Do not include credentials, personal data, or generated local installs.
- Pin GitHub Actions to a full commit SHA and include the upstream version comment. Dependabot is configured to propose updates.

## Run checks locally

```bash
bash tests/test-install.sh
python3 tests/test-manifest.py
shellcheck install.sh router/load.sh tests/test-install.sh
```

Pull requests run the same checks in GitHub Actions. Please describe any checks you could not run and why.

## License

By contributing original project files, you agree they may be distributed under the MIT License in `LICENSE`. Contributions that add or modify vendored skills remain subject to those skills' original licenses and attribution requirements.

# env-secret-guard

A pre-commit guard for shell profiles and dotfiles that rejects staged values resembling API keys, private keys, and password assignments. It scans index content rather than the working tree, so partial staging is respected.

Enable it as a repository hook:

```sh
git config core.hooksPath hooks
```

Run the checks directly with `bin/scan-staged --staged`; use `# secret-guard:allow` on a reviewed line to suppress a finding. Tests: `bash tests/run-tests.sh`.

Exit codes: 0 clean, 1 findings, 2 usage or repository error.

# PLE Harness Writeup

Repository: https://github.com/juggernautpalsson-commits/ple-harness
Submission model (submission.yaml): google-cloud/gemini-3.8-flash, max_steps 300.

## Approach
A single-agent harness (serve.py + taskbridge.py) that exposes the task workspace to the model through a small tool set (shell, file read/write, patch), with structured step logging, retry/backoff on model API errors (429 quota backoffs up to 900s), and artifact collection. Evaluated with the official PLE kit (google-research/ple, eval/run.py) on the 29-task dev set.

## Measured results (honest numbers)
- Banked overall dev score: 0.011.
- wind-diaphragm-shear: 0.033 (measured in a GitHub Codespace run).
- GitHub Actions full dev-set run (29 tasks, parallel matrix, ephemeral gemini-3.5-flash-lite): 25 tasks measured 0.000 each; 4 tasks unmeasured (exit 143, no artifact). Cause found in artifacts: Gemini API 429 'You exceeded your current quota' under parallel load; harness gave up after short retries, leaving empty artifacts (NonZeroAgentExitCodeError). Fix applied: longer 429 retry backoffs in serve.py and sequential (max-parallel 1) re-runs; a sequential wind + solar re-run was in progress at submission time.

## Limitations
Scores are low; quota limits on the free model tier dominated the Actions evaluation. The harness itself runs end-to-end (build, task download, agent loop, grading, artifacts) and produced a non-zero measured score on wind-diaphragm-shear in the Codespace environment.

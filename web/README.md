# Web test interface

A browser interface for testing the expert system, served by SWI-Prolog itself (`library(http)`).
It calls the frozen diagnostic engine; it adds no diagnostic knowledge and changes no rule, threshold, weight, data set or result.

## What a tester can do

- **Test scenarios**: 13 representative behaviours, each with its expected status and conclusion. "Run all scenarios" checks every one and reports how many behaved as expected. The scenarios are normal operation, a borderline reading, start-up defaults, an exclusion, simultaneous faults under C1 and C5, missing data, conflicting sensors, the trip test, water induction, a tie and a known multi-fault failure.
- **Case library**: any of the 426 stored cases (18 handmade, 108 development, 300 locked) under any configuration C1–C7, with its label and strict exact match. "Compare C1–C7" shows the ablation for one case.
- **Enter observations**: type in readings for the 25 variables and the flags (or start from the design point or from a stored case). An empty field means *not measured*, which the system treats as unknown, never as normal. Input is validated before it reaches the engine: only known variables, numbers and stated regimes are accepted.
- Every result shows the status, conclusion, ranked candidates (relative confidence, not a probability), the numbered explanation, the maintenance plan and, on request, the SLD derivations.

## Run locally

```sh
swipl web/server.pl            # then open http://localhost:8080
PORT=9000 swipl web/server.pl  # another port
```

## Deploy on Render (recommended)

The interface needs a running SWI-Prolog process. The repository includes a `Dockerfile` (pinned to SWI-Prolog 10.1.5, the version used for every reported result) and a `render.yaml` blueprint.

1. Push the repository to GitHub (or GitLab).
2. In Render: **New → Blueprint**, select the repository. Render reads `render.yaml`, builds the Docker image and starts the service.
3. Open the `https://<service>.onrender.com` address it gives you.

On Render's free plan the service sleeps after a period without traffic; the first request after that takes about a minute while it restarts.

Any other host that runs a Docker container works the same way (Railway, Fly.io, Google Cloud Run): the container listens on `$PORT`.

## Why not Netlify

Netlify serves static files and short-lived JavaScript functions; it cannot run an SWI-Prolog process. Hosting the page on Netlify would still need the Prolog engine running somewhere else, so Render alone is the simpler choice.

## Verification (2026-12-15)

Run through the Docker image (SWI-Prolog 10.1.5): all 300 locked cases under C5 gave conclusions identical to `results/v3/outcome_types_c5.csv`, with 277 strict exact matches (92.33 %); all 13 scenarios behaved as expected; invalid input (non-numeric values, unknown variables or regimes, malformed JSON) is rejected with a message instead of an engine error.

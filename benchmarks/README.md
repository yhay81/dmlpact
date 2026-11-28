# DMLPact performance baseline

Pull requests run the benchmark evaluator's unit tests and apply the three
versioned SQL workloads to the pinned PostgreSQL fixture. The workflow checks
which rows changed. Maintainers can run the full 20-sample performance
evaluation on demand.

## Workloads

`setup.sql` creates a dedicated 100,000-row synthetic table with a primary key,
10,000 selected rows, and no triggers, rewrite rules, row-level security, or
referential actions. The harness measures fresh CLI processes for:

- plan, apply, and offline receipt verification over exactly 10,000 targets;
- plan, apply, and offline receipt verification over exactly 100,000 targets;
- a 250 ms lock-timeout refusal while another session holds an
  `ACCESS EXCLUSIVE` table lock;
- complete plan JSON Schema generation.

Committed runs must change exactly the fingerprinted target count, leave the
90,000 non-target rows unchanged in the 10k case, produce a complete
integrity-valid two-event receipt, and match the expected final database state.
The contention run must refuse without mutation and also produce a complete
integrity-valid receipt.

The raw result records GNU `time` wall time and peak resident memory, SQL, plan,
and receipt bytes, target-set and artifact digests, database schema and identity,
PostgreSQL and runner images, affected-row and post-state checks, lock timeout,
and the exact DMLPact commit. Database setup and the release build are excluded.

Apply timing includes both DMLPact's locked client-side revalidation and server
mutation execution. It is an end-to-end upper bound, not an isolated claim
about client time. Enforcing the stronger end-to-end limit nevertheless proves
that client overhead alone cannot exceed that same limit.

The full harness builds the release binary once, resets the fixture for each
sample, discards one warm-up, and captures 20 samples.

## Enforced thresholds

The versioned policy in `thresholds.json` enforces:

- 10,000-target plan generation below 5 seconds p95;
- locked revalidation plus server mutation below 2 seconds p95;
- peak RSS no greater than 256 MiB in every bounded sample, including the
  100,000-target workflow.

Twenty samples make nearest-rank p95 the second-slowest observation. Once
`baseline-ubuntu24.json` is present, metrics must also remain within the
stricter of the absolute limit and the versioned noise allowance: 1.5 times
baseline or baseline plus 100 ms for time and 16 MiB for memory.

## Run

The supported environment is the `ubuntu-24.04` x86_64 runner and digest-pinned
`postgres:17-alpine` service selected by `.github/workflows/benchmark.yml`. For
safety, `run.sh` refuses to reset any database whose current name is not exactly
`dmlpact_benchmark`.

The **Benchmark** workflow runs the short checks. For full measurements, use
an expendable local database with the pinned PostgreSQL image and the same
Ubuntu 24.04 runner image as the baseline. The collector reads the runner's
actual `ImageOS` and `ImageVersion` environment values to identify the image.

```bash
export DMLPACT_DATABASE_URL='postgresql://postgres:postgres@127.0.0.1:5432/dmlpact_benchmark'
export DMLPACT_POSTGRES_IMAGE='postgres:17-alpine@sha256:742f40ea20b9ff2ff31db5458d127452988a2164df9e17441e191f3b72252193'
benchmarks/full.sh
```

Run evaluator tests with:

```bash
python3 -m unittest benchmarks/test_evaluate.py
```

GNU `time`, GNU `stat`, `timeout`, `psql`, `jq`, Git, Cargo, and the locked Rust
dependency graph are required. Plans and receipts are temporary and are not
uploaded.

The full harness prints its output directory. It retains the warm-up, all
completed samples, and the evaluation even when a threshold fails. The
checked-in baseline is refreshed only from a successful evaluation of the
exact commit on the fixed runner class.

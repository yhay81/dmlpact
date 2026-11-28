# Fuzzing DMLPact

DMLPact uses AddressSanitizer to fuzz its untrusted SQL boundary.
The `sql_document` target exercises the production PostgreSQL parser and every
single-statement, AST-shape, expression, table, and row-bound policy check
without requiring a database.

Install a current nightly toolchain and the pinned local runner, then run:

```bash
cargo +nightly install cargo-fuzz --version 0.13.2 --locked
mkdir -p fuzz/corpus/sql_document
cp fuzz/seeds/*.sql fuzz/corpus/sql_document/
cargo +nightly fuzz build sql_document
cargo +nightly fuzz run sql_document -- -max_total_time=300
```

The five-minute run is optional. For a 15-minute batch and coverage-based
minimization of the accumulated local corpus, run:

```bash
cargo +nightly fuzz run sql_document -- -max_total_time=900
cargo +nightly fuzz cmin sql_document
```

Minimization rewrites the local corpus; the tracked seeds are kept in
`fuzz/seeds/`. The three ClusterFuzzLite workflows can also be started from
GitHub Actions with **Run workflow**. The comparison build saves the binary
for comparison, batch fuzzing can upload SARIF, and pruning maintains the
hosted corpus. They run only when dispatched. GitHub-hosted jobs have a
one-minute limit, including setup; use the local commands for full runs.

Minimized SQL may contain private schema names or values. Keep crashes private
until reviewed, add a deterministic acceptance or rejection regression test,
and use [SECURITY.md](SECURITY.md) for security-relevant findings.

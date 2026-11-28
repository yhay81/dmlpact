# Fuzzing DMLPact

DMLPact uses AddressSanitizer to fuzz its untrusted SQL boundary.
The `sql_document` target exercises the production PostgreSQL parser and every
single-statement, AST-shape, expression, table, and row-bound policy check
without requiring a database.

Install a current nightly toolchain and the pinned local runner, then run:

```bash
cargo install cargo-fuzz --version 0.13.2 --locked
mkdir -p fuzz/corpus/sql_document
cp fuzz/seeds/*.sql fuzz/corpus/sql_document/
cargo +nightly fuzz run sql_document -- -max_total_time=300
```

The five-minute run above is optional for pull requests. To run until
interrupted, omit `-- -max_total_time=300`. ClusterFuzzLite's weekly batch
workflow on `main` requests 15 minutes of fuzzing, starting from accepted
INSERT, UPDATE, and DELETE forms. It can publish findings to GitHub code
scanning. The hosted job currently has a one-minute limit, so use the local
command for a full run. The main-branch build and corpus-pruning workflows
are separate from pull-request checks.

Minimized SQL may contain private schema names or values. Keep crashes private
until reviewed, add a deterministic acceptance or rejection regression test,
and use [SECURITY.md](SECURITY.md) for security-relevant findings.

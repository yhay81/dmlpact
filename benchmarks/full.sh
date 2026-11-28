#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
results="$(mktemp -d "${1:-/tmp}/dmlpact-benchmark.XXXXXXXX")"
printf 'Benchmark output: %s\n' "$results"
cargo build --release --locked
export BENCHMARK_BINARY="$PWD/target/release/dmlpact"
benchmarks/run.sh "$results/warmup.json"
count="$(jq -er '.sample_count' benchmarks/thresholds.json)"
for ((sample = 1; sample <= count; sample++)); do
  printf -v filename 'sample-%02d.json' "$sample"
  benchmarks/run.sh "$results/$filename"
done
python3 benchmarks/evaluate.py \
  --config benchmarks/thresholds.json \
  --baseline benchmarks/baseline-ubuntu24.json \
  --output "$results/evaluation.json" \
  "$results"/sample-*.json

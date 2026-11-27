#!/usr/bin/env bash
# Runs the hash and QR code in the 8 languages against vectors.json and prints a table.
# Python, PHP, Node and Java use the local toolchain if present; the rest use official Docker images
# (golang, ruby, dotnet/sdk) and a Debian image with Free Pascal 3.2.2 (fpc/Dockerfile).
# Every container runs with --rm and leaves nothing in the repository (it compiles in the container's /tmp).
# The first run builds the local image vf-fpc:local, which stays in Docker for later runs;
# to remove it: docker rmi vf-fpc:local
# Usage: ./run_all.sh   (exits 1 if anything fails; VERBOSE=1 prints every output)
set -uo pipefail
D="$(cd "$(dirname "$0")" && pwd)"
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
NH=$(python3 -I -c 'import json,sys; print(sum(1 for v in json.load(open(sys.argv[1]))["hash"] if not v.get("derived")))' "$D/vectors.json")
ND=$(python3 -I -c 'import json,sys; print(sum(1 for v in json.load(open(sys.argv[1]))["hash"] if v.get("derived")))' "$D/vectors.json")
NQ=$(python3 -I -c 'import json,sys; print(len(json.load(open(sys.argv[1]))["qr"]))' "$D/vectors.json")
python3 -I "$D/enc_reference.py" > "$OUT/enc_ref.txt"
DR=(docker run --rm -i -e LANG=C.UTF-8 -v "$D:/src:ro")

run() { # lang kind cmd...
  local lang=$1 kind=$2; shift 2
  "$@" > "$OUT/$lang.$kind" 2>&1; echo $? > "$OUT/$lang.$kind.rc"
}

# --- Python, PHP, Node (local)
run python hash python3 -I "$D/hash.py"; run python qr python3 -I "$D/qr.py"; run python enc python3 -I "$D/qr.py" --enc
python3 -V > "$OUT/python.ver" 2>&1
run php hash php "$D/hash.php"; run php qr php "$D/qr.php"; run php enc php "$D/qr.php" --enc
php -r 'echo "PHP ", PHP_VERSION, "\n";' > "$OUT/php.ver"
run node hash node "$D/hash.mjs"; run node qr node "$D/qr.mjs"; run node enc node "$D/qr.mjs" --enc
echo "Node $(node -v)" > "$OUT/node.ver"

# --- Java (local if javac 17+ is present, otherwise eclipse-temurin:21)
JAVA_SH='set -e; B=$(mktemp -d); cd "$SRC"
javac -encoding UTF-8 -Xlint:all -Werror -d $B/h Hash.java MiniJson.java
javac -encoding UTF-8 -Xlint:all -Werror -d $B/q Qr.java MiniJson.java
case $1 in hash) java -cp $B/h HashTest vectors.json;; qr) java -cp $B/q QrTest vectors.json;; enc) java -Dstdout.encoding=UTF-8 -cp $B/q QrTest --enc;; ver) java -version 2>&1 | head -1;; esac'
if command -v javac >/dev/null && javac -version 2>&1 | grep -qE 'javac (1[7-9]|[2-9][0-9])'; then
  for k in hash qr enc; do run java $k env SRC="$D" bash -c "$JAVA_SH" _ $k; done
  env SRC="$D" bash -c "$JAVA_SH" _ ver > "$OUT/java.ver"
else
  for k in hash qr enc ver; do run java $k "${DR[@]}" -e SRC=/src eclipse-temurin:21 bash -c "$JAVA_SH" _ $k; done
fi

# --- C# (.NET 8)
"${DR[@]}" -e DOTNET_CLI_TELEMETRY_OPTOUT=1 -e DOTNET_NOLOGO=1 mcr.microsoft.com/dotnet/sdk:8.0 bash -c '
  cp -r /src /tmp/w && cd /tmp/w/dotnet && dotnet build -c Release -v q -nologo >/tmp/build.log 2>&1 || { cat /tmp/build.log; exit 1; }
  P=bin/Release/net8.0/Tests.dll
  dotnet $P hash ../vectors.json > /tmp/h; echo $? > /tmp/h.rc
  dotnet $P qr ../vectors.json > /tmp/q; echo $? > /tmp/q.rc
  dotnet $P enc > /tmp/e; echo $? > /tmp/e.rc
  echo ".NET SDK $(dotnet --version)" > /tmp/v
  tar -C /tmp -cf - h h.rc q q.rc e e.rc v' > "$OUT/cs.tar" 2>"$OUT/cs.err" && tar -C "$OUT" -xf "$OUT/cs.tar"
mv "$OUT/h" "$OUT/csharp.hash"; mv "$OUT/h.rc" "$OUT/csharp.hash.rc"; mv "$OUT/q" "$OUT/csharp.qr"; mv "$OUT/q.rc" "$OUT/csharp.qr.rc"
mv "$OUT/e" "$OUT/csharp.enc"; mv "$OUT/e.rc" "$OUT/csharp.enc.rc"; mv "$OUT/v" "$OUT/csharp.ver"

# --- Go
GO=("${DR[@]}" -w /src -e GOCACHE=/tmp/gocache -e GOFLAGS=-buildvcs=false golang:1.24)
run go hash "${GO[@]}" go run hash.go test_hash.go vectors.json
run go qr "${GO[@]}" go run qr.go test_qr.go vectors.json
run go enc "${GO[@]}" go run qr.go test_qr.go --enc
"${GO[@]}" sh -c 'go version | cut -d" " -f3; test -z "$(gofmt -l hash.go qr.go test_hash.go test_qr.go)" || echo "gofmt: NOT FORMATTED"' > "$OUT/go.ver"

# --- Ruby
RB=("${DR[@]}" -w /src ruby:3.3)
run ruby hash "${RB[@]}" ruby -w hash.rb; run ruby qr "${RB[@]}" ruby -w qr.rb; run ruby enc "${RB[@]}" ruby qr.rb --enc
"${RB[@]}" ruby -e 'puts "Ruby #{RUBY_VERSION}"' > "$OUT/ruby.ver"

# --- Delphi (Free Pascal 3.2.2 in Delphi mode; System.Hash = compatibility unit fpc/system.hash.pas)
docker image inspect vf-fpc:local >/dev/null 2>&1 || docker build -q -t vf-fpc:local "$D/fpc" >/dev/null
FPC_SH='set -e; mkdir -p /tmp/o; cd /src
for p in fpc/sha256_test hash qr; do fpc -Fufpc -FE/tmp/o -FU/tmp/o -ve $p.dpr > /tmp/o/$(basename $p).log || { cat /tmp/o/*.log; exit 1; }; done
case $1 in hash) /tmp/o/sha256_test && /tmp/o/hash vectors.json;; qr) /tmp/o/qr vectors.json;; enc) /tmp/o/qr --enc;; ver) echo "Free Pascal $(fpc -iV), Delphi mode";; esac'
for k in hash qr enc ver; do run delphi $k "${DR[@]}" vf-fpc:local bash -c "$FPC_SH" _ $k; done

# --- Table
fail=0
printf '\n%-8s %-8s %-10s %-8s %-6s %-11s %s\n' language hash derived guards qr "QR encode" toolchain
for l in python node php java csharp go ruby delphi; do
  h=$(grep -c '^\[OK\] \(HASH\|SIGNATURE\|NOVF\)' "$OUT/$l.hash" || true)
  dv=$(grep -c '^\[OK\] DERIVED' "$OUT/$l.hash" || true)
  g=$(grep -c '^\[OK\] guard:' "$OUT/$l.hash" || true); gt=$(grep -c '\] guard:' "$OUT/$l.hash" || true)
  q=$(grep -c '^\[OK\] QR' "$OUT/$l.qr" || true)
  if cmp -s "$OUT/enc_ref.txt" "$OUT/$l.enc"; then e="$(wc -l < "$OUT/enc_ref.txt")/$(wc -l < "$OUT/enc_ref.txt")"; else e="DIFFERENT"; fi
  ok=PASS
  [[ $h == "$NH" && $dv == "$ND" && $q == "$NQ" && $g == "$gt" && $e != DIFFERENT && $(cat "$OUT/$l.hash.rc") == 0 && $(cat "$OUT/$l.qr.rc") == 0 ]] || { ok=FAIL; fail=1; }
  if [[ $l == go ]] && grep -q 'NOT FORMATTED' "$OUT/go.ver"; then ok=FAIL; fail=1; fi
  printf '%-8s %-8s %-10s %-8s %-6s %-11s %s  %s\n' "$l" "$h/$NH" "$dv/$ND" "$g/$gt" "$q/$NQ" "$e" "$(head -1 "$OUT/$l.ver" | tr -d '\r')" "$ok"
  [[ $ok == FAIL ]] && { echo "--- $l"; cat "$OUT/$l.hash" "$OUT/$l.qr"; }
done
grep -h 'sha256 compat' "$OUT/delphi.hash" | sed 's/^/delphi: /'
if [[ -n ${VERBOSE:-} ]]; then
  for l in python node php java csharp go ruby delphi; do
    for k in hash qr; do printf '\n### %s %s (exit %s)\n' "$l" "$k" "$(cat "$OUT/$l.$k.rc")"; cat "$OUT/$l.$k"; done
  done
fi
exit $fail

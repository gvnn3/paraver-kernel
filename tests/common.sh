# Shared helpers for the paraver-kernel test suite. Sourced, not executed.
#
# Environment:
#   PARAMEDIR          paramedir to test (default: the one in the build tree)
#   PARAVER_TESTDATA   directory holding the traces and cfgs; when unset,
#                      ../paraver-testdata and ../using_paraver next to the
#                      source tree are tried. Tests needing data are skipped
#                      (exit 77) when none is found.
#   PARAVER_TEST_FULL  set to 1 to also run the large traces
#   PARAVER_TEST_TIMEOUT  seconds allowed per paramedir run (default 300)

set -u

: "${srcdir:=.}"
: "${top_srcdir:=$srcdir/..}"
: "${top_builddir:=..}"
: "${PARAMEDIR:=$top_builddir/paramedir.bin}"
: "${PARAVER_TEST_TIMEOUT:=300}"

TRACES_QUICK="nemo.new_pt2pt.48.6.nopers.1it nemo.new_pt2pt.96.6.nopers.1it"
TRACES_FULL="nemo.new_pt2pt.48.6.nopers"

fail()
{
  echo "FAIL: $*" >&2
  exit 1
}

skip()
{
  echo "SKIP: $*" >&2
  exit 77
}

# Absolute path of a directory.
abs_dir()
{
  ( cd "$1" 2>/dev/null && pwd )
}

case $PARAMEDIR in
  /*) ;;
  *) PARAMEDIR=$(abs_dir "$(dirname "$PARAMEDIR")")/$(basename "$PARAMEDIR") ;;
esac

# Work in a scratch directory with a private HOME, so that the user's
# ~/.paraver preferences neither change the output nor get modified.
WORKDIR=$(mktemp -d "${TMPDIR:-/tmp}/paraver-test.XXXXXX") || fail "mktemp"
trap 'rm -rf "$WORKDIR"' EXIT
trap 'exit 1' HUP INT TERM
HOME=$WORKDIR/home
export HOME
mkdir -p "$HOME"

need_paramedir()
{
  test -x "$PARAMEDIR" || fail "paramedir not found: $PARAMEDIR"
}

# Sets TESTDATA or skips the test.
need_testdata()
{
  if test -n "${PARAVER_TESTDATA:-}" && ! test -d "$PARAVER_TESTDATA"; then
    fail "PARAVER_TESTDATA is not a directory: $PARAVER_TESTDATA"
  fi
  for d in "${PARAVER_TESTDATA:-}" \
           "$top_srcdir/../paraver-testdata" \
           "$top_srcdir/../using_paraver"; do
    if test -n "$d" && test -d "$d"; then
      TESTDATA=$(abs_dir "$d")
      return 0
    fi
  done
  skip "no test data; set PARAVER_TESTDATA (see tests/README.md)"
}

traces()
{
  if test "${PARAVER_TEST_FULL:-0}" = 1; then
    echo "$TRACES_QUICK $TRACES_FULL"
  else
    echo "$TRACES_QUICK"
  fi
}

# run_limited LOG CMD...: runs CMD with output in LOG and returns its exit
# status; kills it and fails the test after PARAVER_TEST_TIMEOUT seconds.
run_limited()
{
  rl_log=$1
  shift
  "$@" > "$rl_log" 2>&1 &
  rl_pid=$!
  ( sleep "$PARAVER_TEST_TIMEOUT"; kill -9 "$rl_pid" 2>/dev/null ) > /dev/null 2>&1 &
  rl_dog=$!
  wait "$rl_pid"
  rl_rc=$?
  if kill "$rl_dog" 2>/dev/null; then
    wait "$rl_dog" 2>/dev/null
  else
    cat "$rl_log" >&2
    fail "timed out after ${PARAVER_TEST_TIMEOUT}s: $*"
  fi
  return $rl_rc
}

# paramedir writes OUT or OUT.csv depending on the cfg. Prints the one written.
output_of()
{
  if test -s "$1"; then
    echo "$1"
  elif test -s "$1.csv"; then
    echo "$1.csv"
  fi
}

# check_cfg CFG: for every trace, runs the cfg with one and with four OpenMP
# threads, and requires success, a non-empty result and identical results.
check_cfg()
{
  cc_cfg=$1
  need_paramedir
  need_testdata
  test -f "$TESTDATA/$cc_cfg.cfg" || skip "$cc_cfg.cfg not in $TESTDATA"

  cc_ran=0
  for cc_trace in $(traces); do
    test -f "$TESTDATA/$cc_trace.prv" || continue
    cc_ran=1
    cc_sums=
    for cc_threads in 1 4; do
      cc_out=$WORKDIR/$cc_trace.$cc_cfg.$cc_threads.txt
      cc_rc=0
      OMP_NUM_THREADS=$cc_threads run_limited "$cc_out.log" \
        "$PARAMEDIR" "$TESTDATA/$cc_trace.prv" "$TESTDATA/$cc_cfg.cfg" "$cc_out" || cc_rc=$?
      if test "$cc_rc" -ne 0; then
        cat "$cc_out.log" >&2
        fail "$cc_trace + $cc_cfg, $cc_threads threads: exit status $cc_rc"
      fi
      cc_file=$(output_of "$cc_out")
      if test -z "$cc_file"; then
        cat "$cc_out.log" >&2
        fail "$cc_trace + $cc_cfg, $cc_threads threads: no output written"
      fi
      cc_sum=$(cksum < "$cc_file")
      echo "ok: $cc_trace + $cc_cfg, $cc_threads threads: $cc_sum"
      cc_sums="$cc_sums$cc_sum
"
      rm -f "$cc_file"
    done
    test "$(printf '%s' "$cc_sums" | sort -u | wc -l)" -eq 1 ||
      fail "$cc_trace + $cc_cfg: result depends on the number of threads"
  done
  test "$cc_ran" -eq 1 || skip "no traces in $TESTDATA"
}

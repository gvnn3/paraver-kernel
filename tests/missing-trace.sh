#!/bin/sh
# A trace that does not exist is reported, without a crash and without output.
# The exit status is not checked: paramedir currently returns 0 here.
. "${srcdir:-.}/common.sh"
need_paramedir
need_testdata
cfg=$TESTDATA/some_prv_views.cfg
test -f "$cfg" || skip "cfg not in $TESTDATA"
rc=0
run_limited "$WORKDIR/log" "$PARAMEDIR" "$WORKDIR/nonexistent.prv" "$cfg" "$WORKDIR/out.txt" || rc=$?
cat "$WORKDIR/log"
test "$rc" -lt 126 || fail "abnormal exit status $rc"
grep -q "Missing tracefile" "$WORKDIR/log" || fail "missing trace not reported"
test -z "$(output_of "$WORKDIR/out.txt")" || fail "output written for a missing trace"

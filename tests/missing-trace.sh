#!/bin/sh
# A trace that does not exist is reported with a failing exit status, without
# a crash and without output.
. "${srcdir:-.}/common.sh"
need_paramedir
need_testdata
cfg=$TESTDATA/some_prv_views.cfg
test -f "$cfg" || skip "cfg not in $TESTDATA"
rc=0
run_limited "$WORKDIR/log" "$PARAMEDIR" "$WORKDIR/nonexistent.prv" "$cfg" "$WORKDIR/out.txt" || rc=$?
cat "$WORKDIR/log"
test "$rc" -ne 0 || fail "exit status 0 for a missing trace"
test "$rc" -lt 126 || fail "abnormal exit status $rc"
grep -q "Missing tracefile" "$WORKDIR/log" || fail "missing trace not reported"
test -z "$(output_of "$WORKDIR/out.txt")" || fail "output written for a missing trace"

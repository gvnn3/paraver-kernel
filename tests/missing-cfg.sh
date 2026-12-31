#!/bin/sh
# A cfg that does not exist is reported and gives a failing exit status.
. "${srcdir:-.}/common.sh"
need_paramedir
need_testdata
trace=$TESTDATA/nemo.new_pt2pt.48.6.nopers.1it.prv
test -f "$trace" || skip "trace not in $TESTDATA"
rc=0
run_limited "$WORKDIR/log" "$PARAMEDIR" "$trace" "$WORKDIR/nonexistent.cfg" "$WORKDIR/out.txt" || rc=$?
cat "$WORKDIR/log"
test "$rc" -ne 0 || fail "exit status 0 for a missing cfg"
test "$rc" -lt 126 || fail "abnormal exit status $rc"
grep -q "No valid cfgs" "$WORKDIR/log" || fail "missing cfg not reported"
test -z "$(output_of "$WORKDIR/out.txt")" || fail "output written for a missing cfg"

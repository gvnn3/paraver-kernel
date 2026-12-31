#!/bin/sh
# paramedir --version succeeds and names the package.
. "${srcdir:-.}/common.sh"
need_paramedir
out=$("$PARAMEDIR" --version 2>&1) || fail "--version: exit status $?"
case $out in
  *paraver-kernel*) echo "ok: $out" ;;
  *) fail "--version: unexpected output: $out" ;;
esac

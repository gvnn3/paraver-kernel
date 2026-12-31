# paraver-kernel test suite

Run with `make check` after building. The tests drive the `paramedir` in the
build tree; set `PARAMEDIR` to test another one.

| Test | Checks |
|---|---|
| `version.sh` | `paramedir --version` succeeds |
| `missing-cfg.sh` | a missing cfg is reported with a failing exit status |
| `missing-trace.sh` | a missing trace is reported with a failing exit status, no output |
| `cfg-*.sh` | the cfg runs on every trace, writes a non-empty result, and the result is the same with 1 and with 4 OpenMP threads |

## Test data

The traces are too large for this repository (about 290 MB), so they live
outside it and are shared with the wxparaver test suite. The directory is
looked up in this order:

1. `$PARAVER_TESTDATA`
2. `../paraver-testdata` next to the source tree
3. `../using_paraver` next to the source tree

Tests that need data are skipped when none is found.

The CI workflows check out https://github.com/gvnn3/paraver-testdata (Git LFS),
fetch the two small traces only, and fail when a test is skipped.

Expected contents:

- traces (`.prv`, `.pcf`, `.row`): `nemo.new_pt2pt.48.6.nopers.1it`,
  `nemo.new_pt2pt.96.6.nopers.1it`, and `nemo.new_pt2pt.48.6.nopers`
  (large; only used with `PARAVER_TEST_FULL=1`)
- cfgs: `cache_MPKI`, `multispectral_MPI_metrics`,
  `multispectral_scalar_metrics`, `mutispectral_link2src`, `semantic_module`,
  `some_prv_views`

## Options

- `PARAVER_TEST_FULL=1`: also run the large trace
- `PARAVER_TEST_TIMEOUT=N`: seconds allowed per `paramedir` run (default 300)

Each test runs with a private `HOME`, so `~/.paraver` is neither read nor
written.

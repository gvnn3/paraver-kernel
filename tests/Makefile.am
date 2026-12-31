# Test suite: 'make check'. See README.md for the test data.

TEST_EXTENSIONS = .sh
SH_LOG_COMPILER = $(SHELL)

AM_TESTS_ENVIRONMENT = \
	srcdir='$(srcdir)'; export srcdir; \
	top_srcdir='$(top_srcdir)'; export top_srcdir; \
	top_builddir='$(top_builddir)'; export top_builddir;

TESTS = \
	version.sh \
	missing-cfg.sh \
	missing-trace.sh \
	cfg-cache_MPKI.sh \
	cfg-multispectral_MPI_metrics.sh \
	cfg-multispectral_scalar_metrics.sh \
	cfg-mutispectral_link2src.sh \
	cfg-semantic_module.sh \
	cfg-some_prv_views.sh

EXTRA_DIST = $(TESTS) common.sh README.md

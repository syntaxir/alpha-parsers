#!/bin/sh
# Regenerates the recorded reference data of the tests (testdata/cpython-*.jsonl.gz) with CPython
# 3.14.10, the release the tests compare with (referencePython in cpython_test.go):
#
#   SXIR_PYTHON=python3.14 internal/refgen/generate.sh /path/to/cpython-checkout
#
# The checkout gives the sources: Lib/test of the tag v3.14.0 (commit
# ebf955df7a89ed0c7968f79faec1de49f61ed7cb), as in the fetched corpus "cpython". Run it from the
# root of the module.
set -e
py=${SXIR_PYTHON:-python3.14}
v=$("$py" -I -c 'import platform; print(platform.python_implementation(), platform.python_version())')
test "$v" = "CPython 3.14.10" || { echo "$py is $v, not CPython 3.14.10" >&2; exit 1; }
src=${1:?usage: generate.sh CPYTHON_CHECKOUT}
test -f "$src/Lib/test/test_grammar.py" || { echo "no Lib/test in $src" >&2; exit 1; }
cd "$(dirname "$0")/../.."
# The snippets: the string constants and doctest examples of Lib/test, with whether ast.parse
# accepts them and the hashes of the dumps of their trees.
"$py" -I -c "$(cat internal/refgen/refgen.py)" -b -x "$src/Lib/test" | gzip -9n > testdata/cpython-snippets.jsonl.gz
# Whole files of Lib/test that test the grammar.
t="$src/Lib/test"
for f in test_grammar test_patma test_fstring test_tstring test_syntax test_type_params test_type_aliases \
	test_unparse test_positional_only_arg test_keywordonlyarg test_with test_ast/snippets test_future_stmt/test_future; do
	echo "$t/$f.py"
done | "$py" -I -c "$(cat internal/refgen/refgen.py)" -b -r "$t" | gzip -9n > testdata/cpython-files.jsonl.gz
ls -l testdata/cpython-*.jsonl.gz

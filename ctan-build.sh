#!/usr/bin/env bash
# Build rangelog.sty, the documentation PDF, the example, and the CTAN
# upload archives (rangelog.zip in CTAN layout and rangelog.tds.zip).
#
# Needs a TeX engine. Uses tectonic when available (downloads what it needs
# on demand), otherwise pdflatex + a TeX Live installation.
#
# Usage: ./ctan-build.sh            build everything
#        ./ctan-build.sh clean      remove build products
set -euo pipefail

cd "$(dirname "$0")"
PKG=rangelog
VERSION=$(sed -n 's/^\\ProvidesExplPackage{rangelog}{[^}]*}{\([^}]*\)}.*/\1/p' $PKG.dtx)
BUILD=build

if [[ "${1:-}" == "clean" ]]; then
  rm -rf "$BUILD" $PKG.zip $PKG.tds.zip \
    $PKG.aux $PKG.log $PKG.out $PKG.toc $PKG.xdv $PKG.idx $PKG.glo \
    example/*.aux example/*.log example/*.out example/*.pdf example/$PKG.sty \
    test/*.aux test/*.log test/*.out test/*.pdf
  exit 0
fi

if command -v tectonic >/dev/null 2>&1; then
  ENGINE=tectonic
  docstrip() { tectonic -k --outfmt xdv "$1" >/dev/null; }
  compile()  { tectonic -k -Z search-path=.. "$1"; }   # ".." lets example/ find rangelog.sty
  compile_here() { tectonic -k "$1"; }
elif command -v pdflatex >/dev/null 2>&1; then
  ENGINE=pdflatex
  docstrip() { pdflatex -interaction=batchmode "$1" >/dev/null; }
  compile()  { TEXINPUTS=..: pdflatex -interaction=nonstopmode "$1" >/dev/null; TEXINPUTS=..: pdflatex -interaction=nonstopmode "$1" >/dev/null; }
  compile_here() { pdflatex -interaction=nonstopmode "$1" >/dev/null; pdflatex -interaction=nonstopmode "$1" >/dev/null; }
else
  echo "No TeX engine found (tectonic or pdflatex)." >&2
  exit 1
fi
echo "== rangelog $VERSION, engine: $ENGINE"

echo "== 1. docstrip: $PKG.ins -> $PKG.sty"
rm -f $PKG.sty
docstrip $PKG.ins
test -s $PKG.sty

echo "== 2. documentation: $PKG.dtx -> $PKG.pdf"
compile_here $PKG.dtx
test -s $PKG.pdf

echo "== 3. example: example/$PKG-example.tex -> example/$PKG-example.pdf"
( cd example && compile $PKG-example.tex )
test -s example/$PKG-example.pdf

echo "== 3b. test document: test/$PKG-test.tex"
( cd test && compile $PKG-test.tex )
test -s test/$PKG-test.pdf

echo "== 4. CTAN archive: $PKG.zip"
rm -rf "$BUILD" $PKG.zip $PKG.tds.zip
mkdir -p "$BUILD/ctan/$PKG/example"
cp README.md $PKG.dtx $PKG.ins $PKG.pdf "$BUILD/ctan/$PKG/"
cp example/$PKG-example.tex "$BUILD/ctan/$PKG/example/"
( cd "$BUILD/ctan" && zip -q -r -X "../../$PKG.zip" $PKG )

echo "== 5. TDS archive: $PKG.tds.zip"
TDS="$BUILD/tds"
mkdir -p "$TDS/tex/latex/$PKG" "$TDS/doc/latex/$PKG/example" "$TDS/source/latex/$PKG"
cp $PKG.sty "$TDS/tex/latex/$PKG/"
cp README.md $PKG.pdf "$TDS/doc/latex/$PKG/"
cp example/$PKG-example.tex "$TDS/doc/latex/$PKG/example/"
cp $PKG.dtx $PKG.ins "$TDS/source/latex/$PKG/"
( cd "$TDS" && zip -q -r -X "../../$PKG.tds.zip" . )

echo "== done"
unzip -l $PKG.zip
ls -la $PKG.zip $PKG.tds.zip

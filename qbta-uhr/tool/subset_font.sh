#!/bin/sh
# Verkleinert Google Sans Flex auf lateinische Schrift (inkl. Erweiterungen),
# behält alle variablen Achsen. Quelle: github.com/google/fonts (ofl/googlesansflex).
# Benötigt: pip install fonttools brotli
set -e
SRC="${1:-GoogleSansFlex-full.ttf}"
pyftsubset "$SRC" \
  --unicodes="U+0000-024F,U+0259,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0300-036F,U+1E00-1EFF,U+2000-206F,U+20AC,U+2122,U+2190-2193,U+2212,U+2215,U+FEFF,U+FFFD" \
  --layout-features='*' --output-file=assets/fonts/GoogleSansFlex.ttf
# Nicht genutzte Achsen fixieren (Breite, Neigung, Gradation) – spart Platz.
fonttools varLib.instancer assets/fonts/GoogleSansFlex.ttf wdth=100 slnt=0 GRAD=0 \
  --output assets/fonts/GoogleSansFlex.ttf

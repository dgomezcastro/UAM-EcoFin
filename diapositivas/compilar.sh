#!/usr/bin/env bash
# Compila las diapositivas a PDF.
#
# Uso (desde cualquier carpeta):
#   diapositivas/compilar.sh          # todo el curso -> diapositivas/diapositivas.pdf
#   diapositivas/compilar.sh 5 6      # semanas sueltas -> diapositivas/semana-05.pdf, ...
#
# Descarga las fuentes (Lato 2.0 y Fira Mono, licencia OFL; Lete Sans Math,
# OFL/LPPL) en diapositivas/fuentes la primera vez. Para la versión sin
# animaciones (para los alumnos), que se guarda con el sufijo -handout:
#   HANDOUT=true diapositivas/compilar.sh     # -> diapositivas/diapositivas-handout.pdf
set -euo pipefail

cd "$(dirname "$0")/.."
FUENTES=diapositivas/fuentes
mkdir -p "$FUENTES"

descargar() { # archivo url [url alternativas...]
  local archivo=$1
  shift
  [ -s "$FUENTES/$archivo" ] && return 0
  for url in "$@"; do
    curl -sSfL --retry 3 --retry-all-errors -o "$FUENTES/$archivo" "$url" && return 0
  done
  rm -f "$FUENTES/$archivo"
  echo "No se ha podido descargar $archivo" >&2
  return 1
}

# mirrors.ctan.org redirige a un espejo al azar, y alguno falla (p. ej. con un certificado SSL
# incompleto): se reintenta y, si no, se usan espejos fijos.
ctan() { # ruta dentro de CTAN
  descargar "$(basename "$1")" "https://mirrors.ctan.org/$1" \
    "https://mirrors.mit.edu/CTAN/$1" "https://ctan.math.illinois.edu/$1"
}

# Lato 2.0 completa (Google Fonts solo distribuye la versión 1, sin pesos intermedios).
for estilo in Light LightItalic Regular Italic Medium MediumItalic Semibold SemiboldItalic Bold BoldItalic; do
  ctan "fonts/lato/truetype/Lato-$estilo.ttf"
done
descargar FiraMono-Regular.ttf https://github.com/google/fonts/raw/main/ofl/firamono/FiraMono-Regular.ttf
ctan fonts/lete-sans-math/LeteSansMath.otf

compilar() { # salida [opciones extra]
  local salida=$1
  shift
  typst compile --root . --font-path "$FUENTES" \
    --input handout="${HANDOUT:-false}" "$@" diapositivas/diapositivas.typ "$salida"
}

sufijo=""
if [ "${HANDOUT:-false}" = "true" ]; then
  sufijo="-handout"
fi

if [ "$#" -eq 0 ]; then
  echo "Compilando diapositivas/diapositivas$sufijo.pdf"
  compilar "diapositivas/diapositivas$sufijo.pdf"
else
  for n in "$@"; do
    salida=$(printf "diapositivas/semana-%02d%s.pdf" "$((10#$n))" "$sufijo")
    echo "Compilando $salida"
    compilar "$salida" --input semana="$((10#$n))"
  done
fi

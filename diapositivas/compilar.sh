#!/usr/bin/env bash
# Compila las diapositivas a PDF.
#
# Uso (desde cualquier carpeta):
#   diapositivas/compilar.sh          # todo el curso -> diapositivas/diapositivas.pdf
#   diapositivas/compilar.sh 5 6      # semanas sueltas -> diapositivas/semana-05.pdf, ...
#
# Descarga las fuentes (Fira Sans, Fira Math y Fira Mono, licencia OFL) en
# diapositivas/fuentes la primera vez. Para la versión sin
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

for estilo in Light LightItalic Regular Italic Medium MediumItalic SemiBold SemiBoldItalic Bold BoldItalic; do
  ctan "fonts/fira/opentype/FiraSans-$estilo.otf"
done
descargar FiraMono-Regular.ttf https://github.com/google/fonts/raw/main/ofl/firamono/FiraMono-Regular.ttf
ctan fonts/firamath/FiraMath-Regular.otf

compilar() { # salida [opciones extra]
  local salida=$1
  shift
  # Sin las fuentes del sistema, para que todos los ordenadores (y GitHub) usen los mismos archivos.
  typst compile --root . --ignore-system-fonts --font-path "$FUENTES" \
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

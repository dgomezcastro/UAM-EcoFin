// LTeX: language=es
//
// Diapositivas de Economía y Finanzas Matemáticas (curso 2026-2027).
//
// Compilar (desde la raíz del repositorio):
//   diapositivas/compilar.sh                  # todo el curso
//   diapositivas/compilar.sh 5                # solo la semana 5
//
// Cada semana está en su propio archivo semana-NN.typ, con tres clases.

#import "tema.typ": *

#show: tema

// Con `--input semana=n` se compila solo la semana n.
#let solo = sys.inputs.at("semana", default: none)

#if solo == none {
  title-slide()
  indice-slide()
}

#for n in range(1, 16) {
  if solo == none or int(solo) == n {
    include "semana-" + _dos-cifras(n) + ".typ"
  }
}

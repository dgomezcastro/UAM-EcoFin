#let titulo = [Ecuación sin _drift_]
#let contexto = [
  El ruido $W$ es un movimiento browniano estándar y la ecuación se interpreta en el sentido de Itô. La función $g$ es determinista y satisface $integral_0^t g(s)^2 dif s<infinity$ para todo $t$ finito.
]

#let enunciado = [
  Considerar el problema de valor inicial
  $
    dif X_t = g(t) X_t dif W_t "para" t>0, quad X_0 = 1.
  $
  Se pide:

  + Utilizar cálculo de Itô para escribir la ecuación de $log X_t$.

  + Deducir que la solución viene dada por
  $
    X_t = exp(-1/2 integral_0^t g(s)^2 dif s + integral_0^t g(s) dif W_s)
  $
]

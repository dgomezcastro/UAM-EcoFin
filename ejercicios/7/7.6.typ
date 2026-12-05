#let titulo = [Puente browniano]
#let contexto = [
  Sea $W$ un browniano estándar. La ecuación diferencial del puente se plantea para $0<=t<1$, donde su coeficiente de deriva está definido. El valor en $t=1$ corresponde al extremo final del puente.
]

#let enunciado = [
  Un puente browniano es un ejemplo de proceso estocástico con los valores $B_0 = B_1 = 0$. Se puede obtener resolviendo la ecuación
  $
    dif B_t = - B_t / (1 -t) dif t + dif W_t, quad B_0 = 0.
  $
  Usar la regla de la cadena de Itô para deducir que
  $
    B_t = (1-t) integral_0^t 1/(1-s) dif W_s.
  $
]

#let titulo = none
#let contexto = [
  Escribe $p(0,T)$ para el precio de un bono cupón cero que paga una unidad en $T$. Un bono de nominal $K$ con dos cupones iguales $c_1$ paga $c_1$ en $T_1$ y $K+c_1$ en $T_2$. La fórmula que se contrasta es $P=c_1 p(0,T_1)+(K+c_1)p(0,T_2)$. Se permiten ventas en corto.
]

#let enunciado = [
  Supongamos que encontramos en el mercado un bono con $T_1 = 0.5$, vencimiento $T_2 = 1$ y cupón fijo $c_1 > 0$ y que no satisface la fórmula @eq-bonocuponfijo. Utilizar bonos cupón cero (ver @def-bonocuponcero) para crear una estrategia de arbitraje.
]

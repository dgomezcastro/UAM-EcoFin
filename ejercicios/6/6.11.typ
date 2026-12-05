#let titulo = none
#let contexto = [
  En el árbol binomial $S_0>0$, cada paso multiplica el precio por $u$ o $d$, con $u>d>0$. La información $cal(F)_t$ está generada por las ramas observadas hasta $t$. En la primera afirmación se pide la existencia de una función determinista de la historia de precios.
]

#let enunciado = [
  Sea $H_t : Omega -> RR$.
  Comprobar que son equivalentes:
  + $H_t = bold(F)_t (S_0, dots.c, S_(t))$
  // - $bold(theta)_t^(-1) ({a}) = A' times {0,1}^(N-n+1)$
  + $H_t$ es medible respecto de $cal(F)_t$.
  Cuando $H_t$ es un proceso estocástico y esto ocurre para todo $t$, se dice que es un *proceso adaptado a $cal(F)_(t)$*.
]

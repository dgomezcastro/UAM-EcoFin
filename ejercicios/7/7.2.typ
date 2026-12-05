#let titulo = none
#let contexto = [
  Sea $W$ un movimiento browniano estándar con su filtración. Las integrales son de Itô. Se trabaja con integrandos predecibles de segundo momento integrado finito: $EE[integral_0^T G_t^2 dif t]<infinity$, y análogamente para $H$.
]

#let enunciado = [
  Sean $a,b in RR$ y $G, H in LL^2(0,T)$. Demostrar que

  + $integral_0^T (a G_t + b H_t ) dif W_t = a integral_0^T G_t dif W_t + b integral_0^T H_t dif W_t$
  + $EE[integral_0^T G_t dif W_t] = 0$
]

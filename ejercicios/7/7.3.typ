#let titulo = none
#let contexto = [
  Sea $W$ un browniano estándar con $W_0=0$ y sean los integrandos predecibles y de segundo momento integrado finito. La integral sin círculo se entiende en el sentido de Itô. El círculo denota la integral de Stratonovich, definida aquí mediante sumas simétricas.
]

#let enunciado = [
  Sean $G, H in LL^2(0,T)$. Demostrar rigurosamente que

  + $EE [(integral_0^T G_t dif W_t)^2] = EE[integral_0^T G_t^2 dif t]$

  + $EE[integral_0^T G_t dif W_t integral_0^T H_t dif W_t] = EE[integral_0^T G_t H_t dif t]$

  + $integral_0^T W_t dif W_t = W_T^2 / 2 - T/2$

  + $integral_0^T W_t compose dif W_t = W_T^2/2$
]

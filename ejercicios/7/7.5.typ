#let titulo = [Movimiento browniano geométrico]
#let contexto = [
  Parte de un precio inicial $S_0>0$. La deriva $mu$ y la volatilidad $sigma>0$ son constantes, $W$ es un browniano estándar y la ecuación se interpreta en el sentido de Itô.
]

#let enunciado = [
  Se llama movimiento browniano geométrico a la solución de
  $
    dif S_t = S_t (mu dif t + sigma dif W_t).
  $<eq-BlackScholes-SDE>
  Se pide:

  + Utilizar la regla de la cadena de Itô para demostrar que
    $
      dif log S_t = (mu - sigma^2/2) dif t + sigma dif W_t.
    $

  + Integrar la ecuación de $log S_t$ para deducir que
    $
      S_t = S_0 exp((mu - sigma^2/2)t + sigma W_t)
    $<eq-BlackScholes-St-P>
    es la única solución de @eq-BlackScholes-SDE.
]

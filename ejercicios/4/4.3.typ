#import "../../apuntes/header/math.typ": sign

#let titulo = [Contrato a plazo]
#let contexto = [
  En el modelo binomial, una acción sin dividendos cuesta $S_0$ y en $T$ vale $u S_0$ o $d S_0$. Se puede comprar o vender en corto y prestar o pedir prestado al mismo tipo continuo $r$. El precio de entrega $F_0$ se acuerda hoy y se paga en $T$.
]

#let enunciado = [
  Vamos a volver sobre la @example-arbitrage-forward, estudiada en el mercado @eq-unperiodo-2states.
  Un contrato a plazo es el derecho y la obligación de comprar un bien a un valor fijado $F_0$ a un tiempo fijado $T$.
  Sea $H_T$ el valor de este contrato.
  Como en el contrato a plazo no se intercambia dinero a tiempo $0$ se establece que $H_0 = 0$.
  A tiempo $T$ ejecuto el contrato, compro el bien por $F_0$€, y luego puedo venderlo inmediatamente por $S_T$€.
  De modo que el beneficio es
  $
    H_T = S_T - F_0.
  $
  Cuando introducimos un nuevo derivado, por ejemplo $H_t$, en el mercado, estamos extendiendo el mercado de tal modo que ahora tiene tres activos con los que construir carteras: ${S, B, H}$.

  + Suponer que $F_0 > S_0 e^(r T)$ y construir una cartera en el mercado ${S, B, H}$ que sea una oportunidad de arbitraje.

  + Adaptar la cartera en el caso $F_0 < S_0 e^(r T)$.

  + Escribir una cartera que sirva en ambos casos, utilizando la función signo
    $
      sign(s) = cases(
        1 & "si" s > 0,
        0 & "si" s = 0,
        -1 & "si" s < 0
      )
    $

  + ¿Qué ocurre con estas carteras si $F_0 = S_0 e^(r T)$?
]

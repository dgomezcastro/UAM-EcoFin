#let titulo = [Precio de una _call_ europea mediante EDPs]
#let enunciado = [
  Consideremos una cartera autofinanciada de la forma $C_t = theta_t^((1)) S_t + theta_t^((2)) B_t$. Supongamos además que su precio viene descrito como
  $
    C_t = u(t, S_t).
  $

  + Pasar al límite en @eq:arbol-autofinanciacion para deducir que la condición de autofinanciación se escribe
    $
      dif C_t = theta_t^((1)) dif S_t + theta_t^((2)) dif B_t.
    $

  + Usar la regla de la cadena de Itô para deducir que si $u$ es la solución de la famosa ecuación de Black-Scholes
    $
      cases(
        display((partial u)/(partial t) + 1/2 sigma^2 s^2 (partial^2 u)/(partial s^2) + r s (partial u)/(partial s)- r u = 0)
        & "para " t in [0,T] "y" s > 0,
        u(T,s) = (s - K)_+
      )
    $<eq-BlackScholes-PDE>

  + Buscar un cambio de variable que permita escribir $u$ en función de la solución de la ecuación de calor con dato inicial, y utilizar la solución fundamental de la ecuación del calor para resolver la ecuación para obtener una expresión integral.

  + Comparar con el @ex-blackscholes-call-riskfreemeasure.
]

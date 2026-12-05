#let titulo = [Precio de una _call_ europea mediante EDPs]
#let contexto = [
  La acción sin dividendos satisface $dif S_t=mu S_t dif t + sigma S_t dif W_t$ y el bono $dif B_t=r B_t dif t$, con parámetros constantes. Una _call_ paga $(S_T-K)_+$. En un paso autofinanciado la ganancia es la suma de las variaciones de los precios multiplicadas por las posiciones mantenidas durante ese paso. Para la comparación final, la valoración bajo $QQ$ es la esperanza descontada del pago con $log(S_T/S_t)$ normal de media $(r-sigma^2/2)(T-t)$ y varianza $sigma^2(T-t)$, condicionada a $S_t$.
]

#let enunciado = [
  Consideremos una cartera autofinanciada de la forma $C_t = theta_t^((1)) S_t + theta_t^((2)) B_t$. Supongamos además que su precio viene descrito como
  $
    C_t = u(t, S_t).
  $

  + Pasar al límite en @eq:arbol-autofinanciacion para deducir que la condición de autofinanciación se escribe
    $
      dif C_t = theta_t^((1)) dif S_t + theta_t^((2)) dif B_t.
    $

  + Usar la regla de la cadena de Itô para deducir que $u$ satisface la ecuación de Black-Scholes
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

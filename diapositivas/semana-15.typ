// LTeX: language=es
#import "tema.typ": *

// Función de distribución de la normal estándar (Abramowitz–Stegun 26.2.17,
// error < 1e-7), para la gráfica de la delta.
#let _densidad(x) = calc.exp(-x * x / 2) / calc.sqrt(2 * calc.pi)
#let _Ncdf(x) = {
  if x < 0 { 1 - _Ncdf(-x) } else {
    let t = 1 / (1 + 0.2316419 * x)
    let poli = t * (0.319381530 + t * (-0.356563782 + t * (1.781477937 + t * (-1.821255978 + t * 1.330274429))))
    1 - _densidad(x) * poli
  }
}
#let _delta(S, K, r, s, tau) = _Ncdf((calc.ln(S / K) + (r + s * s / 2) * tau) / (s * calc.sqrt(tau)))

// Volatilidad de una cartera con peso w en el activo 1 y 1 - w en el 2.
#let _vol-cartera(w, s1, s2, rho) = calc.sqrt(calc.max(
  0,
  w * w * s1 * s1 + 2 * w * (1 - w) * rho * s1 * s2 + (1 - w) * (1 - w) * s2 * s2,
))

= Carteras en tiempo continuo

#notebook("stock-correlation.jl")[Comprobando la correlación en el mercado]

// ===========================================================================
== La medida libre de riesgo
// ===========================================================================

=== ¿Dónde estamos?

*En los árboles* (semana 9):
- $q = (e^(r Delta t) - d) \/ (u - d)$ hace del precio descontado $tilde(S)_t = S_t \/ B_t$ una martingala:
  $
    EE^QQ [tilde(S)_(t + Delta t) | tilde(S)_t] = tilde(S)_t.
  $
- Todo derivado se valora como $H_0 = e^(-r T) EE^QQ [H_T]$.

#pause

*La semana pasada* usamos, sin justificarlo del todo,
$
  S_T = S_0 exp((r - sigma^2 / 2) T + sigma W_T^QQ).
$

#destacado[Hoy: ¿qué es $QQ$ en tiempo continuo? ¿Por qué $tilde(S)_t$ es una martingala?]

=== Buscando $QQ$

Bajo la probabilidad real, $S_t = S_0 exp((mu - sigma^2 \/ 2) t + sigma W_t)$. Buscamos
$
  S_t = S_0 exp(nu t + sigma W_t^QQ), quad W^QQ "browniano bajo una nueva medida" QQ.
$

#pause

Versión continua de la condición de martingala: $EE^QQ [tilde(S)_t] = S_0$. Como $EE[e^(sigma W_t)] = e^(sigma^2 t \/ 2)$,
$
  S_0 = EE^QQ [S_0 exp(-r t + nu t + sigma W_t^QQ)] = S_0 exp(-r t + nu t + sigma^2 / 2 t).
$

#pause

Despejando, $nu = r - sigma^2 \/ 2$:
#destacado[$ S_t = S_0 exp((r - sigma^2 / 2) t + sigma W_t^QQ). $]

=== Ejercicio: la esperanza de una log-normal

#ejercicio[
  + Si $X ~ Normal(m, s^2)$, demostrar que $EE[e^X] = e^(m + s^2 \/ 2)$.
  + Deducir que $EE^QQ [S_t] = S_0 e^(r t)$. Interpretarlo.
]

#pause

*Solución.*
+ Completando el cuadrado como en la semana 14, $e^x phi(x; m, s) = e^(m + s^2 \/ 2) phi(x; m + s^2, s)$, e integramos en $RR$:
  $
    EE[e^X] = e^(m + s^2 \/ 2) integral_(-oo)^oo phi(x; m + s^2, s) dif x = e^(m + s^2 \/ 2).
  $
+ Con $m = (r - sigma^2 \/ 2) t$ y $s^2 = sigma^2 t$: $EE^QQ [S_t] = S_0 e^(r t)$. Bajo $QQ$, el activo con riesgo rinde *en media* lo mismo que el bono.

=== El cambio de browniano

Igualando las dos expresiones de $S_t$:
$
  (mu - sigma^2 / 2) t + sigma W_t = (r - sigma^2 / 2) t + sigma W_t^QQ
  quad ==> quad
  W_t^QQ = W_t + (mu - r) / sigma t.
$

En forma diferencial:
#destacado[$ dif W_t^QQ = dif W_t + (mu - r) / sigma dif t. $]

#pause

- Bajo $PP$, $W^QQ$ es un browniano *con deriva* $lambda = (mu - r) \/ sigma$.
- Queremos una medida $QQ$ bajo la cual $W^QQ$ sea un browniano *sin* deriva.
- $lambda$ se llama *precio de mercado del riesgo*: exceso de rentabilidad sobre $r$ por unidad de volatilidad.

=== Existencia de $QQ$

#teorema[Existencia de $QQ$ en el mercado de Black–Scholes][
  Existe una medida $QQ$, equivalente a $PP$, bajo la cual $W_t^QQ = W_t + (mu - r) \/ sigma dot t$ es un movimiento browniano. En consecuencia,
  $
    S_t = S_0 exp((r - sigma^2 / 2) t + sigma W_t^QQ).
  $
]

Es consecuencia del *teorema de Girsanov*, que no estudiaremos en este curso.

#nota[Para curiosos: $QQ$ tiene densidad $dif QQ \/ dif PP = exp(-lambda W_T - lambda^2 T \/ 2)$ respecto de $PP$.]

#pause

#observacion[Bajo $QQ$ la dinámica solo depende de $r$ y $sigma$: $dif S_t = S_t (r dif t + sigma dif W_t^QQ)$.]

=== Valoración con $QQ$

Igual que en los árboles (no lo demostraremos rigurosamente):
#destacado[$ C_0 = e^(-r T) EE^QQ [(S_T - K)_+], quad quad H_0 = e^(-r T) EE^QQ [H_T]. $]

#pause

- Para la _call_, es la vía 1 de la semana pasada: fórmula de Black–Scholes.
- Para otros pagos $h(S_T)$, basta calcular una integral gaussiana:
  $
    H_0 = e^(-r T) integral_(-oo)^oo h(S_0 e^x) phi(x; (r - sigma^2 \/ 2) T, sigma sqrt(T)) dif x.
  $
- Si no hay fórmula cerrada: Monte Carlo, simulando $W_T^QQ ~ Normal(0, T)$.

=== Ejemplo: $PP$ frente a $QQ$

#ejemplo[$S_0 = K = 100$, $r = 0.05$, $sigma = 0.2$, $T = 1$ y tendencia real $mu = 0.10$.]

#table(
  columns: 3,
  align: (left, center, center),
  table.header[][Bajo $PP$ ($mu = 0.10$)][Bajo $QQ$ ($mu -> r = 0.05$)],
  [Probabilidad de ejercicio], [$op("N")(0.40) approx 0.655$], [$op("N")(d_2) = op("N")(0.15) approx 0.560$],
  [$e^(-r T) EE[(S_T - K)_+]$], [$approx 13.95$], [$approx 10.45 = C_0$],
)

#pause

- Bajo $PP$ la opción se ejerce más a menudo y paga más en media.
- Pero el precio *sin arbitraje* es $10.45$: si se vendiera a $13.95$, venderíamos la _call_ y la replicaríamos por $10.45$.

#nota[Bajo $PP$: $e^(-r T) EE^PP [(S_T - K)_+] = e^(-r T) (S_0 e^(mu T) op("N")(0.6) - K op("N")(0.4))$, misma cuenta que la vía 1 con $mu$ en lugar de $r$.]

=== Martingalas en tiempo continuo

#definicion[Martingala][
  Un proceso $X_t$ es una *martingala* respecto de $PP$ si para todo $T >= t$
  $
    X_t = EE^PP [X_T | cal(F)_t],
  $
  donde $cal(F)_t$ es la información disponible en el tiempo $t$.
]

- «Juego justo»: la mejor predicción del valor futuro es el valor actual.

#pause

#ejemplo[El browniano es una martingala: como $W_T - W_t$ es independiente de $cal(F)_t$ y tiene media $0$,
  $
    EE[W_T | cal(F)_t] = W_t + EE[W_T - W_t] = W_t.
  $]

=== Martingalas y cálculo de Itô

#proposicion[
  Si $dif X_t = A_t dif t + B_t dif W_t$, con $W_t$ browniano respecto de $PP$, entonces
  $
    X "es martingala respecto de" PP quad <==> quad A_t = 0.
  $
]

#pause

*Idea.* $X_T - X_t = integral_t^T A_s dif s + integral_t^T B_s dif W_s$ y la integral de Itô tiene esperanza nula (semana 12):
$
  EE[X_T - X_t | cal(F)_t] = EE[integral_t^T A_s dif s | cal(F)_t].
$
Esto se anula para todo $T >= t$ si y solo si $A equiv 0$.

#destacado[Martingala $=$ ecuación *sin término en* $dif t$ (sin _drift_).]

=== El precio descontado bajo $QQ$

$
  tilde(S)_t = e^(-r t) S_t = S_0 exp(-sigma^2 / 2 t + sigma W_t^QQ) = f(t, W_t^QQ).
$

#pause

Con $f(t, w) = S_0 e^(-sigma^2 t \/ 2 + sigma w)$: $f_t = -sigma^2 / 2 f$, $f_w = sigma f$, $f_(w w) = sigma^2 f$. Por Itô:
$
  dif tilde(S)_t = (-sigma^2 / 2 + 1 / 2 sigma^2) tilde(S)_t dif t + sigma tilde(S)_t dif W_t^QQ.
$

#pause

#destacado[$ dif tilde(S)_t = sigma tilde(S)_t dif W_t^QQ $ Sin _drift_: $tilde(S)$ es una $QQ$-martingala.]

Por eso $QQ$ se llama también *medida martingala*. Bajo $PP$, en cambio, $dif tilde(S)_t = (mu - r) tilde(S)_t dif t + sigma tilde(S)_t dif W_t$.

=== Ejercicio

#ejercicio[
  + Usando $dif W_t^QQ = dif W_t + lambda dif t$, comprobar que $dif S_t = S_t (r dif t + sigma dif W_t^QQ)$.
  + Comprobar directamente que $EE^QQ [tilde(S)_T | cal(F)_t] = tilde(S)_t$.
]

#pause

*Solución.*
+ $dif S_t = S_t (mu dif t + sigma (dif W_t^QQ - lambda dif t)) = S_t (r dif t + sigma dif W_t^QQ)$, pues $sigma lambda = mu - r$.
+ $tilde(S)_T = tilde(S)_t exp(-sigma^2 / 2 (T - t) + sigma (W_T^QQ - W_t^QQ))$. El segundo factor es independiente de $cal(F)_t$ y, por el ejercicio anterior, tiene esperanza $e^(-sigma^2 (T - t) \/ 2 + sigma^2 (T - t) \/ 2) = 1$.

=== Árboles y tiempo continuo

#align(center, table(
  columns: 3,
  align: (left, center, center),
  table.header[][Árbol binomial][Tiempo continuo],
  [Probabilidad real], [$p$], [$mu$ (en $dif S = S (mu dif t + sigma dif W)$)],
  [Medida de riesgo neutro], [$q = (e^(r Delta t) - d) \/ (u - d)$], [$W^QQ = W + (mu - r) \/ sigma dot t$],
  [Martingala], [$EE^QQ [tilde(S)_(t + Delta t) | tilde(S)_t] = tilde(S)_t$], [$dif tilde(S)_t = sigma tilde(S)_t dif W_t^QQ$],
  [Precio], [$e^(-r T) EE^QQ [H_T]$], [$e^(-r T) EE^QQ [H_T]$],
))

#v(0.3em)

#destacado[Ni $p$ ni $mu$ aparecen en el precio.]

#focus-slide[
  En los árboles, el precio era el coste de replicar. \
  ¿Cómo se replica en tiempo continuo? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: carteras autofinanciadas y la EDP de Black–Scholes.]
]

// ===========================================================================
== Replicación y la EDP de Black–Scholes
// ===========================================================================

=== Recordatorio: autofinanciación en árboles

Una cartera $bold(theta)_t = (theta_t^((1)), theta_t^((2)))$ en el mercado ${S, B}$ tiene valor
$
  V_t = theta_t^((1)) S_t + theta_t^((2)) B_t.
$

#definicion[Cartera autofinanciada (árboles)][
  $
    Delta V_t = bold(theta)_t dot Delta bold(S)_t = theta_t^((1)) Delta S_t + theta_t^((2)) Delta B_t.
  $
]

- Equivale a $bold(S)_t dot Delta bold(theta)_t = 0$: recomponer la cartera *no cuesta nada*.
- El valor cambia solo porque cambian los precios: no se mete ni se saca dinero.

=== Autofinanciación en tiempo continuo

Pasando al límite $Delta t -> 0$:

#definicion[Cartera autofinanciada][
  $
    dif V_t = theta_t^((1)) dif S_t + theta_t^((2)) dif B_t, quad quad dif B_t = r B_t dif t,
  $
  es decir, $V_t = V_0 + integral_0^t theta_s^((1)) dif S_s + integral_0^t theta_s^((2)) dif B_s$.
]

#pause

- ¡Ojo! En general $dif (theta S) != theta dif S$: la condición dice que los términos con $dif theta$ se compensan.
- $bold(theta)_t$ solo puede usar la información hasta $t$: por eso la integral de Itô evalúa en el extremo *izquierdo* (semana 12).

=== Replicar la _call_

Buscamos una cartera autofinanciada con $V_T = (S_T - K)_+$. Sin arbitraje, $C_t = V_t$. Suponemos
$
  C_t = u(t, S_t), quad u "regular".
$

#pause

*Por Itô*, con $dif S_t = mu S_t dif t + sigma S_t dif W_t$ y $(dif S_t)^2 = sigma^2 S_t^2 dif t$:
$
  dif C_t = ((partial u) / (partial t) + mu S_t (partial u) / (partial s) + 1 / 2 sigma^2 S_t^2 (partial^2 u) / (partial s^2)) dif t + sigma S_t (partial u) / (partial s) dif W_t.
$

#pause

*Por autofinanciación*:
$
  dif C_t = theta_t^((1)) dif S_t + theta_t^((2)) dif B_t = (theta_t^((1)) mu S_t + theta_t^((2)) r B_t) dif t + theta_t^((1)) sigma S_t dif W_t.
$

=== Identificar coeficientes

*Términos en $dif W_t$* (el riesgo):
$
  theta_t^((1)) sigma S_t = sigma S_t (partial u) / (partial s)
  quad ==> quad
  theta_t^((1)) = (partial u) / (partial s) (t, S_t) quad "(la delta)".
$

#pause

*Términos en $dif t$*, usando $theta_t^((2)) B_t = C_t - theta_t^((1)) S_t = u - S_t u_s$:
$
  u_t + cancel(mu S_t u_s) + 1 / 2 sigma^2 S_t^2 u_(s s) = cancel(mu S_t u_s) + r (u - S_t u_s).
$

#pause

#destacado[¡$mu$ se cancela! Queda una ecuación en la que solo intervienen $r$ y $sigma$.]

=== La EDP de Black–Scholes

#teorema[Ecuación de Black–Scholes][
  Si $C_t = u(t, S_t)$ se replica con una cartera autofinanciada, entonces
  $
    cases(
      display((partial u) / (partial t) + 1 / 2 sigma^2 s^2 (partial^2 u) / (partial s^2) + r s (partial u) / (partial s) - r u = 0) & quad t in [0, T] "y" s > 0,
      u(T, s) = (s - K)_+,
    )
  $
  y la cartera replicante es $theta_t^((1)) = u_s (t, S_t)$, $theta_t^((2)) = (u - S_t u_s) \/ B_t$.
]

- La solución es la fórmula de Black–Scholes (semana 14, vía 3).
- Para otro derivado europeo de pago $h(S_T)$: misma EDP con $u(T, s) = h(s)$.

=== Otra mirada: una cartera sin riesgo

Vendemos la _call_ y compramos $Delta = u_s$ acciones: $Pi_t = -C_t + Delta S_t$.

#pause

Con $Delta$ fijo en $[t, t + dif t]$ y por Itô:
$
  dif Pi_t = -dif C_t + Delta dif S_t = -(u_t + 1 / 2 sigma^2 S_t^2 u_(s s)) dif t + underbrace((Delta - u_s), = 0) sigma S_t dif W_t.
$

#pause

Sin riesgo y sin arbitraje, debe rendir como el bono: $dif Pi_t = r Pi_t dif t$. Entonces
$
  -(u_t + 1 / 2 sigma^2 s^2 u_(s s)) = r (-u + s u_s)
  quad <==> quad
  u_t + 1 / 2 sigma^2 s^2 u_(s s) + r s u_s - r u = 0.
$

#destacado[Es la misma idea que en el modelo de un periodo: la cobertura *elimina* el riesgo.]

=== La cartera delta de la _call_

Con $tau = T - t$ y $u(t, s) = s op("N")(d_1) - K e^(-r tau) op("N")(d_2)$, donde $d_(1,2) = (log(s \/ K) + (r plus.minus sigma^2 \/ 2) tau) \/ (sigma sqrt(tau))$:

$
  theta_t^((1)) = (partial u) / (partial s) = op("N")(d_1) in (0, 1),
  quad quad
  theta_t^((2)) B_t = u - S_t u_s = -K e^(-r tau) op("N")(d_2) < 0.
$

#pause

#destacado[Replicar la _call_ $=$ tener $op("N")(d_1)$ acciones, \ financiadas con un préstamo de $K e^(-r tau) op("N")(d_2)$.]

#observacion[Como en el modelo de un periodo, donde $theta^((1)) = (C_u - C_d) \/ ((u - d) S_0) in [0, 1]$ y $theta^((2)) <= 0$.]

=== Ejemplo numérico

#ejemplo[$S_0 = K = 100$, $r = 0.05$, $sigma = 0.2$, $T = 1$: $d_1 = 0.35$, $d_2 = 0.15$.]

#table(
  columns: 3,
  align: (left, right, right),
  table.header[Posición][Cantidad][Valor en $t = 0$],
  [Acciones], [$theta_0^((1)) = op("N")(0.35) approx 0.6368$], [$63.68$],
  [Bono (préstamo)], [$-K e^(-r T) op("N")(0.15)$], [$-53.23$],
  [Cartera replicante], [], [$10.45 = C_0$],
)

#pause

Si $S$ sube de $100$ a $101$ al instante: la cartera gana $0.637$; la _call_ pasa a valer $11.097$ (sube $0.646$).

#nota[La diferencia, $approx 0.009 approx 1/2 u_(s s) (Delta S)^2$, se debe a la curvatura de $u$ (la _gamma_): por eso hay que *rebalancear* continuamente.]

=== Cobertura dinámica

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  {
    let ss = lq.linspace(60, 140, num: 161)
    grafica(
      width: 10cm,
      height: 6.5cm,
      xlabel: $S_t$,
      ylabel: [$Delta = op("N")(d_1)$],
      ylim: (-0.03, 1.03),
      lq.plot(ss, ss.map(s => _delta(s, 100, 0.05, 0.2, 1)), mark: none, stroke: 1.5pt, label: $tau = 1$),
      lq.plot(ss, ss.map(s => _delta(s, 100, 0.05, 0.2, 0.25)), mark: none, stroke: 1.5pt, label: $tau = 0.25$),
      lq.plot(ss, ss.map(s => _delta(s, 100, 0.05, 0.2, 0.01)), mark: none, stroke: 1.5pt, label: $tau = 0.01$),
    )
  },
  [
    #set text(size: 0.9em)
    #set par(justify: false)
    $K = 100$, $r = 0.05$, $sigma = 0.2$.

    - La delta cambia con $S_t$ y con $t$: hay que recomponer la cartera *continuamente*.
    - Cerca del vencimiento, $Delta -> 1$ si $S_t > K$ y $Delta -> 0$ si $S_t < K$.
    - En la práctica se rebalancea a intervalos discretos y con comisiones (_bid_/_ask_): la cobertura no es perfecta.
  ],
)

=== Ejercicio

#ejercicio[
  + Usando $s op("N")'(d_1) = K e^(-r tau) op("N")'(d_2)$ (semana 14), comprobar que $(partial u) / (partial s) = op("N")(d_1)$.
  + Comprobar que $u(t, s) = s - K e^(-r (T - t))$ resuelve la EDP de Black–Scholes. ¿Qué derivado representa?
]

#pause

*Solución.*
+ $(partial d_1) / (partial s) = (partial d_2) / (partial s) = 1 / (s sigma sqrt(tau))$, luego $u_s = op("N")(d_1) + (s op("N")'(d_1) - K e^(-r tau) op("N")'(d_2)) (partial d_1) / (partial s) = op("N")(d_1)$.
+ $u_t = -r K e^(-r tau)$, $u_s = 1$, $u_(s s) = 0$: $-r K e^(-r tau) + r s - r (s - K e^(-r tau)) = 0$. Con $u(T, s) = s - K$ es un contrato a plazo con precio $K$; por la paridad, $u = C - P$.

=== Resumen

- Autofinanciación en continuo: $dif V_t = theta_t^((1)) dif S_t + theta_t^((2)) dif B_t$.
- $C_t = u(t, S_t)$ + Itô + autofinanciación:
  - términos en $dif W_t$: $theta^((1)) = u_s$ (la delta);
  - términos en $dif t$: la EDP de Black–Scholes.
- $mu$ se cancela: la cobertura elimina el riesgo, que es lo único que dependía de $mu$.
- _Call_: $op("N")(d_1)$ acciones y un préstamo de $K e^(-r tau) op("N")(d_2)$.

#focus-slide[
  Con un activo, el riesgo se cubre con el propio activo. \
  ¿Y si hay varios activos con riesgo, correlacionados? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: correlación, diversificación y cierre del curso.]
]

// ===========================================================================
== Correlación, diversificación y cierre
// ===========================================================================

=== Sistemas de activos

$n$ activos con riesgo, cada uno un browniano geométrico:
$
  dif S_t^((i)) = mu^((i)) S_t^((i)) dif t + sigma^((i)) S_t^((i)) dif W_t^((i)), quad i = 1, dots, n,
$
con solución
$
  log S_t^((i)) = log S_0^((i)) + (mu^((i)) - (sigma^((i)))^2 / 2) t + sigma^((i)) W_t^((i)).
$

#pause

- Cada $W^((i))$ es un browniano, pero *no tienen por qué ser independientes*: una subida del petróleo afecta a muchas empresas a la vez.
- $bold(W)_t = (W_t^((1)), dots, W_t^((n)))$ es un *browniano multidimensional* con componentes correlacionadas.

=== Correlación de los brownianos

Para los incrementos $Delta W^((i)) = W_(t + h)^((i)) - W_t^((i))$, de varianza $h$:
$
  corr(Delta W^((i)), Delta W^((j)))
  = EE[Delta W^((i)) Delta W^((j))] / sqrt(var(Delta W^((i))) var(Delta W^((j))))
  = EE[Delta W^((i)) Delta W^((j))] / h =: rho^((i j)).
$

Suponemos que no depende de $t$ ni de $h$. En cálculo de Itô:

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  destacado[$ dif W_t^((i)) dif W_t^((j)) = rho^((i j)) dif t $],
  table(
    columns: 3,
    align: center,
    table.header[$times$][$dif t$][$dif W_t^((j))$],
    [$dif t$], [$0$], [$0$],
    [$dif W_t^((i))$], [$0$], [$rho^((i j)) dif t$],
  ),
)

Con $rho^((i i)) = 1$ recuperamos $(dif W_t)^2 = dif t$.

=== Correlación de los log-rendimientos

$
  log S_(t + h)^((i)) - log S_t^((i)) = (mu^((i)) - (sigma^((i)))^2 / 2) h + sigma^((i)) (W_(t + h)^((i)) - W_t^((i))).
$

La primera parte es determinista (la media). Por tanto
$
  cov(log S_(t + h)^((i)) - log S_t^((i)), log S_(t + h)^((j)) - log S_t^((j))) = sigma^((i)) sigma^((j)) rho^((i j)) h,
$
y como $sqrt(var(log S_(t + h)^((i)) - log S_t^((i)))) = sigma^((i)) sqrt(h)$:

#destacado[$ rho^((i j)) = corr(log S_(t + h)^((i)) - log S_t^((i)), thick log S_(t + h)^((j)) - log S_t^((j))). $]

=== Estimación con datos de mercado

Con precios de cierre en $t_k = k Delta t$: $X_k = Delta log S^((i))$, $Y_k = Delta log S^((j))$ y
$
  hat(rho)^((i j)) = (sum_k (X_k - overline(X)) (Y_k - overline(Y))) / sqrt(sum_k (X_k - overline(X))^2 sum_k (Y_k - overline(Y))^2).
$

#notebook("stock-correlation.jl")[Comprobando la correlación en el mercado]

#pause

#ejercicio[
  El notebook calcula `cor(S1, S2)` con los *precios*. Modificarlo para usar los incrementos de $log S$. ¿Cambia el resultado? ¿Por qué dos precios con tendencia creciente parecen muy correlacionados aunque sus rendimientos no lo estén?
]

=== Varianza de una cartera

Cartera con $theta^((i))$ unidades de cada activo: $dif V_t = sum_i theta^((i)) dif S_t^((i))$. Por la tabla de Itô,
$
  (dif V_t)^2 = sum_(i, j) theta^((i)) theta^((j)) dif S_t^((i)) dif S_t^((j))
  = sum_(i, j) (theta^((i)) S_t^((i))) (theta^((j)) S_t^((j))) sigma^((i)) sigma^((j)) rho^((i j)) dif t.
$

#pause

Con los *pesos* $w_i = theta^((i)) S_t^((i)) \/ V_t$ (fracción del capital en el activo $i$, $sum_i w_i = 1$):
#destacado[$
  ((dif V_t) / V_t)^2 = sigma_V^2 dif t, quad quad
  sigma_V^2 = bold(w)^trans Sigma bold(w), quad quad
  Sigma_(i j) = sigma^((i)) sigma^((j)) rho^((i j)).
$]

$Sigma$ es la matriz de covarianzas de los log-rendimientos (por unidad de tiempo): simétrica y semidefinida positiva.

=== Dos activos

Con pesos $w$ y $1 - w$:
$
  sigma_V^2 (w) = w^2 sigma_1^2 + 2 w (1 - w) rho sigma_1 sigma_2 + (1 - w)^2 sigma_2^2.
$

- $rho = 1$: $sigma_V = w sigma_1 + (1 - w) sigma_2$. *No* hay diversificación.
- $rho < 1$: $sigma_V < w sigma_1 + (1 - w) sigma_2$ si $0 < w < 1$. El riesgo se *diversifica*.
- $rho = -1$: $sigma_V = |w sigma_1 - (1 - w) sigma_2|$, que se anula en $w = sigma_2 \/ (sigma_1 + sigma_2)$.

#pause

#ejercicio[Comprobar que la cartera de *mínima varianza* es
  $
    w^* = (sigma_2^2 - rho sigma_1 sigma_2) / (sigma_1^2 + sigma_2^2 - 2 rho sigma_1 sigma_2).
  $]

=== La volatilidad en función del peso

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let ws = lq.linspace(0, 1, num: 101)
    grafica(
      width: 10cm,
      height: 6.5cm,
      xlabel: [$w$ (peso del activo 1)],
      ylabel: $sigma_V$,
      ylim: (0, 0.31),
      ..(-1, -0.5, 0, 0.5, 1).map(c => lq.plot(
        ws,
        ws.map(w => _vol-cartera(w, 0.2, 0.3, c)),
        mark: none,
        stroke: 1.5pt,
        label: $rho = #c$,
      )),
    )
  },
  [
    #set text(size: 0.9em)
    #set par(justify: false)
    $sigma_1 = 20 %$, $sigma_2 = 30 %$.

    - Con $rho = 1$ la volatilidad es la media ponderada: una recta.
    - Cuanto menor es $rho$, más se curva hacia abajo.
    - Con $rho = -1$ se llega a $sigma_V = 0$: una cartera *sin riesgo*.
  ],
)

=== Ejemplo numérico

#ejemplo[$sigma_1 = 20 %$, $sigma_2 = 30 %$. ¿Cuánto riesgo podemos quitar mezclando?]

#align(center, table(
  columns: 4,
  align: center,
  table.header[$rho$][$sigma_V (w = 1\/2)$][$w^*$][$sigma_V (w^*)$],
  [$-1$], [$5.0 %$], [$0.600$], [$0$],
  [$-0.5$], [$13.2 %$], [$0.632$], [$11.9 %$],
  [$0$], [$18.0 %$], [$0.692$], [$16.6 %$],
  [$0.5$], [$21.8 %$], [$0.857$], [$19.6 %$],
))

#pause

Con $rho = 0$: $sigma_V (1\/2) = sqrt(1/4 dot 0.04 + 1/4 dot 0.09) = sqrt(0.0325) approx 18.0 %$. \
¡Añadir un activo *más* arriesgado (30 %) *reduce* el riesgo por debajo del 20 %!

=== Diversificación con $n$ activos

$n$ activos con la misma $sigma$, la misma correlación $rho$ y pesos iguales $w_i = 1\/n$:
$
  sigma_V^2 = sum_i 1 / n^2 sigma^2 + sum_(i != j) 1 / n^2 rho sigma^2 = sigma^2 (1 / n + (1 - 1 / n) rho)
  ->_(n -> oo) rho sigma^2.
$

#pause

- $rho = 0$: $sigma_V = sigma \/ sqrt(n) -> 0$.
- $rho > 0$: $sigma_V -> sigma sqrt(rho)$: *riesgo sistemático*, que no se puede diversificar.

#align(center, table(
  columns: 5,
  align: center,
  table.header[$sigma_V$ con $sigma = 20 %$][$n = 1$][$n = 10$][$n = 100$][$n -> oo$],
  [$rho = 0$], [$20 %$], [$6.3 %$], [$2.0 %$], [$0$],
  [$rho = 0.3$], [$20 %$], [$12.2 %$], [$11.1 %$], [$11.0 %$],
))

=== Optimización de carteras

Si además conocemos las rentabilidades esperadas $bold(mu) = (mu^((1)), dots, mu^((n)))$:

#destacado[$
  min_(bold(w)) bold(w)^trans Sigma bold(w)
  quad "sujeto a" quad
  bold(w)^trans bold(mu) = m, quad bold(w)^trans bold(1) = 1.
$]

- Problema de Markowitz (1952): para cada rentabilidad objetivo $m$, la cartera de menor riesgo.
- Las soluciones forman la *frontera eficiente*.
- Existe toda una teoría de optimización de carteras, en la que no entraremos.

#nota[Ojo: estimar $bold(mu)$ con datos es mucho más difícil que estimar $Sigma$.]

=== Cierre: el mapa del curso

#{
  set text(size: 0.85em)
  align(center, table(
    columns: 4,
    align: (left, center, center, center),
    table.header[][Un periodo (sem. 5–7)][Árbol (sem. 8–10)][Continuo (sem. 11–15)],
    [Activo], [$S_T in {u S_0, d S_0}$], [$S_(t + Delta t) in {u S_t, d S_t}$], [$dif S = S (mu dif t + sigma dif W)$],
    [No arbitraje], [$d < e^(r T) < u$], [$d < e^(r Delta t) < u$], [existe $QQ$ (Girsanov)],
    [Medida $QQ$], [$q = (e^(r T) - d) \/ (u - d)$], [$q$ en cada paso], [$W^QQ = W + lambda t$],
    [Precio], [$e^(-r T) EE^QQ [H_T]$], [$e^(-r T) EE^QQ [H_T]$], [$e^(-r T) EE^QQ [H_T]$],
    [Cobertura], [$theta^((1)) = (C_u - C_d) \/ ((u - d) S_0)$], [$theta^((1))$ en cada nodo], [$theta^((1)) = u_s$ (delta)],
    [_Call_], [una ecuación lineal], [$S_0 op("B")(a; N, rho) - K e^(-r T) op("B")(a; N, q)$], [$S_0 op("N")(d_1) - K e^(-r T) op("N")(d_2)$],
  ))
}

#v(0.3em)
Semanas 1–4: interés, bonos e instrumentos; de ahí el bono $B_t = e^(r t)$ y el descuento $e^(-r T)$.

=== Las ideas que se repiten

+ *No arbitraje* $=>$ dos productos con el mismo pago tienen el mismo precio.
+ *Replicación:* precio $=$ coste de la cartera autofinanciada que reproduce el pago.
+ *Medida de riesgo neutro:* ese coste es $e^(-r T) EE^QQ [H_T]$, con $tilde(S)$ martingala bajo $QQ$.
+ *La probabilidad real no importa:* ni $p$ ni $mu$ aparecen en el precio.
+ *Del discreto al continuo:* pasos de tamaño $sqrt(Delta t)$, TCL, browniano, Itô.
+ *Contraste con datos:* log-normalidad (aproximada), volatilidad implícita, correlaciones.

=== Para seguir aprendiendo

- *Teoría:* martingalas y teorema de Girsanov; teorema fundamental de valoración en tiempo continuo.
- *Más derivados:* opciones americanas en tiempo continuo (problemas de frontera libre), exóticas.
- *Más allá de Black–Scholes:* volatilidad estocástica, saltos, modelos que reproducen la sonrisa.
- *Carteras:* Markowitz, frontera eficiente, CAPM.
- *Numérica:* Monte Carlo, diferencias finitas para la EDP.

#nota[Referencias de las notas: Björk, _Arbitrage Theory in Continuous Time_; Etheridge, _A Course in Financial Calculus_; Evans, _An Introduction to Stochastic Differential Equations_; Gatheral, _The Volatility Surface_.]

#focus-slide[
  De lanzar una moneda \
  a la fórmula de Black–Scholes. #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[¡Gracias! ¿Preguntas?]
]

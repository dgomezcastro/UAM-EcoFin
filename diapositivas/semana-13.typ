// LTeX: language=es
#import "tema.typ": *

// ---------------------------------------------------------------------------
// Utilidades de esta semana
// ---------------------------------------------------------------------------

// Generador congruencial lineal (constantes de Numerical Recipes) y
// Box-Muller: las trayectorias de las gráficas son reproducibles.
#let _m = 4294967296
#let _lcg(x) = calc.rem(1664525 * x + 1013904223, _m)

// `n` muestras independientes de una Normal(0, 1).
#let _normales(semilla, n) = {
  let x = semilla
  let res = ()
  while res.len() < n {
    x = _lcg(x)
    let u1 = (x + 0.5) / _m
    x = _lcg(x)
    let u2 = (x + 0.5) / _m
    let r = calc.sqrt(-2 * calc.ln(u1))
    res.push(r * calc.cos(2 * calc.pi * u2))
    res.push(r * calc.sin(2 * calc.pi * u2))
  }
  res.slice(0, n)
}

// Sumas parciales, empezando en 0.
#let _acumular(xs) = {
  let s = (0.0,)
  for x in xs { s.push(s.last() + x) }
  s
}

// Trayectoria browniana en la malla k T / n, k = 0, ..., n.
#let _browniano(semilla, n, T: 1.0) = _acumular(_normales(semilla, n).map(z => z * calc.sqrt(T / n)))

// Movimiento browniano geométrico exacto sobre una trayectoria `w` (malla uniforme en [0, T]).
#let _gbm-exacto(w, S0, mu, sigma, T: 1.0) = {
  let n = w.len() - 1
  range(n + 1).map(k => S0 * calc.exp((mu - sigma * sigma / 2) * k * T / n + sigma * w.at(k)))
}

// Euler-Maruyama para el GBM con `N` pasos, usando los incrementos de la trayectoria fina `w`.
#let _gbm-em(w, N, S0, mu, sigma, T: 1.0) = {
  let paso = calc.div-euclid(w.len() - 1, N)
  let dt = T / N
  let S = (S0,)
  for k in range(N) {
    let dW = w.at((k + 1) * paso) - w.at(k * paso)
    S.push(S.last() * (1 + mu * dt + sigma * dW))
  }
  S
}

= Ecuaciones diferenciales estocásticas

#notebook("euler-maruyama.jl")[El método numérico de Euler--Maruyama]

// ===========================================================================
== EDEs y la ecuación sin _drift_
// ===========================================================================

=== ¿Dónde estamos?

La semana pasada construimos la integral de Itô y su regla de la cadena:

#destacado[
  Si $dif X_t = A_t dif t + B_t dif W_t$ y $Y_t = u(t, X_t)$,
  $
    dif Y_t = ((partial u) / (partial t) + A_t (partial u) / (partial x) + B_t^2 / 2 (partial^2 u) / (partial x^2)) dif t + B_t (partial u) / (partial x) dif W_t .
  $
]

#pause

Esta semana la usamos para *resolver* ecuaciones: hallar $X_t$ a partir de $dif X_t$.

=== Ecuaciones diferenciales estocásticas

#definicion[Ecuación diferencial estocástica (EDE)][
  $
    dif X_t = a(t, X_t) dif t + b(t, X_t) dif W_t, quad X_0 "dado",
  $
  es decir, $X_t = X_0 + integral_0^t a(s, X_s) dif s + integral_0^t b(s, X_s) dif W_s$ para todo $t$.
]

- $a$ es la *deriva* (_drift_): la tendencia.
- $b$ es la *difusión* (o volatilidad): la intensidad del ruido.
- Si $b = 0$ es una ecuación diferencial ordinaria.

=== Existencia y unicidad

#teorema[Existencia y unicidad][
  Si $a$ y $b$ son lipschitzianas en $x$,
  $
    |a(t, x) - a(t, y)| + |b(t, x) - b(t, y)| <= L |x - y|,
  $
  la EDE tiene una única solución.
]

- Es el análogo del teorema de Picard para EDOs.
- Solo lo mencionamos: ver Evans (2013).
- Algunas EDEs admiten resolución *analítica*. Para el resto, métodos *numéricos* (clase 3).

=== Ejemplos

#table(
  columns: 3,
  align: (left, center, center),
  inset: (x: 1em, y: 0.5em),
  table.header[Ecuación][$a(t, x)$][$b(t, x)$],
  [Movimiento browniano $W_t$], [$0$], [$1$],
  [Browniano con deriva], [$mu$], [$sigma$],
  [Ecuación sin _drift_], [$0$], [$g(t) x$],
  [Browniano geométrico], [$mu x$], [$sigma x$],
  [Puente browniano], [$-x \/ (1 - t)$], [$1$],
)

#pause

*Estrategia.* Como con las EDOs: buscar un cambio de variable $Y_t = u(t, X_t)$ tal que el lado derecho de $dif Y_t$ no dependa de $Y_t$, e integrar.

=== Ejemplo: coeficientes constantes

#ejemplo[
  $dif X_t = mu dif t + sigma dif W_t$, con $X_0$ dado.

  El lado derecho no depende de $X_t$: basta integrar,
  $
    X_t = X_0 + integral_0^t mu dif s + integral_0^t sigma dif W_s = X_0 + mu t + sigma W_t .
  $
]

#pause

- Es el browniano con deriva de la semana 11.
- $X_t tilde Normal(X_0 + mu t, sigma^2 t)$.

=== Ejercicio: ecuación sin _drift_

#ejercicio[Ecuación sin _drift_][
  Considerar el problema de valor inicial
  $
    dif X_t = g(t) X_t dif W_t quad "para" t > 0, quad quad X_0 = 1.
  $
  + Utilizar cálculo de Itô para escribir la ecuación de $log X_t$.
  + Deducir que la solución viene dada por
    $
      X_t = exp(-1/2 integral_0^t g(s)^2 dif s + integral_0^t g(s) dif W_s).
    $
]

=== Solución: la ecuación de $log X_t$

Aplicamos la regla de Itô con $A_t = 0$, $B_t = g(t) X_t$ y $u(x) = log x$:
$
  (partial u) / (partial t) = 0, quad quad (partial u) / (partial x) = 1 / x, quad quad (partial^2 u) / (partial x^2) = -1 / x^2 .
$

#pause

$
  dif (log X_t) & = (0 + 0 + (g(t)^2 X_t^2) / 2 dot (-1 / X_t^2)) dif t + g(t) X_t dot 1 / X_t dif W_t \
  & = -1 / 2 g(t)^2 dif t + g(t) dif W_t .
$

#pause

#destacado[El lado derecho ya no depende de $X_t$: podemos integrar.]

=== Solución: integración

Integrando entre $0$ y $t$, con $log X_0 = log 1 = 0$:
$
  log X_t = -1 / 2 integral_0^t g(s)^2 dif s + integral_0^t g(s) dif W_s .
$

#pause

#destacado[
  $
    X_t = exp(-1 / 2 integral_0^t g(s)^2 dif s + integral_0^t g(s) dif W_s).
  $
]

#pause

*Caso $g = sigma$ constante:* $quad X_t = e^(sigma W_t - sigma^2 t \/ 2)$. Con $sigma = 1$ es el ejercicio de la semana pasada.

=== La media de $X_t$

Dos formas de ver que $EE[X_t] = 1$:

+ En forma integral, $X_t = 1 + integral_0^t g(s) X_s dif W_s$, y la integral de Itô tiene media cero.
#pause
+ Si $g$ es determinista, $integral_0^t g dif W_s tilde Normal(0, v)$ con $v = integral_0^t g^2 dif s$ (isometría). Por la media de la log-normal,
  $
    EE[X_t] = EE[e^(-v\/2 + Normal(0, v))] = e^(-v\/2 + v\/2) = 1 .
  $

#observacion[Sin el término $-1/2 integral g^2$ la media *crecería*: es la corrección de Itô.]

=== Ejemplo numérico

#ejemplo[
  $g = sigma = 0.5$ y $t = 1$: $quad X_1 = exp(0.5 thin W_1 - 0.125)$.
  - Media: $EE[X_1] = 1$.
  - Mediana: $e^(-0.125) approx 0.8825$.
  - $PP(X_1 < 1) = PP(0.5 thin W_1 < 0.125) = PP(W_1 < 0.25) = Phi(0.25) approx 0.599$.
]

#pause

#destacado[La media es $1$, pero el $60%$ de las trayectorias acaba *por debajo* de $1$.]

Unas pocas trayectorias muy grandes compensan a la mayoría.

=== Resumen

- EDE: $dif X_t = a(t, X_t) dif t + b(t, X_t) dif W_t$, en forma integral.
- Coeficientes lipschitzianos $=>$ existe una única solución.
- Método: un cambio de variable $u(t, X_t)$ y la regla de Itô.
- Ecuación sin _drift_: $X_t = exp(-1/2 integral_0^t g^2 dif s + integral_0^t g dif W_s)$, con media $1$.

#focus-slide[
  ¿Y si añadimos deriva? \
  $dif S_t = S_t (mu dif t + sigma dif W_t)$ #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: el movimiento browniano geométrico.]
]

// ===========================================================================
== El movimiento browniano geométrico
// ===========================================================================

=== Un modelo para los precios

Queremos que la *rentabilidad* en cada intervalo sea deriva más ruido:
$
  (S_(t + Delta t) - S_t) / S_t = mu Delta t + sigma (W_(t + Delta t) - W_t).
$

- $mu$: rentabilidad esperada por unidad de tiempo.
- $sigma > 0$: volatilidad.

#pause

#definicion[Movimiento browniano geométrico][
  Es la solución de
  $
    dif S_t = S_t (mu dif t + sigma dif W_t), quad S_0 > 0 .
  $
]

=== Un error tentador

Con cálculo *clásico*: $dif (log S) = (dif S) \/ S$, luego
$
  dif (log S_t) = mu dif t + sigma dif W_t
  quad ==> quad
  S_t = S_0 e^(mu t + sigma W_t) .
$

#pause

#text(fill: rojo)[*Incorrecto.*] Falta el término de Itô $1/2 B_t^2 thin partial_(x x) u$, que *no* es despreciable porque $(dif W_t)^2 = dif t$.

#pause

#ejercicio[Movimiento browniano geométrico][
  + Usar la regla de Itô para probar que $dif log S_t = (mu - sigma^2 \/ 2) dif t + sigma dif W_t$.
  + Integrar para deducir que $S_t = S_0 exp((mu - sigma^2 \/ 2) t + sigma W_t)$ es la única solución.
]

=== Paso 1: la ecuación de $log S_t$

Regla de Itô con $A_t = mu S_t$, $B_t = sigma S_t$ y $u(x) = log x$:
$
  (partial u) / (partial t) = 0, quad quad (partial u) / (partial x) = 1 / x, quad quad (partial^2 u) / (partial x^2) = -1 / x^2 .
$

#pause

$
  dif (log S_t) = (0 + mu S_t dot 1 / S_t + (sigma^2 S_t^2) / 2 dot (-1 / S_t^2)) dif t + sigma S_t dot 1 / S_t dif W_t .
$

#destacado[
  $
    dif (log S_t) = (mu - sigma^2 / 2) dif t + sigma dif W_t .
  $
]

=== Paso 2: integrar

El lado derecho tiene coeficientes constantes. Integrando entre $0$ y $t$:
$
  log S_t - log S_0 = (mu - sigma^2 / 2) t + sigma W_t .
$

#pause

#destacado[
  $
    S_t = S_0 exp((mu - sigma^2 / 2) t + sigma W_t)
  $
]

#pause

*Unicidad.* $a(t, x) = mu x$ y $b(t, x) = sigma x$ son lipschitzianas (con $L = |mu| + sigma$): no hay otra solución.

=== Paso 3: comprobación directa

Sea $u(t, x) = S_0 exp((mu - sigma^2 \/ 2) t + sigma x)$, de modo que $S_t = u(t, W_t)$. Ahora $X_t = W_t$, es decir, $A = 0$ y $B = 1$:
$
  (partial u) / (partial t) = (mu - sigma^2 / 2) u, quad quad
  (partial u) / (partial x) = sigma u, quad quad
  (partial^2 u) / (partial x^2) = sigma^2 u .
$

#pause

Por la regla de Itô:
$
  dif S_t = ((mu - sigma^2 / 2) + 0 + 1 / 2 sigma^2) S_t dif t + sigma S_t dif W_t
  = S_t (mu dif t + sigma dif W_t). space checkmark
$

=== Distribución de $S_t$

Como $W_t tilde Normal(0, t)$:
$
  log S_t tilde Normal(log S_0 + (mu - sigma^2 / 2) t, thin sigma^2 t) .
$

#destacado[$S_t$ es *log-normal*.]

#pause

Con $EE[e^Y] = e^(m + v\/2)$ si $Y tilde Normal(m, v)$:
$
  EE[S_t] = S_0 e^((mu - sigma^2\/2) t + sigma^2 t \/ 2) = S_0 e^(mu t),
  quad quad
  "mediana"(S_t) = S_0 e^((mu - sigma^2\/2) t) .
$

$mu$ es la rentabilidad *media*; $mu - sigma^2 \/ 2$, la *típica*.

=== Ejercicio

#ejercicio[
  Comprobar $EE[S_t] = S_0 e^(mu t)$ sin usar la log-normal: tomar esperanzas en la forma integral
  $
    S_t = S_0 + integral_0^t mu S_s dif s + integral_0^t sigma S_s dif W_s .
  $
]

#pause

*Solución.* Sea $m(t) = EE[S_t]$. La integral de Itô tiene media cero:
$
  m(t) = S_0 + mu integral_0^t m(s) dif s
  quad ==> quad
  m'(t) = mu m(t), quad m(0) = S_0 .
$
Luego $m(t) = S_0 e^(mu t)$. #h(0.3em) $checkmark$

=== Ejemplo numérico

#ejemplo[
  $S_0 = 100$, $mu = 0.08$, $sigma = 0.3$, $t = 1$. Entonces $mu - sigma^2 \/ 2 = 0.08 - 0.045 = 0.035$.
  - $EE[S_1] = 100 e^(0.08) approx 108.33$.
  - Mediana: $100 e^(0.035) approx 103.56$.
  - $PP(S_1 > 100) = PP(0.035 + 0.3 thin W_1 > 0) = Phi(0.035 \/ 0.3) approx Phi(0.117) approx 0.546$.
  - $PP(S_1 > EE[S_1]) = PP(0.3 thin W_1 > 0.045) = 1 - Phi(0.15) approx 0.440$.
]

#pause

Menos de la mitad de las trayectorias supera la media.

=== Trayectorias

#grid(
  columns: (2fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let N = 250
    let (S0, mu, sigma) = (100, 0.08, 0.3)
    let ts = range(N + 1).map(k => k / N)
    set grid(row-gutter: 0.35em)
    grafica(
      width: 12cm,
      height: 7.5cm,
      xlabel: $t$,
      ylabel: $S_t$,
      ..(3, 11, 17, 29, 41).map(s => lq.plot(ts, _gbm-exacto(_browniano(s, N), S0, mu, sigma), mark: none, stroke: 0.9pt)),
      lq.plot(ts, ts.map(t => S0 * calc.exp(mu * t)), mark: none, stroke: (paint: rojo, thickness: 1.8pt, dash: "dashed"), label: [media]),
      lq.plot(ts, ts.map(t => S0 * calc.exp((mu - sigma * sigma / 2) * t)), mark: none, stroke: (paint: tinta, thickness: 1.5pt, dash: "dotted"), label: [mediana]),
    )
  },
  [
    $S_0 = 100$, $mu = 0.08$, $sigma = 0.3$, con $250$ pasos («días»).

    Siempre positivas, y con fluctuaciones *proporcionales* al nivel.
  ],
)

=== ¿Por qué $mu - sigma^2 \/ 2$?

#ejemplo[
  Un activo sube un $10%$ y después baja un $10%$:
  $
    1.1 times 0.9 = 0.99 < 1 .
  $
  La rentabilidad media es $0$, pero el capital *decrece*.
]

#pause

- La volatilidad «frena» el crecimiento compuesto: $quad log(1 + x) approx x - x^2 \/ 2$.
- Por eso la tasa típica de crecimiento es $mu - sigma^2 \/ 2 < mu$.
- Si $0 < mu < sigma^2 \/ 2$, la mediana *decrece* aunque la media crezca.

=== Resumen

- Browniano geométrico: $dif S_t = S_t (mu dif t + sigma dif W_t)$.
- Itô con $u = log x$: $dif (log S_t) = (mu - sigma^2 \/ 2) dif t + sigma dif W_t$.
- Solución única: $S_t = S_0 exp((mu - sigma^2 \/ 2) t + sigma W_t)$, log-normal.
- $EE[S_t] = S_0 e^(mu t)$; mediana $S_0 e^((mu - sigma^2\/2) t)$.

#focus-slide[
  ¿Y si no sabemos resolver la EDE? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: puente browniano y el método de Euler--Maruyama.]
]

// ===========================================================================
== Puente browniano y resolución numérica
// ===========================================================================

=== El puente browniano

Un proceso estocástico con $B_0 = B_1 = 0$. Se obtiene resolviendo
$
  dif B_t = - B_t / (1 - t) dif t + dif W_t, quad B_0 = 0, quad t in [0, 1).
$

- La deriva empuja hacia $0$, cada vez con más fuerza cuando $t -> 1$.

#ejercicio[Puente browniano][
  Usar la regla de la cadena de Itô para deducir que
  $
    B_t = (1 - t) integral_0^t 1 / (1 - s) dif W_s .
  $
]

=== Solución

Probamos $Y_t = u(t, B_t)$ con $u(t, x) = x \/ (1 - t)$. Aquí $A_t = -B_t \/ (1 - t)$ y el coeficiente de $dif W_t$ es $1$:
$
  (partial u) / (partial t) = x / (1 - t)^2, quad quad (partial u) / (partial x) = 1 / (1 - t), quad quad (partial^2 u) / (partial x^2) = 0 .
$

#pause

$
  dif Y_t = (B_t / (1 - t)^2 - B_t / (1 - t) dot 1 / (1 - t) + 0) dif t + 1 / (1 - t) dif W_t = 1 / (1 - t) dif W_t .
$

#pause

Integrando, con $Y_0 = 0$: $quad Y_t = integral_0^t 1 / (1 - s) dif W_s$, es decir,
#destacado[
  $
    B_t = (1 - t) integral_0^t 1 / (1 - s) dif W_s .
  $
]

=== Varianza del puente

El integrando es determinista: por la isometría de Itô, $EE[B_t] = 0$ y
$
  var(B_t) = (1 - t)^2 integral_0^t (dif s) / (1 - s)^2 = (1 - t)^2 (1 / (1 - t) - 1) = t (1 - t) .
$

#pause

#grid(
  columns: (1.7fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let N = 400
    let ts = range(N + 1).map(k => k / N)
    let puente(s) = {
      let z = _normales(s, N)
      let suma = 0.0
      let res = (0.0,)
      for k in range(N) {
        suma += z.at(k) * calc.sqrt(1 / N) / (1 - ts.at(k))
        res.push((1 - ts.at(k + 1)) * suma)
      }
      res
    }
    grafica(
      width: 11cm,
      height: 5.2cm,
      xlabel: $t$,
      ..(2, 9, 31).map(s => lq.plot(ts, puente(s), mark: none, stroke: 0.9pt)),
      lq.plot(ts, ts.map(t => 2 * calc.sqrt(t * (1 - t))), mark: none, stroke: (paint: tinta, dash: "dashed"), label: $plus.minus 2 sqrt(t (1 - t))$),
      lq.plot(ts, ts.map(t => -2 * calc.sqrt(t * (1 - t))), mark: none, stroke: (paint: tinta, dash: "dashed")),
    )
  },
  [
    La varianza vale $0$ en $t = 0$ y en $t = 1$: $B_1 = 0$.

    Máxima en $t = 1\/2$: $var(B_(1\/2)) = 1\/4$, frente a $var(W_(1\/2)) = 1\/2$.
  ],
)

=== Simular el movimiento browniano

Los incrementos son normales e independientes. Si $xi_1, xi_2, dots$ son i.i.d. $Normal(0, 1)$:
$
  sqrt(Delta t) thin xi_k tilde Normal(0, Delta t) tilde W_(t + Delta t) - W_t .
$

#pause

Por tanto
$
  w_k = sqrt(Delta t) sum_(i = 1)^k xi_i
$
es una muestra *exacta* de $W_(k Delta t)$ en los nodos.

#observacion[
  A diferencia del paseo aleatorio, aquí no hay error de aproximación en los nodos: solo entre ellos.
]

=== El método de Euler--Maruyama

#definicion[Euler--Maruyama][
  Para $dif X_t = a(t, X_t) dif t + b(t, X_t) dif W_t$, con paso $Delta t$:
  $
    X_(t + Delta t) = X_t + a(t, X_t) Delta t + b(t, X_t) thin xi_t sqrt(Delta t),
  $
  donde $xi_t$ son variables i.i.d. $Normal(0, 1)$.
]

- Si $b = 0$ es el método de Euler para EDOs.
- Es exactamente el modelo discreto con el que empezamos la semana 12.

=== En Julia

#grid(
  columns: (1.3fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  text(size: 1.15em)[
    ```julia
    T, N = 1.0, 100
    Δt = T / N
    S₀, μ, σ = 1.0, 1.0, 0.6

    ΔW = sqrt(Δt) * randn(N)
    W = [0.0; cumsum(ΔW)]
    t = 0:Δt:T

    S = zeros(N + 1); S[1] = S₀
    for n = 1:N
        S[n+1] = S[n] + μ*S[n]*Δt + σ*S[n]*ΔW[n]
    end
    S_exacta = S₀ * exp.((μ - σ^2/2)*t + σ*W)
    ```
  ],
  [
    - Las *mismas* $Delta W$ sirven para la solución numérica y para la exacta.
    - Así podemos comparar trayectoria a trayectoria.

    #v(0.5em)
    #notebook("euler-maruyama.jl")[Euler--Maruyama]
  ],
)

=== Ejemplo: cuatro pasos a mano

#ejemplo[
  GBM con $S_0 = 1$, $mu = 1$, $sigma = 0.6$, $Delta t = 0.25$ y $xi = (0.5, -1, 1.5, 0.2)$. \
  Euler--Maruyama: $S_(k + 1) = S_k (1 + mu Delta t + sigma Delta W_k) = S_k (1.25 + 0.6 thin Delta W_k)$. \
  Exacta: $S_t = exp(0.82 thin t + 0.6 thin W_t)$.
  #table(
    columns: 6,
    align: center,
    table.header[$t$][$Delta W = 0.5 thin xi$][$W_t$][Factor EM][$S_t^"EM"$][$S_t$ exacta],
    [$0.25$], [$0.25$], [$0.25$], [$1.40$], [$1.4000$], [$1.4262$],
    [$0.50$], [$-0.50$], [$-0.25$], [$0.95$], [$1.3300$], [$1.2969$],
    [$0.75$], [$0.75$], [$0.50$], [$1.70$], [$2.2610$], [$2.4968$],
    [$1.00$], [$0.10$], [$0.60$], [$1.31$], [$2.9619$], [$3.2544$],
  )
]

=== Exacta frente a aproximada

#grid(
  columns: (2fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let Nf = 1000
    let w = _browniano(6, Nf)
    let (S0, mu, sigma) = (1.0, 1.0, 0.6)
    set grid(row-gutter: 0.35em)
    grafica(
      width: 11.5cm,
      height: 7.5cm,
      xlabel: $t$,
      lq.plot(range(Nf + 1).map(k => k / Nf), _gbm-exacto(w, S0, mu, sigma), mark: none, stroke: 1.5pt + tinta, label: [exacta]),
      lq.plot(range(11).map(k => k / 10), _gbm-em(w, 10, S0, mu, sigma), mark: "o", mark-size: 4pt, stroke: 1.2pt + acento, label: [EM, $N = 10$]),
      lq.plot(range(101).map(k => k / 100), _gbm-em(w, 100, S0, mu, sigma), mark: none, stroke: 1.2pt + azul, label: [EM, $N = 100$]),
    )
  },
  {
    let w = _browniano(6, 1000)
    let r(x) = str(calc.round(x, digits: 2))
    [
      $S_0 = 1$, $mu = 1$, $sigma = 0.6$. Una misma trayectoria de $W$ ($1000$ pasos para la exacta).

      En $t = 1$:
      - exacta: #r(_gbm-exacto(w, 1.0, 1.0, 0.6).last());
      - EM, $N = 10$: #r(_gbm-em(w, 10, 1.0, 1.0, 0.6).last());
      - EM, $N = 100$: #r(_gbm-em(w, 100, 1.0, 1.0, 0.6).last()).
    ]
  },
)

=== Convergencia

Error medio en $T = 1$, sobre $4000$ trayectorias simuladas (mismos parámetros):

#align(center, table(
  columns: 4,
  align: center,
  inset: (x: 1.2em, y: 0.5em),
  table.header[$N$][$Delta t$][$EE|S_1^"EM" - S_1|$][$"error" \/ sqrt(Delta t)$],
  [$10$], [$0.1$], [$approx 0.20$], [$approx 0.6$],
  [$100$], [$0.01$], [$approx 0.055$], [$approx 0.55$],
  [$1000$], [$0.001$], [$approx 0.017$], [$approx 0.53$],
))

#pause

- Multiplicar $N$ por $10$ divide el error por $approx sqrt(10) approx 3.2$.
- Error de orden $sqrt(Delta t)$: es el *orden fuerte* $1\/2$ de Euler--Maruyama.

=== Ejercicio

#ejercicio[
  + Para el GBM, ¿puede la solución de Euler--Maruyama hacerse negativa? Con los parámetros del ejemplo, ¿con qué probabilidad en un paso?
  + Aplicar Euler--Maruyama a la ecuación de $log S_t$. ¿Qué se obtiene?
]

#pause

*Solución.*
+ $S_(k + 1) = S_k (1 + mu Delta t + sigma sqrt(Delta t) thin xi_k) < 0$ si $xi_k < -(1 + mu Delta t) \/ (sigma sqrt(Delta t)) = -1.25 \/ 0.3 approx -4.17$. Probabilidad $Phi(-4.17) approx 1.5 dot 10^(-5)$: pequeña, pero la exacta *nunca* es negativa.
+ $log S_(k + 1) = log S_k + (mu - sigma^2 \/ 2) Delta t + sigma Delta W_k$: coincide con la solución exacta en los nodos.

=== Hacia Black--Scholes

El movimiento browniano geométrico
$
  dif S_t = S_t (mu dif t + sigma dif W_t), quad quad S_t = S_0 e^((mu - sigma^2\/2) t + sigma W_t),
$
es el modelo de *Black--Scholes* para el subyacente.

#pause

La próxima semana:
- Los árboles binomiales convergen a este modelo cuando $Delta t -> 0$.
- Precio de una _call_ europea:
  $
    C_0 = S_0 op("N")(d_1) - K e^(-r T) op("N")(d_2).
  $
- Igual que en el modelo binomial, $mu$ *no* aparece en el precio.

=== Resumen

- Puente browniano: $B_t = (1 - t) integral_0^t (1 - s)^(-1) dif W_s$, con $var(B_t) = t (1 - t)$.
- Simulación: $Delta W = sqrt(Delta t) thin xi$, con $xi tilde Normal(0, 1)$.
- Euler--Maruyama: $X_(t + Delta t) = X_t + a Delta t + b thin xi sqrt(Delta t)$.
- Converge a la solución exacta con error de orden $sqrt(Delta t)$.

#focus-slide[
  El precio de una _call_ no depende de $mu$. \
  ¿Cómo se calcula entonces? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: el modelo de Black--Scholes.]
]

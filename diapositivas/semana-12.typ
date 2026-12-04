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

// Valores de una trayectoria fina en una malla más gruesa de `n` pasos.
#let _submalla(w, n) = {
  let paso = calc.div-euclid(w.len() - 1, n)
  range(n + 1).map(k => w.at(k * paso))
}

= Cálculo de Itô

#notebook("brownian-dW-squared.jl")[Justificación visual de $(dif W_t)^2 = dif t$]
#v(0.3em)
#notebook("ito-v-stratonovich.jl")[Integrales de Itô y Stratonovich de $W_t dif W_t$]

// ===========================================================================
== La integral de Itô
// ===========================================================================

=== ¿Dónde estamos?

El movimiento browniano $W_t$: incrementos $W_(t + Delta t) - W_t tilde Normal(0, Delta t)$, independientes. Trayectorias continuas, pero no derivables.

#pause

Queremos modelos en tiempo discreto de la forma
$
  X_(t + Delta t) - X_t = A_t Delta t + B_t (W_(t + Delta t) - W_t),
$
donde típicamente $A_t = a(t, X_t)$ y $B_t = b(t, X_t)$.

#ejemplo[
  Un precio: $S_(t + Delta t) - S_t = mu S_t Delta t + sigma S_t Delta W_t$. \
  Rentabilidad $=$ deriva $+$ ruido.
]

=== El problema

Al dividir por $Delta t$:
$
  (X_(t + Delta t) - X_t) / (Delta t) = A_t + B_t (Delta W_t) / (Delta t),
  quad quad (Delta W_t) / (Delta t) tilde Normal(0, 1 / (Delta t)).
$

No existe «$dif W \/ dif t$». Aun así, querríamos escribir

#destacado[
  $
    dif X_t = A_t dif t + B_t dif W_t .
  $
]

#pause

Hay que dar sentido a esta expresión. La clave: escribirla en *forma integral*.

=== El diferencial de Itô

#definicion[Diferencial de Itô][
  Decimos que $dif X_t = A_t dif t + B_t dif W_t$ si para todo $t$
  $
    X_t = X_0 + integral_0^t A_s dif s + integral_0^t B_s dif W_s .
  $
]

- Los incrementos son integrales en $[t, t + Delta t]$:
  $
    X_(t + Delta t) - X_t = integral_t^(t + Delta t) A_s dif s + integral_t^(t + Delta t) B_s dif W_s .
  $
- La primera integral es la de Lebesgue, trayectoria a trayectoria.
- La segunda es *nueva*: hay que construirla.

=== Procesos constantes a trozos

Llamamos
$
  LL^2(0, T) = { (X_t)_t thin | thin integral_0^T X_t^2 dif t < oo }.
$

Sus elementos se aproximan en $LL^2$ por procesos *constantes a trozos*: dada una partición
$
  0 = t_0 < t_1 < dots.c < t_N = T, quad quad A_t = A_(t_i) "si" t in [t_i, t_(i + 1)).
$

Para ellos, la integral de Lebesgue es una suma:
$
  integral_0^T A_s dif s = sum_(i = 0)^(N - 1) A_(t_i) (t_(i + 1) - t_i).
$

=== La integral de Itô

#grid(
  columns: (1fr, 1.05fr),
  gutter: 1.2em,
  align: horizon,
  [
    #definicion[Integral de Itô][
      Si $A$ es constante a trozos,
      $
        integral_0^T A_s dif W_s := sum_(i = 0)^(N - 1) A_(t_i) (W_(t_(i + 1)) - W_(t_i)).
      $
      Se extiende por continuidad a todo $LL^2(0, T)$.
    ]
    $A$ se evalúa en el extremo *izquierdo*: $A_(t_i)$ se conoce *antes* que el incremento $Delta W_i = W_(t_(i + 1)) - W_(t_i)$.
  ],
  {
    let w = _browniano(7, 512)
    let N = 8
    let wc = _submalla(w, N)
    set grid(row-gutter: 0.35em)
    grafica(
      width: 10.5cm,
      height: 7cm,
      xlabel: $t$,
      legend: (position: top + left),
      lq.plot(range(513).map(k => k / 512), w, mark: none, stroke: 0.8pt + gris, label: $W_t$),
      lq.plot(range(N + 1).map(k => k / N), wc, mark: "o", mark-size: 4pt, step: end, stroke: 1.5pt + acento, label: $A_t = W_(t_i)$),
    )
  },
)

=== Ejemplo: integrando determinista

#ejemplo[
  Sea $A_t = 1$ en $[0, 1)$ y $A_t = 2$ en $[1, 2)$. Entonces
  $
    integral_0^2 A_t dif W_t = 1 dot (W_1 - W_0) + 2 dot (W_2 - W_1).
  $
  #pause
  Los incrementos son independientes, $W_1 tilde Normal(0, 1)$ y $2 (W_2 - W_1) tilde Normal(0, 4)$:
  $
    integral_0^2 A_t dif W_t tilde Normal(0, 1 + 4) = Normal(0, 5).
  $
]

#pause

Nótese que $5 = integral_0^2 A_t^2 dif t$. ¿Casualidad? (Clase 2.)

=== Linealidad y media cero

#ejercicio[
  Sean $a, b in RR$ y $G, H in LL^2(0, T)$. Demostrar que
  + $integral_0^T (a G_t + b H_t) dif W_t = a integral_0^T G_t dif W_t + b integral_0^T H_t dif W_t$;
  + $EE[integral_0^T G_t dif W_t] = 0$.
]

#pause

*Solución* (para $G$, $H$ constantes a trozos; luego se pasa al límite).
+ Con una partición común a $G$ y $H$, es la linealidad de las sumas.
+ $G_(t_i)$ solo depende de lo ocurrido hasta $t_i$, y $Delta W_i = W_(t_(i + 1)) - W_(t_i)$ es independiente del pasado:
  $
    EE[G_(t_i) Delta W_i] = EE[G_(t_i)] thin EE[Delta W_i] = 0 .
  $

=== La integral de Stratonovich

La elección del punto $A_(t_i)$ en la suma es completamente intencional. Otra opción:

#definicion[Integral de Stratonovich][
  $
    integral_0^T A_s compose dif W_s := sum_(i = 0)^(N - 1) (A_(t_(i + 1)) + A_(t_i)) / 2 (W_(t_(i + 1)) - W_(t_i)).
  $
]

- Es la regla del trapecio: media de los dos extremos.
- Pero $A_(t_(i + 1))$ depende del incremento $Delta W_i$: *anticipa* el futuro.

#destacado[Veremos que las dos integrales son *distintas*.]

=== Ejemplo: una trayectoria concreta

#ejemplo[
  Partición ${0, 1\/2, 1}$ y trayectoria $W_0 = 0$, $W_(1\/2) = 0.3$, $W_1 = -0.1$. Calculamos $integral_0^1 W_t dif W_t$:
  $
    "Itô:" quad & W_0 (W_(1\/2) - W_0) + W_(1\/2) (W_1 - W_(1\/2)) = 0 + 0.3 dot (-0.4) = -0.12, \
    "Stratonovich:" quad & (0 + 0.3) / 2 dot 0.3 + (0.3 - 0.1) / 2 dot (-0.4) = 0.045 - 0.04 = 0.005 .
  $
]

#pause

- Stratonovich: $0.005 = W_1^2 \/ 2$.
- Diferencia: $-0.125 = -1/2 sum_i (Delta W_i)^2 = -1/2 (0.3^2 + 0.4^2)$.

=== Ejercicio

#ejercicio[
  Con la partición ${0, 1\/4, 1\/2, 3\/4, 1}$ y la trayectoria
  $
    W_0 = 0, quad W_(1\/4) = 0.2, quad W_(1\/2) = 0.3, quad W_(3\/4) = 0.1, quad W_1 = -0.1,
  $
  calcular las sumas de Itô y de Stratonovich de $integral_0^1 W_t dif W_t$. Comparar con $W_1^2 \/ 2$ y con $sum_i (Delta W_i)^2$.
]

#pause

*Solución.* Incrementos $0.2, 0.1, -0.2, -0.2$.
- Itô: $0 + 0.2 dot 0.1 + 0.3 dot (-0.2) + 0.1 dot (-0.2) = -0.06$.
- Stratonovich: $0.005 = W_1^2 \/ 2$ de nuevo.
- $sum_i (Delta W_i)^2 = 0.13$ y $-0.06 = 0.005 - 0.13 \/ 2$.

=== Resumen

- $dif X_t = A_t dif t + B_t dif W_t$ significa $X_t = X_0 + integral_0^t A_s dif s + integral_0^t B_s dif W_s$.
- Integral de Itô: sumas $sum A_(t_i) Delta W_i$ con el extremo *izquierdo*.
- Es lineal y tiene media cero.
- Stratonovich: media de los extremos. Da otro resultado.

#focus-slide[
  ¿Cuánto vale $sum_i (Delta W_i)^2$ \ al refinar la partición? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: $(dif W_t)^2 = dif t$.]
]

// ===========================================================================
== El cuadrado del ruido
// ===========================================================================

=== Recordatorio: momentos de la normal

Si $X tilde Normal(mu, sigma^2)$:
$
  EE[X^2] = mu^2 + sigma^2, quad EE[X^3] = mu^3 + 3 mu sigma^2, quad EE[X^4] = mu^4 + 6 mu^2 sigma^2 + 3 sigma^4.
$

#pause

Con $mu = 0$: $quad EE[X^2] = sigma^2, quad EE[X^4] = 3 sigma^4$.

#pause

Para el incremento $Delta W = W_(t + Delta t) - W_t tilde Normal(0, Delta t)$:

#destacado[
  $
    EE[(Delta W)^2] = Delta t
    quad quad "y" quad quad
    EE[(Delta W)^4] = 3 (Delta t)^2 .
  $
]

=== $(Delta W)^2$ es casi determinista

$
  var((Delta W)^2) = EE[(Delta W)^4] - EE[(Delta W)^2]^2 = 3 (Delta t)^2 - (Delta t)^2 = 2 (Delta t)^2 .
$

#pause

#table(
  columns: 3,
  align: (left, center, center),
  table.header[][Media][Desviación típica],
  [$Delta W$], [$0$], [$sqrt(Delta t)$],
  [$(Delta W)^2$], [$Delta t$], [$sqrt(2) thin Delta t$],
)

#pause

- $Delta W$ es *mucho* mayor que $Delta t$: de orden $sqrt(Delta t)$.
- $(Delta W)^2$ es de orden $Delta t$, y sus fluctuaciones se compensan al sumar.

=== Variación cuadrática

Dividimos $[0, T]$ en $N$ pasos $Delta t = T \/ N$ y sumamos:
$
  Q_N := sum_(i = 0)^(N - 1) (Delta W_i)^2 .
$

#pause

- $EE[Q_N] = N Delta t = T$.
- Por independencia, $var(Q_N) = N dot 2 (Delta t)^2 = 2 T Delta t -> 0$.

#pause

#destacado[
  $
    sum_i (Delta W_i)^2 -> T = integral_0^T dif t
    quad quad "es decir," quad quad
    (dif W_t)^2 = dif t .
  $
]

=== Ejemplo numérico

#ejemplo[
  En $[0, 1]$, con $N$ pasos:
  #table(
    columns: 5,
    align: center,
    table.header[$N$][$Delta t$][$sqrt(Delta t)$][$sqrt(var(Q_N))$][$EE[sum_i |Delta W_i|]$],
    [$100$], [$0.01$], [$0.1$], [$sqrt(0.02) approx 0.141$], [$approx 7.98$],
    [$10^4$], [$10^(-4)$], [$0.01$], [$sqrt(0.0002) approx 0.0141$], [$approx 79.8$],
  )
]

- $Q_N$ se concentra en $1$.
- En cambio, $EE[sum_i |Delta W_i|] = N sqrt(Delta t) sqrt(2 \/ pi) -> oo$: la trayectoria tiene *longitud infinita*.

#nota[Si $X tilde Normal(0, sigma^2)$, $EE|X| = sigma sqrt(2 \/ pi)$.]

=== Visualización

#grid(
  columns: (2fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let w = _browniano(21, 1000)
    let curva(N) = {
      let wc = _submalla(w, N)
      _acumular(range(N).map(i => calc.pow(wc.at(i + 1) - wc.at(i), 2)))
    }
    grafica(
      width: 12cm,
      height: 7.5cm,
      xlabel: $t$,
      ..(20, 1000).map(N => lq.plot(range(N + 1).map(k => k / N), curva(N), mark: none, stroke: 1.3pt, label: [$N = #N$])),
      lq.plot((0, 1), (0, 1), mark: none, stroke: (paint: tinta, thickness: 1pt, dash: "dashed"), label: $t$),
    )
  },
  [
    $V_t^((N)) = sum_(t_i < t) (Delta W_i)^2$ sobre una misma trayectoria.

    Al refinar, $V_t^((N)) -> t$.

    #v(0.5em)
    #notebook("brownian-dW-squared.jl")[$(dif W)^2 = dif t$]
  ],
)

=== Reglas de cálculo

#grid(
  columns: (1fr, 1.2fr),
  gutter: 2em,
  align: horizon,
  text(size: 1.3em, table(
    columns: 3,
    align: center,
    inset: (x: 1em, y: 0.6em),
    table.header[$times$][$dif t$][$dif W_t$],
    [$dif t$], [$0$], [$0$],
    [$dif W_t$], [$0$], [$dif t$],
  )),
  [
    - $(Delta t)^2$ es despreciable frente a $Delta t$.
    - $Delta t thin Delta W$ es de orden $(Delta t)^(3\/2)$: despreciable.
    - $(Delta W)^2 approx Delta t$: *no* es despreciable.

    #v(0.5em)
    Las usaremos en la regla de la cadena.
  ],
)

=== Isometría de Itô

#teorema[Isometría de Itô][
  Si $G in LL^2(0, T)$,
  $
    EE[(integral_0^T G_t dif W_t)^2] = EE[integral_0^T G_t^2 dif t].
  $
]

- Como la media es $0$, da la *varianza* de la integral.
- Ejemplo anterior: $var(integral_0^2 A_t dif W_t) = 1^2 dot 1 + 2^2 dot 1 = 5$. #h(0.3em) $checkmark$
- Si $f$ es determinista: $integral_0^T f(t) dif W_t tilde Normal(0, integral_0^T f(t)^2 dif t)$.

=== Isometría: demostración

#demostracion(titulo: [Demostración (G constante a trozos)])[
  Con $G_i = G_(t_i)$ y $Delta W_i = W_(t_(i + 1)) - W_(t_i)$:
  $
    (sum_i G_i Delta W_i)^2 = sum_i G_i^2 (Delta W_i)^2 + 2 sum_(i < j) G_i G_j Delta W_i Delta W_j .
  $
  #pause
  - Si $i < j$, $Delta W_j$ es independiente de $G_i G_j Delta W_i$, luego el término tiene media $0$.
  - $EE[G_i^2 (Delta W_i)^2] = EE[G_i^2] (t_(i + 1) - t_i)$.

  #pause
  Sumando, $EE[(sum_i G_i Delta W_i)^2] = sum_i EE[G_i^2] (t_(i + 1) - t_i) = EE[integral_0^T G_t^2 dif t]$.
]

=== Ejercicio

#ejercicio[
  Sean $G, H in LL^2(0, T)$. Demostrar que
  $
    EE[integral_0^T G_t dif W_t integral_0^T H_t dif W_t] = EE[integral_0^T G_t H_t dif t].
  $
  Calcular además $var(integral_0^T t dif W_t)$.
]

#pause

*Solución.* Usamos $x y = 1/4 ((x + y)^2 - (x - y)^2)$, la linealidad y la isometría para $G plus.minus H$:
$
  EE[dots.c] = 1/4 EE[integral_0^T ((G + H)^2 - (G - H)^2) dif t] = EE[integral_0^T G H dif t].
$
Por la isometría, $var(integral_0^T t dif W_t) = integral_0^T t^2 dif t = T^3 \/ 3$.

=== Resumen

- $EE[(Delta W)^2] = Delta t$ y $EE[(Delta W)^4] = 3 (Delta t)^2$.
- $sum_i (Delta W_i)^2 -> T$: en notación diferencial, $(dif W_t)^2 = dif t$.
- Reglas: $(dif t)^2 = 0$, $dif t dif W_t = 0$, $(dif W_t)^2 = dif t$.
- Isometría de Itô: $EE[(integral G dif W)^2] = EE[integral G^2 dif t]$.

#focus-slide[
  En cálculo clásico, $integral_0^T w thin dif w = w(T)^2 \/ 2$. \
  ¿Cuánto vale $integral_0^T W_t dif W_t$? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: Itô frente a Stratonovich, y la regla de la cadena.]
]

// ===========================================================================
== La regla de la cadena de Itô
// ===========================================================================

=== El objetivo

#ejercicio[
  Demostrar que
  + $integral_0^T W_t dif W_t = W_T^2 \/ 2 - T \/ 2$;
  + $integral_0^T W_t compose dif W_t = W_T^2 \/ 2$.
]

Tomamos una partición $0 = t_0 < dots.c < t_N = T$ y escribimos $W_i = W_(t_i)$, $Delta W_i = W_(i + 1) - W_i$.

#pause

*Identidad clave:* para $a, b in RR$,
$
  b^2 - a^2 = 2 a (b - a) + (b - a)^2 = (a + b)(b - a).
$

=== La suma de Itô

Con $a = W_i$, $b = W_(i + 1)$: $quad W_i Delta W_i = 1/2 (W_(i + 1)^2 - W_i^2) - 1/2 (Delta W_i)^2$.

#pause

Sumando, la primera parte es *telescópica*:
$
  sum_(i = 0)^(N - 1) W_i Delta W_i
  = 1/2 sum_(i = 0)^(N - 1) (W_(i + 1)^2 - W_i^2) - 1/2 sum_(i = 0)^(N - 1) (Delta W_i)^2
  = W_T^2 / 2 - 1/2 sum_(i = 0)^(N - 1) (Delta W_i)^2 .
$

#pause

Por la clase anterior, $sum_i (Delta W_i)^2 -> T$:

#destacado[
  $
    integral_0^T W_t dif W_t = W_T^2 / 2 - T / 2 .
  $
]

=== La suma de Stratonovich

Con la otra forma de la identidad, $(W_(i + 1) + W_i) \/ 2 dot Delta W_i = 1/2 (W_(i + 1)^2 - W_i^2)$:
$
  sum_(i = 0)^(N - 1) (W_(i + 1) + W_i) / 2 Delta W_i = 1/2 sum_(i = 0)^(N - 1) (W_(i + 1)^2 - W_i^2) = W_T^2 / 2
$
para *cualquier* partición.

#destacado[
  $
    integral_0^T W_t compose dif W_t = W_T^2 / 2 .
  $
]

Es lo que explica los ejemplos numéricos de la clase 1.

=== Itô frente a Stratonovich

$
  integral_0^T W_t dif W_t = W_T^2 / 2 - T / 2
  quad quad quad
  integral_0^T W_t compose dif W_t = W_T^2 / 2
$

#pause

*Comprobaciones* (con $EE[W_T^2] = T$, $EE[W_T^4] = 3 T^2$):
- $EE[integral_0^T W_t dif W_t] = T\/2 - T\/2 = 0$. #h(0.3em) $checkmark$ #h(0.5em) En cambio, Stratonovich tiene media $T \/ 2$.
- Isometría: $EE[(W_T^2 - T)^2 \/ 4] = (3 T^2 - 2 T^2 + T^2) \/ 4 = T^2 \/ 2$, y
  $
    EE[integral_0^T W_t^2 dif t] = integral_0^T t dif t = T^2 / 2 . space checkmark
  $

=== Visualización

#grid(
  columns: (2fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let N = 200
    let w = _browniano(5, N)
    let ts = range(N + 1).map(k => k / N)
    let ito = _acumular(range(N).map(i => w.at(i) * (w.at(i + 1) - w.at(i))))
    let st = _acumular(range(N).map(i => (w.at(i) + w.at(i + 1)) / 2 * (w.at(i + 1) - w.at(i))))
    set grid(row-gutter: 0.35em)
    grafica(
      width: 11cm,
      height: 7.5cm,
      xlabel: $t$,
      lq.plot(ts, w, mark: none, stroke: 0.8pt + gris, label: $W_t$),
      lq.plot(ts, ito, mark: none, stroke: 1.5pt + azul, label: [suma de Itô]),
      lq.plot(ts, range(N + 1).map(k => (w.at(k) * w.at(k) - ts.at(k)) / 2), mark: none, stroke: (paint: tinta, thickness: 1pt, dash: "dashed"), label: $(W_t^2 - t) \/ 2$),
      lq.plot(ts, st, mark: none, stroke: 1.5pt + acento, label: [suma de Strat.]),
      lq.plot(ts, w.map(x => x * x / 2), mark: "o", mark-size: 3.5pt, every: 8, stroke: none, color: rojo, label: $W_t^2 \/ 2$),
    )
  },
  [
    $N = 200$ pasos.

    La suma de Stratonovich coincide *exactamente* con $W_t^2 \/ 2$ en los nodos.

    #v(0.5em)
    #notebook("ito-v-stratonovich.jl")[Itô y Stratonovich]
  ],
)

=== ¿Por qué Itô en finanzas?

Una cartera con $A_(t_i)$ acciones durante $[t_i, t_(i + 1))$ gana
$
  A_(t_i) (S_(t_(i + 1)) - S_(t_i)).
$

#pause

- $A_(t_i)$ se decide con la información disponible en $t_i$.
- La ganancia total es una *suma de Itô*: $integral_0^T A_t dif S_t$.
- Stratonovich exigiría conocer $S_(t_(i + 1))$ al decidir: anticipar el futuro.

#destacado[En finanzas usamos siempre la integral de Itô.]

=== Regla de la cadena: heurística

Sea $dif X_t = A_t dif t + B_t dif W_t$ y $Y_t = u(t, X_t)$, con $u$ regular. Por Taylor,
$
  Y_(t + Delta t) - Y_t approx (partial u) / (partial t) Delta t + (partial u) / (partial x) (X_(t + Delta t) - X_t) + 1 / 2 (partial^2 u) / (partial x^2) (X_(t + Delta t) - X_t)^2 .
$

#pause

Además $X_(t + Delta t) - X_t approx A_t Delta t + B_t Delta W_t$, luego
$
  (X_(t + Delta t) - X_t)^2 & approx A_t^2 (Delta t)^2 + 2 A_t B_t (Delta t) (Delta W_t) + B_t^2 (Delta W_t)^2 \
  & = B_t^2 (Delta W_t)^2 + O((Delta t)^(3\/2)) approx B_t^2 Delta t .
$

#nota[En cálculo clásico el término de segundo orden se desprecia. Aquí *no*: $(Delta W)^2 approx Delta t$.]

=== Regla de la cadena: resultado

Sustituyendo:
$
  Y_(t + Delta t) - Y_t approx ((partial u) / (partial t) + A_t (partial u) / (partial x) + 1 / 2 B_t^2 (partial^2 u) / (partial x^2)) Delta t + B_t (partial u) / (partial x) Delta W_t .
$

#pause

#teorema[Regla de la cadena de Itô][
  Sea $dif X_t = A_t dif t + B_t dif W_t$ y sea $u$ dos veces diferenciable en $x$ y una vez en $t$, con derivadas continuas. Si $Y_t = u(t, X_t)$,
  $
    dif Y_t = ((partial u) / (partial t) + A_t (partial u) / (partial x) + B_t^2 / 2 (partial^2 u) / (partial x^2)) dif t + B_t (partial u) / (partial x) dif W_t .
  $
]

#nota[Demostración rigurosa en Evans (2013).]

=== Ejemplo: $Y_t = W_t^2$

#ejemplo[
  $X_t = W_t$, es decir $A = 0$, $B = 1$, y $u(t, x) = x^2$:
  $
    (partial u) / (partial t) = 0, quad (partial u) / (partial x) = 2 x, quad (partial^2 u) / (partial x^2) = 2 .
  $
  #pause
  Por la regla de Itô:
  $
    dif (W_t^2) = (0 + 0 + 1 / 2 dot 2) dif t + 2 W_t dif W_t = dif t + 2 W_t dif W_t .
  $
]

#pause

Integrando: $W_T^2 = T + 2 integral_0^T W_t dif W_t$, es decir, $integral_0^T W_t dif W_t = W_T^2 \/ 2 - T \/ 2$. #h(0.3em) $checkmark$

=== Ejercicio

#ejercicio[
  Usar la regla de Itô para calcular
  + $dif (e^(W_t))$;
  + $dif (e^(W_t - t\/2))$, y deducir $EE[e^(W_t - t\/2)]$.
]

#pause

*Solución.*
+ $u = e^x$, todas las derivadas en $x$ valen $e^x$: $quad dif (e^(W_t)) = 1 / 2 e^(W_t) dif t + e^(W_t) dif W_t$.
+ $u = e^(x - t\/2)$: $partial_t u = -u \/ 2$, $partial_x u = partial_(x x) u = u$. Con $Y_t = e^(W_t - t\/2)$,
  $
    dif Y_t = (-1 / 2 + 1 / 2) Y_t dif t + Y_t dif W_t = Y_t dif W_t .
  $
  Como la integral de Itô tiene media cero, $EE[Y_t] = Y_0 = 1$.

=== Resumen

- $integral_0^T W_t dif W_t = W_T^2 \/ 2 - T \/ 2$, pero $integral_0^T W_t compose dif W_t = W_T^2 \/ 2$.
- En finanzas, Itô: las decisiones no anticipan el futuro.
- Regla de la cadena de Itô: aparece el término extra $1/2 B_t^2 thin partial_(x x) u$.
- Viene de $(dif W_t)^2 = dif t$.

#focus-slide[
  ¿Podemos resolver $dif S_t = S_t (mu dif t + sigma dif W_t)$? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: ecuaciones diferenciales estocásticas.]
]

// LTeX: language=es
#import "tema.typ": *

// ---------------------------------------------------------------------------
// Utilidades de esta semana
// ---------------------------------------------------------------------------

// Generador congruencial lineal (constantes de Numerical Recipes): las
// trayectorias «aleatorias» de las gráficas son reproducibles.
#let _m = 4294967296
#let _lcg(x) = calc.rem(1664525 * x + 1013904223, _m)

// `n` pasos: +1 con probabilidad `p` y -1 con probabilidad 1 - p.
#let _pasos(semilla, n, p: 0.5) = {
  let x = semilla
  let res = ()
  for _ in range(n) {
    x = _lcg(x)
    res.push(if (x + 0.5) / _m < p { 1 } else { -1 })
  }
  res
}

// Sumas parciales, empezando en 0.
#let _acumular(xs) = {
  let s = (0,)
  for x in xs { s.push(s.last() + x) }
  s
}

// Función de masa del paseo: (P(X_n = 2k - n))_(k = 0..n).
#let _masa(n) = {
  let p = calc.pow(0.5, n)
  let res = (p,)
  for k in range(1, n + 1) {
    p = p * (n - k + 1) / k
    res.push(p)
  }
  res
}

// Densidad de la normal estándar.
#let _phi(x) = calc.exp(-x * x / 2) / calc.sqrt(2 * calc.pi)

// Tablero de Galton con `filas` filas de clavos y el histograma de la
// binomial debajo.
#let _galton(filas: 6) = cetz.canvas(length: 1.15cm, {
  import cetz.draw: *
  let dy = 0.75
  // recorrido de una bola: +1 derecha, -1 izquierda
  let movs = (1, -1, 1, 1, -1, 1, -1, 1).slice(0, filas)
  let x = 0
  let pts = ((0, 1.1),)
  for (r, m) in movs.enumerate() {
    pts.push((x, -r * dy + 0.28))
    x += m / 2
  }
  let base = -filas * dy - 3.4
  pts.push((x, -filas * dy + 0.1))
  line(..pts, stroke: 1.2pt + acento)
  circle(pts.first(), radius: 0.22, fill: acento, stroke: none)
  for r in range(filas) {
    for j in range(r + 1) {
      circle((j - r / 2, -r * dy), radius: 0.11, fill: tinta, stroke: none)
    }
  }
  // histograma de P(X_n = 2k - n), situado en x = k - n/2
  let masa = _masa(filas)
  let alto = 3.0 / calc.max(..masa)
  for (k, p) in masa.enumerate() {
    let xk = k - filas / 2
    rect((xk - 0.42, base), (xk + 0.42, base + alto * p), fill: azul.lighten(55%), stroke: 0.5pt + azul)
  }
  line((-filas / 2 - 0.7, base), (filas / 2 + 0.7, base), stroke: 0.6pt + gris)
  // densidad normal con la misma escala (X_n / 2 tiene desviación sqrt(n) / 2)
  let s = calc.sqrt(filas) / 2
  let curva = range(81).map(i => {
    let u = -filas / 2 - 0.6 + i * (filas + 1.2) / 80
    (u, base + alto * _phi(u / s) / s)
  })
  line(..curva, stroke: 1.2pt + rojo)
})

= Paseos aleatorios y movimiento browniano

#notebook("random-walk-density.jl")[Estudio de paseos aleatorios]
#v(0.3em)
#notebook("random-walk-limit.jl")[De paseos aleatorios a movimiento browniano]

// ===========================================================================
== El paseo aleatorio
// ===========================================================================

=== ¿Dónde estamos?

En un árbol binomial, en cada paso el precio se multiplica por $u$ o por $d$:
$
  S_(n Delta t) = S_0 R_1 R_2 dots.c R_n
  quad ==> quad
  log S_(n Delta t) = log S_0 + sum_(k = 1)^n log R_k .
$

El log-precio es una *suma de pasos aleatorios independientes*.

#pause

#destacado[¿Qué ocurre cuando $Delta t -> 0$ y el número de pasos $n -> oo$?]

Empezamos por el caso más sencillo: sumar lanzamientos de una moneda.

=== El paseo aleatorio

#grid(
  columns: (1.25fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  [
    #definicion[Paseo aleatorio][
      Sean $Z_1, Z_2, dots$ independientes, con
      $
        Z_i = cases(+1 & "con probabilidad " 1\/2, -1 & "con probabilidad " 1\/2.)
      $
      El paseo aleatorio es
      $
        X_0 := 0, quad X_n := sum_(i = 1)^n Z_i .
      $
    ]
  ],
  [
    #arbol-binomial(3, (j, i) => $#(2 * i - j)$, sube: $1\/2$, baja: $1\/2$, dx: 1.9, dy: 1.1)

    Es un árbol binomial recombinante: $X_(n + 1) = X_n plus.minus 1$.
  ],
)

=== Trayectorias

#grid(
  columns: (1.4fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  {
    let n = 60
    grafica(
      width: 12.5cm,
      height: 7.5cm,
      xlabel: $n$,
      ylabel: $X_n$,
      ..(11, 23, 37, 41, 59).map(s => lq.plot(range(n + 1), _acumular(_pasos(s, n)), mark: none, stroke: 1.2pt)),
    )
  },
  [
    Cinco realizaciones de $60$ pasos.

    - Ninguna tendencia: $EE[X_n] = 0$.
    - Pero se alejan de $0$: ¿cuánto?
  ],
)

=== Media y varianza

Cada paso cumple
$
  EE[Z_i] = 1/2 - 1/2 = 0, quad var(Z_i) = EE[Z_i^2] = 1.
$

#pause

Por linealidad y por independencia:
$
  EE[X_n] = sum_(i = 1)^n EE[Z_i] = 0, quad quad var(X_n) = sum_(i = 1)^n var(Z_i) = n.
$

#destacado[Típicamente $|X_n| approx sqrt(n)$, no $n$.]

#observacion[$X_n$ tiene la paridad de $n$ y $|X_n| <= n$.]

=== La distribución de $X_n$

Si en $n$ pasos hay $k$ hacia la derecha y $n - k$ hacia la izquierda,
$
  X_n = k - (n - k) = 2 k - n .
$

#pause

El número de pasos a la derecha es una $"Binomial"(n, 1\/2)$:

#destacado[
  $
    PP(X_n = 2 k - n) = PP("Binomial"(n, 1\/2) = k) = binom(n, k) (1 / 2)^n, quad k = 0, dots, n.
  $
]

=== Ejemplo: $n = 4$

#grid(
  columns: (1.6fr, 1fr),
  gutter: 1em,
  align: horizon,
  [
    #table(
      columns: 6,
      align: center,
      table.header[$k$][$0$][$1$][$2$][$3$][$4$],
      [$x = 2 k - 4$], [$-4$], [$-2$], [$0$], [$2$], [$4$],
      [$binom(4, k)$], [$1$], [$4$], [$6$], [$4$], [$1$],
      [$PP(X_4 = x)$], [$1 / 16$], [$4 / 16$], [$6 / 16$], [$4 / 16$], [$1 / 16$],
    )
    #pause
    *Comprobación.* $EE[X_4] = 0$ por simetría y
    $
      var(X_4) = EE[X_4^2] = (2 dot 16 dot 1 + 2 dot 4 dot 4) / 16 = 4 = n. space checkmark
    $
  ],
  {
    let n = 4
    grafica(
      width: 6.5cm,
      height: 5cm,
      xlabel: $x$,
      ylabel: $PP(X_4 = x)$,
      lq.bar(range(n + 1).map(k => 2 * k - n), _masa(n), width: 0.8, fill: azul.lighten(40%)),
    )
  },
)

=== Ejercicio

#ejercicio[
  + Calcular $PP(X_6 = 0)$ y $PP(X_6 >= 4)$.
  + Probar que $PP(X_(2 m) = 0) = binom(2 m, m) 4^(-m)$.
]

#pause

*Solución.*
+ $X_6 = 0 <=> k = 3$: $quad PP(X_6 = 0) = 20 \/ 64 = 5 \/ 16 approx 0.31$, pues $binom(6, 3) = 20$. \
  $X_6 >= 4 <=> k >= 5$: $quad PP(X_6 >= 4) = (6 + 1) \/ 64 = 7 \/ 64 approx 0.11$.
+ $X_(2 m) = 0 <=> k = m$, y $(1\/2)^(2 m) = 4^(-m)$.

#nota[Con la fórmula de Stirling, $binom(2 m, m) 4^(-m) approx 1 \/ sqrt(pi m) -> 0$. Para $m = 50$: $0.0796$ frente a $0.0798$.]

=== La función de masa para varios $n$

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1em,
  align: horizon,
  grafica(
    width: 11.5cm,
    height: 7.5cm,
    xlabel: $x$,
    ylabel: $PP(X_n = x)$,
    xlim: (-32, 32),
    ..(10, 20, 40, 60).map(n => lq.plot(
      range(n + 1).map(k => 2 * k - n),
      _masa(n),
      mark: "o",
      mark-size: 3pt,
      stroke: 1pt,
      label: [$n = #n$],
    )),
  ),
  [
    - Forma de *campana*.
    - Cada vez más ancha: anchura $tilde sqrt(n)$.
    - Cada vez más baja: el máximo es $approx sqrt(2 \/ (pi n))$.

    #v(0.5em)
    #notebook("random-walk-density.jl")[Paseos aleatorios]
  ],
)

=== El tablero de Galton

#grid(
  columns: (1fr, 1.3fr),
  gutter: 1.5em,
  align: horizon,
  _galton(filas: 6),
  [
    - Cada bola rebota a derecha o izquierda con probabilidad $1\/2$ en cada fila.
    - Tras $n$ filas, su posición es $X_n \/ 2$.
    - Con muchas bolas, el histograma reproduce $binom(n, k) 2^(-n)$...
    - ...que se parece mucho a una *densidad normal* (en rojo).

    #nota[Ver el vídeo en #link("https://en.wikipedia.org/wiki/Galton_board")[en.wikipedia.org/wiki/Galton_board].]
  ],
)

=== Comparación con la normal

#ejercicio[Representar la función de masa del paseo para varios $n$ y compararla con una normal. ¿Qué relación se observa?]

#grid(
  columns: (1.4fr, 1fr),
  gutter: 1em,
  align: horizon,
  grafica(
    width: 10cm,
    height: 5.8cm,
    xlabel: $x \/ sqrt(n)$,
    xlim: (-3.6, 3.6),
    ..(6, 40).map(n => lq.plot(
      range(n + 1).map(k => (2 * k - n) / calc.sqrt(n)),
      _masa(n).map(p => p * calc.sqrt(n) / 2),
      stroke: none,
      mark: "o",
      mark-size: 4pt,
      label: [$n = #n$],
    )),
    lq.plot(lq.linspace(-3.5, 3.5, num: 120), _phi, mark: none, stroke: 1.5pt + rojo, label: $phi$),
  ),
  [
    #pause
    Los valores de $X_n \/ sqrt(n)$ distan $2 \/ sqrt(n)$, y
    $
      PP(X_n = x) approx 2 / sqrt(n) dot phi(x / sqrt(n)),
    $
    con $phi(z) = e^(-z^2\/2) \/ sqrt(2 pi)$.
  ],
)

=== Resumen

- Paseo aleatorio: $X_n = Z_1 + dots.c + Z_n$, con pasos $plus.minus 1$ equiprobables.
- $X_n = 2 k - n$ con $k tilde "Binomial"(n, 1\/2)$.
- $EE[X_n] = 0$, $var(X_n) = n$: la escala natural es $sqrt(n)$.
- Para $n$ grande, la función de masa tiene forma de campana de Gauss.

#focus-slide[
  ¿Por qué aparece la campana de Gauss? \
  ¿Y qué tiene que ver con $sqrt(n)$? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: el teorema central del límite.]
]

// ===========================================================================
== Teorema central del límite y reescalado
// ===========================================================================

=== Recordatorio: la distribución normal

#definicion[Distribución normal][
  $X tilde Normal(mu, sigma^2)$, con $mu in RR$ y $sigma > 0$, si tiene densidad
  $
    f(x) = 1 / sqrt(2 pi sigma^2) e^(-1/2 ((x - mu) / sigma)^2).
  $
]

- $EE[X] = mu$, $quad var(X) = sigma^2$.
- Si $Y tilde Normal(0, 1)$, entonces $mu + sigma Y tilde Normal(mu, sigma^2)$.
- Escribimos $Phi(a) := PP(Y <= a)$. Por ejemplo, $Phi(1) approx 0.841$, $Phi(1.96) approx 0.975$.

=== Teorema central del límite

#teorema[Teorema central del límite][
  Sean $Z_1, Z_2, dots$ independientes e idénticamente distribuidas como $Z$, con media $mu_Z$ y varianza $sigma_Z^2 in (0, oo)$. Entonces
  $
    (sum_(k = 1)^n Z_k - n mu_Z) / (sigma_Z sqrt(n)) ->^d Y tilde Normal(0, 1) quad "cuando" n -> oo.
  $
]

Con la media muestral $overline(Z)_n := 1/n sum_(k = 1)^n Z_k$:
$
  sqrt(n) (overline(Z)_n - mu_Z) / sigma_Z ->^d Normal(0, 1).
$

#nota[Convergencia en distribución: $PP(dots.c <= a) -> PP(Y <= a)$ para todo $a$. Informalmente, $overline(Z)_n approx Normal(mu_Z, sigma_Z^2 \/ n)$ para $n$ grande.]

=== El TCL para el paseo aleatorio

Para los pasos $plus.minus 1$: $quad mu_Z = EE[Z] = 0, quad sigma_Z = EE[Z^2]^(1\/2) = 1$.

#destacado[
  $
    X_n / sqrt(n) ->^d Y tilde Normal(0, 1),
    quad quad "es decir," quad
    X_n approx sqrt(n) thin Y .
  $
]

- Explica la campana del tablero de Galton.
- Explica la escala $sqrt(n)$: tras $n$ pasos, el paseo está a distancia $tilde sqrt(n)$.

=== Ejemplo: $PP(X_100 >= 10)$

#ejemplo[
  *Exacto.* $X_100 = 2 k - 100 >= 10 <=> k >= 55$:
  $
    PP(X_100 >= 10) = sum_(k = 55)^(100) binom(100, k) 2^(-100) approx 0.1841 .
  $
  #pause
  *Con el TCL.* $X_100 \/ 10 approx Y$:
  $quad PP(X_100 >= 10) approx PP(Y >= 1) = 1 - Phi(1) approx 0.1587$.
  #pause

  *Mejor.* $X_100$ es par, luego $X_100 >= 10 <=> X_100 > 8$. Partiendo la diferencia, $PP(Y >= 0.9) approx 0.1841$.
]

#nota[Es la llamada _corrección de continuidad_.]

=== Hacia el tiempo continuo

Queremos un proceso $W_t$ con $t in [0, oo)$. Damos $n$ pasos por unidad de tiempo:
$
  Delta t = 1 / n, quad quad "salto" = plus.minus h .
$

#definicion[Paseo aleatorio reescalado][
  $
    W_t^((n)) := X_(floor(n t)) / sqrt(n), quad t >= 0 .
  $
]

- Es constante a trozos: salta $plus.minus 1 \/ sqrt(n)$ en los instantes $k \/ n$.
- Saltos de tamaño $h = 1 \/ sqrt(n) = sqrt(Delta t)$, es decir, *$h^2 = Delta t$*.

=== ¿Por qué dividir por $sqrt(n)$?

Con saltos de tamaño $h$:
$
  var(h X_(floor(n t))) = h^2 floor(n t) approx h^2 n t .
$

#pause

- $h = 1 \/ n$: la varianza tiende a $0$. El límite es $0$ (ley de los grandes números).
- $h = 1$: la varianza tiende a $oo$. No hay límite.
- $h = 1 \/ sqrt(n)$: la varianza tiende a $t$. *Único límite no trivial.*

#destacado[En un proceso «difusivo», el espacio escala como la raíz del tiempo.]

=== Trayectorias reescaladas

#grid(
  columns: (2fr, 1fr),
  gutter: 1em,
  align: horizon,
  grafica(
    width: 12cm,
    height: 7.5cm,
    xlabel: $t$,
    ylabel: $W_t^((n))$,
    ..((10, 5), (100, 7), (1000, 3)).map(((n, s)) => lq.plot(
      range(n + 1).map(k => k / n),
      _acumular(_pasos(s, n)).map(x => x / calc.sqrt(n)),
      mark: none,
      step: end,
      stroke: if n == 10 { 1.6pt } else { 1pt },
      label: [$n = #n$],
    )),
  ),
  [
    - Saltos más pequeños y más frecuentes.
    - Para $n$ grande, ya no se distinguen los escalones.
    - En todos los casos, $W_1^((n))$ es de orden $1$.
  ],
)

=== La distribución de $W_t^((n))$

$
  W_t^((n)) = sqrt(floor(n t) / n) dot X_(floor(n t)) / sqrt(floor(n t)) .
$

#pause

- $floor(n t) \/ n -> t$.
- Por el TCL, $X_(floor(n t)) \/ sqrt(floor(n t)) ->^d Y tilde Normal(0, 1)$.

#destacado[
  $
    W_t^((n)) ->^d sqrt(t) thin Y tilde Normal(0, t).
  $
]

=== Incrementos

Sean $s = ell \/ n < t = k \/ n$. Entonces
$
  W_t^((n)) - W_s^((n)) = 1 / sqrt(n) sum_(j = ell + 1)^k Z_j ->^d Normal(0, t - s).
$

#pause

#align(center, cetz.canvas(length: 1.35cm, {
  import cetz.draw: *
  line((0, 0), (16, 0), stroke: 0.8pt + tinta, mark: (end: ">"))
  for (x, l) in ((0, $0$), (3, $s$), (7, $t$), (9.5, $r$), (14.5, $u$)) {
    line((x, -0.15), (x, 0.15), stroke: 0.8pt + tinta)
    content((x, -0.5), l)
  }
  rect((3, 0.3), (7, 1.2), fill: azul.lighten(80%), stroke: 0.8pt + azul)
  content((5, 0.75), text(fill: azul)[$Z_(ell + 1), dots, Z_k$])
  rect((9.5, 0.3), (14.5, 1.2), fill: acento.lighten(80%), stroke: 0.8pt + acento)
  content((12, 0.75), text(fill: acento)[$Z_(floor(n r) + 1), dots, Z_(floor(n u))$])
}))

Si $s < t <= r < u$, los incrementos $W_t^((n)) - W_s^((n))$ y $W_u^((n)) - W_r^((n))$ usan pasos $Z_j$ *distintos*: son *independientes*.

=== Ejercicio: covarianza

#ejercicio[
  Sean $s = ell \/ n <= t = k \/ n$. Probar que $cov(W_s^((n)), W_t^((n))) = s$.
]

#pause

*Solución.* Escribimos $W_t^((n)) = W_s^((n)) + (W_t^((n)) - W_s^((n)))$. El incremento es independiente de $W_s^((n))$ y tiene media cero, luego
$
  cov(W_s^((n)), W_t^((n))) = var(W_s^((n))) + 0 = ell / n = s.
$

#destacado[En general: $cov(W_s^((n)), W_t^((n))) approx min(s, t)$.]

=== Resumen

- TCL: $X_n \/ sqrt(n) ->^d Normal(0, 1)$.
- Reescalado: $W_t^((n)) = X_(floor(n t)) \/ sqrt(n)$, con saltos $sqrt(Delta t)$.
- En el límite:
  - $W_0^((n)) = 0$;
  - $W_t^((n)) - W_s^((n)) approx Normal(0, t - s)$;
  - incrementos sobre intervalos disjuntos son independientes.

#focus-slide[
  ¿Existe un proceso límite \ con estas propiedades? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: el movimiento browniano.]
]

// ===========================================================================
== El movimiento browniano
// ===========================================================================

=== Recordatorio

El paseo reescalado $W_t^((n)) = X_(floor(n t)) \/ sqrt(n)$ cumple, para $n$ grande:

+ Empieza en cero: $W_0^((n)) = 0$.
+ Incrementos aproximadamente normales: $W_t^((n)) - W_s^((n)) approx Normal(0, t - s)$.
+ Incrementos sobre intervalos disjuntos, independientes.

#pause

#destacado[Tomamos estas tres propiedades como *definición* del proceso límite.]

=== Movimiento browniano

#definicion[Movimiento browniano][
  Un proceso $(W_t)_(t >= 0)$, continuo en tiempo, con las propiedades
  - $W_0 = 0$;
  - si $t > s >= 0$, $quad W_t - W_s tilde Normal(0, t - s)$;
  - si $0 <= s < t <= u < r$, $quad W_t - W_s$ y $W_r - W_u$ son independientes.
]

- También se llama _proceso de Wiener_: de ahí la notación $W$.
- En particular $W_t tilde Normal(0, t)$: $quad EE[W_t] = 0$, $var(W_t) = t$.

=== El teorema de Donsker

Hemos construido $W$ de manera formal, como límite de paseos aleatorios:
$
  W_t := lim_(n -> oo) W_t^((n)).
$

#teorema[Teorema de Donsker][
  El límite anterior se da en sentido de distribuciones, y $W_t$ es un movimiento browniano.
]

#nota[
  Una construcción analítica, con funciones de Haar, en Evans (2013). En Björk (2019) se justifica con más detalle el paso al límite $Delta t -> 0$.
]

=== Del paseo al movimiento browniano

#grid(
  columns: (1.6fr, 1fr),
  gutter: 1em,
  align: horizon,
  image("../apuntes/figures/random-walk-limit.pdf", height: 80%),
  [
    Paseos reescalados $h X_(t \/ h^2)$, con $h = 2^(-2), dots, 2^(-9)$.

    Es $W_t^((n))$ con $h = 1 \/ sqrt(n)$.

    #v(0.5em)
    #notebook("random-walk-limit.jl")[Paseos y browniano]
  ],
)

=== Las trayectorias

Las trayectorias $t |-> W_t$ son *continuas*, pero muy irregulares.

#pause

#observacion[Heurística: no son derivables][
  El cociente incremental es
  $
    (W_(t + h) - W_t) / h tilde Normal(0, 1 / h),
  $
  cuya varianza $1\/h -> oo$ cuando $h -> 0$.
]

#pause

- *Autosemejanza:* para $c > 0$, $W_(c t) \/ sqrt(c)$ es otro movimiento browniano.
- Al hacer _zoom_, la trayectoria parece igual de irregular.

=== Ejemplo: probabilidades

#ejemplo[
  + $PP(W_1 > 1) = 1 - Phi(1) approx 0.159$.
  + $PP(W_4 > 2) = PP(W_4 \/ 2 > 1) = 1 - Phi(1) approx 0.159$, pues $W_4 \/ 2 tilde Normal(0, 1)$.
  + $PP(W_1 > 0, thin W_2 - W_1 > 0) = 1 / 2 dot 1 / 2 = 1 / 4$, por independencia.
  + $PP(W_2 - W_1 > 1, thin W_3 - W_2 > 1) = (1 - Phi(1))^2 approx 0.025$.
]

#observacion[
  En cambio, $W_1$ y $W_2$ *no* son independientes: comparten el tramo $[0, 1]$.
]

=== Ejercicio

#ejercicio[
  Sean $0 <= s <= t$. Calcular
  + $cov(W_s, W_t)$;
  + la distribución de $W_s + W_t$;
  + $EE[(W_t - W_s)^4]$.
]

#pause

*Solución.* Usamos $W_t = W_s + (W_t - W_s)$, con sumandos independientes.
+ $cov(W_s, W_t) = var(W_s) = s = min(s, t)$.
+ $W_s + W_t = 2 W_s + (W_t - W_s) tilde Normal(0, 4 s + t - s) = Normal(0, 3 s + t)$.
+ Si $X tilde Normal(0, sigma^2)$, $EE[X^4] = 3 sigma^4$: $quad EE[(W_t - W_s)^4] = 3 (t - s)^2$.

=== El paseo aleatorio sesgado

Ahora $PP(xi = +1) = p$ y $PP(xi = -1) = 1 - p$. Entonces
$
  mu_xi := EE[xi] = 2 p - 1, quad quad var(xi) = 1 - mu_xi^2 = 4 p (1 - p).
$

#pause

Si $p$ está *fijo* y $p != 1\/2$:
$
  1 / sqrt(n) sum_(k = 1)^(floor(t n)) xi_k approx (floor(t n) mu_xi) / sqrt(n) approx sqrt(n) thin mu_xi t -> plus.minus oo.
$

#pause

#destacado[El sesgo debe ser pequeño: $p = p_n$ con $sqrt(n) (2 p_n - 1) -> mu$, \ por ejemplo $p_n = 1/2 (1 + mu / sqrt(n))$.]

=== Movimiento browniano con deriva

#proposicion[
  Si $mu_xi = 2 p_n - 1$ cumple $sqrt(n) thin mu_xi -> mu$ y $W_t$ es un movimiento browniano,
  $
    1 / sqrt(n) sum_(k = 1)^(floor(t n)) xi_k ->^d mu t + W_t .
  $
]

#demostracion(titulo: [Esbozo])[
  Separamos media y fluctuación, y aplicamos el TCL ($var(xi) = 1 - mu_xi^2 -> 1$):
  $
    1 / sqrt(n) sum_(k = 1)^(floor(t n)) xi_k
    = underbrace(floor(t n) / n dot sqrt(n) thin mu_xi, -> mu t)
    + underbrace(1 / sqrt(n) sum_(k = 1)^(floor(t n)) (xi_k - mu_xi), ->^d W_t).
  $
]

=== Trayectorias con deriva

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let n = 400
    let deriva = 2
    let p = (1 + deriva / calc.sqrt(n)) / 2
    grafica(
      width: 12cm,
      height: 7.5cm,
      xlabel: $t$,
      ..(3, 8, 13, 21).map(s => lq.plot(
        range(n + 1).map(k => k / n),
        _acumular(_pasos(s, n, p: p)).map(x => x / calc.sqrt(n)),
        mark: none,
        stroke: 1pt,
      )),
      lq.plot((0, 1), (0, deriva), mark: none, stroke: (paint: tinta, thickness: 1.5pt, dash: "dashed"), label: $mu t$),
    )
  },
  [
    $mu = 2$, $n = 400$, luego
    $
      p_n = 1 / 2 (1 + 2 / 20) = 0.55 .
    $

    Las trayectorias fluctúan alrededor de la recta $mu t$, con desviación típica $sqrt(t)$.
  ],
)

=== Hacia los precios

En el árbol binomial, $log S_(n Delta t) = log S_0 + sum_k log R_k$ es un paseo con deriva. En el límite (semana 14):
$
  log S_t = log S_0 + kappa t + sigma W_t
  quad ==> quad
  S_t = S_0 e^(kappa t + sigma W_t) quad "log-normal".
$

#pause

#ejemplo[
  $S_0 = 100$, $kappa = 0.05$, $sigma = 0.2$, $t = 1$: $quad log S_1 tilde Normal(log 100 + 0.05, thin 0.04)$.
  - Mediana: $100 e^(0.05) approx 105.13$.
  - Media (log-normal, $EE[e^Y] = e^(mu + sigma^2\/2)$): $100 e^(0.05 + 0.02) approx 107.25$.
  - $PP(S_1 < 100) = PP(0.05 + 0.2 thin Y < 0) = Phi(-0.25) approx 0.401$.
]

=== Resumen

- *Movimiento browniano:* $W_0 = 0$, incrementos $Normal(0, t - s)$ independientes.
- *Donsker:* es el límite de los paseos reescalados $X_(floor(n t)) \/ sqrt(n)$.
- Trayectorias continuas, pero no derivables.
- Paseo con sesgo de orden $1 \/ sqrt(n)$ $->$ browniano con deriva $mu t + W_t$.
- $S_t = S_0 e^(kappa t + sigma W_t)$ es log-normal.

#focus-slide[
  Las trayectorias de $W$ no son derivables. \
  ¿Qué significa entonces $dif W_t$? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: cálculo de Itô.]
]

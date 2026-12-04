// LTeX: language=es
#import "tema.typ": *

// ---------------------------------------------------------------------------
// Utilidades de esta semana
// ---------------------------------------------------------------------------

// Número con exactamente n decimales (para tablas y nodos).
#let _fijo(x, n) = {
  let s = str(calc.round(x, digits: n))
  if not s.contains(".") { s += "." }
  s + "0" * (n - s.split(".").at(1).len())
}

// Valores de un derivado europeo en el árbol recombinante, hacia atrás.
// Devuelve V con V.at(j).at(i) = valor en el paso j con i subidas.
#let _valores(S0, u, d, r, dt, N, phi) = {
  let q = (calc.exp(r * dt) - d) / (u - d)
  let desc = calc.exp(-r * dt)
  let V = ((),) * (N + 1)
  V.at(N) = range(N + 1).map(i => phi(S0 * calc.pow(u, i) * calc.pow(d, N - i)))
  for j in range(N - 1, -1, step: -1) {
    let sig = V.at(j + 1)
    V.at(j) = range(j + 1).map(i => desc * (q * sig.at(i + 1) + (1 - q) * sig.at(i)))
  }
  V
}

// Precio de la call europea: e^(-rT) sum_j binom(N, j) q^j (1-q)^(N-j) (S_T - K)_+.
#let _call(S0, K, r, T, N, u, d) = {
  let q = (calc.exp(r * T / N) - d) / (u - d)
  let prob = calc.pow(1 - q, N)
  let suma = 0.0
  for j in range(N + 1) {
    suma += prob * calc.max(S0 * calc.pow(u, j) * calc.pow(d, N - j) - K, 0)
    prob = prob * (N - j) / (j + 1) * q / (1 - q)
  }
  calc.exp(-r * T) * suma
}

// Elección de u y d.
#let _crr(sigma, dt) = (calc.exp(sigma * calc.sqrt(dt)), calc.exp(-sigma * calc.sqrt(dt)))
#let _jr(r, sigma, dt) = {
  let nu = (r - sigma * sigma / 2) * dt
  (calc.exp(nu + sigma * calc.sqrt(dt)), calc.exp(nu - sigma * calc.sqrt(dt)))
}

// Probabilidad de riesgo neutro de llegar al nodo final con i subidas de n.
#let _prob-q(n, i) = {
  let c = calc.binom(n, i)
  let a = if i == 0 { none } else if i == 1 { $q$ } else { $q^#i$ }
  let b = if n - i == 0 { none } else if n - i == 1 { $(1 - q)$ } else { $(1 - q)^#(n - i)$ }
  $#if c > 1 { str(c) } #a #b$
}

// Nodo con dos líneas: precio (pequeño, gris) y valor del derivado.
#let _nodo(s, v) = align(center, text(size: 0.95em)[#text(size: 0.75em, fill: gris)[$#s$] \ $#v$])

= Árboles binomiales: el modelo de Jarrow-Rudd y las opciones europeas

#notebook("binomial-tree-call.jl")[El valor de una _call_ europea]

// ===========================================================================
== La medida de riesgo neutro en el árbol
// ===========================================================================

=== ¿Dónde estamos?

- Semana 6, un periodo: $q = (e^(r T) - d) \/ (u - d)$ y $H_0 = e^(-r T) EE^QQ [H_T]$.
- Semana 8, árbol de $N$ pasos: carteras autofinanciadas y replicación. Si $V_T = H_T$, entonces $H_t = V_t$.

#destacado[
  Objetivo: $H_0 = e^(-r T) EE^QQ [H_T]$ también en el árbol de $N$ pasos.
]

#pause

En cada nodo ya conocemos parte del camino: necesitamos *condicionar* a lo ocurrido.

=== Esperanza condicionada

#definicion[Valor esperado condicionado][
  Sean $X$, $Y$ variables aleatorias discretas. Si $PP(Y = y) > 0$,
  $
    EE^PP [X | Y = y] := sum_x x thin PP(X = x | Y = y) = sum_x x thin PP({X = x} inter {Y = y}) / PP(Y = y).
  $
  La esperanza condicionada es la variable aleatoria $EE^PP [X | Y] := g(Y)$, donde
  $
    g(y) := EE^PP [X | Y = y].
  $
]

$EE^PP [X | Y]$ es *aleatoria*: su valor depende del valor que tome $Y$.

=== Ejemplo

#grid(
  columns: (1fr, 1.25fr),
  gutter: 1em,
  align: horizon,
  arbol-binomial(
    2,
    (j, i) => $#calc.round(100 * calc.pow(1.1, i) * calc.pow(0.9, j - i), digits: 1)$,
    sube: $0.6$,
    baja: $0.4$,
    dx: 3,
    dy: 1.5,
  ),
  [
    $S_0 = 100$, $u = 1.1$, $d = 0.9$, $p = 0.6$.
    $
      EE[S_(2 Delta t) | S_(Delta t) = 110] & = 0.6 dot 121 + 0.4 dot 99 = 112.2 \
       EE[S_(2 Delta t) | S_(Delta t) = 90] & = 0.6 dot 99 + 0.4 dot 81 = 91.8
    $
    #pause
    Es decir,
    $
      EE[S_(2 Delta t) | S_(Delta t)] = 1.02 thin S_(Delta t).
    $
  ],
)

=== Propiedades que usaremos

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  [
    *Esperanza total*
    $
      EE[EE[X | Y]] = EE[X]
    $
  ],
  [
    *Lo conocido sale fuera*
    $
      EE[f(Y) X | Y] = f(Y) EE[X | Y]
    $
  ],
)

*Independencia:* si $X$ es independiente de $Y$, entonces $EE[X | Y] = EE[X]$.

#v(0.4em)

#observacion[
  De manera similar se define $EE^PP [X | cal(F)]$ para una $sigma$-álgebra $cal(F)$, y se tiene $EE^PP [X | Y] = EE^PP [X | sigma(Y)]$. Lo veremos en la semana 10.
]

=== Medida de riesgo neutro

Usamos el precio *descontado*
$
  tilde(S)_t := S_t / B_t = e^(-r t) S_t.
$

#definicion[Medida de riesgo neutro para un árbol binomial][
  Una medida de probabilidad $QQ tilde PP$ tal que
  $
    EE^QQ [tilde(S)_(t + Delta t) | tilde(S)_t] = tilde(S)_t,
  $
  es decir, $EE^QQ [tilde(S)_(t + Delta t) | tilde(S)_t = s] = s$ para todo $s$ con $PP(tilde(S)_t = s) > 0$.
]

Bajo $QQ$, el precio descontado no sube ni baja *en media*.

=== Martingalas

#ejercicio[
  Demostrar por inducción que si $t > s$ entonces
  $
    EE^QQ [tilde(S)_t | tilde(S)_s] = tilde(S)_s.
  $
]

#pause

*Esbozo.* El futuro de $tilde(S)$ solo depende de su valor presente, así que
$
  EE^QQ [tilde(S)_t | tilde(S)_s] = EE^QQ [EE^QQ [tilde(S)_t | tilde(S)_(t - Delta t)] | tilde(S)_s]
  = EE^QQ [tilde(S)_(t - Delta t) | tilde(S)_s] = dots.c = tilde(S)_s.
$

#destacado[$tilde(S)_t$ es una *martingala* bajo $QQ$: la mejor predicción del futuro es el presente.]

=== Existencia de la medida de riesgo neutro

#teorema[
  Existe una medida de riesgo neutro para el árbol binomial si y solo si $d < e^(r Delta t) < u$. En tal caso
  $
    q := QQ(S_(t + Delta t) = u S_t) = (e^(r Delta t) - d) / (u - d), quad
    QQ(S_(t + Delta t) = d S_t) = (u - e^(r Delta t)) / (u - d).
  $
]

#demostracion[
  En un nodo con $tilde(S)_t = s$, la definición exige
  $
    s = EE^QQ [tilde(S)_(t + Delta t) | tilde(S)_t = s] = q e^(-r Delta t) u s + (1 - q) e^(-r Delta t) d s.
  $
  Despejamos $q$. Como $QQ tilde PP$, ha de ser $0 < q < 1$, que equivale a $d < e^(r Delta t) < u$.
]

=== La medida $QQ$ en el árbol

#grid(
  columns: (1fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  arbol-binomial(
    3,
    (j, i) => if j < 3 { $bullet$ } else { _prob-q(3, i) },
    sube: $q$,
    baja: $1 - q$,
    dx: 2.6,
    dy: 1.7,
  ),
  [
    El mismo $q$ en todos los nodos:
    $
      QQ(bold(omega)) = q^a (1 - q)^(N - a),
    $
    y contando caminos,
    $
      QQ(S_T = u^j d^(N - j) S_0) = binom(N, j) q^j (1 - q)^(N - j).
    $
    - $QQ tilde PP$: ambas dan probabilidad positiva a todos los caminos.
    - La probabilidad real $p$ *no aparece*.
  ],
)

=== Ejemplo

#ejemplo[$S_0 = 1$, $u = 1.2$, $d = 0.9$, $r = 0$ y $N = 2$.]

#grid(
  columns: (1fr, 1.1fr),
  gutter: 1em,
  align: horizon,
  arbol-binomial(
    2,
    (j, i) => $#calc.round(calc.pow(1.2, i) * calc.pow(0.9, j - i), digits: 2)$,
    sube: $1 \/ 3$,
    baja: $2 \/ 3$,
    dx: 3,
    dy: 1.5,
  ),
  [
    $
      q = (1 - 0.9) / (1.2 - 0.9) = 1 / 3.
    $
    Probabilidades finales: $1\/9$, $4\/9$, $4\/9$.
    #pause
    $
      EE^QQ [S_(2 Delta t)] = (1.44 + 4 dot 1.08 + 4 dot 0.81) / 9 = 1 = S_0. quad checkmark
    $
  ],
)

=== Carteras autofinanciadas bajo $QQ$

#proposicion[
  En un árbol binomial, toda cartera autofinanciada $bold(theta)$ satisface
  $
    EE^QQ [tilde(V)_t^(bold(theta))] = V_0 quad "para todo" t.
  $
]

#v(0.5em)

- Recomponer la cartera *no crea ni destruye valor* (autofinanciación).
- Bajo $QQ$, cada activo descontado tiene incremento medio nulo (martingala).

#pause

#destacado[Una cartera autofinanciada descontada es también una martingala bajo $QQ$.]

=== Demostración

Multiplicando $bold(S)_t dot Delta bold(theta)_t = 0$ por $e^(-r t)$: $quad tilde(bold(S))_t dot Delta bold(theta)_t = 0$, $quad$ luego
$
  Delta tilde(V)_t = bold(theta)_(t + Delta t) dot Delta tilde(bold(S))_t.
$

#pause

$bold(theta)_(t + Delta t)$ solo depende de $S_0, dots, S_t$, y bajo $QQ$ los retornos son independientes:
$
  EE^QQ [bold(theta)_(t + Delta t) dot Delta tilde(bold(S))_t]
  = EE^QQ [bold(theta)_(t + Delta t) dot EE^QQ [Delta tilde(bold(S))_t | S_0, dots, S_t]] = 0.
$

Así $EE^QQ [tilde(V)_(t + Delta t)] = EE^QQ [tilde(V)_t] = dots.c = V_0$. #h(1fr) $square$

#nota[El bono descontado es constante, $tilde(B)_t = 1$, así que solo cuenta el activo $S$.]

=== Valoración con la medida de riesgo neutro

#corolario[Valor de un derivado][
  En el árbol binomial, sea $H$ un derivado. El mercado ${S, B, H}$ es libre de arbitraje si y solo si
  $
    H_0 = e^(-r T) EE^QQ [H_T].
  $
]

#demostracion[
  Como en un periodo, se construye una cartera autofinanciada $V$ con $V_T = H_T$ (lo haremos en la próxima clase). Por el teorema de replicación $H_t = V_t$, o hay arbitraje. Así
  $
    H_0 = V_0 = EE^QQ [tilde(V)_T] = EE^QQ [tilde(H)_T] = e^(-r T) EE^QQ [H_T].
  $
]

=== Ejercicio: el contrato a plazo

#ejercicio[
  En el árbol binomial, un contrato a plazo tiene $H_0 = 0$ y $H_T = S_T - F_0$. \
  Calcular el precio a plazo $F_0$ libre de arbitraje.
]

#pause

*Solución.* Por el corolario,
$
  0 = H_0 = e^(-r T) (EE^QQ [S_T] - F_0).
$
Como $tilde(S)$ es martingala, $EE^QQ [S_T] = e^(r T) EE^QQ [tilde(S)_T] = e^(r T) S_0$. Por tanto
$
  F_0 = S_0 e^(r T),
$
el mismo resultado que obtuvimos en la semana 4 *sin ningún modelo*.

#focus-slide[
  Ya sabemos que $C_0 = e^(-r T) EE^QQ [(S_T - K)_+]$. \
  ¿Podemos calcularlo explícitamente? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: la _call_ europea en $N$ pasos.]
]

// ===========================================================================
== La _call_ europea en $N$ pasos
// ===========================================================================

=== Recordatorio

#grid(
  columns: (1.1fr, 1fr),
  gutter: 1em,
  align: horizon,
  [
    Precio de la _call_ europea:
    $
      C_0 = e^(-r T) EE^QQ [(S_T - K)_+].
    $
    El precio final $S_T = u^j d^(N - j) S_0$ solo depende del número $j$ de subidas, que bajo $QQ$ es binomial:
    $
      QQ(S_T = u^j d^(N - j) S_0) = binom(N, j) q^j (1 - q)^(N - j).
    $
  ],
  arbol-binomial(
    3,
    (j, i) => if j < 3 { $bullet$ } else { _prob-q(3, i) },
    sube: $q$,
    baja: $1 - q$,
    dx: 2.4,
    dy: 1.6,
  ),
)

=== Precio de la _call_ europea

#teorema[
  El precio de no arbitraje de una _call_ europea en el árbol binomial es
  $
    C_0 = cases(
      S_0 op("B")(a; N, rho) - K e^(-r T) op("B")(a; N, q) & "si" u^N S_0 > K,
      0 & "si" u^N S_0 <= K,
    )
  $
  donde $T = N Delta t$ y, si $u^N S_0 > K$,
  $
    a := ceil((log K \/ S_0 - N log d) / (log u - log d)), quad
    q := (e^(r Delta t) - d) / (u - d), quad
    rho := e^(-r Delta t) u q.
  $
]

=== La función $op("B")$

$
  op("B")(a; N, p) := sum_(j = a)^N binom(N, j) p^j (1 - p)^(N - j)
$

#pause

- Si $X tilde op("B")(N, p)$ es binomial, entonces $op("B")(a; N, p) = PP(X >= a)$.
- En términos de la función de distribución:
$
  op("B")(a; N, p) = 1 - F_(op("B")(N, p)) (a - 1).
$
- Así se calcula en la práctica, con cualquier biblioteca de estadística.

=== Demostración (I): contar caminos

Si $K >= u^N S_0$, entonces $S_T <= K$ siempre: $(S_T - K)_+ = 0$ y $C_0 = 0$.

#pause

Si $K < u^N S_0$:
$
  EE^QQ [(S_T - K)_+] = sum_(j = 0)^N (u^j d^(N - j) S_0 - K)_+ QQ(S_T = u^j d^(N - j) S_0),
$
y contando caminos en el árbol
$
  C_0 = e^(-r T) sum_(j = 0)^N binom(N, j) q^j (1 - q)^(N - j) (u^j d^(N - j) S_0 - K)_+.
$

=== Demostración (II): la parte positiva

Sea $a$ el menor número de subidas con el que la opción acaba *dentro del dinero*:
$
  a := min {x in [0, N] inter ZZ : u^x d^(N - x) S_0 - K >= 0}.
$
Entonces
$
  (u^j d^(N - j) S_0 - K)_+ = cases(u^j d^(N - j) S_0 - K & "si" j >= a, 0 & "si" j < a.)
$

#pause

Tomando logaritmos, la condición es $x log u + (N - x) log d >= log K \/ S_0$, es decir
$
  x >= (log K \/ S_0 - N log d) / (log u - log d),
$
y $a$ es el primer entero que lo cumple (si sale negativo, $a = 0$).

=== Demostración (III): la medida $rho$

Repartiendo $e^(-r T) = (e^(-r Delta t))^j (e^(-r Delta t))^(N - j)$:
$
  C_0 = S_0 sum_(j = a)^N binom(N, j) (e^(-r Delta t) u q)^j (e^(-r Delta t) d (1 - q))^(N - j)
  - K e^(-r T) sum_(j = a)^N binom(N, j) q^j (1 - q)^(N - j).
$

#pause

Con $rho := e^(-r Delta t) u q$, la definición de $q$ da
$
  e^(-r Delta t) d (1 - q) = e^(-r Delta t) (u q + d (1 - q)) - rho = 1 - rho.
$
Por tanto
$
  C_0 = S_0 op("B")(a; N, rho) - K e^(-r T) op("B")(a; N, q). #h(2em) square
$

=== Interpretación

$
  C_0 = S_0 op("B")(a; N, rho) - K e^(-r T) op("B")(a; N, q)
$

- $op("B")(a; N, q) = QQ(S_T >= K)$: probabilidad (de riesgo neutro) de *ejercer*.
- $K e^(-r T) op("B")(a; N, q)$: valor hoy de *pagar* $K$ si se ejerce.
- $rho in (0, 1)$ es *otra* probabilidad de subida, y $S_0 op("B")(a; N, rho)$ es el valor hoy de *recibir* $S_T$ si se ejerce.

#v(0.4em)

#observacion[La fórmula de Black–Scholes (semana 14) tiene exactamente esta estructura.]

=== Ejercicio

#ejercicio[
  Valorar una opción _call_ europea con
  $
    S_0 = 1, quad u = 1.2, quad d = 0.9, quad K = 1, quad r = 0, quad T = 1, quad N = 2.
  $
]

#pause

*Solución.* $Delta t = 1\/2$ y $q = (1 - 0.9) \/ (1.2 - 0.9) = 1\/3$.

#table(
  columns: 4,
  align: center,
  table.header[$j$][$S_T$][$(S_T - 1)_+$][$QQ(S_T)$],
  [$2$], [$1.44$], [$0.44$], [$1\/9$],
  [$1$], [$1.08$], [$0.08$], [$4\/9$],
  [$0$], [$0.81$], [$0$], [$4\/9$],
)

$
  C_0 = (0.44 + 4 dot 0.08) / 9 = 0.76 / 9 = 19 / 225 approx 0.0844.
$

=== Con la fórmula cerrada

$
  a = ceil((log 1 - 2 log 0.9) / (log 1.2 - log 0.9)) = ceil(0.7325) = 1,
  quad quad
  rho = 1.2 dot 1 / 3 = 0.4.
$

#pause

$
  op("B")(1; 2, 0.4) = 1 - 0.6^2 = 0.64,
  quad quad
  op("B")(1; 2, 1\/3) = 1 - (2\/3)^2 = 5 / 9.
$

#pause

$
  C_0 = 1 dot 0.64 - 1 dot e^0 dot 5 / 9 = 0.0844. quad checkmark
$

=== Hacia atrás en el árbol

#let _C = _valores(1, 1.2, 0.9, 0, 0.5, 2, s => calc.max(s - 1, 0))

#grid(
  columns: (1.15fr, 1fr),
  gutter: 1em,
  align: horizon,
  arbol-binomial(
    2,
    (j, i) => _nodo(
      _fijo(calc.pow(1.2, i) * calc.pow(0.9, j - i), 2),
      _fijo(_C.at(j).at(i), 4),
    ),
    sube: $1 \/ 3$,
    baja: $2 \/ 3$,
    dx: 3.8,
    dy: 2.4,
  ),
  [
    #set par(justify: false)
    En cada nodo, un paso del modelo de un periodo:
    $
      C_t = e^(-r Delta t) (q thin C_(t + Delta t)^"sube" + (1 - q) C_(t + Delta t)^"baja").
    $
    - $C^"sube" = (0.44 + 2 dot 0.08) \/ 3 = 0.2$.
    - $C^"baja" = 0.08 \/ 3 approx 0.0267$.
    - $C_0 = (0.2 + 2 dot 0.0267) \/ 3 approx 0.0844$.
  ],
)

#nota[En cada nodo: precio del activo (gris) y valor de la _call_.]

=== La cartera de cobertura

En cada nodo: $theta^((1)) = (C^"sube" - C^"baja") \/ ((u - d) S_t)$ acciones y $theta^((2)) = C_t - theta^((1)) S_t$ unidades del bono (con $r = 0$, $B_t = 1$).

#table(
  columns: 5,
  align: center,
  table.header[Nodo][$S_t$][$C_t$][$theta^((1))$][$theta^((2))$],
  [$t = 0$], [$1$], [$0.0844$], [$26\/45 approx 0.578$], [$-37\/75 approx -0.493$],
  [sube], [$1.2$], [$0.2$], [$1$], [$-1$],
  [baja], [$0.9$], [$0.0267$], [$8\/27 approx 0.296$], [$-0.24$],
)

#pause

Autofinanciada: si sube, la cartera inicial vale $0.578 dot 1.2 - 0.493 = 0.2$, justo lo que cuesta la nueva, $1 dot 1.2 - 1 = 0.2$.

=== Ejercicio: la _put_

#ejercicio[
  Con los mismos datos, valorar la _put_ europea con $K = 1$ y comprobar la paridad #box[_put-call_]
  $
    C_0 - P_0 = S_0 - K e^(-r T).
  $
]

#pause

*Solución.* Los pagos son $(1 - S_T)_+ in {0, thin 0, thin 0.19}$, luego
$
  P_0 = 4 / 9 dot 0.19 = 0.76 / 9 approx 0.0844.
$
Como $S_0 = K$ y $r = 0$, la paridad dice $C_0 = P_0$. $quad checkmark$

=== Resumen

#destacado[
  $
    C_0 = e^(-r T) sum_(j = 0)^N binom(N, j) q^j (1 - q)^(N - j) (u^j d^(N - j) S_0 - K)_+
    = S_0 op("B")(a; N, rho) - K e^(-r T) op("B")(a; N, q)
  $
]

Tres formas de calcular el mismo número:
+ Sumar sobre los nodos finales con las probabilidades binomiales de $QQ$.
+ La fórmula cerrada con $op("B")$.
+ Hacia atrás en el árbol, nodo a nodo (y obtenemos la cobertura).

#focus-slide[
  ¿Cómo elegir $u$ y $d$ para que \ el árbol se parezca al mercado? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: los modelos de Cox–Ross–Rubinstein y Jarrow–Rudd.]
]

// ===========================================================================
== Calibrar $u$ y $d$: CRR y Jarrow–Rudd
// ===========================================================================

=== ¿Cómo elegir $u$ y $d$?

Hasta ahora $u$ y $d$ nos venían dados. En la práctica conocemos:
- el precio $S_0$ y el tipo de interés $r$;
- la *volatilidad* $sigma$: desviación típica anual de los retornos logarítmicos (semana 1).

#pause

Queremos muchos pasos: $N -> oo$ con $T = N Delta t$ fijo, es decir $Delta t -> 0$.

#destacado[¿Cómo deben depender $u$ y $d$ de $Delta t$ para que el modelo tenga sentido?]

=== Retornos logarítmicos

$
  log S_T = log S_0 + sum_(k = 1)^N log R_(k Delta t).
$

Escribimos
$
  log u = nu^((Delta t)) + sigma^((Delta t)), quad log d = nu^((Delta t)) - sigma^((Delta t)),
  quad "luego" quad log R_(k Delta t) = nu^((Delta t)) + sigma^((Delta t)) xi_k,
$
con $xi_k = plus.minus 1$.

#pause

Si $p = 1\/2$, los $xi_k$ tienen media $0$ y varianza $1$, y
$
  EE[log S_T] = log S_0 + N nu^((Delta t)), quad quad var(log S_T) = N (sigma^((Delta t)))^2.
$

=== La escala correcta

Como $N = T \/ Delta t$:
$
  EE[log S_T] = log S_0 + T dot nu^((Delta t)) / (Delta t), quad quad
  var(log S_T) = T dot (sigma^((Delta t)))^2 / (Delta t).
$

#pause

Para que tengan límite (finito y no nulo) cuando $Delta t -> 0$:
$
  nu := lim_(Delta t -> 0) nu^((Delta t)) / (Delta t), quad quad
  sigma := lim_(Delta t -> 0) sigma^((Delta t)) / sqrt(Delta t).
$

#destacado[La deriva escala con $Delta t$; la volatilidad, con $sqrt(Delta t)$.]

#nota[En la semana 14 veremos que, en el límite, $S_T$ es log-normal.]

=== Modelo de Cox–Ross–Rubinstein

La elección más sencilla: $nu^((Delta t)) = 0$ y $sigma^((Delta t)) = sigma sqrt(Delta t)$.

#destacado[
  $
    u = e^(sigma sqrt(Delta t)), quad quad d = e^(-sigma sqrt(Delta t)) = 1 / u.
  $
]

- $u d = 1$: subir y bajar devuelve el precio a $S_0$; el árbol es simétrico en escala logarítmica.
- No arbitraje: $e^(-sigma sqrt(Delta t)) < e^(r Delta t) < e^(sigma sqrt(Delta t))$ $<==>$ $|r| sqrt(Delta t) < sigma$. Se cumple si $Delta t$ es pequeño.
- La probabilidad de riesgo neutro $q -> 1\/2$ cuando $Delta t -> 0$.

=== Modelo de Jarrow–Rudd

Se toma $p = 1\/2$ y $nu^((Delta t)) = (r - sigma^2 \/ 2) Delta t$:

#destacado[
  $
    u = e^((r - sigma^2 \/ 2) Delta t + sigma sqrt(Delta t)), quad quad
    d = e^((r - sigma^2 \/ 2) Delta t - sigma sqrt(Delta t)).
  $
]

#pause

- Con $x = sigma sqrt(Delta t)$, la probabilidad de riesgo neutro es
  $
    q = (e^(x^2 \/ 2) - e^(-x)) / (e^x - e^(-x)) approx 1 / 2 quad (#text[el error es del orden de] x^3).
  $
- Así $QQ approx PP$ y, bajo $QQ$, $log S_T$ tiene media $approx log S_0 + (r - sigma^2 \/ 2) T$.
- Esta representación será muy útil para Black–Scholes (semana 14).

=== Ejemplo: $N = 4$

#let _dt4 = 0.25
#let _m4 = (
  ([Cox–Ross–Rubinstein], _crr(0.2, _dt4)),
  ([Jarrow–Rudd], _jr(0.05, 0.2, _dt4)),
)

$sigma = 0.2$, $r = 0.05$, $T = 1$, $S_0 = K = 100$. Entonces $Delta t = 0.25$ y $e^(r Delta t) approx 1.0126$.

#align(center, table(
  columns: 5,
  align: (left, center, center, center, center),
  table.header[Modelo][$u$][$d$][$q$][$C_0$],
  ..for (nombre, (u, d)) in _m4 {
    let q = (calc.exp(0.05 * _dt4) - d) / (u - d)
    (
      nombre,
      $#_fijo(u, 4)$,
      $#_fijo(d, 4)$,
      $#_fijo(q, 4)$,
      $#_fijo(_call(100, 100, 0.05, 1, 4, u, d), 2)$,
    )
  },
))

#pause

Con solo $4$ pasos los precios difieren. ¿Y cuando $N$ crece?

=== Convergencia cuando $N -> oo$

#let _Ns = range(1, 51)
#let _bs = 10.4506 // Black–Scholes con S0 = K = 100, r = 0.05, sigma = 0.2, T = 1

#grid(
  columns: (2.2fr, 1fr),
  gutter: 2em,
  align: horizon,
  grafica(
    width: 12cm,
    height: 8cm,
    xlabel: $N$,
    ylabel: $C_0$,
    ylim: (9.4, 12.4),
    lq.plot(_Ns, _Ns.map(n => _call(100, 100, 0.05, 1, n, .._crr(0.2, 1 / n))), mark-size: 3.5pt, label: [CRR]),
    lq.plot(_Ns, _Ns.map(n => _call(100, 100, 0.05, 1, n, .._jr(0.05, 0.2, 1 / n))), mark-size: 3.5pt, label: [JR]),
    lq.hlines(_bs, stroke: (paint: gris, dash: "dashed"), label: [límite]),
  ),
  [
    #set par(justify: false)
    Mismos datos que el ejemplo anterior.

    - Ambos convergen al mismo valor, $approx 10.45$.
    - CRR oscila entre $N$ par e impar.
    - El límite es la fórmula de Black–Scholes (semana 14).
  ],
)

=== Programar la fórmula cerrada

#notebook("binomial-tree-call.jl")[El valor de una _call_ europea]

#text(size: 1.2em)[
```julia
using Distributions
B(a, N, p) = 1 - cdf(Binomial(N, p), a - 1)

function call_europea(; S₀, K, r, Δt, N, u, d)
    T = N * Δt
    u^N * S₀ <= K && return 0.0
    q = (exp(r * Δt) - d) / (u - d)
    ρ = exp(-r * Δt) * u * q
    a = ceil((log(K / S₀) - N * log(d)) / (log(u) - log(d)))
    return S₀ * B(a, N, ρ) - K * exp(-r * T) * B(a, N, q)
end
```
]

=== Programar hacia atrás

Válido para *cualquier* pago $phi.alt(S_T)$:

#text(size: 1.2em)[
```julia
function europea(φ; S₀, r, Δt, N, u, d)
    q = (exp(r * Δt) - d) / (u - d)
    V = [φ(S₀ * u^i * d^(N - i)) for i in 0:N]       # valores en T
    for j in N-1:-1:0                                 # hacia atrás
        V = [exp(-r * Δt) * (q * V[i+2] + (1 - q) * V[i+1]) for i in 0:j]
    end
    return V[1]
end
```
]

- No usa coeficientes binomiales: no hay desbordamientos.
- Coste: unas $N^2 \/ 2$ operaciones.
- La semana que viene añadiremos *una línea* para las opciones americanas.

=== El _notebook_

#notebook("binomial-tree-call.jl")[El valor de una _call_ europea]

#v(0.3em)

+ Compara `B(a, N, p)` (con `Distributions.jl`) con la suma explícita `B2`. \
  *Ejercicio:* explicar las discrepancias que aparecen.
+ `B2(25, 100, 0.1)` falla: $binom(100, 25) approx 2.4 dot 10^23$ no cabe en un entero de 64 bits ($approx 9.2 dot 10^18$).
+ Dibuja $C_0$ como función de $K$.

#pause

#nota[Pista para el ejercicio: cuando $op("B")(a; N, p)$ es muy pequeño, $1 - F(a - 1)$ resta dos números casi iguales y pierde precisión relativa.]

=== Precio en función de $K$

#let _u5 = calc.exp(0.5 * calc.sqrt(0.2))
#let _Ks = lq.linspace(0, 2.5, num: 126)

#grid(
  columns: (1.9fr, 1fr),
  gutter: 2.5em,
  align: horizon,
  grafica(
    width: 11cm,
    height: 8cm,
    xlabel: $K$,
    ylabel: $C_0$,
    ylim: (0, 1.05),
    lq.plot(_Ks, _Ks.map(k => _call(1, k, 0, 1, 5, _u5, 1 / _u5)), mark: none, stroke: 1.5pt, label: [$N = 5$]),
    lq.plot(_Ks, _Ks.map(k => calc.max(1 - k, 0)), mark: none, stroke: (dash: "dashed"), label: [$(S_0 - K)_+$]),
  ),
  [
    #set par(justify: false)
    $S_0 = 1$, $r = 0$, $sigma = 0.5$, CRR con $N = 5$.

    - $C_0 (0) = S_0$.
    - Decreciente y convexa.
    - Lineal a trozos: cambia de pendiente en los nodos finales $u^j d^(N - j) S_0$.
  ],
)

=== Ejercicio de programación

#ejercicio[
  + Escribir un programa que valore opciones europeas de manera automática, para cualquier pago $phi.alt(S_T)$.
  + Valorar una _put_ con los modelos CRR y Jarrow–Rudd para $N = 1, dots, 100$ y dibujar ambas sucesiones.
  + Comprobar numéricamente la paridad #box[_put-call_].
  + Dibujar el árbol de la _call_ del ejemplo con $N = 4$, indicando en cada nodo el precio y la cartera de cobertura.
]

#focus-slide[
  ¿Y si el poseedor puede ejercer \ la opción *antes* de $T$? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: opciones americanas.]
]

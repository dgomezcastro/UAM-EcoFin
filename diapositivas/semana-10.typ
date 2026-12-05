// LTeX: language=es
#import "tema.typ": *

// ---------------------------------------------------------------------------
// Utilidades de esta semana
// ---------------------------------------------------------------------------

// Número con exactamente n decimales.
#let _fijo(x, n) = {
  let s = str(calc.round(x, digits: n))
  if not s.contains(".") { s += "." }
  s + "0" * (n - s.split(".").at(1).len())
}

#let _crr(sigma, dt) = (calc.exp(sigma * calc.sqrt(dt)), calc.exp(-sigma * calc.sqrt(dt)))
#let _call(K) = s => calc.max(s - K, 0)
#let _put(K) = s => calc.max(K - s, 0)

// Valoración hacia atrás en el árbol recombinante (americana o europea).
// V.at(j).at(i): valor en el paso j con i subidas; M.at(j).at(i): valor de mantener.
#let _opcion(S0, u, d, r, dt, N, phi, americana: true) = {
  let q = (calc.exp(r * dt) - d) / (u - d)
  let desc = calc.exp(-r * dt)
  let S(j, i) = S0 * calc.pow(u, i) * calc.pow(d, j - i)
  let V = ((),) * (N + 1)
  let M = ((),) * (N + 1)
  V.at(N) = range(N + 1).map(i => phi(S(N, i)))
  for j in range(N - 1, -1, step: -1) {
    let sig = V.at(j + 1)
    let m = range(j + 1).map(i => desc * (q * sig.at(i + 1) + (1 - q) * sig.at(i)))
    M.at(j) = m
    V.at(j) = range(j + 1).map(i => if americana { calc.max(phi(S(j, i)), m.at(i)) } else { m.at(i) })
  }
  (V: V, M: M, q: q)
}

// ¿Se ejerce en el nodo (j, i)? Devuelve "si", "indiferente" o "no".
#let _ejercicio(res, S0, u, d, N, phi, j, i) = {
  let e = phi(S0 * calc.pow(u, i) * calc.pow(d, j - i))
  if e <= 0 { "no" } else if j == N { "si" } else {
    let m = res.M.at(j).at(i)
    if calc.abs(e - m) < 1e-9 { "indiferente" } else if e > m { "si" } else { "no" }
  }
}

// Color de los nodos: rojo si se ejerce, cobre si es indiferente.
#let _colores(res, S0, u, d, N, phi) = (j, i) => {
  let c = _ejercicio(res, S0, u, d, N, phi, j, i)
  if c == "si" { rojo } else if c == "indiferente" { acento } else { none }
}

// Nodo con dos líneas: precio (pequeño, gris) y valor de la opción.
#let _nodo(s, v) = align(center, text(size: 0.95em)[#text(size: 0.75em, fill: gris)[$#s$] \ $#v$])

// Árbol con precio y valor en cada nodo, coloreando los nodos de ejercicio.
#let _arbol-opcion(S0, u, d, r, dt, N, phi, dx: 3.8, dy: 2.4, sube: none, baja: none) = {
  let res = _opcion(S0, u, d, r, dt, N, phi)
  arbol-binomial(
    N,
    (j, i) => _nodo(_fijo(S0 * calc.pow(u, i) * calc.pow(d, j - i), 2), _fijo(res.V.at(j).at(i), 4)),
    sube: sube,
    baja: baja,
    dx: dx,
    dy: dy,
    color-nodo: _colores(res, S0, u, d, N, phi),
  )
}

// Ejemplos de la clase: S0 = 1, u = 1.2, d = 0.9, K = 1, T = 1, N = 2.
#let _callA = _opcion(1, 1.2, 0.9, 0, 0.5, 2, _call(1))
#let _putA = _opcion(1, 1.2, 0.9, 0.1, 0.5, 2, _put(1))
#let _putE = _opcion(1, 1.2, 0.9, 0.1, 0.5, 2, _put(1), americana: false)
#let _putA3 = _opcion(1, 1.2, 0.9, 0.1, 1 / 3, 3, _put(1))
#let _putE3 = _opcion(1, 1.2, 0.9, 0.1, 1 / 3, 3, _put(1), americana: false)

// Frontera libre de una put: S0 = K = 100, sigma = 0.3, r = 0.1, T = 1 (CRR).
#let (_u6, _d6) = _crr(0.3, 1 / 6)
#let _put6 = _opcion(100, _u6, _d6, 0.1, 1 / 6, 6, _put(100))
#let _put6E = _opcion(100, _u6, _d6, 0.1, 1 / 6, 6, _put(100), americana: false)

#let (_u40, _d40) = _crr(0.3, 1 / 40)
#let _put40 = _opcion(100, _u40, _d40, 0.1, 1 / 40, 40, _put(100))
#let _region = {
  let (ex, ey, cx, cy) = ((), (), (), ())
  for j in range(41) {
    for i in range(j + 1) {
      let s = 100 * calc.pow(_u40, i) * calc.pow(_d40, j - i)
      if s < 45 or s > 200 { continue }
      if _ejercicio(_put40, 100, _u40, _d40, 40, _put(100), j, i) == "no" {
        cx.push(j / 40)
        cy.push(s)
      } else {
        ex.push(j / 40)
        ey.push(s)
      }
    }
  }
  (ex: ex, ey: ey, cx: cx, cy: cy)
}

// Particiones que generan la filtración en un árbol de 3 pasos.
#let _particiones = cetz.canvas({
  import cetz.draw: *
  let w = 2.1
  let h = 1.6
  let omegas = ("111", "110", "101", "100", "011", "010", "001", "000")
  let filas = ($cal(F)_0$, $cal(F)_(Delta t)$, $cal(F)_(2 Delta t)$, $cal(F)_(3 Delta t)$)
  let nombres = (($Omega$,), ($A_1$, $A_0$), ($A_11$, $A_10$, $A_01$, $A_00$), none)
  for (k, o) in omegas.enumerate() {
    content((k * w, 0.95), text(size: 0.8em, fill: gris, raw(o)))
  }
  for (r, nombre) in filas.enumerate() {
    let y = -r * h
    content((-0.9, y), nombre, anchor: "east")
    let tam = calc.pow(2, 3 - r)
    for b in range(calc.pow(2, r)) {
      let x0 = b * tam * w - 0.6
      let x1 = ((b + 1) * tam - 1) * w + 0.6
      rect((x0, y - 0.55), (x1, y + 0.55), radius: 0.22, stroke: 0.8pt + acento, fill: acento-claro.lighten(55%))
      if nombres.at(r) != none {
        content(((x0 + x1) / 2, y - 0.27), text(size: 0.75em, fill: acento, nombres.at(r).at(b)))
      }
    }
    for k in range(8) {
      circle((k * w, if r < 3 { y + 0.2 } else { y }), radius: 0.08, fill: tinta, stroke: none)
    }
  }
})

= Árboles binomiales: opciones americanas y ejercicio óptimo

// ===========================================================================
== Opciones americanas en el árbol
// ===========================================================================

=== ¿Dónde estamos?

- Semana 9, opciones europeas: se valoran *hacia atrás* desde $V_T = phi.alt(S_T)$,
$
  V_t = e^(-r Delta t) EE^QQ [V_(t + Delta t) | S_t].
$
- Semana 4: una opción *americana* puede ejercerse en *cualquier* momento $t <= T$, al precio $K$.

#pause

#destacado[¿Cuánto vale poder elegir *cuándo* ejercer?]

Sea $phi.alt(s) = (s - K)_+$ para una _call_, o $phi.alt(s) = (K - s)_+$ para una _put_.

=== Ejercer o esperar

En cada nodo del árbol, el poseedor de la opción puede:

+ *Ejercer* la opción y ganar $phi.alt(S_t)$.
+ *Mantener* la opción una unidad de tiempo más. Siguiendo la teoría de opciones europeas, eso vale
$
  e^(-r Delta t) EE^QQ [V_(t + Delta t) | S_t].
$

#pause

#destacado[Un poseedor racional elige la opción que *más vale*.]

=== La recursión hacia atrás

$
  V_T & = phi.alt(S_T), \
  V_t & = max (
          underbrace(phi.alt(S_t), "valor de ejercer" \ "la opción"), quad
          underbrace(e^(-r Delta t) EE^QQ [V_(t + Delta t) | S_t], "valor de mantener la opción" \ "una unidad de tiempo")
        ) quad "para" t = 0, dots, T - Delta t.
$

- $V_t$ solo depende del valor «futuro»: se resuelve en $t = T - Delta t, T - 2 Delta t, dots, 0$.
- Sin el máximo, es exactamente la valoración europea.

=== Notación en el árbol

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1em,
  align: horizon,
  [
    $
      V_j^((i)) := [V_t "en" t = j Delta t "si" S_t = S_0 u^i d^(j - i)].
    $
    Con $T = N Delta t$, en los nodos finales
    $
      V_N^((i)) = phi.alt(S_0 u^i d^(N - i)).
    $
  ],
  arbol-binomial(2, (j, i) => $V_#j^((#i))$, sube: $q$, baja: $1 - q$, dx: 3, dy: 1.9),
)

Y para $j < N$:

#destacado[
  $
    V_j^((i)) = max (phi.alt(S_0 u^i d^(j - i)), quad e^(-r Delta t) (q V_(j + 1)^((i + 1)) + (1 - q) V_(j + 1)^((i))))
  $
]

=== Ejemplo: _call_ americana

#ejercicio[
  Valorar una _call_ americana con $S_0 = 1$, $u = 1.2$, $d = 0.9$, $K = 1$, $r = 0$, $T = 1$, $N = 2$.
]

#pause

*Solución.* $q = 1\/3$ y $e^(-r Delta t) = 1$. En $T$: pagos $0.44$, $0.08$, $0$.

#table(
  columns: 5,
  align: center,
  table.header[Nodo][$S_t$][Ejercer][Mantener][$V_t$],
  [$V_1^((1))$], [$1.2$], [$0.2$], [$(0.44 + 2 dot 0.08) \/ 3 = 0.2$], [$0.2$],
  [$V_1^((0))$], [$0.9$], [$0$], [$0.08 \/ 3 approx 0.0267$], [$0.0267$],
  [$V_0^((0))$], [$1$], [$0$], [$(0.2 + 2 dot 0.0267) \/ 3 approx 0.0844$], [$0.0844$],
)

=== _Call_ americana: el árbol

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1em,
  align: horizon,
  _arbol-opcion(1, 1.2, 0.9, 0, 0.5, 2, _call(1), sube: $1 \/ 3$, baja: $2 \/ 3$),
  [
    #set par(justify: false)
    $V_0 = #_fijo(_callA.V.at(0).at(0), 4)$: *el mismo* precio que la _call_ europea (semana 9).

    En el nodo de subida, ejercer y mantener valen lo mismo, $0.2$: es *indiferente*.

    En ningún nodo es estrictamente mejor ejercer antes de $T$.
  ],
)

#nota[Rojo: se ejerce. Cobre: ejercer y mantener valen lo mismo. En gris, el precio del activo.]

=== ¿Conviene ejercer antes una _call_?

#ejercicio[
  Si $r >= 0$, demostrar que nunca es estrictamente mejor ejercer antes una _call_ americana. Deducir que vale lo mismo que la europea.
]

#pause

*Solución.* Como $V_(t + Delta t) >= (S_(t + Delta t) - K)_+$ y $x |-> x_+$ es convexa (Jensen),
$
  e^(-r Delta t) EE^QQ [V_(t + Delta t) | S_t]
  >= e^(-r Delta t) (EE^QQ [S_(t + Delta t) | S_t] - K)_+
  = (S_t - e^(-r Delta t) K)_+
  >= (S_t - K)_+.
$
El máximo siempre se alcanza en «mantener»: la recursión es la europea.

=== Ejemplo: _put_ americana

Mismos datos, pero ahora una _put_ con $K = 1$ y $r = 0.1$: $e^(r Delta t) = e^(0.05) approx 1.0513$ y
$
  q = (e^(0.05) - 0.9) / (1.2 - 0.9) approx #_fijo(_putA.q, 4).
$

#pause

En $T$ los pagos son $0$, $0$ y $0.19$.

#table(
  columns: 5,
  align: center,
  table.header[Nodo][$S_t$][Ejercer][Mantener][$V_t$],
  [$V_1^((1))$], [$1.2$], [$0$], [$0$], [$0$],
  [$V_1^((0))$], [$0.9$], [*$0.1$*], [$e^(-0.05) (1 - q) dot 0.19 approx #_fijo(_putA.M.at(1).at(0), 4)$], [$0.1$],
  [$V_0^((0))$], [$1$], [$0$], [$e^(-0.05) (1 - q) dot 0.1 approx #_fijo(_putA.M.at(0).at(0), 4)$], [$#_fijo(_putA.V.at(0).at(0), 4)$],
)

=== _Put_ americana: el árbol

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1em,
  align: horizon,
  _arbol-opcion(1, 1.2, 0.9, 0.1, 0.5, 2, _put(1), sube: $q$, baja: $1 - q$),
  [
    #set par(justify: false)
    Si el activo baja a $0.9$, *conviene ejercer ya*: $0.1 > #_fijo(_putA.M.at(1).at(0), 4)$.

    - _Put_ americana: $V_0 approx #_fijo(_putA.V.at(0).at(0), 4)$.
    - _Put_ europea: $P_0 approx #_fijo(_putE.V.at(0).at(0), 4)$.

    El derecho a ejercer antes vale $approx #_fijo(_putA.V.at(0).at(0) - _putE.V.at(0).at(0), 4)$.
  ],
)

#nota[Rojo: se ejerce. En gris, el precio del activo.]

=== ¿Por qué ejercer antes una _put_?

- Una _put_ paga *como mucho* $K$: cuando $S_t$ es pequeño, ya hemos ganado casi todo lo posible.
- Con $r > 0$, cobrar $K - S_t$ *hoy* permite ganar intereses hasta $T$.
- En el ejemplo, en $S = 0.9$:
  - ejercer: $0.1$ hoy;
  - esperar: $0.19$ solo si vuelve a bajar ($1 - q approx 0.50$), descontado: $approx #_fijo(_putA.M.at(1).at(0), 4)$.

#pause

#destacado[Para la _call_ esperar nunca es peor; para la _put_, a veces sí.]

=== Propiedades

#proposicion[
  Para una opción americana con pago $phi.alt$ y la europea con el mismo pago:
  + $V_t^"am" >= phi.alt(S_t)$: siempre se puede ejercer.
  + $V_t^"am" >= V_t^"eur"$: más derechos, más valor.
]

#demostracion[
  1 es inmediata. Para 2, hacia atrás: en $T$ coinciden; si ya sabemos que $V^"am" >= V^"eur"$ en $t + Delta t$,
  $
    V_t^"am" >= e^(-r Delta t) EE^QQ [V_(t + Delta t)^"am" | S_t] >= e^(-r Delta t) EE^QQ [V_(t + Delta t)^"eur" | S_t] = V_t^"eur".
  $
]

La _call_ (con $r >= 0$) cumple 2 con igualdad; la _put_ con $r > 0$, en general no.

#focus-slide[
  ¿Dónde está la frontera \ entre *ejercer* y *esperar*? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: ejercicio óptimo y frontera libre.]
]

// ===========================================================================
== Ejercicio óptimo y frontera libre
// ===========================================================================

=== Recordatorio

#destacado[
  $
    V_N^((i)) = phi.alt(S_0 u^i d^(N - i)), quad
    V_j^((i)) = max (phi.alt(S_0 u^i d^(j - i)), quad e^(-r Delta t) (q V_(j + 1)^((i + 1)) + (1 - q) V_(j + 1)^((i))))
  $
]

En cada nodo, una de dos:
- *Región de ejercicio:* $V_t = phi.alt(S_t)$ (con $phi.alt(S_t) > 0$). Ejercer es óptimo.
- *Región de continuación:* $V_t > phi.alt(S_t)$. Es mejor esperar.

#pause

¿Es $V_t$ realmente el precio? ¿Qué forma tienen estas regiones?

=== La opción americana es un derivado

#ejercicio[
  Como el mercado ${S, B}$ en el árbol es completo, cualquier derivado se puede escribir como una cartera autofinanciada.
  + Comprobar que la recursión define un _derivado_ en nuestro sentido riguroso.
  + Suponer que la opción americana tiene precio $H_t$ y comprobar que si $V_t != H_t$, entonces el mercado ${S, B, H}$ admite arbitraje.
]

*Sugerencia:* considerar el máximo de los $t$ donde no coinciden y distinguir casos.

#pause

*Apartado 1.* Por inducción hacia atrás, $V_t = v(t, S_t)$ es función del precio actual, luego $V_t = h_t (S_0, dots, S_t)$.

=== Idea de la solución del apartado 2

Sea $t_0$ el último tiempo con $H_(t_0) != V_(t_0)$ (en $t_0 + Delta t$ ya es $H = V$) y sea
$
  c := e^(-r Delta t) EE^QQ [V_(t_0 + Delta t) | S_(t_0)] <= V_(t_0)
$
el coste en $t_0$ de la cartera que replica $V_(t_0 + Delta t)$.

#pause

- *Si $H_(t_0) < V_(t_0)$:* compramos la opción. Si $V_(t_0) = phi.alt(S_(t_0))$, la ejercemos y ganamos $V_(t_0) - H_(t_0) > 0$. Si no, $V_(t_0) = c$: vendemos la cartera que replica $V_(t_0 + Delta t)$ y en $t_0 + Delta t$ vendemos la opción a $H = V$. Ganancia: $V_(t_0) - H_(t_0) > 0$.

#pause

- *Si $H_(t_0) > V_(t_0)$:* vendemos la opción. Si el comprador ejerce en $t_0$, pagamos $phi.alt(S_(t_0)) <= V_(t_0) < H_(t_0)$. Si no, compramos por $c < H_(t_0)$ la cartera que replica $V_(t_0 + Delta t)$, y con ella compramos en $t_0 + Delta t$ una opción igual a la vendida.

=== Ejercicio óptimo y frontera libre

#definicion[
  - *Región de ejercicio:* nodos con $V_t = phi.alt(S_t) > 0$.
  - *Región de continuación:* nodos con $V_t > phi.alt(S_t)$.
  - La frontera entre ambas regiones se llama a veces *frontera libre*.
]

#pause

- *Estrategia óptima:* ejercer la *primera vez* que se entra en la región de ejercicio.
- Para una _put_: se ejerce cuando $S_t$ cae por debajo de un valor crítico $s^*(t)$.
- Es «libre» porque no se conoce de antemano: se determina a la vez que $V$.

=== La frontera libre en el árbol

#grid(
  columns: (1.6fr, 1fr),
  gutter: 1em,
  align: horizon,
  arbol-binomial(
    6,
    (j, i) => text(size: 0.75em, $#_fijo(100 * calc.pow(_u6, i) * calc.pow(_d6, j - i), 1)$),
    dx: 2.5,
    dy: 0.95,
    color-nodo: _colores(_put6, 100, _u6, _d6, 6, _put(100)),
  ),
  [
    #set par(justify: false)
    _Put_ americana con $S_0 = K = 100$, $sigma = 0.3$, $r = 0.1$, $T = 1$; CRR con $N = 6$.

    En rojo, los nodos en los que se ejerce.

    - Americana: $V_0 approx #_fijo(_put6.V.at(0).at(0), 2)$.
    - Europea: $P_0 approx #_fijo(_put6E.V.at(0).at(0), 2)$.
  ],
)

=== La región de ejercicio

#grid(
  columns: (2fr, 1fr),
  gutter: 2em,
  align: horizon,
  grafica(
    width: 12cm,
    height: 7.5cm,
    xlabel: $t$,
    ylabel: $S_t$,
    ylim: (40, 205),
    lq.scatter(_region.cx, _region.cy, size: 5pt, color: azul, label: [esperar]),
    lq.scatter(_region.ex, _region.ey, size: 5pt, color: rojo, label: [ejercer]),
    lq.hlines(100, stroke: (paint: gris, dash: "dashed"), label: $K$),
  ),
  [
    #set par(justify: false)
    Mismos datos, $N = 40$. Cada punto es un nodo del árbol.

    - Se ejerce si $S_t <= s^*(t)$.
    - $s^*(t)$ crece hacia $K$ cuando $t -> T$.
    - En el árbol la frontera es escalonada; en el límite $Delta t -> 0$ es una curva.
  ],
)

=== Americana frente a europea

#let _S0s = lq.linspace(0.5, 1.5, num: 41)
#let (_uP, _dP) = _crr(0.3, 1 / 30)

#grid(
  columns: (2fr, 1fr),
  gutter: 2em,
  align: horizon,
  grafica(
    width: 12cm,
    height: 7.5cm,
    xlabel: $S_0$,
    ylabel: [precio],
    lq.plot(_S0s, _S0s.map(s0 => _opcion(s0, _uP, _dP, 0.1, 1 / 30, 30, _put(1)).V.at(0).at(0)), mark: none, stroke: 1.5pt, label: [americana]),
    lq.plot(_S0s, _S0s.map(s0 => _opcion(s0, _uP, _dP, 0.1, 1 / 30, 30, _put(1), americana: false).V.at(0).at(0)), mark: none, stroke: 1.5pt, label: [europea]),
    lq.plot(_S0s, _S0s.map(s0 => calc.max(1 - s0, 0)), mark: none, stroke: (dash: "dashed"), label: $(K - S_0)_+$),
  ),
  [
    #set par(justify: false)
    _Put_ con $K = 1$, $sigma = 0.3$, #box($r = 0.1$), $T = 1$; CRR, $N = 30$.

    - La americana nunca está por debajo del pago: si $S_0$ es pequeño, *coincide* con él.
    - La europea puede valer *menos* que el pago inmediato.
  ],
)

=== Ejercicio de programación

#ejercicio[
  + Escribir un programa que calcule el valor de una opción americana en función de $(K, r, N, u, d)$.
  + Dibujar el árbol y señalar en rojo los estados en los que la opción se ha ejercido, es decir, cuando $V_t = phi.alt(S_t)$.
]

#pause

*Pistas.*
- Partir del programa europeo de la semana 9 (hacia atrás).
- Guardar, además del valor, si en cada nodo $phi.alt(S_t) >= $ valor de mantener.
- Comprobar el programa con los ejemplos de la clase anterior.

=== Programar la opción americana

#text(size: 1.15em)[
  ```julia
  function americana(φ; S₀, r, Δt, N, u, d)
      q = (exp(r * Δt) - d) / (u - d)
      S(j, i) = S₀ * u^i * d^(j - i)
      V = [φ(S(N, i)) for i in 0:N]
      for j in N-1:-1:0
          V = [max(φ(S(j, i)), exp(-r * Δt) * (q * V[i+2] + (1 - q) * V[i+1]))
               for i in 0:j]
      end
      return V[1]
  end
  ```
]

Respecto a la europea (semana 9), solo cambia el `max`.

=== Ejercicio: más pasos

#ejercicio[
  Valorar la _put_ americana con $S_0 = 1$, $u = 1.2$, $d = 0.9$, $K = 1$, $r = 0.1$, $T = 1$ y ahora $N = 3$. ¿En qué nodos se ejerce? ¿Se ejerce en $S = 0.9$, como con $N = 2$?
]

#pause

#grid(
  columns: (1.4fr, 1fr),
  gutter: 1em,
  align: horizon,
  _arbol-opcion(1, 1.2, 0.9, 0.1, 1 / 3, 3, _put(1), dx: 3.2, dy: 1.85),
  [
    #set par(justify: false)
    $Delta t = 1\/3$, $q approx #_fijo(_putA3.q, 4)$.

    - En $S = 0.9$ *no*: mantener vale $#_fijo(_putA3.M.at(1).at(0), 4) > 0.1$.
    - En $S = 0.81$ sí: $0.19 > #_fijo(_putA3.M.at(2).at(0), 4)$.
    - $V_0 approx #_fijo(_putA3.V.at(0).at(0), 4)$; europea: $approx #_fijo(_putE3.V.at(0).at(0), 4)$.
  ],
)

=== Resumen

- Opción americana: en cada nodo, $max$(ejercer, mantener).
- Se valora hacia atrás con $V_j^((i))$; con $phi.alt$ y sin el máximo, recuperamos la europea.
- $V^"am" >= max(phi.alt, V^"eur")$.
- _Call_ con $r >= 0$: nunca conviene ejercer antes. _Put_ con $r > 0$: a veces sí.
- La región de ejercicio está limitada por la *frontera libre*; ejercer la primera vez que se entra es óptimo.

#focus-slide[
  Hasta ahora condicionamos a $S_t$. \
  ¿Qué es «toda la información hasta $t$»? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: filtraciones.]
]

// ===========================================================================
== Filtraciones y valoración en tiempo $t$
// ===========================================================================

=== Motivación

- Para definir $QQ$ nos bastó condicionar a $tilde(S)_t$: cada periodo depende solo del anterior. A esto se le llama *markovianidad*.
- Para valorar una *cartera* necesitamos sus pesos, que dependen de *todo* el pasado $S_0, dots, S_t$.

#pause

#destacado[
  Necesitamos condicionar a «toda la información en $[0, t]$». \
  La forma rigurosa de hacerlo es con una *filtración*.
]

=== La información en el árbol

Construimos una sucesión de $sigma$-álgebras en $Omega = {0, 1}^N$:

- $cal(F)_0 := {emptyset, Omega}$: al principio no sabemos nada.
- Con $A_1 := {bold(omega) : omega_(Delta t) = 1}$ y $A_0 := {bold(omega) : omega_(Delta t) = 0}$,
$
  cal(F)_(Delta t) := {emptyset, A_1, A_0, Omega}.
$
- Con $A_00 := {bold(omega) : omega_(Delta t) = 0, thin omega_(2 Delta t) = 0}$, etc.,
$
  cal(F)_(2 Delta t) := sigma(A_11, A_10, A_01, A_00).
$
- Repetimos el proceso hasta $cal(F)_T = 2^Omega$.

=== Un dibujo: $N = 3$

#grid(
  columns: (2.4fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  _particiones,
  [
    #set par(justify: false)
    Cada punto es un camino $bold(omega)$.

    $cal(F)_t$ está generada por una *partición*: los caminos que coinciden hasta $t$.

    Conocer $cal(F)_t$ = saber en qué nodo del árbol (no recombinante) estamos en $t$.
  ],
)

=== Filtraciones

#definicion[Filtración][
  Una sucesión no decreciente de $sigma$-álgebras
  $
    cal(F)_0 subset cal(F)_(Delta t) subset dots.c subset cal(F)_T.
  $
]

#ejercicio[
  + Construir $cal(F)_(2 Delta t)$.
  + Comprobar que lo construido anteriormente es una filtración.
]

#pause

*Solución.* $cal(F)_(2 Delta t)$ está formada por las $2^4 = 16$ uniones de $A_11, A_10, A_01, A_00$. Como $A_1 = A_11 union A_10$ y $A_0 = A_01 union A_00$, se tiene $cal(F)_(Delta t) subset cal(F)_(2 Delta t)$.

=== Procesos adaptados

#ejercicio[
  Sea $H_t : Omega -> RR$. Comprobar que son equivalentes:
  + $H_t = bold(F)_t (S_0, dots, S_t)$.
  + $H_t$ es medible respecto de $cal(F)_t$.
]

#definicion[
  Un proceso estocástico $H_t$ que cumple esto para todo $t$ se dice *adaptado* a $cal(F)_t$.
]

#pause

*Intuición:* $H_t$ es medible respecto de $cal(F)_t$ si y solo si es *constante en cada bloque* de la partición: solo depende de lo ocurrido hasta $t$.

=== Derivados y carteras

#observacion[
  Los derivados son procesos $H_t$ adaptados a $cal(F)_t$, mientras que las carteras son procesos $bold(theta)_t$ adaptados a $cal(F)_(t - Delta t)$.
]

Por analogía con el caso continuo, con $NN_(Delta t) := {0, Delta t, 2 Delta t, dots}$:
$
  cal(F)_t = sigma({S_s^(-1) (B) : B in cal(B), thin s in [0, t] inter NN_(Delta t)}).
$

Es la $sigma$-álgebra *generada* por $(S_s : s in [0, t] inter NN_(Delta t))$, que a veces se denota
$
  cal(F)_t = cal(U)(S_s | s in [0, t] inter NN_(Delta t)) = cal(U)(R_s | s in [0, t] inter NN_(Delta t)).
$

=== Esperanza condicionada a una $sigma$-álgebra

#definicion[Esperanza condicionada a una $sigma$-álgebra][
  Dada una $sigma$-álgebra $cal(G)$, $EE[X | cal(G)] := Y$ es la única variable aleatoria tal que:
  - $EE[ |Y| ] < oo$;
  - $Y$ es medible respecto de $cal(G)$;
  - para todo evento $A in cal(G)$, $EE[Y bold(1)_A] = EE[X bold(1)_A]$, donde $bold(1)_A$ es la función indicatriz de $A$.
]

#pause

En el árbol, si $A$ es un bloque de la partición de $cal(F)_t$ y $bold(omega) in A$:
$
  EE[X | cal(F)_t] (bold(omega)) = EE[X bold(1)_A] / PP(A).
$

=== Intuición

$
  EE[Phi(S_0, dots, S_T) | cal(F)_t]
$

es la esperanza *fijados* $S_0, dots, S_t$, promediando sobre los valores de $S_(t + Delta t), dots, S_T$.

#pause

La condición de martingala se escribe
$
  tilde(S)_s = EE^QQ [tilde(S)_t | tilde(S)_s] = EE^QQ [tilde(S)_t | cal(F)_s], quad t > s.
$

Razonando como en $t = 0$, ahora para tiempos generales:

#destacado[
  $
    C_t = e^(-r (T - t)) EE^QQ [(S_T - K)_+ | cal(F)_t].
  $
]

=== Ejemplo: la _call_ en $t = Delta t$

#ejemplo[$S_0 = 1$, $u = 1.2$, $d = 0.9$, $K = 1$, $r = 0$, $N = 2$, $q = 1\/3$ (semana 9).]

$cal(F)_(Delta t) = {emptyset, A_1, A_0, Omega}$, luego $C_(Delta t)$ es constante en $A_1$ y en $A_0$:
$
  C_(Delta t) = cases(
    1 / 3 dot 0.44 + 2 / 3 dot 0.08 = 0.2 & "en" A_1 " (sube)",
    1 / 3 dot 0.08 + 2 / 3 dot 0 approx 0.0267 & "en" A_0 " (baja)",
  )
$

#pause

Y, por la propiedad de la esperanza total,
$
  EE^QQ [C_(Delta t)] = 1 / 3 dot 0.2 + 2 / 3 dot 0.0267 approx 0.0844 = C_0.
$

Son los valores del árbol de la semana 9.

=== VaR en el árbol

Una cartera *fija* $bold(theta)$ en ${S, B}$: en $T$, $bold(S)_T$ toma los valores $D_(bullet j) = (S_0 u^j d^(N - j), e^(r T))$.
$
  PP(V_T <= v) = sum_(j "t.q." bold(theta) dot D_(bullet j) <= v) PP(bold(S)_T = D_(bullet j)).
$

Es una función de distribución discreta. Buscamos el menor $v$ con
#destacado[
  $
    "VaR" N"-días al" X% = inf {v "tal que" PP(V_T <= v) >= 1 - X / 100}.
  $
]

#observacion[Aquí se usa la probabilidad *real* $PP$, no $QQ$: el VaR mide *riesgo*, no precio.]

=== Ejemplo de VaR

#ejemplo[Una acción con $S_0 = 100$, $u = 1.1$, $d = 0.9$, $p = 0.6$ y $N = 3$ días.]

#grid(
  columns: (1fr, 1.3fr),
  gutter: 1.5em,
  align: horizon,
  table(
    columns: 3,
    align: center,
    table.header[$V_T$][$PP(V_T = v)$][$PP(V_T <= v)$],
    [$72.9$], [$0.064$], [$0.064$],
    [$89.1$], [$0.288$], [$0.352$],
    [$108.9$], [$0.432$], [$0.784$],
    [$133.1$], [$0.216$], [$1$],
  ),
  [
    #set par(justify: false)
    VaR 3 días al $90%$: $1 - X\/100 = 0.10$.
    #pause
    $
      PP(V_T <= 72.9) & = 0.064 < 0.10, \
      PP(V_T <= 89.1) & = 0.352 >= 0.10,
    $
    luego $"VaR" = 89.1$: con probabilidad al menos $90%$, la pérdida no supera $100 - 89.1 = 10.9$.

    Al $95%$: $"VaR" = 72.9$.
  ],
)

=== Resumen

- Una *filtración* $cal(F)_0 subset cal(F)_(Delta t) subset dots.c subset cal(F)_T$ modela la información disponible en cada instante.
- Derivados: adaptados a $cal(F)_t$. Carteras: adaptadas a $cal(F)_(t - Delta t)$.
- $EE[X | cal(F)_t]$: promedio sobre el futuro, fijado el pasado.
- $C_t = e^(-r (T - t)) EE^QQ [(S_T - K)_+ | cal(F)_t]$.
- El VaR se calcula con la medida real $PP$ sobre los nodos finales.

#focus-slide[
  ¿Qué le ocurre al árbol cuando $Delta t -> 0$? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: paseos aleatorios y movimiento browniano.]
]

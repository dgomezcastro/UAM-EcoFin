// LTeX: language=es
#import "tema.typ": *

= El modelo matricial de un periodo

// Dibujo en R^2 (un solo estado, M = 1) del subespacio A (recta por el origen
// con dirección `dir`) y del cuadrante K, con un vector `normal` a A.
#let dibujo-AK(dir, normal, etiqueta, ancla-A: "south-east", arbitraje: false) = cetz.canvas(length: 1.25cm, {
  import cetz.draw: *
  let L = 2.1
  rect((0, 0), (L, L), fill: verde.lighten(82%), stroke: none)
  content((L - 0.35, L - 0.35), text(fill: verde)[$K$])
  line((-L - 0.2, 0), (L + 0.4, 0), stroke: 0.6pt + gris, mark: (end: "stealth", fill: gris))
  line((0, -L - 0.2), (0, L + 0.4), stroke: 0.6pt + gris, mark: (end: "stealth", fill: gris))
  content((L + 0.4, 0), anchor: "west", padding: 0.1, text(size: 0.7em, fill: gris)[$x$])
  content((0, L + 0.4), anchor: "south", padding: 0.1, text(size: 0.7em, fill: gris)[$y$])
  let (a, b) = dir
  let n = calc.sqrt(a * a + b * b)
  let (a, b) = (a / n * L, b / n * L)
  line((-a, -b), (a, b), stroke: 1.6pt + azul)
  content((-a, -b), anchor: ancla-A, padding: 0.1, text(fill: azul)[$A$])
  if arbitraje {
    let (p, s) = if a >= 0 and b >= 0 { (a, b) } else { (-a, -b) }
    line((0, 0), (p, s), stroke: 3pt + rojo)
  }
  let (c, e) = normal
  let n2 = calc.sqrt(c * c + e * e)
  let fin = (c / n2 * 1.5, e / n2 * 1.5)
  line((0, 0), fin, stroke: 1.3pt + acento, mark: (end: "stealth", fill: acento))
  content(fin, anchor: "west", padding: 0.12, text(fill: acento, size: 0.85em, etiqueta))
})

// ===========================================================================
== $N$ activos y $M$ estados
// ===========================================================================

=== De dos y tres estados a $M$

Lo que hemos visto:

#align(center, table(
  columns: 5,
  align: (left, center, center, center, center),
  table.header[Modelo][Activos][Estados][Medidas $QQ$][¿Completo?],
  [Binomial], [$S$, $B$], [$2$], [una], [sí],
  [Trinomial], [$S$, $B$], [$3$], [infinitas], [no],
))

#v(0.5em)

Esta semana: un marco general con $N$ activos y $M$ estados, en el que
- la *completitud* es una cuestión de álgebra lineal (el rango de una matriz);
- el *no arbitraje* equivale a la existencia de un vector con entradas positivas.

=== El modelo

- $N$ activos (acciones, bonos, opciones…) con precios
  $
    bold(S)_t = (S_t^((1)), dots, S_t^((N))) in RR^N, quad t in {0, T}, quad bold(S)_0 "conocido".
  $
- $M$ estados $omega_1, dots, omega_M$ a tiempo $T$, con $PP({omega_j}) > 0$ para todo $j$.
- $D_(i j)$ es el valor del activo $i$ en el estado $j$. Así
  $
    bold(S)_T (omega_j) = D_(bullet j) = vec(D_(1 j), dots.v, D_(N j)) quad "(columna " j " de " D ")".
  $

=== La matriz de pagos

$
  D = mat(D_(1 1), D_(1 2), dots.c, D_(1 M); dots.v, dots.v, , dots.v; D_(N 1), D_(N 2), dots.c, D_(N M)) in RR^(N times M):
  quad "filas" = "activos", quad "columnas" = "estados".
$

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  [
    *Binomial* ($N = M = 2$):
    $
      D = mat(u S_0, d S_0; e^(r T), e^(r T)), quad bold(S)_0 = vec(S_0, 1).
    $
  ],
  [
    *Trinomial* ($N = 2$, $M = 3$):
    $
      D = mat(u S_0, m S_0, d S_0; e^(r T), e^(r T), e^(r T)).
    $
  ],
)

=== Carteras

Una cartera es $bold(theta) in RR^N$ ($theta_i$ unidades del activo $i$). Su valor:
$
  V_0 = bold(S)_0 dot bold(theta),
  quad quad
  V_T (omega_j) = D_(bullet j) dot bold(theta) = (D^trans bold(theta))_j.
$

#destacado[El vector de pagos de la cartera es $D^trans bold(theta) in RR^M$.]

Un derivado queda descrito por su vector de pagos $bold(h) = (h_1, dots, h_M) in RR^M$: lo que paga en cada estado.

=== Replicación

Replicar $bold(h)$ es encontrar $bold(theta) in RR^N$ con
$
  D^trans bold(theta) = bold(h).
$

- Es un sistema lineal con $M$ ecuaciones (estados) y $N$ incógnitas (activos).
- El mercado es *completo* si el sistema tiene solución para *todo* $bold(h) in RR^M$, es decir, si
  $
    D^trans : RR^N -> RR^M quad "es sobreyectiva".
  $

=== Completitud

#teorema[Completitud][
  El modelo es completo si y solo si $N >= M$ y $op("rango")(D) = M$.
]

#demostracion[
  $
    D^trans "sobreyectiva" <==> op("rango")(D^trans) = M <==> op("rango")(D) = M.
  $
  Como $op("rango")(D) <= min{N, M}$, esto exige $N >= M$.
]

- Hacen falta *al menos tantos activos como estados*…
- …y que no sean redundantes: añadir una copia de un activo no ayuda.

=== Ejemplos

- *Binomial*: $det D = (u - d) S_0 e^(r T) != 0$, así que $op("rango")(D) = 2 = M$: *completo*.
- *Trinomial*: $N = 2 < 3 = M$: *incompleto*.
- *Trinomial con una _call_*: con $S_0 = 1$, $u = 2$, $m = 1$, $d = 1\/2$, $r = 0$ y $K = 1$, el mercado ${S, B, C}$ tiene
  $
    D = mat(2, 1, 1\/2; 1, 1, 1; 1, 0, 0), quad det D = 1 / 2 != 0.
  $
  Es *completo*: añadir un activo bien elegido completa el mercado.

=== Activos de Arrow–Debreu

#definicion[Activo elemental (o de Arrow–Debreu)][
  El activo $bold(e)_j$ paga $1$ en el estado $omega_j$ y $0$ en los demás.
]

Todo pago es combinación de activos elementales:
$
  bold(h) = h_1 bold(e)_1 + h_2 bold(e)_2 + dots.c + h_M bold(e)_M.
$

#destacado[Completo $<==>$ cada $bold(e)_j$ es replicable.]

Si $bold(theta)^([j])$ replica $bold(e)_j$, su precio es $psi_j := bold(S)_0 dot bold(theta)^([j])$, y el de $bold(h)$ es $sum_j h_j psi_j$.

=== Ejemplo: Arrow–Debreu en el binomial

#ejemplo[
  $
    S_0 = 1, thick u = 2, thick d = 1\/2, thick r = 0:
    quad quad
    D = mat(2, 1\/2; 1, 1), quad bold(S)_0 = vec(1, 1).
  $
]

Resolviendo $D^trans bold(theta) = bold(e)_j$:
$
  bold(e)_1: bold(theta)^([1]) = (2 / 3, -1 / 3), quad psi_1 = 1 / 3;
  quad quad
  bold(e)_2: bold(theta)^([2]) = (-2 / 3, 4 / 3), quad psi_2 = 2 / 3.
$

#pause

Cualquier derivado vale entonces
$
  h_1 psi_1 + h_2 psi_2 = 1 / 3 h_1 + 2 / 3 h_2 = EE^QQ [bold(h)] quad "con" q = 1 / 3.
$

¡Los precios de los activos elementales son la medida de riesgo neutro!

=== Ejercicio

#ejercicio[
  Con $S_0 = 1$, $u = 2$, $m = 1$, $d = 1\/2$, $r = 0$, consideramos el trinomial con la acción, el bono y una _put_ con $K = 1$.
  + Escribir $D$ y comprobar que el mercado ${S, B, P}$ es completo.
  + Replicar la _call_ con $K = 1$. ¿Qué relación conocida se obtiene?
]

#pause

*Solución.*
+ $display(D = mat(2, 1, 1\/2; 1, 1, 1; 0, 0, 1\/2))$, con $det D = 1\/2 != 0$.
+ $D^trans bold(theta) = (1, 0, 0)$ da $bold(theta) = (1, -1, 1)$: $C = S - K B + P$. Es la paridad _put-call_.

=== Desigualdades entre vectores

Para $bold(x) in RR^n$ escribimos:

#align(center, table(
  columns: 3,
  align: (center, left, center),
  table.header[Notación][Significado][Conjunto],
  [$bold(x) >= 0$], [todas las entradas son $>= 0$], [$RR^n_+$],
  [$bold(x) gt.neq 0$], [$bold(x) >= 0$ y $bold(x) != 0$: alguna entrada es $> 0$], [$RR^n_+ without {bold(0)}$],
  [$bold(x) > 0$], [*todas* las entradas son $> 0$], [$RR^n_(++)$],
))

#v(0.5em)

#ejemplo[$(1, 0) gt.neq 0$, pero no es cierto que $(1, 0) > 0$.]

=== Arbitraje en forma matricial

Como $PP({omega_j}) > 0$ para todo $j$, $bold(theta)$ es una oportunidad de arbitraje si

$
  underbrace(bold(S)_0 dot bold(theta) <= 0 " y " D^trans bold(theta) gt.neq 0, "no cuesta nada y puede ganar sin perder")
  quad "o" quad
  underbrace(bold(S)_0 dot bold(theta) < 0 " y " D^trans bold(theta) >= 0, "cobramos hoy y no perdemos").
$

#v(0.5em)

Son las dos condiciones de la definición de arbitraje de la semana 5, escritas con $D$.

=== Ejemplo: un mercado con arbitraje

#ejemplo[
  $
    "Binomial con" u = 2, thick d = 3\/2, thick r = 0:
    quad quad
    D = mat(2, 3\/2; 1, 1), quad bold(S)_0 = vec(1, 1).
  $
]

Como $d > e^(r T)$, el activo siempre rinde más que el bono. Con $bold(theta) = (1, -1)$:
$
  bold(S)_0 dot bold(theta) = 0,
  quad quad
  D^trans bold(theta) = (2 - 1, 3\/2 - 1) = (1, 1\/2) > 0.
$

#pause

#destacado[¿Cómo detectar el arbitraje *sin* adivinar $bold(theta)$?]

#focus-slide[
  ¿Hay una condición sencilla sobre $bold(S)_0$ y $D$ \
  que garantice que no hay arbitraje? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: el vector de estado.]
]

// ===========================================================================
== El teorema fundamental de valoración
// ===========================================================================

=== Recordatorio

Hay arbitraje si existe $bold(theta) in RR^N$ con
$
  (bold(S)_0 dot bold(theta) <= 0 " y " D^trans bold(theta) gt.neq 0)
  quad "o" quad
  (bold(S)_0 dot bold(theta) < 0 " y " D^trans bold(theta) >= 0).
$

En el binomial, el no arbitraje equivalía a la existencia de la medida de riesgo neutro $QQ$.

#destacado[¿Qué condición sobre $bold(S)_0$ y $D$ equivale al no arbitraje?]

=== Un subespacio y un cono

Juntamos el coste (cambiado de signo) y los pagos de cada cartera:
$
  A := { (-bold(S)_0 dot bold(theta), D^trans bold(theta)) : bold(theta) in RR^N } subset RR^(1 + M),
  quad quad
  K := [0, +oo)^(1 + M).
$

- $A$ es un *subespacio lineal*: la imagen de una aplicación lineal.
- $K$ es el *cuadrante positivo*, un cono convexo.

#proposicion[
  Existen oportunidades de arbitraje $<==>$ $A inter K != {bold(0)}$.
]

#demostracion[
  Sea $(x, bold(y)) in A inter K$ no nulo. Si $bold(y) != bold(0)$, es arbitraje del primer tipo. Si $bold(y) = bold(0)$, entonces $x > 0$ y es del segundo tipo.
]

=== Un dibujo con un solo estado ($M = 1$)

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  align: center + horizon,
  [
    #dibujo-AK((-1, 1.5), (1.5, 1), $(alpha, phi) in A^perp$, ancla-A: "north-west")
    #v(-0.2em)
    #text(size: 0.75em)[$S_0 = 1$, pago $3\/2$: *sin arbitraje*]
  ],
  [
    #dibujo-AK((0.5, 1), (1, -0.5), $(alpha, phi) in A^perp$, ancla-A: "north-east", arbitraje: true)
    #v(-0.2em)
    #text(size: 0.75em)[$S_0 = -1\/2$, pago $1$: *arbitraje*]
  ],
)

Ejes: $x = -bold(S)_0 dot bold(theta)$ (coste cambiado de signo), $y = D^trans bold(theta)$ (pago). Con un activo, $A$ es la recta generada por $(-S_0, D)$ y $A^perp$ la generada por $(D, S_0)$. Sin arbitraje, la normal apunta *dentro* de $K$.

=== Vector de estado

#definicion[Vector de estado][
  Un vector $bold(psi) in RR^M_(++)$ (todas sus entradas $> 0$) tal que
  $
    bold(S)_0 = D bold(psi), quad "es decir," quad S_0^((i)) = sum_(j = 1)^M D_(i j) psi_j quad "para todo" i.
  $
]

- El precio de hoy de cada activo es una combinación *positiva* de sus pagos en cada estado.
- En el dibujo de la izquierda: $psi = phi \/ alpha = S_0 \/ D = 2\/3$.

=== Precios de estado

Si $bold(theta)^([j])$ replica el activo elemental $bold(e)_j$:
$
  bold(S)_0 dot bold(theta)^([j])
  = (D bold(psi)) dot bold(theta)^([j])
  = bold(psi) dot (D^trans bold(theta)^([j]))
  = bold(psi) dot bold(e)_j
  = psi_j.
$

#destacado[$psi_j$ es el precio hoy de recibir $1$ en el estado $omega_j$.]

- Por eso $bold(psi)$ también se llama vector de *precios de estado*.
- Que $psi_j > 0$ es natural: un pago $>= 0$ y no nulo debe costar algo.
- En el binomial del ejemplo: $bold(psi) = (1\/3, 2\/3)$.

=== La clave: el ortogonal de $A$

Sea $(alpha, bold(phi)) in RR times RR^M$. Para $(x, bold(y)) = (-bold(S)_0 dot bold(theta), D^trans bold(theta)) in A$,
$
  alpha x + bold(phi) dot bold(y)
  = -alpha bold(S)_0 dot bold(theta) + bold(phi) dot D^trans bold(theta)
  = (-alpha bold(S)_0 + D bold(phi)) dot bold(theta).
$

Como esto vale para todo $bold(theta) in RR^N$:
$
  (alpha, bold(phi)) in A^perp <==> alpha bold(S)_0 = D bold(phi).
$

#destacado[$bold(psi)$ es vector de estado $<==>$ $(1, bold(psi)) in A^perp$ y $bold(psi) > 0$.]

=== El teorema fundamental

#teorema[Teorema fundamental de valoración][
  En el modelo de un periodo con $N$ activos y $M$ estados, *no existe arbitraje* si y solo si *existe un vector de estado*.
]

Geométricamente:
$
  A inter K = {bold(0)} <==> A^perp "contiene un vector con todas sus entradas" > 0.
$

La base de la prueba es que $A$ y $K$ pueden *separarse* por un hiperplano, al estilo del teorema de Hahn–Banach.

=== Demostración ($<==$)

Sea $bold(psi)$ un vector de estado, así que $(1, bold(psi)) in A^perp$.

Si $(x, bold(y)) in A inter K$, entonces
$
  0 = x + bold(psi) dot bold(y) = x + psi_1 y_1 + dots.c + psi_M y_M.
$

Todos los sumandos son $>= 0$ y $psi_j > 0$, luego $x = 0$ e $bold(y) = bold(0)$.

Así $A inter K = {bold(0)}$: no hay arbitraje.

#observacion[
  Sin geometría: $bold(S)_0 dot bold(theta) = bold(psi) dot D^trans bold(theta)$. Si $D^trans bold(theta) gt.neq 0$, el coste es $> 0$; si $D^trans bold(theta) >= 0$, el coste es $>= 0$.
]

=== Demostración ($==>$)

Supongamos $A inter K = {bold(0)}$.

+ *Separación*: $Delta := {bold(z) in K : z_0 + z_1 + dots.c + z_M = 1}$ es compacto, convexo y disjunto de $A$. Existen $bold(w) in RR^(1 + M)$ y $c in RR$ con
  $
    bold(w) dot bold(a) <= c < bold(w) dot bold(z) quad "para todo" bold(a) in A, thin bold(z) in Delta.
  $
+ Como $A$ es subespacio, $bold(w) dot bold(a) = 0$ en $A$ (si no, $bold(w) dot (t bold(a))$ no estaría acotado en $t$). Así $bold(w) in A^perp$ y $c >= 0$.
+ Con $bold(z) = bold(e)_k in Delta$: todas las entradas de $bold(w) =: (alpha, bold(phi))$ son $> 0$.
+ $bold(psi) := bold(phi) \/ alpha > 0$ cumple $(1, bold(psi)) in A^perp$: es un vector de estado.

#nota[Una prueba con el teorema de Hahn–Banach: Etheridge, _A course in financial calculus_, Teorema 1.5.2.]

=== Ejemplo: el binomial

#ejemplo[
  $
    S_0 = 1, thick u = 2, thick d = 1\/2, thick r = 0:
    quad quad
    D = mat(2, 1\/2; 1, 1), quad bold(S)_0 = vec(1, 1).
  $
]

$
  D bold(psi) = bold(S)_0
  <==>
  cases(2 psi_1 + psi_2 \/ 2 = 1, psi_1 + psi_2 = 1)
  <==>
  bold(psi) = (1 / 3, 2 / 3).
$

- Existe y es *único* ($D$ es invertible): no hay arbitraje.
- Además $psi_1 + psi_2 = 1 = e^(-r T)$ y $psi_1 = 1\/3 = q$. ¿Casualidad?

=== Ejemplo: el trinomial

#ejemplo[
  $
    S_0 = 1, thick u = 2, thick m = 1, thick d = 1\/2, thick r = 0:
    quad quad
    D = mat(2, 1, 1\/2; 1, 1, 1), quad bold(S)_0 = vec(1, 1).
  $
]

$
  cases(2 psi_1 + psi_2 + psi_3 \/ 2 = 1, psi_1 + psi_2 + psi_3 = 1)
  <==>
  bold(psi) = (t, 1 - 3 t, 2 t), quad t in RR.
$

- $bold(psi) > 0 <==> 0 < t < 1\/3$: hay *infinitos* vectores de estado.
- Son exactamente las medidas de riesgo neutro $(q_u, q_m, q_d)$ que obtuvimos para el trinomial.

=== Ejemplo: el mercado con arbitraje

#ejemplo[
  $
    "Binomial con" u = 2, thick d = 3\/2, thick r = 0:
    quad quad
    D = mat(2, 3\/2; 1, 1), quad bold(S)_0 = vec(1, 1).
  $
]

$
  cases(2 psi_1 + 3 \/ 2 psi_2 = 1, psi_1 + psi_2 = 1)
  <==>
  bold(psi) = (-1, 2).
$

- La única solución tiene $psi_1 < 0$: *no hay vector de estado*.
- Por el teorema, hay arbitraje: ya lo encontramos, $bold(theta) = (1, -1)$.
- En general: no hay arbitraje si y solo si el sistema $D bold(psi) = bold(S)_0$ tiene alguna solución $bold(psi) > 0$.

=== Ejercicio

#ejercicio[
  Escribir el modelo binomial y el trinomial generales con $bold(S) = (S, B)$ y su matriz $D$.
  + Estudiar la completitud del mercado.
  + Comprobar que en el binomial existe un único vector de estado.
  + Comprobar que en el trinomial existen varios vectores de estado.
]

#pause

*Pista.* La fila del bono da $e^(r T) (psi_1 + dots.c + psi_M) = 1$. Así $e^(r T) bold(psi)$ es una probabilidad, y la fila de $S$ dice que es de riesgo neutro:
$
  bold(psi) = e^(-r T) (q, 1 - q) quad "(binomial)", quad quad
  bold(psi) = e^(-r T) (q_u, q_m, q_d) quad "(trinomial)".
$

#focus-slide[
  $psi_j > 0$ y, en los ejemplos, $sum_j psi_j = e^(-r T)$. \
  ¿Es $bold(psi)$ una probabilidad disfrazada? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: medida de riesgo neutro y valoración.]
]

// ===========================================================================
== Medida de riesgo neutro y valoración
// ===========================================================================

=== Recordatorio

- Vector de estado: $bold(psi) > 0$ con $bold(S)_0 = D bold(psi)$.
- Teorema fundamental: no hay arbitraje $<==>$ existe un vector de estado.
- $psi_j$ es el precio hoy de recibir $1$ en el estado $omega_j$.
- En el binomial, $bold(psi) = e^(-r T) (q, 1 - q)$.

#destacado[Objetivo: obtener $QQ$ a partir de $bold(psi)$ y valorar derivados.]

=== Del vector de estado a una probabilidad

Dado un vector de estado $bold(psi)$, definimos
$
  psi_0 := sum_(j = 1)^M psi_j > 0,
  quad quad
  QQ({omega_j}) := psi_j / psi_0.
$

- $QQ$ es una probabilidad, y $QQ ~ PP$ porque $psi_j > 0$ para todo $j$.
- Su esperanza:
  $
    EE^QQ [bold(S)_T] = sum_(j = 1)^M psi_j / psi_0 D_(bullet j) = (D bold(psi)) / psi_0 = bold(S)_0 / psi_0.
  $

#destacado[$ bold(S)_0 = psi_0 EE^QQ [bold(S)_T] $]

=== El factor de descuento $psi_0$

- $psi_0 = sum_j psi_j dot 1$ es el precio de recibir $1$ en *todos* los estados: un pago sin riesgo.
- *Bono natural*: $B_0 = 1$, $B_T = 1 \/ psi_0$.
- Precio descontado: $tilde(bold(S))_t := bold(S)_t \/ B_t$, es decir, $tilde(bold(S))_0 = bold(S)_0$ y $tilde(bold(S))_T = psi_0 bold(S)_T$.
- Entonces
  $
    EE^QQ [tilde(bold(S))_T] = psi_0 EE^QQ [bold(S)_T] = bold(S)_0 = tilde(bold(S))_0.
  $
  $tilde(bold(S))$ es una *martingala* bajo $QQ$: $QQ$ es una medida de riesgo neutro.

=== Ejercicio: de $(QQ, psi_0)$ a $bold(psi)$

#ejercicio[
  Dados una medida $QQ$ con $QQ({omega_j}) > 0$ para todo $j$ y un factor de descuento $psi_0 > 0$ tales que $bold(S)_0 = psi_0 EE^QQ [bold(S)_T]$, construir un vector de estado.
]

#pause

*Solución.* $psi_j := psi_0 QQ({omega_j}) > 0$. Entonces
$
  D bold(psi) = sum_(j = 1)^M psi_0 QQ({omega_j}) D_(bullet j) = psi_0 EE^QQ [bold(S)_T] = bold(S)_0.
$

#destacado[$ exists bold(psi) <==> exists (QQ, psi_0) $]

=== Ejercicio: $psi_0$ en el binomial

#ejercicio[En el modelo binomial, analizar el único vector de estado para deducir que $psi_0 = e^(-r T)$.]

#pause

$
  mat(u S_0, d S_0; e^(r T), e^(r T)) vec(psi_1, psi_2) = vec(S_0, 1)
  quad <==> quad
  cases(u psi_1 + d psi_2 = 1, e^(r T) (psi_1 + psi_2) = 1).
$

#pause

- La segunda ecuación da $psi_0 = psi_1 + psi_2 = e^(-r T)$.
- La primera, con $psi_2 = e^(-r T) - psi_1$, da $psi_1 = e^(-r T) (e^(r T) - d) \/ (u - d) = e^(-r T) q$.
- Luego $QQ({"sube"}) = psi_1 \/ psi_0 = q$: la medida de riesgo neutro de la semana 6.

=== Valoración de derivados

Sea $C$ un derivado con pagos $C_T (omega_j) = c_j$. Definimos $C_0 := psi_0 EE^QQ [C_T] = sum_j psi_j c_j$.

#proposicion[
  Con este precio, el mercado ampliado ${bold(S), C}$ es libre de arbitraje.
]

#demostracion[
  La matriz de pagos del mercado ampliado es $D'$, que añade a $D$ la fila $bold(c)^trans$:
  $
    D' = mat(D; bold(c)^trans), quad quad D' bold(psi) = vec(D bold(psi), bold(c) dot bold(psi)) = vec(bold(S)_0, C_0).
  $
  Luego $bold(psi)$ es vector de estado del mercado ampliado: por el teorema, no hay arbitraje.
]

=== Ejemplo: completar el trinomial

#ejemplo[
  Trinomial con $S_0 = 1$, $u = 2$, $m = 1$, $d = 1\/2$, $r = 0$, y una _call_ con $K = 1$ de precio $C_0$.
]

$
  mat(2, 1, 1\/2; 1, 1, 1; 1, 0, 0) vec(psi_1, psi_2, psi_3) = vec(1, 1, C_0)
  quad <==> quad
  bold(psi) = (C_0, 1 - 3 C_0, 2 C_0).
$

- $op("rango")(D) = 3 = M$: el mercado ${S, B, C}$ es *completo* y $bold(psi)$ es *único*.
- $bold(psi) > 0 <==> C_0 in (0, 1\/3)$: recuperamos $cal(C)_0 = (0, 1\/3)$ de la semana 6.

=== Ejemplo: valorar una _put_

Tomemos $C_0 = 1\/6 in cal(C)_0$. Entonces $bold(psi) = (1\/6, 1\/2, 1\/3)$, $psi_0 = 1$ y $QQ = (1\/6, 1\/2, 1\/3)$.

Una _put_ con $K = 1$ paga $(0, 0, 1\/2)$:
$
  P_0 = psi_0 EE^QQ [P_T] = 1 / 6 dot 0 + 1 / 2 dot 0 + 1 / 3 dot 1 / 2 = 1 / 6.
$

#pause

- Cobertura: $D^trans bold(theta) = (0, 0, 1\/2)$ da $bold(theta) = (-1, 1, 1)$, o sea $P = -S + B + C$.
- Su coste: $-1 + 1 + 1\/6 = 1\/6 = P_0$.
- Es la paridad _put-call_: $C_0 - P_0 = 0 = S_0 - e^(-r T) K$.

=== Unicidad

#proposicion[
  Si el mercado es completo ($N >= M = op("rango")(D)$), hay a lo sumo un vector de estado.
]

#demostracion[
  Si $op("rango")(D) = M$, la aplicación $D : RR^M -> RR^N$ es inyectiva, así que $D bold(psi) = bold(S)_0$ tiene a lo sumo una solución.
]

#observacion[
  Recíproco: si existe un único vector de estado, el mercado es completo. Si hubiese $bold(v) != bold(0)$ con $D bold(v) = bold(0)$, entonces $bold(psi) + epsilon bold(v)$ sería otro vector de estado para $|epsilon|$ pequeño.
]

=== Los teoremas fundamentales

#teorema[Primer teorema fundamental][
  $
    "no hay arbitraje" <==> exists bold(psi) <==> exists (QQ, psi_0).
  $
]

#teorema[Segundo teorema fundamental (en un mercado sin arbitraje)][
  $
    "completo" <==> N >= M = op("rango")(D) <==> bold(psi) "es único" <==> (QQ, psi_0) "es único".
  $
]

Precio de un derivado: $C_0 = psi_0 EE^QQ [C_T]$. Es único si el mercado es completo; si no, recorre un intervalo.

=== Volatilidad de una cartera

Para una cartera fija $bold(theta)$, con $V_t = bold(theta) dot bold(S)_t$ y $overline(bold(S))_t := EE[bold(S)_t]$:
$
  var(V_t)
  = EE[(bold(theta) dot (bold(S)_t - overline(bold(S))_t))^2]
  = sum_(i, j) theta_i theta_j cov(S_t^((i)), S_t^((j)))
  = bold(theta)^trans Sigma bold(theta),
$
donde $Sigma_(i j) = cov(S_t^((i)), S_t^((j)))$ es la *matriz de covarianzas* de $bold(S)_t$.

- $Sigma$ es simétrica y semidefinida positiva: $bold(theta)^trans Sigma bold(theta) >= 0$.
- La volatilidad de la cartera es $sqrt(bold(theta)^trans Sigma bold(theta))$.

#nota[Aquí $EE$ y $cov$ se calculan con la probabilidad real $PP$: el riesgo se mide con $PP$, el precio con $QQ$.]

=== Ejemplo: diversificación

#grid(
  columns: (1.45fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let (s1, s2) = (0.2, 0.3)
    let sd(t, rho) = calc.sqrt(calc.max(
      0,
      t * t * s1 * s1 + 2 * t * (1 - t) * rho * s1 * s2 + (1 - t) * (1 - t) * s2 * s2,
    ))
    let xs = lq.linspace(0, 1, num: 101)
    grafica(
      width: 9.5cm,
      height: 6.5cm,
      xlabel: $theta_1$,
      ylabel: [volatilidad],
      ..((-1, [$rho = -1$]), (0, [$rho = 0$]), (1, [$rho = 1$])).map(((rho, et)) => lq.plot(
        xs,
        xs.map(t => sd(t, rho)),
        mark: none,
        stroke: 1.5pt,
        label: et,
      )),
    )
  },
  [
    Dos activos con $S_0^((i)) = 1$, $sigma_1 = 0.2$, $sigma_2 = 0.3$, correlación $rho$ y $theta_2 = 1 - theta_1$:
    $
      bold(theta)^trans Sigma bold(theta) = theta_1^2 sigma_1^2 + 2 theta_1 theta_2 rho sigma_1 sigma_2 + theta_2^2 sigma_2^2.
    $
    - $rho < 1$: mezclar *reduce* el riesgo.
    - $rho = -1$: riesgo nulo con $theta_1 = 0.6$.
  ],
)

=== Ejercicio

#ejercicio[
  + En el binomial con $bold(S) = (S, B)$, escribir $Sigma$ y comprobar que $var(V_T) = (theta^((1)))^2 var(S_T)$, como en la semana 5.
  + En el ejemplo anterior con $rho = 0$, hallar el $theta_1$ que minimiza la varianza.
]

#pause

*Solución.*
+ $B_T$ es constante: $display(Sigma = mat(var(S_T), 0; 0, 0))$, luego $bold(theta)^trans Sigma bold(theta) = (theta^((1)))^2 var(S_T)$.
+ Minimizando $theta_1^2 sigma_1^2 + (1 - theta_1)^2 sigma_2^2$:
  $
    theta_1^* = sigma_2^2 / (sigma_1^2 + sigma_2^2) = 0.09 / 0.13 approx 0.69,
    quad quad
    sqrt(var(V_T)) = (sigma_1 sigma_2) / sqrt(sigma_1^2 + sigma_2^2) approx 0.166 < 0.2.
  $

=== Resumen

- Modelo matricial: precios $bold(S)_0 in RR^N$ y matriz de pagos $D in RR^(N times M)$.
- Completo $<==>$ $N >= M$ y $op("rango")(D) = M$.
- No arbitraje $<==>$ existe $bold(psi) > 0$ con $bold(S)_0 = D bold(psi)$.
- $psi_0 = sum_j psi_j$, $QQ({omega_j}) = psi_j \/ psi_0$ y $C_0 = psi_0 EE^QQ [C_T]$.
- Riesgo de una cartera: $var(V_T) = bold(theta)^trans Sigma bold(theta)$.

#focus-slide[
  ¿Y si el precio evoluciona en *varios* periodos? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: árboles binomiales.]
]

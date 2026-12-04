// LTeX: language=es
#import "tema.typ": *

= El modelo binomial de un periodo: carteras, arbitraje y replicación

#notebook("oneperiod-portfolio.jl")[Valor de carteras]

// ===========================================================================
== El modelo binomial de un periodo
// ===========================================================================

=== ¿Dónde estamos?

Hasta ahora hemos valorado productos *sin riesgo* (o cuyo pago es lineal en el subyacente):

- Bonos cupón cero, bonos de cupón fijo y variable.
- Contratos a plazo: $F_0 = S_0 e^(r T)$, deducido *solo* por no arbitraje.

#pause

Las *opciones* son distintas: el pago $(S_T - K)_+$ no es lineal en $S_T$.

#destacado[¿Cuánto vale hoy el derecho a comprar $S$ a precio $K$ en tiempo $T$?]

Necesitamos un *modelo* para la evolución aleatoria de $S_t$. Empezamos por el más sencillo posible.

=== El modelo binomial

Un activo con riesgo $S$ y un bono $B$, observados en $t = 0$ y $t = T$:

#grid(
  columns: (1fr, 1fr),
  align: horizon,
  arbol(($S_0$, ($p$, $u S_0$), ($1-p$, $d S_0$))), arbol(($B_0 = 1$, ($1$, $B_T = e^(r T)$))),
)

$
  PP(S_T = u S_0) = p, quad PP(S_T = d S_0) = 1 - p, quad PP(B_T = e^(r T)) = 1.
$

- $S_0 > 0$ es conocido; $0 < d < u$ (si $d = u$ el modelo es determinista).
- $p in (0, 1)$ es la probabilidad «real» de subida.
- $r$ es el tipo de interés continuo libre de riesgo.

=== El espacio de probabilidad

Formalmente, $Omega = {"sube", "baja"}$, $cal(F) = cal(P)(Omega)$ y
$
  PP({"sube"}) = p, quad PP({"baja"}) = 1 - p.
$

El mercado son dos procesos $S = (S_0, S_T)$ y $B = (1, B_T)$:
$
  "sube" |-> (S_T, B_T) = (u S_0, e^(r T)), quad
  "baja" |-> (S_T, B_T) = (d S_0, e^(r T)).
$

La notación $PP(S_T = u S_0)$ significa $PP({omega in Omega : S_T (omega) = u S_0}) = PP({"sube"}) = p$.

#observacion[Como $cal(F)$ es la $sigma$-álgebra discreta, *cualquier* función $H_T : Omega -> RR$ es medible.]

=== Derivados

#definicion[Derivado o derecho contingente][
  Un par $H = (H_0, H_T)$ con $H_0 in RR$ y $H_T = h(S_T)$, donde $h$ puede depender de los parámetros del modelo.
]

$H_T$ es el *pago* (_payoff_) a vencimiento, conocido por contrato. \
$H_0$ es el *precio hoy*: es lo que queremos determinar.

#v(0.5em)

#table(
  columns: 3,
  align: (left, center, center),
  table.header[Derivado][Pago $H_T$][$H_0$],
  [_Call_ europea], [$(S_T - K)_+$], [$C_0$ = ?],
  [_Put_ europea], [$(K - S_T)_+$], [$P_0$ = ?],
  [Contrato a plazo], [$S_T - F_0$], [$0$ (por convención)],
)

=== Pagos de _call_ y _put_

#grid(
  columns: (1.3fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  {
    let xs = lq.linspace(0, 2, num: 81)
    grafica(
      width: 8.5cm,
      height: 6cm,
      xlabel: $S_T$,
      ylabel: [pago],
      lq.plot(xs, xs.map(s => calc.max(s - 1, 0)), mark: none, stroke: 1.5pt, label: [_call_ $(S_T - K)_+$]),
      lq.plot(xs, xs.map(s => calc.max(1 - s, 0)), mark: none, stroke: 1.5pt, label: [_put_ $(K - S_T)_+$]),
    )
  },
  [
    Con $K = 1$.

    - La _call_ gana si el subyacente *sube* por encima de $K$.
    - La _put_ gana si *baja* por debajo de $K$.
    - El pago nunca es negativo: el poseedor solo ejerce si le conviene.
  ],
)

=== La _call_ en el modelo binomial

#grid(
  columns: (1fr, 1.2fr),
  align: horizon,
  arbol(($C_0 = thin ?$, ($p$, $(u S_0 - K)_+$), ($1-p$, $(d S_0 - K)_+$))),
  [
    Conocemos el pago en cada estado, pero *no* $C_0$.

    Primera idea: ¿el valor esperado descontado?
    $
      e^(-r T) EE^PP [(S_T - K)_+]
    $
    #pause
    Veremos que *no*: este precio, en general, permite arbitraje.
  ],
)

=== Ejercicio

#ejercicio[
  En el modelo binomial:
  + Calcular $EE[S_T]$ y $var(S_T)$.
  + ¿Cuál es la probabilidad de que $S_T > B_T S_0$, es decir, de que invertir en $S$ sea mejor que invertir en el bono?
]

#pause

#v(0.5em)
*Solución.*
$EE[S_T] = (p u + (1 - p) d) S_0$, $quad var(S_T) = p (1 - p) (u - d)^2 S_0^2$.

$PP(S_T > e^(r T) S_0)$ vale $p$ si $d <= e^(r T) < u$, vale $1$ si $e^(r T) < d$ y vale $0$ si $u <= e^(r T)$.

// ===========================================================================
== Carteras y arbitraje
// ===========================================================================

=== Carteras

#definicion[Cartera en el mercado ${S, B}$][
  Un vector $bold(theta) = (theta^((1)), theta^((2))) in RR^2$: $theta^((1))$ unidades del activo y $theta^((2))$ unidades del bono. Su valor es
  $
    V_t^(bold(theta)) = theta^((1)) S_t + theta^((2)) B_t, quad t in {0, T}.
  $
]

#arbol(
  ($theta^((1)) S_0 + theta^((2))$, ($p$, $theta^((1)) u S_0 + theta^((2)) e^(r T)$), ($1-p$, $theta^((1)) d S_0 + theta^((2)) e^(r T)$)),
  dx: 6,
)

- $theta^((i)) > 0$: posición *larga* (hemos comprado).
- $theta^((i)) < 0$: posición *corta* (hemos vendido algo que no teníamos, o pedido prestado).

=== Carteras con $N$ activos

Si en el mercado hay derivados $S^((1)), dots, S^((N))$, una cartera es $bold(theta) in RR^N$ y
$
  V_t^(bold(theta)) = sum_(i = 1)^N theta^((i)) S_t^((i)) = bold(theta) dot bold(S)_t.
$

#observacion[Una cartera es a su vez un derivado: $V_T^(bold(theta))$ es función de $S_T$.]

#hipotesis[Hipótesis sobre el mercado][
  - Se permiten posiciones cortas y fraccionarias: $bold(theta) in RR^N$.
  - No hay comisiones ni diferencial _bid-ask_: se compra y vende al mismo precio.
  - El mercado es líquido: podemos comprar o vender cualquier cantidad.
]

=== Rentabilidad y riesgo de una cartera

$
  EE[V_T] = theta^((1)) (p u + (1 - p) d) S_0 + theta^((2)) e^(r T),
  quad
  var(V_T) = (theta^((1)))^2 var(S_T).
$

#ejercicio[Volatilidad de una cartera][
  Sea $p = 1/2$, $S_0 = 1$, $u = 2$, $d = 1/2$, $r = 0$ y una inversión inicial $V_0 = 1$.
  + Escribir $theta^((2))$ en función de $theta^((1))$.
  + Representar $EE[V_T]$ y $sqrt(var(V_T))$ en función de $theta^((1))$.
  + Representar también los dos valores posibles de $V_T$. ¿Qué sugiere la gráfica?
]

#notebook("oneperiod-portfolio.jl")[Valor de carteras]

=== Rentabilidad y riesgo: solución

#grid(
  columns: (1.3fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  {
    let xs = lq.linspace(-1, 2, num: 31)
    grafica(
      width: 9cm,
      height: 6cm,
      xlabel: $theta^((1))$,
      lq.plot(xs, xs.map(t => 1 + t / 4), mark: none, stroke: 1.5pt, label: $EE[V_T]$),
      lq.plot(xs, xs.map(t => calc.abs(t) * 3 / 4), mark: none, stroke: 1.5pt, label: $sqrt(var(V_T))$),
      lq.plot(xs, xs.map(t => 1 + t), mark: none, stroke: (dash: "dashed"), label: [sube]),
      lq.plot(xs, xs.map(t => 1 - t / 2), mark: none, stroke: (dash: "dashed"), label: [baja]),
    )
  },
  [
    $theta^((2)) = 1 - theta^((1))$, luego
    $
      V_T = cases(1 + theta^((1)) & "si sube", 1 - theta^((1)) \/ 2 & "si baja")
    $
    Más riesgo $=>$ más rentabilidad esperada, pero también *más pérdidas posibles*.
  ],
)

=== Arbitraje

#definicion[Oportunidad de arbitraje][
  Un derivado (o cartera) $H$ es una oportunidad de arbitraje si
  + $H_0 <= 0$, $H_T >= 0$ y $PP(H_T > 0) > 0$; o bien
  + $H_0 < 0$ y $H_T >= 0$.

  Un mercado ${S^((1)), dots, S^((N))}$ es *libre de arbitraje* si ninguna cartera es oportunidad de arbitraje.
]

En palabras: no se puede ganar dinero *seguro* sin invertir nada (1), ni cobrar hoy sin riesgo de pagar mañana (2).

=== ¿Cuándo hay arbitraje en ${S, B}$?

Busquemos carteras con $V_0 = theta^((1)) S_0 + theta^((2)) = 0$, es decir $theta^((2)) = -theta^((1)) S_0$:
$
  V_T = theta^((1)) (S_T - e^(r T) S_0) = theta^((1)) S_0 dot cases(u - e^(r T) & "si sube", d - e^(r T) & "si baja")
$

#pause

- Si $e^(r T) <= d < u$: con $theta^((1)) > 0$ (comprar el activo con dinero prestado) $V_T >= 0$ siempre, y $V_T > 0$ si sube.
- Si $d < u <= e^(r T)$: con $theta^((1)) < 0$ (vender en corto e invertir en el bono) $V_T >= 0$ siempre, y $V_T > 0$ si baja.

#pause

#teorema[Condición de no arbitraje][
  El mercado ${S, B}$ es libre de arbitraje si y solo si $d < e^(r T) < u$.
]

=== Condición de no arbitraje: interpretación

#destacado[$ d < e^(r T) < u $]

- El activo con riesgo no puede ser *siempre* mejor que el bono ($e^(r T) <= d$).
- Ni *siempre* peor ($u <= e^(r T)$).

#observacion[
  Para el recíproco hay que comprobar también las carteras con $V_0 < 0$; se sigue igual escribiendo $theta^((2)) = V_0 - theta^((1)) S_0$. Lo veremos de forma más elegante con la medida de riesgo neutro.
]

=== Ejercicio: el contrato a plazo, otra vez

#ejercicio[Contrato a plazo en el modelo binomial][
  Un contrato a plazo tiene $H_0 = 0$ y $H_T = S_T - F_0$. Al introducirlo, el mercado pasa a ser ${S, B, H}$.
  + Si $F_0 > S_0 e^(r T)$, construir una cartera en ${S, B, H}$ que sea oportunidad de arbitraje.
  + Adaptarla al caso $F_0 < S_0 e^(r T)$.
  + Escribir una cartera que sirva en ambos casos usando la función $sign$.
  + ¿Qué ocurre con estas carteras si $F_0 = S_0 e^(r T)$?
]

#pause

*Pista.* Vender el contrato, comprar el activo y financiarlo con el bono:
$
  V_t = -H_t + S_t - S_0 B_t quad => quad V_0 = 0, quad V_T = F_0 - S_0 e^(r T).
$

// ===========================================================================
== Valoración por replicación
// ===========================================================================

=== Idea: replicar el pago

Solo sabemos valorar *carteras*: su precio hoy es $theta^((1)) S_0 + theta^((2))$.

#destacado[Buscamos una cartera cuyo pago coincida con el de la _call_ en *todos* los estados.]

$
  cases(
    theta^((1)) u S_0 + theta^((2)) e^(r T) = (u S_0 - K)_+ =: C_u,
    theta^((1)) d S_0 + theta^((2)) e^(r T) = (d S_0 - K)_+ =: C_d,
  )
  quad <==> quad
  mat(u S_0, e^(r T); d S_0, e^(r T)) vec(theta^((1)), theta^((2))) = vec(C_u, C_d).
$

Como $u S_0 != d S_0$, el determinante es no nulo: *solución única*.

=== La cartera de cobertura

Restando las ecuaciones:
$
  theta^((1)) = (C_u - C_d) / ((u - d) S_0),
  quad quad
  theta^((2)) = e^(-r T) (u C_d - d C_u) / (u - d).
$

#pause

Su valor hoy es
$
  V_0 = theta^((1)) S_0 + theta^((2)) = (C_u - C_d) / (u - d) + e^(-r T) (u C_d - d C_u) / (u - d).
$

#observacion[
  $theta^((1))$ es el cociente «variación del derivado / variación del subyacente». En tiempo continuo será la _delta_ de la opción.
]

=== Si $C_0 != V_0$ hay arbitraje

Supongamos que alguien compra y vende la _call_ a un precio $C_0 > V_0$:

- *Hoy:* vendemos la _call_ por $C_0$ y compramos la cartera de cobertura por $V_0$. Nos quedamos $C_0 - V_0 > 0$.
- *En $T$:* la cartera vale exactamente $(S_T - K)_+$, que es lo que debemos al comprador de la _call_.
  - Si $S_T <= K$: no ejerce, la cartera vale $0$.
  - Si $S_T > K$: ejerce, nos paga $K$, y con $K$ más la cartera, $S_T - K$, compramos el activo y se lo entregamos.

#pause

Ganamos $C_0 - V_0 > 0$ *con probabilidad 1*. Si $C_0 < V_0$, hacemos lo contrario.

#destacado[El único precio sin arbitraje es $C_0 = V_0 = theta^((1)) S_0 + theta^((2))$.]

=== Ejemplo

#ejemplo[
  $S_0 = 1$, $u = 2$, $d = 1/2$, $r = 0$, _call_ con $K = 1$. Entonces $C_u = 1$, $C_d = 0$.
]

#grid(
  columns: (1fr, 1.3fr),
  align: horizon,
  arbol(($C_0$, ($$, $C_u = 1$), ($$, $C_d = 0$))),
  [
    $
      theta^((1)) = (1 - 0) / ((2 - 1\/2) dot 1) = 2 / 3,
      quad
      theta^((2)) = (2 dot 0 - 1\/2 dot 1) / (3\/2) = -1 / 3.
    $
    #pause
    $
      C_0 = 2 / 3 dot 1 - 1 / 3 = 1 / 3.
    $
    Compramos $2\/3$ de acción pidiendo prestado $1\/3$.
  ],
)

#pause

Nótese que $p$ *no ha intervenido*: el precio es el mismo para $p = 0.01$ que para $p = 0.99$.

=== Ejercicio

#ejercicio[
  Sea $S_0 = 100$, $u = 1.1$, $d = 0.9$ y $e^(r T) = 1.02$.
  + Comprobar que se cumple la condición de no arbitraje.
  + Calcular la cartera de cobertura y el precio de una _call_ con $K = 100$.
  + Hacer lo mismo para una _put_ con $K = 100$.
  + Comprobar que $C_0 - P_0 = S_0 - e^(-r T) K$.
]

#pause

*Solución (call).* $C_u = 10$, $C_d = 0$; $theta^((1)) = 1\/2$, $theta^((2)) = -45 \/ 1.02 approx -44.12$; $C_0 approx 5.88$.

=== Unicidad del precio

#teorema[Unicidad del precio][
  Sean $V$, $H$ dos derivados con el mismo pago, $H_T = V_T$. Si $H_0 != V_0$, el mercado ${V, H}$ admite arbitraje.
]

#demostracion[
  Supongamos $H_0 > V_0$ (el otro caso es simétrico). La cartera «vender $H$, comprar $V$», $hat(V)_t = V_t - H_t$, cumple
  $
    hat(V)_0 = V_0 - H_0 < 0, quad hat(V)_T = V_T - H_T = 0 >= 0.
  $
  Es una oportunidad de arbitraje del segundo tipo.
]

#nota[En las notas se usa la cartera $hat(V)_t = sign(H_0 - V_0) (H_0 V_t - V_0 H_t)$, que tiene coste inicial nulo.]

=== Cobertura y completitud

#definicion[Cartera de cobertura (o replicante)][
  Una cartera $bold(theta)$ tal que $V_T^(bold(theta)) (omega) = H_T (omega)$ para todo $omega in Omega$.
]

En el modelo binomial, para cualquier derivado $H$ el sistema de la cobertura (con $H_T ("sube")$, $H_T ("baja")$ en lugar de $C_u$, $C_d$) tiene solución única.

#definicion[Mercado completo][
  Un mercado es completo si todo derivado admite una cartera de cobertura.
]

#destacado[El modelo binomial ${S, B}$ es *completo*.]

=== Resumen

- Modelo binomial: $S_T in {u S_0, d S_0}$, $B_T = e^(r T)$, con $0 < d < u$.
- Carteras $bold(theta) in RR^2$ con valor $V_t = theta^((1)) S_t + theta^((2)) B_t$.
- No hay arbitraje si y solo si $d < e^(r T) < u$.
- Todo derivado se puede *replicar*: el mercado es completo.
- Precio de no arbitraje $=$ coste de la cartera de cobertura.

#v(0.5em)

#focus-slide[
  La probabilidad $p$ no aparece en el precio. \
  ¿Hay una «probabilidad» que sí lo haga? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: la medida de riesgo neutro.]
]

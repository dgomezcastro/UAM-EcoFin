// LTeX: language=es
#import "tema.typ": *

// Línea temporal de flujos de caja. Cada flujo es
//   (posición en cm, altura de la flecha (> 0 cobro, < 0 pago, 0 sin flecha),
//    etiqueta del tiempo, etiqueta del flujo).
#let flujos(pagos, largo: 20) = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  line((-0.4, 0), (largo, 0), stroke: 0.8pt + gris, mark: (end: "straight"))
  for (x, h, et, ef) in pagos {
    line((x, -0.12), (x, 0.12), stroke: 0.8pt + gris)
    content((x, if h < 0 { 0.55 } else { -0.55 }), text(size: 0.8em, et))
    if h != 0 {
      let col = if h > 0 { verde } else { rojo }
      line((x, 0), (x, h), stroke: 1.6pt + col, mark: (end: "stealth", fill: col))
      content((x, h + if h > 0 { 0.45 } else { -0.45 }), text(size: 0.8em, fill: col, ef))
    }
  }
})

= Activos de renta fija

// ===========================================================================
== Bono cupón cero y estructura temporal
// ===========================================================================

=== ¿Dónde estamos?

La semana pasada: un único tipo continuo $r$,
$
  1 " € hoy" quad --> quad e^(r T) " € en " T.
$

#pause

Pero en el mercado el tipo *depende del plazo*: no rinde lo mismo una letra a 3 meses que un bono a 10 años.

#destacado[¿Cuánto vale *hoy* 1 \$ que recibiremos en la fecha $T$?]

Esta semana:
- Lo llamaremos $p(t, T)$ y lo usaremos para valorar todo flujo de caja *cierto*.
- Veremos cómo deducirlo de los precios de los bonos, por *no arbitraje*.

=== Bonos

#quote(attribution: [Traducido de Wikipedia, _Bond (finance)_])[
  Un bono es un valor por el cual el emisor (deudor) contrae una deuda con el tenedor (acreedor) y está obligado a pagarle un flujo de caja: el principal en la fecha de vencimiento y unos intereses (cupones) periódicos.
]

- Emisores: Estados (Tesoro Público: *letras* y *bonos*; _US Treasury_: _bills_ y _bonds_) y empresas.
- Es la forma en que un Gobierno pide prestado en su propia moneda.
- Supondremos que el emisor *no impaga* (_default_): los bonos del Estado se consideran *libres de riesgo*.

=== Un bono del Tesoro

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  image("../apuntes/figures/bono-tesoro.jpg", height: 78%),
  [
    #set par(justify: false)
    «100 reales de vellón con interés de 6 p.% anual».

    - *Principal* (o nominal): $K = 100$.
    - *Cupón*: el $6 %$ anual del principal.

    #nota[Bono del Tesoro español, Bayona, 1873.]
  ],
)

=== Bono cupón cero

#quote(attribution: [Traducido de Wikipedia, _Zero-coupon bond_])[
  Un bono cupón cero (o bono al descuento) devuelve el valor nominal en el vencimiento y no realiza pagos periódicos de intereses.
]

Ejemplos: letras del Tesoro, _Treasury bills_.

#v(0.3em)

#align(center, flujos(
  (
    (1, -1.2, $t$, [pagamos $p(t, T)$]),
    (15, 1.2, $T$, [cobramos $1$ \$]),
  ),
  largo: 17,
))

=== El bono cupón cero bajo no arbitraje

#definicion[Bono cupón cero][
  Contrato que garantiza a su poseedor $K$ unidades monetarias en la fecha $T$. Denotamos
  $
    p(t, T) := "precio en " t " del bono de principal " K = 1 " y vencimiento " T.
  $
]

#hipotesis[
  - En cada $t$ podemos comprar a precio $p(t, T)$ un bono que garantiza $1$ \$ en $T$.
  - Se compra y se vende sin coste.
  - A vencimiento el precio es el principal: $p(t, t) = 1$.
]

El bono de principal $K$ vale $K p(t, T)$. Su existencia depende de la hipótesis de *no arbitraje*.

=== Rendimiento del cupón cero

#definicion[Rendimiento (_yield_) con composición continua][
  Es el $R(t, T)$ tal que $p(t, T) = e^(-R(t, T) (T - t))$, es decir,
  $
    R(t, T) := -(log p(t, T)) / (T - t).
  $
  La función $T |-> R(t, T)$ es la *curva de rendimiento cupón cero*. Escribimos $R(T) := R(0, T)$.
]

- También se habla de tipo (_rate_) o índice (_index_).
- Vencimiento, en inglés, es _maturity_.

=== Ejemplo: de tipos a precios

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  table(
    columns: 3,
    align: (center, center, center),
    table.header[$T$ (años)][$R(T)$][$p(0, T) = e^(-R(T) T)$],
    [0.5], [5.0 %], [0.9753],
    [1.0], [5.8 %], [0.9436],
    [1.5], [6.4 %], [0.9085],
    [2.0], [6.8 %], [0.8728],
  ),
  [
    Tipos cero del Tesoro (ejemplo de Hull).

    - $p(0, T)$ es *decreciente*: el dinero lejano vale menos.
    - $R(T)$ es *creciente*: los plazos largos rinden más.

    #v(0.3em)
    Usaremos esta tabla toda la semana.
  ],
)

=== Estructura temporal de los tipos

¿Podemos fijar *hoy* el tipo de una inversión entre dos fechas futuras $T_1 < T_2$?

#proposicion[Tipo _forward_][
  Bajo la hipótesis de no arbitraje, invertir $1$ \$ en $T_1 > t$ con vencimiento $T_2 > T_1$ produce en $T_2$
  $
    p(t, T_1) / p(t, T_2) thin \$.
  $
]

#pause

Es el *tipo _forward_*: lo fija hoy el mercado de bonos cupón cero.

=== Demostración: una estrategia

#table(
  columns: (auto, 1fr, auto),
  align: (center, left, center),
  table.header[Fecha][Operación][Flujo],
  [$t$], [Vendemos un bono con vencimiento $T_1$], [$+p(t, T_1)$],
  [$t$], [Compramos $p(t, T_1) \/ p(t, T_2)$ bonos con vencimiento $T_2$], [$-p(t, T_1)$],
  [$T_1$], [Pagamos el bono vendido], [$-1$],
  [$T_2$], [Cobramos los bonos comprados], [$+p(t, T_1) \/ p(t, T_2)$],
)

#pause

- En $t$ no hemos invertido nada.
- Pagar $1$ \$ en $T_1$ produce, con total garantía, $p(t, T_1) \/ p(t, T_2)$ \$ en $T_2$. #h(1fr) $square$

=== Ejemplo: tipo _forward_

Con la tabla, entre $T_1 = 0.5$ y $T_2 = 1$:
$
  p(0, 0.5) / p(0, 1) = e^(-0.050 times 0.5) / e^(-0.058 times 1) = e^(0.033) approx 1.0336.
$

#pause

Invertir $1$ \$ dentro de 6 meses nos asegura $1.0336$ \$ dentro de un año. Como tipo continuo en $[0.5, 1]$:
$
  e^(R_f times 0.5) = e^(0.033) quad => quad R_f = (0.058 times 1 - 0.050 times 0.5) / 0.5 = 6.6 %.
$

#observacion[
  $R_f = 6.6 % > R(1) = 5.8 %$: si la curva es creciente, el tipo _forward_ está por encima de ella.
]

=== Tipos LIBOR _forward_ y _spot_

Con *interés simple* en lugar de continuo:

#definicion[Tipo LIBOR _forward_][
  Es el $L$ tal que $1 + (T_2 - T_1) L = p(t, T_1) \/ p(t, T_2)$:
  $
    L(t; T_1, T_2) := - (p(t, T_2) - p(t, T_1)) / ((T_2 - T_1) p(t, T_2)).
  $
]

#definicion[Tipo LIBOR _spot_][
  El caso $t = T_1$: #h(1fr) $display(L(T_1, T_2) := - (p(T_1, T_2) - 1) / ((T_2 - T_1) p(T_1, T_2)).)$ #h(1fr)
]

En el ejemplo: $L(0; 0.5, 1) = (1.0336 - 1) \/ 0.5 approx 6.71 %$.

=== LIBOR y euríbor

- *LIBOR* (_London Interbank Offered Rate_): tipo de préstamo a corto plazo entre bancos, sin garantías. Se calcula cada día laborable en 10 monedas y 15 plazos (de 1 día a 1 año).
- *Euríbor* (_Euro Interbank Offered Rate_): tipo medio al que los bancos europeos dicen prestarse entre sí.

#observacion[
  En realidad $L(T_1, T_2)$ lo *decide* un organismo en la fecha $T_1$. Si creemos en el no arbitraje, eso fija una condición sobre $p(T_1, T_2)$, que es un ente «a posteriori».
]

=== Tipos instantáneos

#definicion[_Forward_ instantáneo y tipo corto][
  $
    f(t, T) := - (partial log p(t, T)) / (partial T), quad quad r(t) := f(t, t).
  $
]

#pause

Como $p(t, t) = 1$, el tipo corto es el rendimiento a plazo infinitesimal:
$
  r(t) = lim_(Delta t -> 0) R(t, t + Delta t) = lim_(Delta t -> 0) (-(log p(t, t + Delta t)) / (Delta t)).
$

#pause

Integrando la definición de $f$ entre $T_1$ y $T_2$:
$
  p(t, T_2) = p(t, T_1) exp(- integral_(T_1)^(T_2) f(t, u) dif u).
$

=== La cuenta bancaria $B_t$

El bono de composición continua con $B_0 = 1$ es
#destacado[$ B_t = exp(integral_0^t r(s) dif s). $]

#pause

En todos nuestros ejercicios de valoración de opciones tomaremos $r(t) = r$ *constante*:
$
  B_t = e^(r t), quad p(t, T) = e^(-r (T - t)), quad R(t, T) = f(t, T) = r.
$

Es la «curva plana»: el modelo de la semana pasada.

=== Ejercicio

#ejercicio[
  + Demostrar que el rendimiento es la *media* de los tipos _forward_ instantáneos:
    $
      R(t, T) = 1 / (T - t) integral_t^T f(t, u) dif u.
    $
  + Con la tabla de tipos cero, calcular los tipos _forward_ continuos en $[1, 1.5]$ y en $[1.5, 2]$.
]

#pause

*Solución.* (1) Tomar $T_1 = t$, $T_2 = T$ en la relación anterior y usar $p(t, t) = 1$. \
(2) $(0.064 times 1.5 - 0.058 times 1) \/ 0.5 = 7.6 %$ y $(0.068 times 2 - 0.064 times 1.5) \/ 0.5 = 8.0 %$.

#focus-slide[
  Casi ningún bono es cupón cero. \
  ¿Cómo se valora un bono que paga cupones? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: bonos de cupón fijo y rendimiento.]
]

// ===========================================================================
== Bonos de cupón fijo y rendimiento
// ===========================================================================

=== Recordatorio

$p(0, T)$ es el precio hoy de $1$ \$ seguro en $T$:

#align(center, table(
  columns: 5,
  align: center,
  table.header[$T$][0.5][1.0][1.5][2.0],
  [$R(T)$], [5.0 %], [5.8 %], [6.4 %], [6.8 %],
  [$p(0, T)$], [0.9753], [0.9436], [0.9085], [0.8728],
))

#v(0.5em)

#destacado[Hoy: bonos que pagan *varias veces* hasta el vencimiento.]

=== Bono de cupón fijo

#definicion[Bono de cupón fijo][
  Con cupones $c_i$ en las fechas $T_1 < dots < T_n$, vencimiento $T_n$ y principal $K$:
  - en cada fecha $T_i$ paga el cupón $c_i$;
  - en $T_n$ paga el último cupón *y* el principal.
  A veces el cupón se expresa como un tipo: $c_i = r_i (T_i - T_(i - 1)) K$.
]

Lo más estándar: $T_i = i delta$ y $r_i = r$, es decir, $c_i = r delta K$.

#align(center, flujos(
  (
    (0, 0, $0$, []),
    (4, 0.9, $T_1$, $c_1$),
    (8, 0.9, $T_2$, $c_2$),
    (12, 0, $dots$, []),
    (16, 1.6, $T_n$, $c_n + K$),
  ),
  largo: 18,
))

=== Valoración de un bono de cupón fijo

Un bono de cupón fijo es una *cartera de bonos cupón cero*:
- $c_i$ bonos cupón cero con vencimiento $T_i$, para cada $i$;
- y $K$ bonos cupón cero más con vencimiento $T_n$.

#pause

Por no arbitraje, si $t < T_1$,
#destacado[$ p_"fijo" (t) = sum_(i = 1)^n c_i p(t, T_i) + K p(t, T_n). $]

=== Ejercicio: si no se cumple, hay arbitraje

#ejercicio[
  Encontramos en el mercado un bono con $T_1 = 0.5$, vencimiento $T_2 = 1$ y cupón fijo $c > 0$, a un precio $P$ que *no* cumple la fórmula. Usar bonos cupón cero para construir una estrategia de arbitraje.
]

#pause

*Pista.* El bono es una cartera de bonos cupón cero: compararlo con esa cartera.

=== Solución: la cartera de arbitraje

Si $P > p_"fijo" (0) = c thin p(0, T_1) + (c + K) thin p(0, T_2)$, vendemos el bono y compramos la cartera de bonos cupón cero que lo replica:

#table(
  columns: (1fr, auto, auto, auto),
  align: (left, center, center, center),
  table.header[Operación][$t = 0$][$T_1$][$T_2$],
  [Vender el bono], [$+P$], [$-c$], [$-(c + K)$],
  [Comprar $c$ cupón cero a $T_1$], [$-c thin p(0, T_1)$], [$+c$], [$0$],
  [Comprar $c + K$ cupón cero a $T_2$], [$-(c + K) thin p(0, T_2)$], [$0$], [$+(c + K)$],
  [*Total*], [$P - p_"fijo" (0) > 0$], [$0$], [$0$],
)

Hoy ganamos $P - p_"fijo" (0) > 0$ y en $T_1$, $T_2$ los flujos se cancelan. Si $P < p_"fijo" (0)$, hacemos lo contrario.

=== Ejemplo: un bono a 2 años

#ejemplo[
  Principal $100$ \$, cupón del $6 %$ anual pagado semestralmente: $3$ \$ cada 6 meses durante 2 años.
]

#align(center, flujos(
  (
    (0, 0, $0$, []),
    (4, 0.8, $0.5$, $3$),
    (8, 0.8, $1$, $3$),
    (12, 0.8, $1.5$, $3$),
    (16, 1.5, $2$, $103$),
  ),
  largo: 18,
))

#pause

$
  p_"fijo" (0) & = 3 e^(-0.050 times 0.5) + 3 e^(-0.058 times 1.0) + 3 e^(-0.064 times 1.5) + 103 e^(-0.068 times 2.0) \
               & = 2.926 + 2.831 + 2.725 + 89.903 = 98.39 thin \$.
$

=== Rendimiento del bono hasta el vencimiento

#definicion[Rendimiento (_yield_) del bono][
  El *único* tipo continuo $y$ que, descontando todos los pagos, da el precio:
  $
    p_"fijo" (t) = sum_(i = 1)^n c_i e^(-y (T_i - t)) + K e^(-y (T_n - t)).
  $
]

#pause

En el ejemplo, buscamos $y$ tal que
$
  3 e^(-0.5 y) + 3 e^(-1.0 y) + 3 e^(-1.5 y) + 103 e^(-2.0 y) = 98.39.
$

No tiene solución explícita. Pero el lado izquierdo es *estrictamente decreciente* en $y$.

=== Precio y rendimiento

#grid(
  columns: (1.6fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  {
    // y en %.
    let P(y) = {
      let y = y / 100
      3 * calc.exp(-0.5 * y) + 3 * calc.exp(-y) + 3 * calc.exp(-1.5 * y) + 103 * calc.exp(-2 * y)
    }
    let ys = lq.linspace(0, 15, num: 61)
    grafica(
      width: 10.5cm,
      height: 6.8cm,
      xlabel: [rendimiento $y$ (%)],
      ylabel: [precio],
      lq.plot(ys, ys.map(P), mark: none, stroke: 1.8pt, label: [$P(y)$]),
      lq.hlines(98.39, stroke: (paint: acento, dash: "dashed"), label: [$98.39$]),
      lq.plot((6.76,), (98.39,), stroke: none, mark: "o", mark-size: 7pt, color: rojo),
    )
  },
  [
    #set par(justify: false)
    - $P(0) = 112$: la suma de los pagos.
    - $P(y) -> 0$ cuando $y -> oo$.
    - Hay *una única* solución: $y approx 6.76 %$.

    #v(0.3em)
    Si los tipos suben, el precio del bono *baja*.
  ],
)

=== Bisección

#grid(
  columns: (1fr, 1.25fr),
  gutter: 1.5em,
  align: horizon,
  [
    #set par(justify: false)
    Sea $g(y) := P(y) - 98.39$. \
    Partimos de $g(a) > 0 > g(b)$.
    + Tomar $m = (a + b) \/ 2$.
    + Si $g(m) > 0$, $a <- m$; si no, $b <- m$.
    + Repetir.

    #v(0.3em)
    Tras $k$ pasos el error es $<= (b - a) \/ 2^k$.

    #pause
    #v(0.3em)
    Converge a $y = 6.76 %$.
  ],
  table(
    columns: 4,
    align: center,
    table.header[$k$][$[a, b]$ (%)][$m$ (%)][$g(m)$],
    [0], [$[0, 20]$], [10], [$-5.91$],
    [1], [$[0, 10]$], [5], [$+3.37$],
    [2], [$[5, 10]$], [7.5], [$-1.38$],
    [3], [$[5, 7.5]$], [6.25], [$+0.96$],
    [4], [$[6.25, 7.5]$], [6.875], [$-0.22$],
    [5], [$[6.25, 6.875]$], [6.5625], [$+0.37$],
    [6], [$[6.5625, 6.875]$], [6.71875], [$+0.08$],
  ),
)

=== Ejercicio: el bono a la par

#ejercicio[
  Con la tabla de tipos cero, ¿qué cupón semestral $c$ debe pagar un bono a 2 años de principal $100$ \$ para que su precio sea exactamente $100$ \$ («a la par»)?
]

#pause

*Solución.* Hay que resolver
$
  c (p(0, 0.5) + p(0, 1) + p(0, 1.5) + p(0, 2)) + 100 thin p(0, 2) = 100,
$
$
  c = (100 (1 - 0.8728)) / 3.7003 approx 3.44 thin \$,
$
es decir, un cupón del $6.87 %$ anual. Lo volveremos a encontrar con los _swaps_.

=== Resumen

- Bono de cupón fijo $=$ cartera de bonos cupón cero:
  $
    p_"fijo" (t) = sum_(i = 1)^n c_i p(t, T_i) + K p(t, T_n).
  $
- Si un bono no cumple esta fórmula, hay arbitraje.
- Rendimiento $y$: el único tipo que descuenta todos los pagos al precio. Se calcula numéricamente (bisección).
- Precio y rendimiento se mueven en *sentido contrario*.

#focus-slide[
  Hemos ido de la curva $R(T)$ a los precios. \
  Pero el mercado nos da los *precios*. ¿Cómo obtenemos la curva? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: la curva cupón cero.]
]

// ===========================================================================
== La curva cupón cero y los bonos variables
// ===========================================================================

=== El problema inverso

En el mercado se observan precios de bonos, casi todos con cupones. Queremos $R(T)$.

#destacado[Método _bootstrap_: usar los bonos más cortos para ir fijando $R(T)$ plazo a plazo.]

#align(center, table(
  columns: 4,
  align: center,
  table.header[Principal (\$)][Duración (años)][Cupón anual (\$)][Precio (\$)],
  [100], [0.25], [0], [97.5],
  [100], [0.5], [0], [94.9],
  [100], [1.0], [0], [90.0],
  [100], [1.5], [8], [96.0],
  [100], [2.0], [12], [101.6],
))

#nota[Los cupones se pagan cada 6 meses. Ejemplo tomado de Hull.]

=== Los bonos sin cupón

Igualamos el precio al principal descontado:
$
  100 e^(-R(0.25) times 0.25) = 97.5 quad => quad R(0.25) = -4 log 0.975 = 10.127 %.
$

#pause

Igualmente,
$
  R(0.5) = -2 log 0.949 = 10.469 %, quad quad R(1.0) = -log 0.900 = 10.536 %.
$

#pause

#observacion[Para un bono cupón cero el rendimiento del bono y el rendimiento cupón cero coinciden: $y = R(T)$.]

=== El bono a 1.5 años

Paga $4$ \$ a los 6 meses, $4$ \$ al año y $104$ \$ a los 18 meses:
$
  4 e^(-0.10469 times 0.5) + 4 e^(-0.10536 times 1.0) + 104 e^(-R(1.5) times 1.5) = 96.
$

#pause

Solo $R(1.5)$ es desconocido:
$
  3.796 + 3.600 + 104 e^(-1.5 R(1.5)) = 96 quad => quad e^(-1.5 R(1.5)) = 88.604 / 104 = 0.85196,
$

#destacado[$ R(1.5) = -(log 0.85196) / 1.5 = 10.681 %. $]

=== Ejercicio: el bono a 2 años

#ejercicio[
  Completar la curva calculando $R(2.0)$ con el quinto bono.
]

#pause

*Solución.* Paga $6$ \$ cada semestre y $106$ \$ a los 2 años:
$
  6 e^(-0.10469 times 0.5) + 6 e^(-0.10536 times 1.0) + 6 e^(-0.10681 times 1.5) + 106 e^(-2 R(2.0)) = 101.6,
$
$
  5.694 + 5.400 + 5.112 + 106 e^(-2 R(2.0)) = 101.6 quad => quad e^(-2 R(2.0)) = 85.394 / 106 = 0.80561,
$
$
  R(2.0) = -(log 0.80561) / 2 = 10.808 %.
$

=== La curva cupón cero

#grid(
  columns: (1.7fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let ts = (0.25, 0.5, 1.0, 1.5, 2.0)
    let rs = (10.127, 10.469, 10.536, 10.681, 10.808)
    // Tipo forward continuo en cada tramo, (R_j T_j - R_i T_i) / (T_j - T_i).
    let fx = (0.25, 0.5, 0.5, 1.0, 1.0, 1.5, 1.5, 2.0)
    let fy = (10.812, 10.812, 10.603, 10.603, 10.971, 10.971, 11.189, 11.189)
    grafica(
      width: 11cm,
      height: 7cm,
      xlabel: [vencimiento $T$ (años)],
      ylabel: [tipo (%)],
      xlim: (0, 2.1),
      xaxis: (ticks: (0, 0.5, 1, 1.5, 2)),
      ylim: (9.9, 11.4),
      lq.plot(ts, rs, mark: "o", mark-size: 6pt, stroke: 1.8pt, label: [$R(T)$]),
      lq.plot(fx, fy, mark: none, stroke: (dash: "dashed", thickness: 1.2pt), label: [_forward_]),
    )
  },
  [
    #set par(justify: false)
    Entre los nodos se *interpola* (aquí, linealmente).

    En discontinua, el tipo _forward_ continuo de cada tramo, p. ej.
    $
      (10.808 times 2 - 10.681 times 1.5) / 0.5 approx 11.19 %.
    $
    #nota[Hay otros métodos; también se usan tipos LIBOR o precios de otros derivados.]
  ],
)

=== Bonos de interés variable

El cupón no se fija al emitir el bono, sino en cada periodo, con un índice de referencia (LIBOR, euríbor).

#definicion[Cupón LIBOR][
  $
    c_i = (T_i - T_(i - 1)) L(T_(i - 1), T_i) K,
  $
  donde el LIBOR _spot_ $L(T_(i - 1), T_i)$ se fija en $T_(i - 1)$, pero el cupón se cobra en $T_i$.
]

#align(center, flujos(
  (
    (0, 0, $T_0$, []),
    (5, 0, $T_(i - 1)$, []),
    (11, 1.1, $T_i$, $c_i$),
    (17, 1.6, $T_n$, $c_n + K$),
  ),
  largo: 19,
))

#nota[Es la situación de una hipoteca a tipo variable, vista desde el banco.]

=== Valor de un cupón LIBOR

#proposicion[Valor de un cupón LIBOR][
  Con $K = 1$, el valor en $t < T_(i - 1)$ del cupón $c_i$ cobrado en $T_i$ es
  $
    p(t, T_(i - 1)) - p(t, T_i).
  $
]

#pause

Con $delta = T_i - T_(i - 1)$ y la definición del LIBOR _spot_,
$
  c_i = delta (1 - p(T_(i - 1), T_i)) / (delta p(T_(i - 1), T_i)) = 1 / p(T_(i - 1), T_i) - 1.
$

- El $-1$ cobrado en $T_i$ vale hoy $-p(t, T_i)$.
- Falta ver cuánto vale hoy cobrar $1 \/ p(T_(i - 1), T_i)$ en $T_i$.

=== Demostración: una estrategia

Para obtener $1 \/ p(T_(i - 1), T_i)$ \$ en $T_i$:
+ En $t$ compramos un bono cupón cero con vencimiento $T_(i - 1)$: cuesta $p(t, T_(i - 1))$.
+ En $T_(i - 1)$ cobramos $1$ \$ y compramos con él $1 \/ p(T_(i - 1), T_i)$ bonos con vencimiento $T_i$.
+ En $T_i$ cobramos $1 \/ p(T_(i - 1), T_i)$ \$.

#pause

Invirtiendo $p(t, T_(i - 1))$ en $t$ obtenemos $1 \/ p(T_(i - 1), T_i)$ en $T_i$: ese es su valor de no arbitraje. Por tanto,
$
  "valor de " c_i = p(t, T_(i - 1)) - p(t, T_i). #h(4em) square
$

=== El bono de tipo variable

Sumando los cupones y el principal ($K = 1$), la suma es *telescópica*:
$
  p_"var" (t) = p(t, T_n) + sum_(i = 1)^n [p(t, T_(i - 1)) - p(t, T_i)] = p(t, T_0).
$

#pause

#destacado[Si el primer cupón se fija hoy, $T_0 = 0$: $quad p_"var" (0) = 1$.]

El bono variable cotiza *a la par*: su cupón se adapta siempre a los tipos del momento.

=== Ejercicio

#ejercicio[
  Deducir $p_"var" (t) = p(t, T_0)$ directamente, construyendo una cartera autofinanciada que reproduzca los pagos del bono de tipo variable.
]

#pause

*Solución.* En $t$ compramos un bono cupón cero con vencimiento $T_0$: cuesta $p(t, T_0)$.
- En $T_0$ cobramos $1$ y lo invertimos en bonos con vencimiento $T_1$.
- En $T_1$ cobramos $1 \/ p(T_0, T_1) = 1 + c_1$: entregamos el cupón $c_1$ y reinvertimos $1$ hasta $T_2$.
- Así sucesivamente; en $T_n$ cobramos $1 + c_n$: el último cupón y el principal.

Sin aportar dinero tras $t$, reproducimos todos los pagos: $p_"var" (t) = p(t, T_0)$.

=== Resumen de la semana

- $p(t, T)$: el precio hoy de $1$ \$ seguro en $T$. De él salen $R(t, T)$, los tipos _forward_, LIBOR, $f(t, T)$ y $r(t)$.
- Bono de cupón fijo: $p_"fijo" (t) = sum c_i p(t, T_i) + K p(t, T_n)$. Su rendimiento $y$ se calcula por bisección.
- _Bootstrap_: de los precios de los bonos a la curva $R(T)$, plazo a plazo.
- Bono de tipo variable: $p_"var" (t) = p(t, T_0)$.

#focus-slide[
  Hemos valorado flujos de caja *ciertos*. \
  ¿Y si el pago depende del precio de una acción? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: contratos a plazo, _swaps_ y opciones.]
]

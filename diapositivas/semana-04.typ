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
    if et != [] {
      content((x, if h < 0 { 0.55 } else { -0.55 }), text(size: 0.8em, et))
    }
    if h != 0 {
      let col = if h > 0 { verde } else { rojo }
      line((x, 0), (x, h), stroke: 1.6pt + col, mark: (end: "stealth", fill: col))
      content((x, h + if h > 0 { 0.45 } else { -0.45 }), text(size: 0.8em, fill: col, ef))
    }
  }
})

// Esquema de un swap entre dos partes.
#let esquema-swap(a, b, de-a, de-b) = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  rect((0, 0), (4.2, 1.6), radius: 0.15, stroke: 1pt + tinta, fill: fondo, name: "a")
  content("a", a)
  rect((11, 0), (15.2, 1.6), radius: 0.15, stroke: 1pt + tinta, fill: fondo, name: "b")
  content("b", b)
  line((4.2, 1.15), (11, 1.15), stroke: 1.5pt + acento, mark: (end: "stealth", fill: acento))
  content((7.6, 1.65), text(size: 0.85em, fill: acento, de-a))
  line((11, 0.45), (4.2, 0.45), stroke: 1.5pt + azul, mark: (end: "stealth", fill: azul))
  content((7.6, -0.05), text(size: 0.85em, fill: azul, de-b))
})

#let xs-pago = lq.linspace(50, 150, num: 101)
#let pos(x) = calc.max(x, 0)

= Instrumentos financieros

// ===========================================================================
== Acciones, mercados y contratos a plazo
// ===========================================================================

=== ¿Dónde estamos?

La semana pasada valoramos flujos de caja *ciertos* con los precios cupón cero $p(t, T)$.

#pause

Ahora entran los activos *con riesgo* y los contratos que dependen de ellos.

#destacado[Un *derivado* es un contrato cuyo pago depende \ del precio de otro activo, el *subyacente*.]

Esta semana:
+ Acciones, índices y contratos a plazo.
+ Contratos sobre tipos de interés: FRA y _swaps_.
+ Opciones europeas y americanas.

=== Acciones

#quote(attribution: [Traducido de Wikipedia, _Stock_])[
  Las acciones son las partes en las que se divide la propiedad de una sociedad. Una acción representa la propiedad de una fracción de la compañía, en proporción al número total de acciones.
]

- Dan derecho, en proporción, a los *beneficios* (dividendos), a lo obtenido en la *liquidación* y al *voto*.
- Hay distintas clases: sin voto, con voto reforzado, con prioridad en los beneficios...
- Se negocian de forma privada o en *bolsas de valores*, supervisadas por los reguladores.
- Emitir acciones nuevas *diluye* a los accionistas; la compañía también puede recomprarlas.

=== Una acción de 1752

#grid(
  columns: (1.6fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  image("../apuntes/figures/Compania_Guipuzcoana_Accion_2124_Madrid_1_junio_1752.jpg", height: 75%),
  [
    #set par(justify: false)
    Acción n.º 2124 de la Real Compañía Guipuzcoana de Caracas, a favor de Doña Juana de Ortega.

    Madrid, 1 de junio de 1752.

    #nota[Fuente: Wikimedia Commons, _Stock certificates_.]
  ],
)

=== Acciones cotizadas e índices

- Cada acción cotizada tiene un _ticker_: Apple, Inc. es `AAPL`.
- En junio de 2026, Apple tenía $14 thin 673 thin 278 thin 000$ acciones a $307.34$ \$:
  $
    1.467 times 10^10 times 307.34 approx 4.5 times 10^12 " dólares" quad (4.5 " billones").
  $

#pause

#definicion[Índice bursátil][
  Mide el rendimiento de un mercado de acciones, o de una parte de él. Debe ser *invertible* y *transparente*.
]

- Ejemplos: S&P 500 (`^SPX`), Euro Stoxx 50 (`^SX5E`).
- Se invierte en él con fondos indexados o ETF; la diferencia con el índice es el _tracking error_.

=== ¿Dónde se negocia?

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  [
    #set par(justify: false)
    *Bolsa de valores* (_exchange_)
    - Institución organizada y regulada.
    - Acciones, bonos y derivados *estandarizados*.
    - Supervisión: CNMV (España), SEC (EE. UU.).
    - Precios públicos y transparentes.
  ],
  [
    #set par(justify: false)
    *Mercado extrabursátil* (OTC)
    - Contratos *a medida*, directamente entre dos partes.
    - Los bancos son creadores de mercado: cotizan un precio de *compra* (_bid_) y otro de *venta* (_ask_).
    - Muy poco regulado hasta la crisis de 2007–2008.
  ],
)

#v(0.5em)

#observacion[Nuestro modelo ignora el diferencial _bid-ask_ y las comisiones: se compra y se vende al mismo precio.]

=== Contrato a plazo

#definicion[Contrato a plazo (_forward contract_)][
  Compromiso (derecho *y obligación*) de intercambiar un activo a un precio $F_0$, llamado _strike_, en una fecha de vencimiento dada $T$. Al firmarlo no se intercambia dinero ni activos.
]

#table(
  columns: (auto, 1fr, auto),
  align: (left, left, center),
  table.header[Posición][Compromiso][Pago en $T$],
  [Larga], [comprar el activo en $T$ a precio $F_0$], [$S_T - F_0$],
  [Corta], [vender el activo en $T$ a precio $F_0$], [$F_0 - S_T$],
)

Se negocia en el mercado OTC, entre instituciones financieras o con sus clientes.

=== Cotizaciones a plazo

#grid(
  columns: (1.3fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  [
    #set par(justify: false)
    #table(
      columns: (auto, auto, auto),
      align: (left, center, center),
      table.header[USD/GBP][Compra (_bid_)][Venta (_ask_)],
      [Contado], [1.5541], [1.5545],
      [A 1 mes], [1.5538], [1.5543],
      [A 3 meses], [1.5533], [1.5538],
      [A 6 meses], [1.5526], [1.5532],
    )
    #nota[Dólares (USD) por libra (GBP), 6 de mayo de 2013. Hull, Tabla 1.1.]
  ],
  [
    #set par(justify: false)
    - El banco compra más barato de lo que vende: _bid_ $<$ _ask_.
    - El precio a plazo *no* coincide con el de contado y depende del plazo.

    #v(0.3em)
    ¿Qué precio a plazo es el «justo»?
  ],
)

=== Pago de un contrato a plazo

#grid(
  columns: (1.4fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  grafica(
    width: 9cm,
    height: 6cm,
    xlabel: $S_T$,
    ylabel: [pago],
    lq.plot(xs-pago, xs-pago.map(s => s - 100), mark: none, stroke: 1.8pt, label: [largo]),
    lq.plot(xs-pago, xs-pago.map(s => 100 - s), mark: none, stroke: 1.8pt, label: [corto]),
  ),
  [
    #set par(justify: false)
    Con $F_0 = 100$.
    - Suma cero: lo que gana una parte lo pierde la otra.
    - El pago puede ser *negativo*: es una obligación.
    - El pago es *lineal* en $S_T$.
  ],
)

=== ¿Cuál es el precio a plazo justo?

Sea $S_0$ el precio actual del activo y $r$ el tipo cupón cero del periodo: $e^(-r T) = p(0, T)$.

#proposicion[Precio a plazo][
  Bajo la hipótesis de no arbitraje,
  $
    F_0 = S_0 e^(r T).
  $
]

#pause

- *No* es $EE[S_T]$: no depende de lo que esperemos del activo.
- Idea: comprar el activo hoy con dinero prestado nos lo «entrega» en $T$ con un coste de $S_0 e^(r T)$.

Veamos que cualquier otro $F_0$ permite *ganar dinero sin riesgo*.

=== Si $F_0 > S_0 e^(r T)$: vender el contrato

#table(
  columns: (1fr, auto, auto),
  align: (left, center, center),
  table.header[Operación][Pago en $t = 0$][Pago en $t = T$],
  [Vender el contrato (posición corta)], [$0$], [$F_0 - S_T$],
  [Comprar el activo], [$-S_0$], [$+S_T$],
  [Pedir prestado $S_0$], [$+S_0$], [$-S_0 e^(r T)$],
  [*Total*], [$0$], [$F_0 - S_0 e^(r T) > 0$],
)

#pause

- No hemos puesto dinero en $t = 0$.
- En $T$ ganamos $F_0 - S_0 e^(r T) > 0$ *sea cual sea* $S_T$.

Esto es un *arbitraje*.

=== Si $F_0 < S_0 e^(r T)$: comprar el contrato

#table(
  columns: (1fr, auto, auto),
  align: (left, center, center),
  table.header[Operación][Pago en $t = 0$][Pago en $t = T$],
  [Comprar el contrato (posición larga)], [$0$], [$S_T - F_0$],
  [Vender el activo en corto], [$+S_0$], [$-S_T$],
  [Prestar $S_0$ a un tercero], [$-S_0$], [$+S_0 e^(r T)$],
  [*Total*], [$0$], [$S_0 e^(r T) - F_0 > 0$],
)

#pause

#destacado[El único precio a plazo sin arbitraje es $F_0 = S_0 e^(r T)$.]

#nota[Suponemos que el contrato se compra y se vende al mismo precio, y que se presta y se pide prestado al mismo tipo.]

=== Ejemplo

#ejemplo[
  Una acción sin dividendos cotiza a $S_0 = 100$; $r = 5 %$ y $T = 1$ año. Entonces
  $
    F_0 = 100 e^(0.05) approx 105.13.
  $
  Un banco está dispuesto a comprarnos la acción a plazo por $110$.
]

#pause

Vendemos el contrato a $110$ y compramos hoy la acción con $100$ prestados:

#align(center, table(
  columns: 3,
  align: (left, center, center),
  table.header[En $T$][$S_T = 80$][$S_T = 130$],
  [Contrato: $110 - S_T$], [$+30$], [$-20$],
  [Acción], [$+80$], [$+130$],
  [Deuda: $100 e^(0.05)$], [$-105.13$], [$-105.13$],
  [*Total*], [$+4.87$], [$+4.87$],
))

=== Dividendos y futuros

Si el activo paga dividendos a tasa continua $q$:
$
  F_0 = S_0 e^((r - q) T).
$
Quien tiene el activo cobra los dividendos; quien tiene el contrato, no. Con $q = 2 %$ en el ejemplo: $F_0 = 100 e^(0.03) approx 103.05$.

#pause

#definicion[Contrato de futuros][
  Como un contrato a plazo, pero *estandarizado* y negociado en bolsa, que garantiza a ambas partes que el contrato se cumplirá.
]

Si $r$ es constante, el precio de un futuro coincide con el de un _forward_ (la justificación es complicada; ver Hull).

=== Ejercicio

#ejercicio[
  Una acción sin dividendos cotiza a $S_0 = 50$ y $r = 3 %$.
  + Calcular el precio a plazo a 6 meses.
  + Un cliente nos ofrece *vendernos* la acción a plazo a 6 meses por $50$. ¿Cómo aprovecharlo? ¿Cuánto ganamos?
]

#pause

*Solución.*
+ $F_0 = 50 e^(0.03 times 0.5) approx 50.76$.
+ $F_0 = 50 < 50.76$: compramos el contrato, vendemos la acción en corto y prestamos los $50$. En $T$ cobramos $50 e^(0.015) approx 50.76$, pagamos $50$ por la acción y la devolvemos. Ganamos $approx 0.76$ sin riesgo.

#focus-slide[
  Un contrato a plazo se valora *sin modelo*: \
  basta con $S_0$ y el tipo de interés. #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: contratos sobre tipos de interés.]
]

// ===========================================================================
== Tipos de interés: FRA y _swaps_
// ===========================================================================

=== Recordatorio

De la semana 3:
- $p(t, T)$: precio en $t$ de $1$ \$ seguro en $T$.
- Invertir $1$ \$ en $T_1$ produce $p(t, T_1) \/ p(t, T_2)$ \$ en $T_2$.
- LIBOR _spot_ $L(T_(i - 1), T_i)$: se fija en $T_(i - 1)$.
- Con $K = 1$ y $delta = T_i - T_(i - 1)$, el cupón LIBOR $delta L(T_(i - 1), T_i)$ cobrado en $T_i$ vale hoy
  $
    p(t, T_(i - 1)) - p(t, T_i).
  $

#destacado[Hoy: contratos que intercambian *tipos de interés*.]

=== _Forward rate agreement_

#definicion[FRA][
  En $t = 0$, un prestamista (_lender_) y un prestatario (_borrower_) acuerdan el préstamo de un principal $K$ a un tipo continuo $R^*$ en un periodo *futuro* $[T_1, T_2]$.
]

Flujos del prestamista:

#align(center, flujos(
  (
    (0, 0, $0$, []),
    (6, -1.2, $T_1$, $-K$),
    (15, 1.5, $T_2$, $K e^(R^* (T_2 - T_1))$),
  ),
  largo: 18,
))

Los del prestatario son los opuestos.

=== Ejercicio: valor de un FRA

#ejercicio[
  + Calcular el precio $Pi(t)$ del FRA para el prestamista, $t < T_1$, en función de los precios cupón cero.
  + Demostrar que si $Pi(0) = 0$, entonces $R^*$ coincide con el tipo _forward_ con composición continua
    $
      R(0; T_1, T_2) := - (log p(0, T_2) - log p(0, T_1)) / (T_2 - T_1).
    $
]

#pause

*Solución (1).* Cada flujo es un múltiplo de un bono cupón cero:
$
  Pi(t) = -K p(t, T_1) + K e^(R^* (T_2 - T_1)) p(t, T_2).
$

=== FRA: el tipo justo

*Solución (2).* Tomando logaritmos,
$
  Pi(0) = 0 quad <==> quad e^(R^* (T_2 - T_1)) = p(0, T_1) / p(0, T_2) quad <==> quad R^* = R(0; T_1, T_2).
$

#pause

*Ejemplo.* Con la tabla de tipos cero de la semana 3, un FRA sobre $[0.5, 1]$:
$
  R^* = - (log p(0, 1) - log p(0, 0.5)) / 0.5 = (0.058 times 1 - 0.050 times 0.5) / 0.5 = 6.6 %.
$

#pause

- Es exactamente el tipo _forward_ que calculamos la semana pasada.
- Un FRA *fija hoy* el tipo de un préstamo futuro. Si se firma con $R^* != 6.6 %$, alguna de las partes paga por entrar.

=== _Swaps_

#definicion[_Swap_ (permuta financiera)][
  Contrato por el cual dos partes se comprometen a intercambiar una serie de cantidades de dinero en fechas futuras, fijando también la forma en que se calcularán.
]

- El más popular: el *_swap_ de tipos de interés*, que intercambia LIBOR por un tipo fijo.
- Consideramos intereses pagados *con atraso*: el LIBOR de $[T_(i - 1), T_i]$ se fija en $T_(i - 1)$ y se paga en $T_i$.

#v(0.3em)

#align(center, esquema-swap([Parte A], [Parte B], [tipo fijo $R$], [LIBOR]))

=== Flujos de un _swap_

Principal $K$, fechas $T_i = T_0 + i delta$, $i = 1, dots, n$. Recibimos LIBOR y pagamos el fijo $R$:

#align(center, flujos(
  (
    (0, 0, $T_0$, []),
    (5, 0, $T_1$, []),
    (4.45, 1.0, [], $K delta L_1$),
    (5.55, -1.0, [], $K delta R$),
    (10, 0, $T_2$, []),
    (9.45, 1.0, [], $K delta L_2$),
    (10.55, -1.0, [], $K delta R$),
    (14, 0, $dots$, []),
    (18, 0, $T_n$, []),
    (17.45, 1.0, [], $K delta L_n$),
    (18.55, -1.0, [], $K delta R$),
  ),
  largo: 20,
))

con $L_i := L(T_(i - 1), T_i)$. El flujo neto en $T_i$ es
$
  K delta [L(T_(i - 1), T_i) - R].
$

=== Valor de un _swap_

#proposicion[
  El valor en $t < T_0$ de un _swap_ de principal $K$ en el que se entrega el tipo fijo $R$ y se recibe LIBOR es
  $
    Pi(t) = K p(t, T_0) - K sum_(i = 1)^n d_i p(t, T_i), quad
    d_i = cases(
      R delta & "si" i = 1 comma dots comma n - 1,
      1 + R delta & "si" i = n.
    )
  $
]

=== Demostración

Valoramos en $t$ el flujo neto de cada fecha $T_i$:
$
  underbrace(K (p(t, T_(i - 1)) - p(t, T_i)), "valor de " K delta L(T_(i - 1), T_i))
  - underbrace(K delta R p(t, T_i), "valor de " K delta R)
  = K p(t, T_(i - 1)) - K (1 + delta R) p(t, T_i).
$

#pause

Sumando,
$
  Pi(t) = K sum_(i = 1)^n [p(t, T_(i - 1)) - (1 + delta R) p(t, T_i)]
  = K p(t, T_0) - K p(t, T_n) - K delta R sum_(i = 1)^n p(t, T_i). #h(1em) square
$

#observacion[$Pi(t) = K p_"var" (t) - K p_"fijo" (t)$: el _swap_ equivale a comprar un bono variable y vender un bono de cupón fijo $R delta$.]

=== El tipo _swap_

Por convención el contrato se firma en $t = 0$ con valor nulo, $Pi(0) = 0$:
#destacado[$ R = (p(0, T_0) - p(0, T_n)) / (delta sum_(i = 1)^n p(0, T_i)). $]
Si $T_0 = 0$, entonces $p(0, T_0) = 1$.

#pause

#ejemplo[
  Con la tabla de la semana 3, $T_0 = 0$, $delta = 0.5$, $n = 4$:
  $
    R = (1 - 0.8728) / (0.5 times (0.9753 + 0.9436 + 0.9085 + 0.8728)) = 0.1272 / (0.5 times 3.7003) approx 6.87 %.
  $
  ¡Es el cupón del bono a la par! (Ya que $p_"var" (0) = 1$.)
]

=== Ejemplo: Microsoft e Intel

#align(center, esquema-swap([Microsoft], [Intel], [5 % fijo], [LIBOR a 6 meses]))

#v(0.3em)

- _Swap_ hipotético a 3 años, iniciado el 5 de marzo de 2014, sobre un principal de 100 millones de dólares.
- Microsoft paga el $5 %$ anual con composición semestral: $100 times 0.05 \/ 2 = 2.5$ millones cada 6 meses.
- Intel paga el LIBOR a 6 meses: $100 times 0.5 times L$ millones.

#nota[Ejemplo tomado de Hull.]

=== Flujos para Microsoft (millones de \$)

#align(center, table(
  columns: 5,
  align: (left, center, center, center, center),
  table.header[Fecha][LIBOR 6 m (%)][Variable recibido][Fijo pagado][Neto],
  [5 mar. 2014], [4.20], [], [], [],
  [5 sep. 2014], [4.80], [$+2.10$], [$-2.50$], [$-0.40$],
  [5 mar. 2015], [5.30], [$+2.40$], [$-2.50$], [$-0.10$],
  [5 sep. 2015], [5.50], [$+2.65$], [$-2.50$], [$+0.15$],
  [5 mar. 2016], [5.60], [$+2.75$], [$-2.50$], [$+0.25$],
  [5 sep. 2016], [5.90], [$+2.80$], [$-2.50$], [$+0.30$],
  [5 mar. 2017], [], [$+2.95$], [$-2.50$], [$+0.45$],
))

El LIBOR de cada fecha determina el pago *seis meses después*: $100 times 0.5 times 4.20 % = 2.10$.

=== ¿Para qué sirve un _swap_?

Por ejemplo, para *convertir un tipo variable en un tipo fijo*.

Si Microsoft tiene una deuda a tipo LIBOR, con el _swap_:

#align(center, table(
  columns: 2,
  align: (left, center),
  table.header[Flujo de Microsoft][Tipo],
  [Paga a su prestamista], [$-"LIBOR"$],
  [Recibe de Intel], [$+"LIBOR"$],
  [Paga a Intel], [$-5 %$],
  [*Total*], [$-5 %$ fijo],
))

#pause

- Elimina el riesgo de que suban los tipos (y renuncia a que bajen).
- Es lo que hace quien cambia una hipoteca variable por una fija.

=== _Credit default swaps_

#quote(attribution: [Traducido de Wikipedia, _Credit default swap_])[
  Una permuta de incumplimiento crediticio (CDS) es un acuerdo por el que el vendedor del CDS compensará al comprador en caso de impago de una deuda u otro evento de crédito.
]

- El comprador paga periódicamente una prima (el _spread_ del CDS).
- Si el activo de referencia entra en impago, recibe una compensación.
- Cualquiera puede comprar un CDS, aunque no posea la deuda: CDS «desnudos».

#observacion[Su precio depende de la *probabilidad de impago*: ya no basta con $p(t, T)$.]

=== La crisis de 2008

- Algunos inversores (entre ellos Michael Burry) obtuvieron retornos astronómicos comprando CDS.
- La clave: estimaron la probabilidad de impago de estos productos mucho mejor que el _spread_ que les cobraban los bancos.

#pause

Dos películas recomendadas:
- _The Big Short_, basada en el libro _The Big Short: Inside the Doomsday Machine_.
- _Margin Call_.

#focus-slide[
  Contratos a plazo, FRA, _swaps_: pagos *lineales*, \
  valorados solo con $S_0$ y $p(t, T)$. \
  ¿Y si el pago no es lineal? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: opciones.]
]

// ===========================================================================
== Opciones
// ===========================================================================

=== Derecho, pero no obligación

#definicion[Opciones de compra y de venta][
  - Una *_call_* es el derecho, pero no la obligación, de *comprar* el subyacente en unas condiciones fijadas.
  - Una *_put_* es el derecho, pero no la obligación, de *venderlo*.
  El precio fijado $K$ es el _strike_ (precio de ejercicio).
]

- En un contrato a plazo *ambas* partes están obligadas, y entrar no cuesta nada.
- En una opción solo está obligado quien la *vende*. Por eso quien la compra paga hoy un precio.

#nota[Ejemplo: las opciones sobre acciones que muchas compañías dan a sus empleados como parte del sueldo.]

=== Europeas y americanas

#definicion[
  - Opción *europea*: solo puede ejercerse en la fecha de vencimiento $T$, al precio $K$.
  - Opción *americana*: puede ejercerse en *cualquier momento* anterior a $T$, al precio $K$.
]

Existen muchos más tipos: asiáticas, bermudas, ...

#pause

#destacado[Lo que conocemos con certeza es el *pago a vencimiento* como función de $S_T$.]

Pero $S_T$ es desconocido: solo podemos modelizarlo, típicamente con una distribución de probabilidad.

=== El pago de una _call_ y de una _put_ europeas

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  [
    #set par(justify: false)
    *_Call_* (precio hoy $C_0$)
    - Si $S_T > K$: ejerzo; compro a $K$ lo que vale $S_T$.
    - Si $S_T <= K$: no ejerzo.
    $
      C_T = (S_T - K)_+.
    $
  ],
  [
    #set par(justify: false)
    *_Put_* (precio hoy $P_0$)
    - Si $S_T < K$: ejerzo; vendo a $K$ lo que vale $S_T$.
    - Si $S_T >= K$: no ejerzo.
    $
      P_T = (K - S_T)_+.
    $
  ],
)

#pause

#destacado[$x_+ := max(x, 0)$. El pago nunca es negativo para quien compra la opción.]

Su valor hoy, $C_0$ o $P_0$, es lo que queremos determinar.

=== Posiciones largas y cortas

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  align: horizon,
  grafica(
    width: 9cm,
    height: 6cm,
    xlabel: $S_T$,
    title: [_Call_, $K = 100$],
    legend: (position: top + left),
    lq.plot(xs-pago, xs-pago.map(s => pos(s - 100)), mark: none, stroke: 1.8pt, label: [larga]),
    lq.plot(xs-pago, xs-pago.map(s => -pos(s - 100)), mark: none, stroke: 1.8pt, label: [corta]),
  ),
  grafica(
    width: 9cm,
    height: 6cm,
    xlabel: $S_T$,
    title: [_Put_, $K = 100$],
    legend: (position: top + right),
    lq.plot(xs-pago, xs-pago.map(s => pos(100 - s)), mark: none, stroke: 1.8pt, label: [larga]),
    lq.plot(xs-pago, xs-pago.map(s => -pos(100 - s)), mark: none, stroke: 1.8pt, label: [corta]),
  ),
)

La posición corta (quien vende la opción) tiene el pago opuesto: $-(S_T - K)_+$ o $-(K - S_T)_+$.

=== Del pago al beneficio

#grid(
  columns: (1.4fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  grafica(
    width: 9cm,
    height: 6cm,
    xlabel: $S_T$,
    ylabel: [beneficio],
    lq.plot(xs-pago, xs-pago.map(s => pos(s - 100) - 5), mark: none, stroke: 1.8pt, label: [_call_]),
    lq.plot(xs-pago, xs-pago.map(s => pos(100 - s) - 4), mark: none, stroke: 1.8pt, label: [_put_]),
    lq.hlines(0, stroke: 0.6pt + gris),
  ),
  [
    #set par(justify: false)
    $K = 100$, $C_0 = 5$, $P_0 = 4$.

    Beneficio $=$ pago $-$ prima.

    - _Call_: gana si $S_T > 105$.
    - _Put_: gana si $S_T < 96$.
    - La pérdida máxima es la prima.

    #nota[Ignoramos aquí el interés de la prima: $C_0 e^(r T)$ en lugar de $C_0$.]
  ],
)

=== Opción frente a contrato a plazo

#grid(
  columns: (1.4fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  grafica(
    width: 9cm,
    height: 6cm,
    xlabel: $S_T$,
    ylabel: [beneficio],
    lq.plot(xs-pago, xs-pago.map(s => s - 100), mark: none, stroke: 1.8pt, label: [_forward_ largo]),
    lq.plot(xs-pago, xs-pago.map(s => pos(s - 100) - 5), mark: none, stroke: 1.8pt, label: [_call_ larga]),
  ),
  [
    #set par(justify: false)
    Con $F_0 = K = 100$ y $C_0 = 5$.
    - El _forward_ no cuesta nada, pero las pérdidas pueden ser grandes.
    - La _call_ cuesta $5$, pero limita la pérdida: es un *seguro* contra la bajada.
    - El pago de la _call_ *no es lineal* en $S_T$.
  ],
)

=== Ganancias y pérdidas máximas

#align(center, table(
  columns: 4,
  align: (left, center, center, center),
  table.header[Posición][Pago en $T$][Pérdida máxima][Ganancia máxima],
  [_Call_ larga], [$(S_T - K)_+$], [$C_0$], [ilimitada],
  [_Call_ corta], [$-(S_T - K)_+$], [ilimitada], [$C_0$],
  [_Put_ larga], [$(K - S_T)_+$], [$P_0$], [$K - P_0$],
  [_Put_ corta], [$-(K - S_T)_+$], [$K - P_0$], [$P_0$],
  [_Forward_ largo], [$S_T - F_0$], [$F_0$], [ilimitada],
))

#v(0.3em)

Vender opciones es cobrar una prima a cambio de asumir un riesgo, a veces *ilimitado*.

#nota[Como en la diapositiva anterior, ignoramos el interés de la prima.]

=== Ejercicio: combinando pagos

#ejercicio[
  + Comprobar que $(S_T - K)_+ - (K - S_T)_+ = S_T - K$. ¿Qué cartera de opciones tiene el mismo pago que un contrato a plazo largo con precio $K$?
  + Dibujar el pago de comprar una _call_ y una _put_ con el mismo $K$ y vencimiento. ¿Cuándo interesa esta cartera?
]

#pause

*Solución.*
+ Si $S_T >= K$, el primer término es $S_T - K$ y el segundo $0$; si $S_T < K$, al revés. _Call_ larga $+$ _put_ corta $=$ _forward_ largo con precio $K$.
+ El pago es $|S_T - K|$: gana si el precio se mueve mucho, en cualquier dirección. Es una apuesta por la *volatilidad*.

#nota[De (1) saldrá una relación entre $C_0$ y $P_0$: la paridad _put-call_ (semana 6).]

=== Opciones americanas

La _call_ americana puede ejercerse en cualquier instante $tau <= T$, con pago
$
  (S_tau - K)_+.
$

- Da *más derechos* que la europea: siempre podemos esperar a $T$. Por eso vale al menos lo mismo.
- Pero el poseedor debe decidir *cuándo* ejercer, sin conocer el futuro.

#pause

#destacado[¿Cuándo conviene ejercer? Es un problema de *parada óptima* (semana 10).]

=== Otros derivados

#align(center, table(
  columns: 2,
  align: (left, left),
  table.header[Tipo][Pago o característica],
  [Asiática], [depende de la *media* del precio, p. ej. $(overline(S) - K)_+$],
  [Bermuda], [como la americana, pero solo en ciertas fechas],
  [Barrera], [se activa o se anula si $S_t$ cruza un nivel],
  [Digital], [paga $1$ si $S_T > K$ y $0$ si no],
  [Futuros, _swaps_, CDS...], [los que hemos visto esta semana],
))

#v(0.3em)

Todos tienen un pago *conocido* como función de la trayectoria del subyacente.

=== ¿Qué sabemos valorar?

#align(center, table(
  columns: 3,
  align: (left, center, center),
  table.header[Contrato][Pago][Precio hoy],
  [Bono cupón cero], [$1$ en $T$], [$p(0, T)$],
  [Contrato a plazo], [$S_T - F_0$ (lineal)], [$F_0 = S_0 e^(r T)$],
  [_Swap_ de tipos], [lineal en los LIBOR], [con $p(0, T_i)$],
  [_Call_ europea], [$(S_T - K)_+$ (no lineal)], [$C_0 = thin ?$],
))

#v(0.5em)

- Los pagos lineales se *replican* con el activo y bonos: no hace falta modelo.
- El valor de no arbitraje de una opción depende *fuertemente* del modelo para $S_T$.

=== Resumen de la semana

- Acciones e índices: los subyacentes con riesgo. Bolsa y mercado OTC.
- Contrato a plazo: $F_0 = S_0 e^(r T)$ por no arbitraje (con dividendos, $S_0 e^((r - q) T)$).
- FRA: fija hoy el tipo _forward_. _Swap_ de tipos: bono variable menos bono fijo.
- Opciones: derecho sin obligación. _Call_ $(S_T - K)_+$, _put_ $(K - S_T)_+$; europeas y americanas.

#focus-slide[
  ¿Cuánto vale hoy el derecho a comprar $S$ a precio $K$ en $T$? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: el modelo binomial de un periodo.]
]

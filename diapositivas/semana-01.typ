// LTeX: language=es
#import "tema.typ": *

= Introducción. El mercado financiero

#notebook("log-normality.jl")[Comprobando la log-normalidad en datos de mercado]

// ===========================================================================
== Productos financieros y arbitraje
// ===========================================================================

=== ¿De qué trata este curso?

Una introducción al «universo» de la Matemática de los Mercados Financieros:

- ¿Quiénes son los *actores* del mercado?
- ¿Cuáles son los *productos* que se compran y se venden?
- ¿Cuáles son las *ideas básicas* que sostienen su valoración?

#pause

#destacado[¿Cuánto debe costar *hoy* un contrato cuyo pago depende del *futuro*?]

#observacion[
  Es un curso introductorio: los métodos de valoración que veremos (árboles binomiales, Black–Scholes) están algo superados por el «estado del arte», pero son su fundamento.
]

=== Activos

Un *activo* (_asset_) es un «objeto» con valor. Los activos *financieros* no son físicos: su valor se deriva de un contrato.

- *Divisas*: unidades monetarias emitidas por bancos centrales (euro, código `EUR`).
- *Acciones*: fracciones de una compañía que esta ha puesto a la venta (Apple, `AAPL`).
- *Bonos*: compromisos de una entidad (p. ej. el Tesoro) de pagar cantidades en fechas fijas.
- *Fondos indexados*: dinero gestionado con reglas fijas para reproducir el rendimiento de una parte del mercado (S&P 500, IBEX 35).

#nota[También hay activos no financieros: tangibles o reales (tierra, cereales) e intangibles (patentes, propiedad intelectual).]

=== Bonos

Un bono tiene una *fecha de vencimiento*, en la que se devuelve el *principal*, y pagos intermedios de intereses llamados *cupones*.

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  definicion[Renta fija][
    Los cupones están *prefijados*. Se consideran activos «seguros».
  ],
  definicion[Renta variable][
    Los cupones dependen de un _benchmark_ que se determinará en el futuro: LIBOR, euríbor…
  ],
)

#pause

#observacion[
  Que un bono sea «seguro» depende de quién lo emite: asumiremos que el emisor (un Estado, una gran entidad) siempre paga. Los bonos serán nuestra referencia para medir el *valor del dinero en el tiempo* (semanas 2 y 3).
]

=== Derivados

Sobre los activos se construyen otros contratos, los *derivados*, con cuatro elementos:

+ un *subyacente* que se puede o se debe comprar o vender;
+ un *acto* futuro (comprar o vender);
+ un *precio* al que se hará la transacción;
+ una *fecha* futura en la que ocurrirá.

#pause

#ejemplo[
  «Dentro de 6 meses compraré 1000 barriles de petróleo a 70 \$ el barril.» \
  Subyacente: petróleo. Acto: comprar. Precio: 70 \$/barril. Fecha: dentro de 6 meses.
]

=== El objetivo de la asignatura

Los derivados se pueden comprar y vender en cualquier momento antes de su fecha, a cualquier persona o entidad.

#destacado[
  Objetivo: fijar el *precio actual* de estos contratos \
  y otras cantidades involucradas (p. ej. el precio pactado en un contrato a plazo).
]

#pause

Para ello necesitaremos:
- el valor del dinero en el tiempo: *tipos de interés*;
- un *modelo* aleatorio para el subyacente;
- un principio de valoración: *no arbitraje*.

=== Retorno de una inversión

Inversión garantizada a un año (por ejemplo, un bono), con tipo de interés $r$:

$
  "dinero recibido el 1/1/2026" = (1 + r) times "dinero invertido el 1/1/2025".
$

- $r$ se mide en $%$, con $1% = 0.01$.
- El *retorno* es $"recibido" - "invertido" = r times "invertido"$.

#pause

#ejemplo[Invertimos $1000$ € al $r = 3%$: recibimos $1000 dot 1.03 = 1030$ €, y el retorno es $30$ €.]

#observacion[Con composición continua (semana 2) se reemplaza $1 + r$ por $e^(r T)$, donde $T$ es la duración del contrato en años.]

=== Arbitraje: dos bancos

Dos bancos ofrecen inversiones a un año. Por cada euro invertido:
$
  "banco 1 devuelve" (1 + r_1) €, quad "banco 2 devuelve" (1 + r_2) €, quad r_1 < r_2.
$

#pause

Un inversor astuto, *sin dinero propio*:
+ Ofrece a los clientes del banco 1 un producto al tipo $r in (r_1, r_2)$ y capta $X$ €.
+ Invierte esos $X$ € en el banco 2.

#pause

Pasado un año:
+ El banco 2 le paga $(1 + r_2) X$ €.
+ Devuelve $(1 + r) X$ € a sus clientes.
+ Se queda con $(r_2 - r) X > 0$ € de beneficio *seguro*.

=== Arbitraje: un ejemplo numérico

#ejemplo[
  $r_1 = 2%$, $r_2 = 3%$. Ofrecemos $r = 2.5%$ y captamos $X = 1 thin 000 thin 000$ €.
]

#table(
  columns: 3,
  align: (left, right, right),
  table.header[][Hoy][Dentro de un año],
  [Dinero de los clientes], [$+1 thin 000 thin 000$], [$-1 thin 025 thin 000$],
  [Depósito en el banco 2], [$-1 thin 000 thin 000$], [$+1 thin 030 thin 000$],
  [*Total*], [$0$], [$+5 thin 000$],
)

#pause

Coste inicial nulo y beneficio seguro de $(r_2 - r) X = 0.005 dot 10^6 = 5 thin 000$ €. \
Los clientes del banco 1 *también* ganan: $2.5% > 2%$.

=== Arbitraje y no arbitraje

#definicion[Arbitraje][
  Una oportunidad de arbitraje es la posibilidad de invertir en el mercado, *sin coste inicial*, de manera que tengamos *beneficio de forma segura*.
]

Si hay bancos con inversiones del mismo plazo y distinto interés, hay arbitraje. En la práctica, los arbitrajistas la explotan y la oportunidad desaparece.

#pause

#hipotesis[Hipótesis de no arbitraje][
  En el mercado no existen oportunidades de arbitraje.
]

#destacado[Es la clave para dar un precio *único* a cada producto.]

=== Hipótesis del mercado financiero

#hipotesis[
  - Se permiten posiciones *en corto* (vender lo que no se tiene, pedir prestado) y *fraccionarias* (cualquier cantidad real).
  - No hay diferencial _bid-ask_: el precio de compra coincide con el de venta.
  - Para cada producto en venta a un precio hay alguien dispuesto a comprarlo a ese precio.
  - La compra o venta se realiza *sin coste*.
  - El mercado es *líquido*: se compran o venden cantidades ilimitadas, y se puede pedir prestada cualquier cantidad de dinero.
]

=== Ejercicio

#ejercicio[
  + En el ejemplo de los dos bancos, ¿qué hipótesis del mercado hemos usado?
  + ¿Cuáles de ellas fallan en los mercados reales?
]

#pause

*Solución (orientativa).*
+ Captar dinero de los clientes es una posición *corta* (pedir prestado); hemos supuesto que no hay *costes* y que podemos captar e invertir *cualquier* $X$ (liquidez).
+ Hay comisiones, diferencial _bid-ask_ (lo veremos en la próxima clase), límites al crédito y a las ventas en corto, y la liquidez es limitada.

#focus-slide[
  ¿Dónde se compran y se venden \ estos activos y derivados? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: mercados, derivados y _traders_.]
]

// ===========================================================================
== Mercados, derivados y _traders_
// ===========================================================================

=== Recordatorio

- *Activos*: divisas, acciones, bonos, fondos…
- *Derivados*: contratos sobre un subyacente, con un acto, un precio y una fecha futuros.
- *No arbitraje*: no se puede obtener beneficio seguro sin invertir nada.

#pause

Hoy:
+ ¿Dónde se negocian? *Bolsa* y mercado *extrabursátil*.
+ Tres derivados básicos: contratos *a plazo*, *futuros* y *opciones*.
+ ¿Quién los usa? Tipos de _traders_.
+ *Carteras*.

#nota[Esta clase está adaptada de Hull, _Options, Futures, and Other Derivatives_, cap. 1.]

=== Bolsa de valores (_exchange_)

Institución que facilita la negociación de valores entre inversores:

- Ofrece un espacio *regulado y transparente*: los intermediarios introducen órdenes de compra y venta, propias o de sus clientes.
- Contribuye a la *formación de precios* y canaliza el ahorro hacia la inversión.
- Se negocian acciones, bonos públicos y privados, certificados y muchos *derivados*.
- Supervisión: CNMV (España), CNBV (México), SEC (Estados Unidos).

#nota[Fuente: es.wikipedia.org/wiki/Bolsa_de_valores]

=== Mercado extrabursátil (_over-the-counter_, OTC)

Se negocia *directamente entre dos partes*, fuera de los mercados organizados: acciones, bonos, materias primas, _swaps_, derivados de crédito…

- Tradicionalmente por teléfono y correo, o mediante intermediarios.
- Los bancos actúan como *creadores de mercado* (_market makers_): siempre cotizan
  - un precio de *compra* (_bid_), al que están dispuestos a comprar, y
  - un precio de *venta* (_ask_), al que están dispuestos a vender.

#pause

#observacion[
  Antes de la crisis de 2007 los mercados OTC operaban casi sin regulación. Tras la quiebra de Lehman Brothers (2008) se regularon para aumentar la *transparencia*, mejorar la *eficiencia* y reducir el *riesgo sistémico*.
]

=== Contratos a plazo (_forwards_)

#definicion[Contrato a plazo][
  Acuerdo para comprar o vender un activo en una fecha futura determinada (*vencimiento*) a un precio determinado (*_strike_*).
]

- Se negocian en el mercado *extrabursátil*: entre dos instituciones financieras, o entre una institución y un cliente.
- Posición *larga*: se compromete a *comprar* el subyacente.
- Posición *corta*: se compromete a *vender* el subyacente, en la misma fecha y al mismo precio.

#pause

#destacado[Pago a vencimiento, con strike $K$: #h(0.5em) larga $S_T - K$, #h(0.5em) corta $K - S_T$.]

=== Ejemplo: cotizaciones a plazo

Tipo de cambio USD/GBP (dólares por libra), 6 de mayo de 2013:

#align(center, table(
  columns: 3,
  align: (left, center, center),
  table.header[][Compra (_bid_)][Venta (_ask_)],
  [Contado], [1.5541], [1.5545],
  [Plazo a 1 mes], [1.5538], [1.5543],
  [Plazo a 3 meses], [1.5533], [1.5538],
  [Plazo a 6 meses], [1.5526], [1.5532],
))

- El banco compra libras a 6 meses a 1.5526 \$ y las vende a 1.5532 \$.
- La diferencia _bid-ask_ es su margen: aquí falla la segunda hipótesis del mercado.

#nota[Hull (2015), Tabla 1.1.]

=== Ejemplo: cubrirse con un contrato a plazo

#ejemplo[
  Una empresa estadounidense debe pagar 1 millón de libras dentro de 6 meses. Hoy toma una posición *larga* en un contrato a plazo a 6 meses a $K = 1.5532$.
]

Pagará $1 thin 553 thin 200$ \$ pase lo que pase: ha eliminado el riesgo de tipo de cambio.

#pause

Frente a no haberse cubierto (comprar las libras al contado en $T$):

#align(center, table(
  columns: 3,
  align: (left, right, right),
  table.header[Contado en $T$][Sin cubrir][Ganancia del contrato $10^6 (S_T - K)$],
  [$S_T = 1.60$], [$1 thin 600 thin 000$ \$], [$+46 thin 800$ \$],
  [$S_T = 1.50$], [$1 thin 500 thin 000$ \$], [$-53 thin 200$ \$],
))

=== Contratos de futuros

Como un contrato a plazo, un *futuro* es un acuerdo para comprar o vender un activo en una fecha futura a un precio determinado. La diferencia:

- Se negocian en un *mercado organizado*.
- La bolsa *estandariza* el contrato (cantidad, fechas, calidad del subyacente…).
- Las partes no se conocen: la bolsa *garantiza* que el contrato se cumplirá.

#pause

#observacion[Su valoración es similar a la de los contratos a plazo; no los trataremos en detalle.]

=== Opciones

#definicion[Opción][
  El *derecho, pero no la obligación*, de comprar (o vender) un activo a un precio y en un momento (una fecha, o cuando se cumplan ciertas condiciones).
]

- Opción de compra: _call_. #h(1em) Opción de venta: _put_.
- *Europea*: solo se ejerce en la fecha $T$. #h(0.5em) *Americana*: en cualquier momento hasta $T$.
- Otras variantes: asiáticas, bermudas…

#pause

#destacado[Al poseedor la opción le da *flexibilidad*; por eso tiene un precio hoy.]

=== _Call_ frente a contrato a plazo

#grid(
  columns: (1.45fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  {
    let xs = lq.linspace(60, 140, num: 81)
    grafica(
      width: 10.5cm,
      height: 6.5cm,
      xlabel: $S_T$,
      ylabel: [pago],
      legend: (position: top + left),
      lq.plot(xs, xs.map(s => s - 100), mark: none, stroke: (dash: "dashed", thickness: 1.5pt), label: [plazo $S_T - K$]),
      lq.plot(xs, xs.map(s => calc.max(s - 100, 0)), mark: none, stroke: 1.5pt, label: [_call_ $(S_T - K)_+$]),
    )
  },
  [
    #set par(justify: false)
    Con strike $K = 100$:
    - $S_T = 120$: ambos pagan $20$.
    #pause
    - $S_T = 90$: el contrato a plazo *obliga* a comprar a $100$ algo que vale $90$: pago $-10$.
    - La _call_ no se ejerce: pago $0$.
  ],
)

=== Tipos de _traders_

#table(
  columns: (auto, 1fr),
  align: (left, left),
  table.header[_Trader_][Qué busca],
  [*Coberturistas* (_hedgers_)], [Reducir el riesgo de una exposición que ya tienen. \ La empresa que compra libras a plazo.],
  [*Especuladores*], [Apostar por la evolución futura de un precio. \ Comprar _calls_ si creemos que la acción subirá.],
  [*Arbitrajistas*], [Beneficio sin riesgo, combinando dos o más mercados. \ El inversor de los dos bancos.],
)

#nota[Hull (2015), secciones 1.6–1.10: _hedge funds_ y ejemplos de los peligros de estas actividades.]

=== Carteras de inversión (_portfolios_)

Una *cartera* es una combinación de activos (subyacentes y derivados) en distintas cantidades. Por ejemplo: 5 acciones de IBM, 1 bono del Tesoro y una _call_ europea sobre 5 acciones de Microsoft.

Si $theta_t^((i))$ es la cantidad del activo $i$-ésimo y $S_t^((i))$ su valor en el tiempo $t$:
#destacado[$ V_t := sum_(i = 1)^N theta_t^((i)) S_t^((i)) $]

#pause

#ejemplo[
  10 acciones a $50$ €, un bono que vale $200$ € y una _call_ *vendida* ($theta = -1$) que vale $3$ €:
  $ V_0 = 10 dot 50 + 1 dot 200 + (-1) dot 3 = 697 "€". $
]

#nota[Las cantidades suelen cambiar con el tiempo; según el momento, $t$ será discreto o continuo.]

#focus-slide[
  El precio futuro $S_T$ de un activo es incierto. \
  ¿Cómo lo modelizamos? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: modelos aleatorios para los precios.]
]

// ===========================================================================
== Modelos aleatorios para los precios
// ===========================================================================

=== Modelizar el precio de un activo

Denotamos por $S_t$ el valor de un activo en el tiempo $t$.

#destacado[Modelizar la evolución de los activos con riesgo, $S_t$, \ es el problema más difícil de la Matemática Financiera.]

- En $S_t$ influyen muchos factores que no sabemos modelizar.
- Pensamos que $S_t$ tiene una *componente aleatoria*.
- Herramienta: los *procesos estocásticos*, familias de variables aleatorias $(S_t)_t$.

=== El modelo más sencillo: binomial

El valor solo puede *subir* por un factor $u$ o *bajar* por un factor $d$:

#grid(
  columns: (1fr, 1.3fr),
  align: horizon,
  arbol(($S_0$, ($p$, $u S_0$), ($1 - p$, $d S_0$))),
  $
    PP(S_T = u S_0) = p, \
    PP(S_T = d S_0) = 1 - p.
  $,
)

#pause

#ejemplo[$S_0 = 100$, $u = 1.2$, $d = 0.9$, $p = 1\/2$: #h(0.3em) $EE[S_T] = 1/2 dot 120 + 1/2 dot 90 = 105$.]

#observacion[Lo estudiaremos a fondo en la semana 5. Hoy nos sirve como punto de partida.]

=== Muchos pasos: hacia la log-normal

Repitiendo $n$ pasos independientes, con $xi_k in {log u, log d}$ el log-retorno del paso $k$:
$
  log (S_n / S_0) = xi_1 + xi_2 + dots.c + xi_n.
$

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let n = 20
    let h = calc.ln(1.05)
    let xs = range(n + 1).map(k => (2 * k - n) * h)
    let ps = range(n + 1).map(k => calc.binom(n, k) / calc.pow(2, n) / (2 * h))
    let s = calc.sqrt(n) * h
    let zs = lq.linspace(-1, 1, num: 101)
    grafica(
      width: 9cm,
      height: 5cm,
      xlabel: $log (S_n \/ S_0)$,
      lq.bar(xs, ps, width: 70%, fill: azul.lighten(55%), label: [binomial]),
      lq.plot(zs, zs.map(z => calc.exp(-z * z / (2 * s * s)) / (s * calc.sqrt(2 * calc.pi))), mark: none, stroke: 1.5pt + acento, label: [normal]),
    )
  },
  [
    #set par(justify: false)
    $n = 20$, $u = 1.05$, $d = 1\/u$, $p = 1\/2$.

    Por el *teorema central del límite*, $log(S_n \/ S_0)$ es aproximadamente *normal*.

    Luego $S_n \/ S_0$ es aproximadamente #box[*log-normal*].
  ],
)

=== Log-retornos

#hipotesis[Modelo log-normal][
  Los *log-retornos* en un intervalo de tiempo $Delta t$ son normales:
  $
    log S_(t + Delta t) - log S_t = log (S_(t + Delta t) / S_t) ~ Normal(mu, sigma^2),
  $
  con $mu$ y $sigma$ que dependen de $Delta t$.
]

Equivalentemente, $S_(t + Delta t) \/ S_t$ tiene distribución *log-normal*.

- Es el modelo más sencillo que es razonablemente realista.
- Será la base del modelo de Black–Scholes (semana 14).

#nota[Bachelier (1900) propuso incrementos normales para $S_t$; el modelo log-normal (Samuelson, 1965) evita precios negativos.]

=== ¿Lo confirman los datos?

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1em,
  align: horizon,
  image("../apuntes/figures/lognormality.pdf", height: 78%),
  [
    #set par(justify: false)
    S&P 500, $Delta t = 1$ semana, desde 1969.

    - Precio y log-precio.
    - Log-incrementos semanales.
    - Histograma y la normal ajustada ($hat(mu)$, $hat(sigma)$ muestrales).

    Buen ajuste en el centro, pero hay *colas pesadas*: caídas extremas más frecuentes de lo previsto.

    #notebook("log-normality.jl")[Otros activos]
  ],
)

=== La distribución log-normal

#grid(
  columns: (1.4fr, 1fr),
  gutter: 1em,
  definicion[
    $X$ es *log-normal* si $Y = log X ~ Normal(mu, sigma^2)$, es decir, $X = e^Y$.
  ],
  proposicion[
    $ EE[X] = e^(mu + sigma^2 \/ 2). $
  ],
)

#pause

#demostracion[
  Escribimos $Y = mu + sigma Z$ con $Z ~ Normal(0, 1)$ y completamos el cuadrado:
  $
    EE[e^(sigma Z)] = integral_RR e^(sigma z) e^(-z^2 \/ 2) / sqrt(2 pi) dif z
    = e^(sigma^2 \/ 2) integral_RR e^(-(z - sigma)^2 \/ 2) / sqrt(2 pi) dif z = e^(sigma^2 \/ 2).
  $
  Luego $EE[X] = e^mu EE[e^(sigma Z)] = e^(mu + sigma^2 \/ 2)$.
]

Observación: $EE[X] > e^mu = e^(EE[Y])$. La media del precio *no* es la exponencial de la media del log-retorno.

=== Ejercicio: ¿cómo escala la volatilidad?

#ejercicio[
  Sea $sigma(Delta t)$ la desviación típica de los log-retornos a plazo $Delta t$. Estudiar con el notebook si $sigma(Delta t) approx C (Delta t)^alpha$ e interpretar $alpha$.
]

#notebook("log-normality.jl")[Elegir $Delta t$ entre 1 día, 1 semana, 1 mes y 3 meses]

#pause

*Idea.* Si los log-retornos semanales son independientes y $Normal(mu, sigma^2)$, el de $n$ semanas es una suma de $n$ de ellos:
$
  log (S_(t + n Delta t) / S_t) ~ Normal(n mu, n sigma^2) quad => quad sigma(n Delta t) = sqrt(n) thin sigma(Delta t), quad alpha = 1 / 2.
$
Por ejemplo, $sigma_"semanal" = 2%$ da $sigma_"anual" approx 2% dot sqrt(52) approx 14.4%$.

=== Valor en riesgo (_Value-at-Risk_, VaR)

#quote[Estoy un $X%$ seguro de que no habrá una pérdida de más de $v$ \$ en los próximos $N$ días.]

#grid(
  columns: (1.3fr, 1fr),
  gutter: 1em,
  align: horizon,
  [
    #definicion[VaR a $N$ días al $X%$][
      La cantidad $v > 0$ tal que
      $
        PP("pérdida en" N "días" >= v) = 1 - X / 100.
      $
    ]
    Es un *cuantil* de la distribución de las ganancias de la cartera.
  ],
  {
    let zs = lq.linspace(-3.5, 3.5, num: 141)
    let f(z) = calc.exp(-z * z / 2) / calc.sqrt(2 * calc.pi)
    let cola = lq.linspace(-3.5, -1.645, num: 40)
    grafica(
      width: 8cm,
      height: 5cm,
      xlabel: [ganancia en $N$ días],
      xaxis: (ticks: ((-1.645, $-v$), (0, $0$))),
      yaxis: (ticks: none),
      legend: none,
      lq.fill-between(cola, cola.map(f), fill: rojo.lighten(30%)),
      lq.plot(zs, zs.map(f), mark: none, stroke: 1.5pt + azul),
      lq.place(-2.9, 0.15, text(size: 1.1em, fill: rojo)[$1 - X\/100$], align: bottom),
    )
  },
)

#nota[El área sombreada es $1 - X\/100$ (en la figura, $X = 95$). El modelo más usado en la práctica es el histórico (Hull, cap. 22).]

=== VaR con ganancias normales

Se suele suponer que la ganancia en $N$ días es $Normal(N mu, N sigma^2)$, con días independientes, y que $mu = 0$ (la media es pequeña frente a la volatilidad).

#pause

Si $Phi$ es la función de distribución de la $Normal(0, 1)$:
$
  1 - X / 100 = PP(Normal(0, N sigma^2) <= -v) = Phi(- v / (sqrt(N) sigma)).
$

#destacado[$ "VaR" N"-días al" X% = sqrt(N) dot sigma_(1 "día") dot Phi^(-1)(X / 100) $]

En particular, $"VaR" N"-días" = sqrt(N) dot "VaR" 1"-día"$. #h(1em) Al $99%$: $Phi^(-1)(0.99) approx 2.326$.

=== Ejemplo: una cartera de Microsoft

#ejemplo[
  Cartera de $10$ M\$ en acciones de Microsoft. VaR al $99%$ a $N = 10$ días.
]

- Volatilidad diaria $2%$ (anual $approx 2% dot sqrt(252) approx 32%$). Retorno del $20%$ anual: $0.2 \/ 252 approx 0.08%$ diario $<< 2%$. Tomamos $mu = 0$.
- Desviación típica diaria de la cartera: $sigma = 0.02 dot 10^7 = 200 thin 000$ \$.

#pause

$
  "VaR 1-día" = 2.326 dot 200 thin 000 approx 465 thin 300 " $", quad
  "VaR 10-días" = sqrt(10) dot 465 thin 300 approx 1 thin 471 thin 300 " $".
$

#nota[Con $Phi^(-1)(0.99) = 2.3263$.]

=== VaR con varios activos

Si $(X, Y)$ es normal bidimensional con correlación $rho$:
$
  sigma_(X + Y) = sqrt(sigma_X^2 + sigma_Y^2 + 2 rho sigma_X sigma_Y).
$
En general, $var(sum_i a_i X_i) = a^trans cov(X, X) thin a$, con $cov(X, X)$ la matriz de covarianzas.

#ejercicio[
  Añadimos $5$ M\$ en AT&T (volatilidad diaria $1%$), con $rho = 0.3$. Calcular el VaR a 1 y 10 días al $99%$.
]

#pause

$sigma = sqrt(200 thin 000^2 + 50 thin 000^2 + 2 dot 0.3 dot 200 thin 000 dot 50 thin 000) approx 220 thin 227$ \$. VaR 1-día $approx 512 thin 300$ \$, VaR 10-días $approx 1 thin 620 thin 100$ \$. #h(0.3em)
*Diversificación*: $512 thin 300 < 465 thin 300 + 116 thin 300$.

=== Simular variables aleatorias

- *Moneda*: el ordenador genera bits pseudo-aleatorios, muestras independientes de una $"B"(1, 1\/2)$.
- *Uniforme*: colocando bits como cifras binarias, $0.b_1 b_2 b_3 dots$, obtenemos una $"U"(0, 1)$.

#proposicion[Método de la inversa][
  Sea $F : RR -> [0, 1]$ estrictamente creciente y $X ~ "U"(0, 1)$. Entonces $Y = F^(-1)(X)$ tiene función de distribución $F$.
]

#pause

#demostracion[
  $PP(Y in [a, b]) = PP(F^(-1)(X) in [a, b]) = PP(X in [F(a), F(b)]) = F(b) - F(a).$
]

=== Simulación en Julia

La mayoría de los lenguajes ya traen estas funciones:

#grid(
  columns: (1fr, 1.25fr),
  gutter: 1.5em,
  align: top,
  [
    Sin librerías:
    ```julia
    rand()  # uniforme (0,1)
    randn() # normal (0,1)
    ```
  ],
  [
    Con `Distributions.jl`:
    ```julia
    using Distributions

    X = Binomial(5, 0.5)
    rand(X) # muestra binomial

    X = Normal(0.0, 1.0)
    rand(X) # muestra normal
    ```
  ],
)

#pause

#ejercicio[Simular $1000$ precios $S_T = S_0 e^(mu + sigma Z)$ con $S_0 = 100$, $mu = 0$, $sigma = 0.2$ y comparar su media con $100 e^(0.02) approx 102.02$.]

=== Resumen

- *Activos* (divisas, acciones, bonos, fondos) y *derivados* (contratos a plazo, futuros, opciones).
- Se negocian en *bolsa* o en el mercado *extrabursátil*.
- *Hipótesis de no arbitraje*: no hay beneficio seguro sin inversión.
- *Carteras*: $V_t = sum_i theta_t^((i)) S_t^((i))$.
- Modelo para $S_t$: binomial y, en el límite, *log-retornos normales*.
- *VaR*: un cuantil de las pérdidas; con normales, $sqrt(N) dot sigma dot Phi^(-1)(X\/100)$.

#focus-slide[
  ¿Es lo mismo un $10%$ anual \ que un $5%$ cada seis meses? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: tipos de interés.]
]

// LTeX: language=es
#import "tema.typ": *

= Tipos de interés

#notebook("mortgage.jl")[Amortización de una hipoteca]

// Hipoteca de ejemplo de la clase 3: 200 000 € al 3 % (TIN) a 25 años.
#let _p0 = 200000
#let _r = 0.03 / 12
#let _N = 300
#let _c = _p0 * _r / (1 - calc.pow(1 + _r, -_N))
// Principal pendiente tras n meses: p_n = c/r + (1 + r)^n (p_0 - c/r).
#let _pend(n) = _c / _r + calc.pow(1 + _r, n) * (_p0 - _c / _r)

// ===========================================================================
== Interés compuesto
// ===========================================================================

=== ¿Qué es un tipo de interés?

Un *tipo de interés* es la cantidad que el *prestatario* promete pagar al *prestamista*.

- Tipos hipotecarios, de depósito, de los bonos…
- Dependen del *riesgo de crédito*: el riesgo de que el préstamo no se devuelva.

#pause

Esta semana:
+ Cómo se *miden*: interés compuesto e interés continuo.
+ Quién los *fija*: bonos estatales, euríbor.
+ Cómo se *usan*: préstamos, hipotecas y la TAE.

=== Intuición

Una inversión el 1/1/2025 que devuelve el dinero el 1/1/2026, al tipo $r$:
$
  "recibido el 1/1/2026" = (1 + r) times "invertido el 1/1/2025",
$
$
  "retorno" := "recibido" - "invertido" = r times "invertido".
$

#pause

Si *reinvertimos* todo (principal e intereses) por el mismo plazo y al mismo tipo:
$
  "recibido el 1/1/2027" = (1 + r)^2 times "invertido el 1/1/2025".
$

#destacado[Tras $n$ años: $quad C_n = (1 + r)^n C_0$.]

=== Ejercicio: el poder de la reinversión

#ejercicio[
  Supongamos que invertir en el S&P 500 da un $7%$ anual en promedio. Si invertimos $500$ € hoy y cada año reinvertimos el principal y los intereses, ¿cuánto tendremos en $5$, $10$ y $15$ años?
]

#pause

#grid(
  columns: (1fr, 1.6fr),
  gutter: 1em,
  align: horizon,
  table(
    columns: 2,
    align: (left, right),
    table.header[Años $n$][$500 dot 1.07^n$],
    [5], [701.28 €],
    [10], [983.58 €],
    [15], [1379.52 €],
  ),
  {
    let ns = range(16)
    grafica(
      width: 9.5cm,
      height: 5cm,
      xlabel: [años],
      ylabel: [€],
      yaxis: (exponent: 0),
      lq.plot(ns, ns.map(n => 500 * calc.pow(1.07, n)), mark-size: 5pt, label: [reinvirtiendo]),
      lq.plot(ns, ns.map(n => 500 * (1 + 0.07 * n)), mark-size: 5pt, label: [sin reinvertir]),
    )
  },
)

=== El tiempo en finanzas

En finanzas, la unidad de tiempo es el *año*. Pero…
- ¿Cuántos días tiene un año? ¿Qué pasa con los bisiestos?
- ¿Cuánto son 6 meses?

#pause

Se usan *convenciones de cómputo de días* (_day count conventions_). Por ejemplo, la *30/360* (bonos municipales y corporativos en EE. UU.): años entre $D_1\/M_1\/Y_1$ y $D_2\/M_2\/Y_2$,

#destacado[
  $
    "DayCountFactor" = (360 times (Y_2 - Y_1) + 30 times (M_2 - M_1) + (D_2 - D_1)) / 360.
  $
]

#nota[Ver en.wikipedia.org/wiki/Day_count_convention]

=== Ejercicio: la convención 30/360

#ejercicio[¿Cuántos años hay entre el 30/11/06 y el 01/03/08?]

#pause

$
  (360 dot (08 - 06) + 30 dot (3 - 11) + (1 - 30)) / 360 = (720 - 240 - 29) / 360 = 451 / 360 approx 1.253 "años".
$

#pause

Con otras convenciones (hay $457$ días reales entre ambas fechas):

#align(center, table(
  columns: 3,
  align: center,
  table.header[30/360][Actual/365][Actual/360],
  [$451 \/ 360 approx 1.253$], [$457 \/ 365 approx 1.252$], [$457 \/ 360 approx 1.269$],
))

#destacado[Antes de calcular, hay que saber *qué convención* usa el contrato.]

=== Curiosidad: el tiempo en el ordenador

- *UNIX time*: número de segundos transcurridos desde el *1 de enero de 1970, 00:00:00 UT* (el _epoch_), sin contar los segundos intercalares (_leap seconds_).
- Así el tiempo se almacena como un número *entero*.

#pause

Con enteros con signo de 32 bits, el máximo es
$
  2^31 - 1 = 2 thin 147 thin 483 thin 647 "segundos",
$
que se alcanza el *19 de enero de 2038 a las 03:14:07 UTC*.

#destacado[El problema del año 2038 (Y2038, o _epochalypse_).]

=== Fórmulas de conversión

Una inversión a plazo $T = 1 \/ N$ años ($N in NN$) promete un retorno $r$. Reinvirtiendo $N$ veces en un año:

#destacado[$ 1 + r_"anual" = (1 + r)^N $]

- Se habla de *tipo de interés nominal* (TIN) cuando $r = "TIN" \/ N$.
- Es la idea detrás de la *TAE* (clase 3).

#pause

#ejemplo[
  Un $1%$ mensual ($N = 12$): el TIN es $12%$, pero $r_"anual" = 1.01^12 - 1 approx 12.68%$.
]

=== Ejercicio: la libreta

#ejercicio[
  El 1/1/2007 se ingresan $1000$ € en una libreta. El 1/1/2008 el banco informa de que se han recibido $40$ € de intereses a lo largo del año.
  + ¿Cuál es el tipo de interés anual asociado?
  + ¿Qué intereses se recibirán a lo largo de 2008?
  + ¿Cuánto se habría recibido cerrando la cuenta el 1 de julio de 2007?
]

#pause

+ $r = 40 \/ 1000 = 4%$.
+ Reinvirtiendo los intereses: $1040 dot 0.04 = 41.60$ €.
+ Con interés compuesto, $1000 dot (1.04^(1\/2) - 1) approx 19.80$ € (con interés simple, $20$ €).

=== Midiendo tipos de interés

«Un $10%$ anual» parece claro… pero depende de la *frecuencia de composición*.

- *Anual* (_annual compounding_): $100 "€" times 1.1 = 110 "€"$.
- *Semestral* (_semi-annual compounding_): un $5%$ cada 6 meses,
  $
    100 "€" times 1.05 = 105 "€" quad "y luego" quad 100 "€" times 1.05 times 1.05 = 110.25 "€".
  $

#pause

Con $n$ periodos de composición al año:

#destacado[$ 100 "€" times (1 + 0.1 / n)^n $]

=== Interés compuesto: la tabla

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  table(
    columns: 2,
    align: (left, right),
    table.header[Composición][$100$ € tras un año],
    [Anual ($n = 1$)], [110.00 €],
    [Semestral ($n = 2$)], [110.25 €],
    [Trimestral ($n = 4$)], [110.38 €],
    [Mensual ($n = 12$)], [110.47 €],
    [Semanal ($n = 52$)], [110.51 €],
    [Diario ($n = 365$)], [110.52 €],
  ),
  [
    #set par(justify: false)
    - Más frecuencia, más dinero: los intereses generan intereses antes.
    - Pero el aumento se *frena*: de semanal a diario, un céntimo.
    #pause
    - ¿Hay un *límite* cuando $n -> oo$?
  ],
)

=== Ejercicio: ordenar tipos de interés

#ejercicio[
  Ordenar de menor a mayor: #h(0.3em) (a) $6%$ anual; #h(0.3em) (b) $0.5%$ mensual; #h(0.3em) (c) $30%$ a 5 años; #h(0.3em) (d) $10%$ el primer año y $4%$ los dos siguientes.
]

#pause

Comparamos el tipo anual equivalente, $1 + r_"anual"$:

#align(center, table(
  columns: 4,
  align: (left, center, center, right),
  table.header[][Crecimiento][Plazo][$r_"anual"$],
  [(a)], [$1.06$], [1 año], [$6.00%$],
  [(b)], [$1.005^12 approx 1.0617$], [1 año], [$6.17%$],
  [(c)], [$1.30$], [5 años], [$1.3^(1\/5) - 1 approx 5.39%$],
  [(d)], [$1.1 dot 1.04^2 approx 1.1898$], [3 años], [$1.1898^(1\/3) - 1 approx 5.96%$],
))

#destacado[(c) $<$ (d) $<$ (a) $<$ (b)]

=== Resumen

- Tipo $r$ por periodo, reinvirtiendo: $C_n = (1 + r)^n C_0$.
- El tiempo se mide en *años*, con una convención (30/360, Actual/365…).
- Conversión: $1 + r_"anual" = (1 + r)^N$ si $r$ es el tipo a plazo $1\/N$; TIN $= N r$.
- Un mismo «$10%$» da resultados distintos según la *frecuencia de composición*.

#focus-slide[
  ¿Qué ocurre si componemos \ infinitas veces al año? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: interés continuo y el número $e$.]
]

// ===========================================================================
== Interés continuo y tipos de referencia
// ===========================================================================

=== Recordatorio: componer más a menudo

#grid(
  columns: (1.5fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  {
    let ns = range(1, 31)
    let lim = 100 * calc.exp(0.1)
    grafica(
      width: 10cm,
      height: 6cm,
      xlabel: $n$,
      ylabel: [€],
      legend: (position: bottom + right),
      lq.plot(ns, ns.map(n => 100 * calc.pow(1 + 0.1 / n, n)), mark-size: 5pt, stroke: none, label: $100 (1 + 0.1 \/ n)^n$),
      lq.plot((1, 30), (lim, lim), mark: none, stroke: (dash: "dashed", thickness: 1.2pt), label: $100 e^(0.1)$),
    )
  },
  [
    #set par(justify: false)
    Valor al cabo de un año de $100$ € al $10%$, componiendo $n$ veces.

    - Crece con $n$…
    - …pero está *acotado*.
    - Límite: $100 e^(0.1) approx 110.517$ €.
  ],
)

=== El número $e$

Jacob Bernoulli descubrió el número $e$ (de Euler o de Napier) calculando límites en la fórmula del interés compuesto:

#destacado[$ e := lim_(x -> oo) (1 + 1 / x)^x approx 2.71828 $]

#pause

Con tipo $r$ durante un tiempo $t$, componiendo $n$ veces y haciendo $x = n \/ (r t)$:
$
  lim_(n -> oo) (1 + (r t) / n)^n
  = lim_(n -> oo) [(1 + (r t) / n)^(n / (r t))]^(r t)
  = [lim_(x -> oo) (1 + 1 / x)^x]^(r t)
  = e^(r t).
$

=== Interés continuo

#definicion[Composición continua][
  Un capital $C_0$ invertido al tipo continuo $r$ durante $t$ años vale
  $
    C_t = C_0 e^(r t).
  $
]

- Tipo anual equivalente: #h(0.3em) $1 + r_"anual" = e^r$.
- Vale para *cualquier* $t >= 0$ real, y $e^(r (t + s)) = e^(r t) e^(r s)$.
- Es el que usaremos para valorar derivados: el bono $B_t = e^(r t)$.

#pause

#ejemplo[
  $100$ € al $10%$ continuo: $100 e^(0.1) approx 110.52$ € al cabo de un año ($r_"anual" approx 10.52%$).
]

=== Conversión entre composiciones

Igualamos en qué se convierte $1$ € al cabo de un año, con $r_c$ el tipo continuo y $r_n$ el tipo anual con composición $n$ veces al año:
$
  e^(r_c) = (1 + r_n / n)^n.
$

#pause

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  destacado[$ r_c = n log(1 + r_n / n) $],
  destacado[$ r_n = n (e^(r_c \/ n) - 1) $],
)

#ejemplo[
  $r_c = 10%$ y composición mensual: $r_12 = 12 (e^(0.1 \/ 12) - 1) approx 10.04%$.
]

=== Ejercicio: tipos continuos

#ejercicio[
  + Dado un tipo del $10%$ compuesto semestralmente, ¿cuál es el tipo continuo equivalente?
  + Un prestamista pretende conseguir el $8%$ continuo y cobra trimestralmente. ¿Cuál es el tipo anual con composición trimestral equivalente?
]

#pause

+ $r_c = 2 log(1 + 0.10 \/ 2) = 2 log 1.05 approx 9.758%$.
+ $r_4 = 4 (e^(0.08 \/ 4) - 1) approx 8.081%$: cobra un $2.02%$ cada trimestre.

=== ¿Quién fija los tipos de interés?

Hay productos con tipos de interés *conocidos* que sirven de referencia:

- *Bonos estatales*: así piden prestado los Estados, a medio y largo plazo.
- *Préstamos interbancarios*: los bancos se prestan entre sí a corto plazo.

#pause

#destacado[
  Si no queremos que haya arbitraje, estos productos fijan \
  «la evolución del valor del dinero» en el tiempo.
]

#observacion[Es una simplificación: lo desarrollaremos con el bono cupón cero en la semana 3.]

=== Bonos estatales: el mercado primario

Un bono estatal se compone de:
- una *fecha de vencimiento*;
- un *valor nominal*: el dinero que se entrega para comprarlo y se recupera al vencimiento;
- *cupones*: cantidades que el Estado paga al poseedor del bono en fechas fijadas.

#pause

Cuando un Estado hace una oferta de bonos (*mercado primario*), elige el valor nominal y las cantidades y fechas de los cupones.

=== El mercado secundario y el rendimiento

El poseedor puede vender el bono antes del vencimiento (*mercado secundario*), normalmente por un precio *distinto* del nominal.

El comprador recibirá los mismos cupones y el mismo nominal: podemos calcular el «tipo de interés de su inversión», el *rendimiento* (_bond yield_). Primera aproximación:

#destacado[$ "rendimiento actual" = "cupón anual" / "valor actual del bono" $]

#pause

#ejemplo[
  Nominal $100$ €, cupón anual de $4$ €. Si cotiza a $95$ €: $4 \/ 95 approx 4.21%$. Si cotiza a $105$ €: $4 \/ 105 approx 3.81%$. #h(0.5em) *Precio más alto, menor rendimiento.*
]

=== Nuevas emisiones

- Al emitir nuevos bonos, el Estado fija los cupones para que su rendimiento sea *similar* al de los ya existentes.
- Si no, los nuevos (o los antiguos) serían mucho menos interesantes: el emisor es el mismo.

#pause

#observacion[
  De nuevo es una simplificación: no siempre hay compradores interesados. Ejemplo: Rusia suspendió subastas de bonos durante la guerra de Ucrania.
]

#nota[Rendimiento del bono español a 10 años: es.investing.com/rates-bonds/spain-10-year-bond-yield]

=== Préstamos interbancarios

Tipos a *corto plazo* con los que los bancos se prestan dinero entre sí:

- *LIBOR* (_London Interbank Offered Rate_): préstamos a corto plazo entre bancos, sin garantías. Se calculaba cada día laborable en 10 monedas y 15 plazos (de 1 día a 1 año).
- *Euríbor* (_Euro Interbank Offered Rate_): índice publicado a diario; tipo medio al que un gran número de bancos europeos dicen prestarse entre sí a corto plazo, para prestárselo a terceros (particulares y empresas).

#nota[El LIBOR dejó de publicarse entre 2021 y 2024; se ha sustituido por tipos como SOFR (EE. UU.) o SONIA (Reino Unido).]

=== Euríbor a 12 meses y bono español a 10 años

#align(center, image("../apuntes/figures/euribor-vs-bono.pdf", width: 88%))

- El bono a 10 años suele rendir *más* que el euríbor a 12 meses: plazo más largo, más riesgo.
- 2012: crisis de deuda soberana. 2016–2022: euríbor *negativo*.

=== Resumen

- Componiendo infinitas veces: $C_t = C_0 e^(r t)$, interés *continuo*.
- Conversión: $e^(r_c) = (1 + r_n \/ n)^n$; en particular $1 + r_"anual" = e^r$.
- Los tipos de referencia los marcan los *bonos estatales* (rendimiento en el mercado secundario) y los *préstamos interbancarios* (euríbor).

#focus-slide[
  Si pedimos $200 thin 000$ € a 25 años, \
  ¿cuánto pagamos cada mes? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: préstamos, hipotecas y TAE.]
]

// ===========================================================================
== Préstamos, hipotecas y TAE
// ===========================================================================

=== Hipoteca a tipo fijo

- El tipo de interés se expresa como *TIN anual*. Además hay comisiones: de apertura (p. ej. el $1.5%$ del principal), de cancelación anticipada…
- Pagos *mensuales*; por convención, el tipo mensual es $r = "TIN" \/ 12$.

#definicion[Amortización francesa][
  La *cuota* mensual $c$ es fija. En el mes $n$, con principal pendiente $p_n$:
  - se pagan *intereses* $i_n = r p_n$;
  - se *amortiza* (devuelve principal) $a_n = c - i_n$.
]

=== La ecuación del principal

El principal pendiente se actualiza cada mes:
$
  p_(n + 1) = p_n - a_n = p_n - (c - i_n) = (1 + r) p_n - c.
$

Es una ecuación de recurrencia de primer orden, *lineal* y *no homogénea*.

#pause

#destacado[
  Problema: dado lo prestado, $p_0$, el tipo $r$ y el plazo de $N$ meses, \
  hallar la cuota $c$ tal que $p_N = 0$.
]

=== La cuota

#proposicion[Cuota de la amortización francesa][
  $
    c = (p_0 r) / (1 - (1 + r)^(-N)).
  $
]

#pause

#demostracion[
  Tomamos el punto fijo $p^* = (1 + r) p^* - c$, es decir, $p^* = c \/ r$. \
  Para $x_n = p_n - p^*$:
  $
    x_(n + 1) = (1 + r) x_n quad => quad x_n = (1 + r)^n x_0 quad "(por inducción)".
  $
  Luego $p_n = c \/ r + (1 + r)^n (p_0 - c \/ r)$, e imponiendo $p_N = 0$ se despeja $c$.
]

=== Ejemplo: una hipoteca

#ejemplo[
  Préstamo de $p_0 = 200 thin 000$ € al $3%$ (TIN) a $25$ años.
]

$
  r = 0.03 / 12 = 0.0025, quad N = 300, quad
  c = (200 thin 000 dot 0.0025) / (1 - 1.0025^(-300)) approx 948.42 "€".
$

#pause

- Total pagado: $300 dot 948.42 approx 284 thin 527$ €.
- Intereses: $approx 84 thin 527$ €, un $42%$ de lo prestado.

#pause

#observacion[Con un TIN del $4%$ la cuota sería $1055.67$ € y los intereses, $116 thin 702$ €: *un punto* de TIN cuesta más de $32 thin 000$ €.]

=== Cuadro de amortización

#align(center, {
  set text(size: 0.95em)
  table(
    columns: 5,
    align: (center, right, right, right, right),
    inset: (x: 0.8em, y: 0.25em),
    table.header[Mes $n$][Cuota $c$][Interés $i_n$][Amortización $a_n$][Pendiente $p_n$],
    [0], [], [], [], [200 000.00],
    [1], [948.42], [500.00], [448.42], [199 551.58],
    [2], [948.42], [498.88], [449.54], [199 102.04],
    [3], [948.42], [497.76], [450.66], [198 651.38],
    [$dots.v$], [], [], [], [],
    [24], [948.42], [473.49], [474.93], [188 922.77],
    [$dots.v$], [], [], [], [],
    [120], [948.42], [344.85], [603.57], [137 337.21],
    [240], [948.42], [133.99], [814.43], [52 782.84],
  )
})

Al principio se pagan sobre todo *intereses*; desde el mes 24, se amortiza más de lo que se paga de interés.

#nota[Importes en euros, redondeando al céntimo cada mes; la última cuota ajusta el redondeo.]

=== La hipoteca, mes a mes

#grid(
  columns: (1fr, 1fr),
  gutter: 0.6em,
  align: horizon,
  {
    let ms = range(0, _N + 1, step: 5)
    grafica(
      width: 9cm,
      height: 5.4cm,
      xlabel: [mes $n$],
      ylabel: [pendiente $p_n$ (miles de €)],
      legend: none,
      lq.plot(ms, ms.map(n => calc.max(_pend(n), 0) / 1000), mark: none, stroke: 1.5pt),
    )
  },
  {
    let ms = range(1, _N + 1, step: 3)
    grafica(
      width: 9cm,
      height: 5.4cm,
      xlabel: [mes $n$],
      ylabel: [€],
      ylim: (0, 1000),
      yaxis: (exponent: 0),
      legend: (position: bottom + left),
      lq.plot((1, _N), (_c, _c), mark: none, stroke: 1.5pt + gris, label: [cuota]),
      lq.plot(ms, ms.map(n => _r * _pend(n - 1)), mark: none, stroke: 1.5pt + acento, label: [interés]),
      lq.plot(ms, ms.map(n => _c - _r * _pend(n - 1)), mark: none, stroke: 1.5pt + verde, label: [amortización]),
    )
  },
)

#align(center, notebook("mortgage.jl")[Cambiar principal, TIN y plazo])

=== Hipotecas variables

Tipo variable, o mixto (unos primeros años fijo y luego variable):

#destacado[$ "TIN" = "euríbor" + "diferencial" $]

- El diferencial se pacta con el banco; el euríbor se anuncia periódicamente.
- Es habitual revisar el tipo cada 6 meses, con el «euríbor a 12 meses».
- En cada revisión cambia $r$ y se recalcula la cuota con el principal pendiente y el plazo restante.

#pause

#ejemplo[
  Si en la hipoteca anterior el tipo pasa al $4%$ tras 12 meses, quedan $p_12 approx 194 thin 544$ € a $288$ meses: la cuota pasa de $948.42$ € a $c' approx 1051.88$ €.
]

=== La tasa anual equivalente (TAE)

Referencia orientativa del *coste o rendimiento efectivo anual* de un producto financiero, independientemente de su plazo:

- Es el tipo anual según el *interés compuesto*: los intereses se remuneran al mismo tipo.
- Incluye *todos* los pagos: intereses, comisiones y otros costes obligatorios (p. ej. seguros).
- Permite comparar productos distintos de forma *homogénea*.

#nota[En España, la fórmula está en el anejo 7 de la Circular 5/2012 del Banco de España, y procede de las directivas europeas 98/7/CE y 2008/48/CE.]

=== La fórmula de la TAE

Con la TAE en tanto por uno:

#destacado[
  $
    sum_(i = 1)^M C_i (1 + "TAE")^(-t_i) = sum_(j = 1)^N D_j (1 + "TAE")^(-s_j)
  $
]

- $C_i$: *disposiciones* del prestamista (lo que nos prestan), en el instante $t_i$.
- $D_j$: *reembolsos* del prestatario (lo que pagamos, gastos incluidos), en $s_j$.
- $t_i$, $s_j$: años desde la primera disposición (un mes $= 1\/12$ de año).

Valor actual de lo prestado $=$ valor actual de lo devuelto, descontando *a la TAE*.

#observacion[Salvo casos triviales, la TAE solo se puede despejar *numéricamente*.]

=== TAE sin gastos

#ejercicio[TAE sin gastos][
  Comprobar que, si no hay gastos, la TAE en tanto por uno a partir del TIN $r$, también en tanto por uno, es
  $
    "TAE" = (1 + r / f)^f - 1,
  $
  donde $f$ es la frecuencia de pagos: 1 (anual), 2 (semestral), 3 (cuatrimestral), 4 (trimestral), 6 (bimestral), 12 (mensual).
]

#ejemplo[La hipoteca al $3%$ con pagos mensuales: $"TAE" = 1.0025^12 - 1 approx 3.04%$.]

#nota[Con gastos, este valor es el _tipo efectivo en la definición restringida_ (TEDR) del Banco de España.]

=== TAE sin gastos: demostración

#demostracion[
  Préstamo $C$ en $t = 0$; reembolsos $D_j$ en $s_j = j \/ f$; tipo por periodo #box($i = r \/ f$), de modo que $p_(j + 1) = (1 + i) p_j - D_(j + 1)$. Dividiendo por $(1 + i)^(j + 1)$ y sumando (suma telescópica):
  $
    0 = p_N (1 + i)^(-N) = C - sum_(j = 1)^N D_j (1 + i)^(-j).
  $
  #pause
  Si $1 + "TAE" = (1 + i)^f$, entonces $(1 + "TAE")^(-s_j) = (1 + i)^(-j)$, y por tanto
  $
    C = sum_(j = 1)^N D_j (1 + "TAE")^(-s_j).
  $
  El lado derecho es estrictamente decreciente en la TAE: la solución es *única*.
]

=== Ejercicio: financiar un teléfono (I)

#ejercicio[
  Un teléfono de $500$ € se financia en cuatro meses «sin intereses» (TIN del $0%$), pero con $20$ € de gastos de gestión, que pagamos al principio. Comprobar que la cuota mensual es de $125$ € y que la TAE es del $21.74%$.
]

#pause

Recibimos $500$ € y pagamos $20$ € en $t = 0$: en neto, nos prestan $480$ €.
$
  480 = sum_(k = 1)^4 125 (1 + "TAE")^(-k \/ 12) quad => quad "TAE" approx 21.74%.
$
Tipo mensual $i approx 1.653%$ y $(1 + i)^12 - 1 approx 21.74%$. En total pagamos $520$ €.

=== Ejercicio: financiar un teléfono (II)

#ejercicio[
  Otra entidad ofrece la misma financiación sin gastos ni comisiones, pero con un TIN del $5%$. Comprobar que la cuota es de $126.30$ €, que pagamos $505.2$ € en total y que la TAE es del $5.1%$.
]

#pause

$
  r = 0.05 / 12, quad c = (500 r) / (1 - (1 + r)^(-4)) approx 126.30 "€", quad 4 c approx 505.22 "€",
$
$
  "TAE" = (1 + 0.05 \/ 12)^12 - 1 approx 5.12%.
$

#destacado[TIN $0%$ con gastos: TAE $21.74%$. #h(0.6em) TIN $5%$ sin gastos: TAE $5.1%$.]

=== Ejercicio: una calculadora de la TAE

Escribir un programa que resuelva numéricamente la ecuación de la TAE.

#pause

*Bisección* en $[0, 1]$ para la función decreciente
$ g(x) = sum_j D_j (1 + x)^(-s_j) - sum_i C_i (1 + x)^(-t_i). $

#grid(
  columns: (1.7fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  [
    ```julia
    function tae(C, t, D, s; a = 0.0, b = 1.0)
        g(x) = sum(D .* (1 + x) .^ (-s)) -
               sum(C .* (1 + x) .^ (-t))
        for _ in 1:60
            m = (a + b) / 2
            g(m) > 0 ? (a = m) : (b = m)
        end
        return (a + b) / 2
    end

    tae([500], [0], [20; fill(125, 4)],
        [0; (1:4) / 12])   # 0.21744...
    ```
  ],
  [
    #set par(justify: false)
    La hipoteca anterior con comisión de apertura del $1.5%$ ($3000$ €): \
    TAE $approx 3.18%$, frente al $3.04%$ sin gastos.
  ],
)

=== Resumen

- Amortización francesa: $p_(n + 1) = (1 + r) p_n - c$, con cuota fija $c = p_0 r \/ (1 - (1 + r)^(-N))$.
- Al principio se pagan sobre todo intereses; al final, principal.
- Hipotecas variables: $"euríbor" + "diferencial"$, revisado periódicamente.
- La *TAE* iguala el valor actual de lo prestado y de lo devuelto, con *todos* los gastos. Sin gastos: $"TAE" = (1 + r \/ f)^f - 1$.

#focus-slide[
  ¿Cuánto vale *hoy* un euro \ que recibiremos dentro de $T$ años? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: activos de renta fija y el bono cupón cero.]
]

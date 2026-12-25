// LTeX: language=es

#import "../header/template.typ": *

= Nociones básicas de aritmética financiera

// Tipos de interés, capitalizaciones, préstamos, rentas.
// Rendimientos, tasa interna de rendimientos. Estructura temporal de tipos de interés, la curva cupón cero. Algunos
// cálculos actuariales.

== Tipos de interés y el bono cupón cero

Un tipo de interés en una situación particular es la cantidad que el prestatario promete pagar al prestamista.
Esto incluye tipos hipotecarios, de depósito y otros.
El tipo de interés aplicable depende del riesgo del crédito, es decir el riesgo de que el crédito no sea devuelto.

=== Intuición

Pensemos, por ejemplo, en una inversión hecha el 1 de enero de 2025 y que devuelve el dinero el 1 de enero de 2026.

En su presentación más sencilla, el tipo de interés $r$ (expresado en %) es el número tal que
$
  "dinero recibido \n el 1 de enero de 2026" = (1 + r) times "dinero invertido \n el 1 de enero de 2025."
$
Se habla del retorno
$
  "retorno" & := "dinero recibido" - "dinero invertido" \
            & = r times "dinero invertido"
$

Si tomamos todo el dinero que sale de una inversión, y lo volvemos a invertir por el mismo plazo y al mismo tipo, entonces obtendremos
$
  "dinero recibido \n el 1 de enero de 2027" = (1 + r)^2 times "dinero invertido \n el 1 de enero de 2025".
$

#ejercicio-apuntes("2.1")<ex-interes-compuesto>



=== Fórmulas de conversión

Si tenemos una inversión que promete un retorno de $r$ a $T = 1/N$ años con $N in NN$, podemos utilizar la fórmula del interés compuesto para deducir cuál es el tipo anual
$
  1 + r_("anual") = (1 + r)^N.
$
Habitualmente se habla de Tipo de Interés Nominal cuando $r = "TIN" / N$.

Esta es la idea detrás de la TAE, que es un asunto más profundo del que hablaremos más adelante.

#ejercicio-apuntes("2.2")

=== Midiendo tipos de interés. Interés compuesto

Anunciar el tipo de interés como un 10% anual parece claro y nada ambiguo. Sin embargo, depende de cómo se mida. Lo habitual es permitir distintas frecuencias de composición.
Si el tipo de interés con $r = 10%$ se mide con composición anual (_annual compounding_) entonces $100€$ crecen como
$
  100€ times 1.1 = 110€.
$
Sin embargo, si hablamos de composición semestral (_semi-annual compounding_) entonces aplicamos $5%$ cada 6 meses. Tras $6$ meses tendremos $100€ times 1.05 = 105€$ y acabado el año
$
  100€ times 1.05 times 1.05 = 110.25€.
$
En general si lo hacemos en $n$ periodos tendremos
$
  100€ times (1 + 0.1/n)^n.
$
Vemos más ejemplos en la @table-interes-compuesto.
// #table(
//   columns: (1fr, auto),
//   table.header([*Composición*], [*Valor de $100€$ a final de año*]),
//   Anual, hola,
// )

#figure(
  table(
    columns: (auto, auto),
    inset: 10pt,
    align: (left, right),
    table.header([*Frecuencia \ de composición*], [*Valor de $100€$ \ a final de año*]),
    [Anual ($n=1$)], [110.00€],
    [Semestral ($n=2$)], [110.25€],
    [Trimestral ($n=4$)], [110.38€],
    [Mensual ($n=12$)], [110.47€],
    [Semanal ($n=52$)], [110.51€],
    [Diario ($n=365$)], [110.52€],
  ),
  caption: "Interés compuesto",
)<table-interes-compuesto>

#ejercicio-apuntes("2.3")


=== Tipo de interés continuo
Jacob Bernoulli descubrió el número $e$, llamado número de Euler o de Napier, calculando límites en la fórmula de interés compuesto
$
  e := lim_(x -> oo) (1 + 1/x)^x.
$
Calculando el límite en la fórmula de interés compuesto obtenemos
$
  lim_(n -> oo) (1 + (r t)/n)^(n) & = lim_(n -> oo) [(1 + (r t)/n)^(n/(r t))]^(r t)
                                    = [lim_(x -> oo) (1 + 1/x)^(x)]^(r t) \
                                  & = e^(r t)
$
Esta representación nos será de gran utilidad. Si intentamos calcular el tipo anual equivalente, entonces
$
  1 + r_"anual" = e^r.
$

#ejercicio-apuntes("2.4")

=== ¿Quién fija los tipos de interés?

Hay diferentes productos con tipos de interés conocidos, además de los tipos oficiales que fijan los bancos centrales.

==== Bonos estatales <sec-bonos-estatales>
Los bonos estatales son la forma en la que los Estados reciben dinero prestado.
- Un bono se compone de una fecha de vencimiento, un valor nominal (el dinero que se entrega para comprar el bono y se recupera en la fecha de vencimiento) y cupones en tiempos fijados (cantidades de dinero que el Estado paga a quien posea el bono en el momento de vencimiento del cupón). Cuando un Estado hace una oferta de bonos elige el valor nominal y las cantidades y vencimiento de los cupones. Este es el conocido como _mercado primario_.
- El poseedor de estos bonos puede venderlos en cualquier momento anterior al vencimiento, en el conocido como _mercado secundario_. Estos valores son habitualmente conocidos, aunque se puedan hacer negocios privados. Lo más habitual es que la venta en el mercado secundario no sea por el valor nominal, sino por otra cantidad. Dado que quien compra el bono en el mercado secundario paga una cantidad distinta, pero va a recibir el mismo valor nominal a vencimiento y los mismos cupones, podemos calcular el "tipo de interés por su inversión". En sentido amplio esto es lo que se conoce como "rendimiento del bono" o "_bond yield_" en inglés. Una primera aproximación es
  $
    "«rendimiento actual del bono»" = "cupón anual"/"valor actual del bono".
  $
  Cuando un Estado va a sacar nuevos bonos, calcula los cupones de manera que el rendimiento de los nuevos bonos sea similar al de los ya existentes. Como el Estado que los respalda es el mismo, en otro caso los bonos nuevos o los bonos existentes serían mucho menos interesantes.
  Para ver el rendimiento del bono español a 10 años ver, por ejemplo, #link("https://es.investing.com/rates-bonds/spain-10-year-bond-yield")[Investing.com].


Esto nos da una forma de estimar "la evolución del valor del dinero" si no queremos que exista arbitraje. Nos habla del valor del dinero en los momentos de vencimiento de estos cupones.

De nuevo, la explicación que estamos haciendo es una simplificación. Por ejemplo, no siempre que un Estado emite bonos con un cierto cupón encuentra compradores interesados. Por ejemplo podemos señalar el caso de Rusia durante la guerra de Ucrania. Ver #link("https://www.bloomberg.com/news/articles/2026-07-21/russia-halts-bond-auctions-with-more-monetary-easing-in-question")[Bloomberg].

==== Préstamos interbancarios

También existen tipos de interés a "corto plazo", con los que los bancos se prestan dinero entre sí.
Esto también establece "restricciones".
Los dos ejemplos más relevantes en nuestro contexto son:

- LIBOR es el acrónimo del _London Interbank Offered Rate_. Era un tipo de préstamo a corto plazo entre bancos, sin garantías, que llegó a calcularse cada día laborable en 10 monedas y 15 periodos (desde 1 día hasta 1 año). Tras los escándalos de manipulación, dejó de publicarse entre 2021 y 2024, y ha sido sustituido por tipos como el SOFR (dólar) o el SONIA (libra). Seguiremos usando el nombre LIBOR para referirnos genéricamente a un tipo interbancario de referencia.

- El euríbor (del inglés euribor), acrónimo de _Euro Interbank Offered Rate_ es un índice de referencia publicado diariamente que indica el tipo de interés promedio al que un gran número de bancos europeos dicen concederse préstamos a corto plazo entre ellos para prestárselo a terceros —particulares y empresas—.

==== Bancos centrales y tipos oficiales

Ni el rendimiento de los bonos estatales ni los índices interbancarios (euríbor o el antiguo LIBOR) los fijan directamente los bancos centrales: son tipos *de mercado*. Cuando se dice que el Banco Central Europeo (BCE) o la Reserva Federal (Fed) «suben o bajan los tipos», se hace referencia a sus *tipos de interés oficiales*, a los que el propio banco central remunera los depósitos de los bancos comerciales o les presta dinero a muy corto plazo, o al objetivo que fija para el tipo de mercado a un día:

- El *BCE* fija tres tipos oficiales: la _facilidad de depósito_ (el interés que paga a los bancos por depositar liquidez a un día, referencia principal en la práctica), las _operaciones principales de financiación_ (préstamos a una semana con garantías) y la _facilidad marginal de crédito_ (préstamos a un día, también con garantías).
- La *Fed* fija un rango objetivo para el tipo interbancario a un día (_federal funds rate_), que mantiene dentro de esa banda ajustando el interés que paga por las reservas bancarias y sus operaciones de liquidez a un día.

Aunque los bancos centrales no fijan directamente los tipos de mercado, sus tipos oficiales actúan como ancla por ausencia de arbitraje: un banco con acceso al banco central no tiene incentivo para prestar a un día por debajo de lo que obtiene en él sin riesgo, ni para pedir prestado por encima de lo que este le cobra (si dispone de garantías). Por eso los índices a un día basados en transacciones reales (€STR en euros, SOFR en dólares, SONIA en libras) se mueven casi pegados al tipo oficial de su banco central. El ancla no es exacta: por ejemplo, el €STR suele quedar ligeramente por debajo de la facilidad de depósito, porque incluye depósitos de entidades sin acceso a ella. El SOFR, por su parte, no es un tipo interbancario en sentido estricto: mide préstamos a un día garantizados con deuda del Tesoro de EE. UU. (_repos_), en los que también participan entidades no bancarias, y puede separarse del tipo oficial cuando escasea la liquidez, como ocurrió en septiembre de 2019. Los interbancarios a plazo (como el euríbor a 12 meses o el antiguo LIBOR) añaden las expectativas sobre las próximas decisiones del banco central y una prima de riesgo bancario; y los bonos estatales a largo plazo reflejan las expectativas de tipos e inflación a ese horizonte junto con el riesgo de crédito del Estado emisor.

#figure(
  image("../figures/euribor-vs-bono.pdf"),
  caption: [Comparación entre el euríbor a 12 meses y el bono español a 10 años],
  placement: auto,
)


=== Bono de cupón cero

La hipótesis de no arbitraje hace que un producto consistente en "invertir 1€ a tiempo $t$ con vencimiento a tiempo $T$" pueda dar un único beneficio a tiempo $T$.
Vamos a utilizar este producto como referencia para valorar el resto de productos, bajo la hipótesis de no arbitraje.
El producto más habitual de esta naturaleza es el siguiente: un contrato por el que una entidad se compromete a pagarnos una cantidad llamada «principal» denotado $K$ en la fecha de vencimiento $T$.
Asumiremos que quien vende el contrato (típicamente un estado o una entidad grande) es «de fiar» y pagará con total garantía, de modo que este producto no tiene riesgo.
Este producto es lo que se llama un «bono».
Además, este producto es un tipo muy sencillo de «bono», que no hace pagos intermedios, los llamados «cupones». Por eso se habla de «cupón cero».

#definition[Bono de cupón cero bajo la hipótesis de no arbitraje][
  Un bono de cupón cero con fecha de vencimiento $T$ y principal $K$ es un contrato que garantiza a su poseedor $K$ unidades monetarias (por ejemplo USD denotado por \$) pagadas en la fecha $T$.
  Denotaremos
  $
    p(t, T) := "precio a tiempo "t" de un bono de principal "K = 1" y vencimiento" T.
  $
  Asumimos que:
  - Siempre podemos comprar a tiempo $t$ un producto (que llamaremos _bono cupón cero_) a precio $p(t,T)$ que garantiza $1$\$ a tiempo $T$.
  - Se puede comprar o vender sin coste.
  - A vencimiento instantáneo el precio es el principal, es decir
  $
    p(t,t) = 1 "para todo "t.
  $
]<def-bonocuponcero>
Así, el valor a tiempo $t$ de un bono de cupón cero y principal $K$ es $K p(t,T)$.

Una de las tareas difíciles de la Matemática Financiera es aproximar este valor. Nótese que su existencia depende fuertemente de la hipótesis de no arbitraje (que podría no cumplirse).

Hay otra forma muy habitual de expresar este valor, que es la siguiente:

#definition[Rendimiento (o _yield_) del cupón cero con composición continua a tiempo $t$ con vencimiento $T$][
  Valor $R(t,T)$ tal que $p(t,T) = e^(-R dot.c (T -t))$, es decir
  $
    R(t, T) := -(log p(t,T))/(T-t).
  $<eq-zerocoupon-yield>
  A la curva $T |-> R(t,T)$ se la llama curva de rendimiento de cupón cero.
  Por comodidad denotaremos $R(T) := R(0,T).$
]
También se utilizan otras terminologías como tipo (_rate_) o índice (_index_).
La traducción de vencimiento en inglés es _maturity_.

#proposition[Estructura temporal de los tipos de interés][
  Bajo la hipótesis de no arbitraje, el valor a tiempo $t$ de la inversión de $1$\$ a tiempo $T_1 > t$ y vencimiento $T_2 > T_1$
  es
  $
    p(t, T_1) / p(t, T_2)
  $
  Este es el llamado *tipo _forward_*.
]
#proof[
  Para entender el precio de un bono cupón cero a diferentes tiempos podemos pensar en la siguiente estrategia. Sea $t < T_1 < T_2$:
  - A tiempo $t$ vendemos un bono con vencimiento en $T_1$ (es decir el compromiso de devolver 1\$ a tiempo $T_1$).
    Su valor es $p(t, T_1)$\$.
  - A tiempo $t$ usamos ese dinero para comprar $p(t,T_1) / p(t, T_2)$ bonos con vencimiento $T_2$. No hemos invertido nada.
  - A tiempo $T_1$ debemos pagar 1\$, que es la inversión que hacemos.
  - A tiempo $T_2$ recibimos $p(t,T_1) / p(t, T_2)$\$.
  La inversión de 1\$ a tiempo $T_1$ ha producido $p(t,T_1) / p(t, T_2)$ \$ a tiempo $T_2$. Esto está garantizado.
]

Podemos escribirlos de diferentes maneras:

- El tipo simple hacia adelante (_simple forward rate_ o tipo LIBOR _forward_) es la solución de la ecuación
  $
    1 + (T_2 - T_1) L = p(t,T_1)/p(t,T_2).
  $
  De modo que
  $
    L(t; T_1, T_2) := - (p(t, T_2) - p(t, T_1)) / ((T_2 - T_1) p(t, T_2)).
  $<eq-LIBOR>

- El _simple spot rate_ para $[T_1,T_2]$ o _LIBOR spot rate_ se define como
  $
    L(T_1, T_2) := - (p(T_1, T_2) - 1)/((T_2-T_1) p(T_1, T_2))
  $
#remark[
  En realidad, el tipo LIBOR entre $T_1$ y $T_2$ (denotado $L(T_1, T_2)$) es un valor que decide el organismo correspondiente a tiempo $T_1$, y este «fija una condición» sobre el rendimiento cupón cero (que es un ente "a posteriori"), si creemos en la ausencia de arbitraje.
  Más abajo, en el @ex-calculo-zerocouponyield, construiremos $R(0,T)$ en varios tiempos a partir de bonos de cupón fijo. Podríamos añadir al cálculo otros productos, como tipos LIBOR entre fechas, o precios de otros derivados.
]

// - El *_continuously compounded spot rate_* en el periodo $[T_1,T_2]$ contratado en $t$ viene dado por
//   $
//     e^(R (T-S)) = (p(t,S))/(p(t,T)).
//   $
//   es decir tal que
//   $
//     R(t; T_1, T_2) := - (log p(t, T_2) - log p (t, T_1)) / ( T_2 - T_1 )
//   $
// - El _continuously compounded spot rate_ del periodo $[T_1, T_2]$ viene dado por
//   $
//     R(T_1, T_2) := - (log p(T_1, T_2)) / (T_2 - T_1).
//   $
//   Nótese que coincide con el rendimiento del cupón cero en ese periodo.

- Se llama tipo _forward_ instantáneo con vencimiento $T$ contratado en $t$ (_instantaneous forward rate_) a
  $
    f(t, T) := - (partial log p (t,T)) / (partial T)
  $
- El tipo corto instantáneo (_instantaneous short rate_) viene dado por
  $
    r(t) := f(t,t).
  $

Nótese que
$
  R(t , t + Delta t) = - (log p(t, t + Delta t)) / (Delta t).
$
Pasando al límite, podemos fijar
$
  r(t) = lim_(Delta t->0) R(t, t + Delta t).
$

El bono de composición continua con valor inicial $B_0 = 1$ (a tiempo $t = 0$) viene dado por
$
  B_t = exp(integral_0^t r(s) dif s).
$
En todos nuestros ejercicios de valoración de opciones trabajaremos con $r(t)$ constante, por simplicidad.

Se tiene la relación
$
  p(t, T_2) = p(t,T_1) exp(- integral_(T_1)^(T_2) f(t,u) dif u).
$

== Préstamos y rentas

#example(breakable: true)[Hipoteca con tipo fijo y amortización francesa][
  En una hipoteca el tipo de interés se suele expresar en TIN anual.
  A esto hay que añadirle una comisión de apertura (por ejemplo el 1.5% del principal), así como otras posibles comisiones por cancelación anticipada, etc.

  La premisa de esta amortización es que la cuota mensual, $c$, permanece fija si el interés nominal no cambia.
  De manera que hemos de deducir $c$.
  El interés en el mes $n$-ésimo, $i_n$, es siempre proporcional al principal pendiente, $p_n$, es decir $i_n = r p_n$, donde $r$ es el tipo de interés mensual.
  Vamos a suponer que la amortización y pago de intereses se hace mensualmente.
  En la práctica se aplica la convención de que el tipo mensual es
  $
    r = "TIN" / 12.
  $
  La amortización $a_n$ varía con el tiempo de manera que $c = a_n + i_n$ sea constante. Calculamos la actualización del principal
  $
    p_(n+1) = p_n - a_n = p_n - (c - i_n) = (1 + r) p_n - c .
  $
  Esta es una ecuación de recurrencia de primer orden, lineal, y no homogénea.
  Tomamos el punto fijo
  $p^* = (1 + r)p^* - c$
  (es decir $p^* = c/r$) y para $x_n = p_n - p^*$ deducimos la ecuación
  $x_(n+1) = (1 + r)x_n$
  de modo que, por inducción, $x_n = (1 + r)^n x_0$.
  // Así $p_n = p^* + (1 + r)^n (p_0 - p^*).$
  Dado que buscamos que $p_N = 0$, si queremos amortizar la hipoteca en $N$ meses, despejamos
  $
    c = (p_0 r)/(1-(1+r)^(-N)).
  $
]

*Comentario: Hipotecas variables*. Un tipo habitual de hipotecas tiene tipo variable o mixto (unos primeros años con tipo fijo, y luego tipo variable).
Es habitual que el tipo variable se exprese como
$
  "Euríbor" + "Diferencial".
$
El diferencial se pacta con el banco en la hipoteca, y el euríbor es anunciado periódicamente.
En este caso, $r$ va cambiando. Es habitual que se revise cada 6 meses o cada año, utilizando como TIN anual el correspondiente #link("https://www.euribor-rates.eu/es/tipos-euribor-actualmente/4/euribor-valor-12-meses/")[«euríbor a 12 meses»] más el diferencial.
En cada revisión se recalcula la cuota $c$ con la fórmula anterior, tomando como $p_0$ el principal pendiente, como $N$ el número de meses restantes y como $r$ el nuevo tipo mensual.

*Otros tipos de amortización:* Existen hipotecas con otros tipos de amortización como el alemán, pero no son muy relevantes en nuestro contexto.

== Valor en riesgo (_Value-at-Risk_, VaR)

Cuando se usa un valor en riesgo se expresa:
#quote(block: true)[
  Estoy $X$% seguro de que no habrá una pérdida de más de $v$\$ en los próximos $N$ días.
]
Si supiésemos la distribución de los retornos, y esta fuese continua, definiríamos
$
  op("VaR") N"-días al" X% := v "tal que" PP lr(("ganancia en" N "días" <= -v), size: #200%) = 1 - X/100.
$
Es decir, la pérdida supera $v$ solo con probabilidad $1 - X/100$.
Por motivos que veremos más adelante, la ganancia/pérdida se suele modelizar con distribuciones normales independientes
y por tanto se suele aproximar
$
  op("VaR") N"-días al" X% approx sqrt(N) dot lr((op("VaR") 1"-día al" X%), size: #200%).
$

El modelo más habitual es el modelo histórico, que se puede leer en #cite(<Hull2015>, form: "prose", supplement: "cap. 22").

==== Ejemplo para un solo activo

Estudiemos el VaR de una cartera de 10M\$ en acciones de Microsoft, al 99% de confianza a lo largo de $N=10$ días.

Normalmente se asume que el cambio esperado de valor de una variable de mercado en un periodo corto es cero. Esto no es estrictamente cierto, pero es una hipótesis razonable porque es un cambio pequeño comparado con la volatilidad.
Si pensamos que
$
  "Ganancia/pérdida" N "días" approx Normal (N mu, N sigma^2),
$
entonces estamos diciendo que $mu << sigma$ y que podemos suponer $mu = 0$.
Por ejemplo, podríamos pensar que Microsoft tiene una volatilidad diaria del $sigma = 2%$ (que es una volatilidad anual del 32%).
Supongamos además que tiene un retorno del 20% anual.
En el periodo de 1 día estamos diciendo que tiene un retorno del $0.2/252 = 0.08%$ mientras que la volatilidad es del 2%.

En el periodo de 10 días, la volatilidad es de $sqrt(10) dot 2% approx 6.3%$.

Sobre esta cartera esto significa que $sigma = 200 thin 000$\$.
Busquemos el VaR de 1 día al 99% de confianza
$
  0.01 = PP(Normal(0, sigma^2) < -v) = PP(Normal(0, 1) < -v / sigma).
$
con lo que, utilizando las tablas de la normal (o algún método más novedoso) $v/(sigma) = 2.326$ y deducimos que el VaR de un día resulta $v = 465 thin 300$\$.
El VaR de 10 días es $sqrt(10) dot 465 thin 300 approx 1 thin 471 thin 300$\$.

En resumen, supuesto un comportamiento normal de media nula
$
  "VaR" N"-días al" X% = sqrt(N) dot sigma_(1 "día") dot Phi^(-1)(X/100),
$
donde $Phi$ es la función de distribución de una $Normal(0,1)$.


==== Ejemplo para varios activos

Para reproducir el argumento anterior en una cartera con dos activos debemos tener en cuenta que si $(X,Y)$ es una normal bidimensional
$
  sigma_(X+Y) = sqrt(sigma_X^2 + sigma_Y^2 + 2 rho sigma_X sigma_Y).
$
donde $rho$ es la correlación entre ambos productos.
Y de hecho, si suponemos que $X_1, dots, X_N$ es una normal $N$-dimensional entonces

$
  var(sum_i a_i X_i) & =
                       underbrace((a_1, dots, a_N), a^trans)
                       underbrace(
                         mat(
                           var(X_1), cov(X_1, X_2), dots, cov(X_1, X_N); cov(X_2, X_1), var(X_2);
                           dots.down, , dots.down;
                           cov(X_N, X_1), , , var(X_N)
                         ),
                         cov(X, X)
                       )
                       underbrace(vec(a_1, dots.v, a_N), a).
$
Esta matriz es simétrica. La matriz de covarianzas se puede escribir en términos de la matriz de correlaciones
$
  cov(X, X) = D_sigma
  underbrace(
    mat(
      1, corr(X_1, X_2), dots, corr(X_1, X_N);
      corr(X_2, X_1), 1;
      dots.down, , dots.down;
      corr(X_N, X_1), , , 1
    ),
    corr(X, X)
  )
  D_sigma
$
donde $D_sigma = op("diag")(sigma_1, dots.c, sigma_N)$ es la matriz diagonal de desviaciones típicas, $sigma_i = sqrt(var(X_i))$.


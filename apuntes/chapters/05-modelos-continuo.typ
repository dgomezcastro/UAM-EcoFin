// LTeX: language=es

#import "../header/template.typ": *

= Modelo en tiempo continuo: Black-Scholes

== Paseos aleatorios y movimiento browniano

Consideremos el proceso aleatorio dado por la siguiente distribución de Bernoulli
$
  Z := cases(
    +1 & "con probabilidad " 1/2,
    -1 & "con probabilidad " 1/2.
  )
$
Consideremos $Z_1, Z_2, ...$ independientes e idénticamente distribuidas.
Llamamos _paseo aleatorio_ al proceso
$
  X_0 := 0, quad X_n := sum_(i=1)^n Z_i
$
Dado que $Z$ es esencialmente un lanzamiento de moneda, podemos contar el número de veces que ha salido $+1$. Si tenemos $k$ movimientos a la derecha y $n-k$ movimientos a la izquierda estaremos en la posición $k - (n-k) = 2k - n$. De modo que
$
  PP(X_n = 2k - n) = PP("B"(n,1/2) = k)= binom(n, k) (1/2)^n.
$
#exercise[Representar la función de masa del paseo aleatorio para diferentes valores de $n$. Comparar con una distribución normal. ¿Qué relación se observa? Leer la entrada de Wikipedia sobre el tablero de Galton y, en particular, ver el vídeo:

  https://en.wikipedia.org/wiki/Galton_board

]
// TODO Añadir alguna figura. Hacer un pluto notebook.

Recordamos el teorema central del límite:
#theorem[Teorema central del límite][
  Sean $Z_1, Z_2, ...$ una sucesión de variables aleatorias independientes e idénticamente distribuidos como una variable aleatoria $Z$,
  de media $mu_Z$ y varianza $sigma_Z^2$.
  Entonces, las medias muestrales dadas por
  $
    overline(Z)_n := 1/n sum_(k=1)^n Z_k
  $
  satisfacen, en distribución,
  $
    sqrt(n) (overline(Z)_n - mu_Z) ->^d Normal(0, sigma_Z^2).
  $
]
Informalmente, $overline(Z)_n approx Normal(mu_Z, sigma_Z^2 \/ n)$ para $n$ grande.
Equivalentemente, este teorema puede reescribirse como
$
  sqrt(n) (overline(Z)_n - mu_Z)/(sigma_Z) ->^d Normal(0,1).
$
Escalando, también deducimos el comportamiento de las sumas
$
  (n overline(Z)_n - n mu_Z)/(sigma_Z sqrt(n)) ->^d Y ~ Normal(0,1) " cuando " n -> oo.
$
Nótese que
$
  mu_Z := EE[Z] = 0, quad sigma_Z := sqrt(var(Z)) = EE[(Z-0)^2]^(1/2) = 1.
$
El teorema central del límite asegura que
$
  X_n approx n mu_Z + sigma_Z sqrt(n) Y = sqrt(n) Y
$
Ahora vamos a construir un proceso límite en tiempo. Consideremos un paso de tiempo $Delta t$ y sea el proceso en tiempo continuo y constante a trozos
$
  W_(t)^((n)) := X_(floor(n t))/(sqrt(n))
$
// Deducimos de los anterior que
// $
//   W_(n Delta t)^((n)) approx lambda_(n) sqrt(n) Normal(0,1).
// $
de modo que
$
  W_t^((n)) approx sqrt(t) Normal(0,1) ~ Normal(0, t)
$
Utilizando el teorema central del límite, existe el siguiente límite en sentido de distribuciones
$
  W_t := lim_(n -> oo) W^((n))_(t) .
$<eq-limite-paseo-aleatorio>
Si $t = k / n$ y $s = ell/n$ entonces
$
  W_(t)^((n)) - W_(s)^((n)) = 1/sqrt(n) sum_(j = ell + 1)^(k) Z_j approx Normal(0, t - s)
$
Además, como los $Z_k$ son independientes, si $s < t <= k/n < ell/n <= r < u$ entonces
$
  W_t^((n)) - W_s^((n))
  " y "
  W_r^((n)) - W_u^((n))
$
son independientes.

#definition[Movimiento browniano][
  Proceso continuo en tiempo con las propiedades
  - $W_0 = 0$
  - Si $t > s >= 0$ tenemos
  $
    W_t - W_s ~ Normal(0,t-s)
  $ <eq-browniano-incrementos-normales>
  - Si $0 < s < t < u < r$ entonces
  $
    W_t - W_s " y " W_r - W_u " son independientes".
  $<eq-browniano-incrementos-independientes>
]
En algunos contextos se habla de _proceso de Wiener_, de donde surge la notación $W$.

Hemos hecho la construcción de manera formal. Para una construcción analítica con funciones de Haar ver #cite(<Evans2013>, form: "prose").
Es interesante también la presentación hecha en #cite(<bjorkArbitrageTheoryContinuous2019>, form: "prose"), donde se justifica con más detalle el paso al límite $Delta t -> 0$.

La construcción que hemos hecho se puede justificar, y de hecho es un resultado famoso.
#theorem[Teorema de Donsker][
  El límite @eq-limite-paseo-aleatorio se da  en sentido de distribuciones, y $W_t$ es un movimiento browniano.
]

Si consideramos un paseo aleatorio sesgado
$
  PP(xi=+1) = p " y " PP(xi=-1) = 1-p
$
entonces
$
  mu_xi := EE[xi] = 2p - 1.
$
Si $p != 1/2$ está fijo, la suma reescalada no converge: su media es $floor(t n) mu_xi \/ sqrt(n) approx sqrt(n) mu_xi t -> plus.minus oo$.
Para obtener un límite el sesgo debe ser pequeño: si $p = p_n$ con $sqrt(n) (2 p_n - 1) -> mu$, aplicando un razonamiento similar al anterior
$
  1 / sqrt(n)sum_(k=1)^( floor(t n) ) xi_k ->^d mu t + W_t
$
donde $W_t$ es un movimiento browniano.

#figure(
  image("../figures/random-walk-limit.pdf"),
  caption: [Algunas muestras de paseos aleatorios reescalados $h X_(t \/ h^2)$, es decir $W_t^((n))$ con $h = 1 \/ sqrt(n)$. Nótese que $W_t^((n))$ son constantes a trozos.],
)

== Cálculo de Itô

=== Integral de Itô
En tiempo discreto vamos a escribir incrementos de la forma
$
  X_(t + Delta t) - X_t = A_t Delta t + B_t (W_(t + Delta t) - W_t),
$
donde típicamente $A_t = a(t, X_t)$ y $B_t = b(t, X_t)$.
Cuando $Delta t -> 0$ formalmente querríamos escribir algo de la forma
$
  dif X_t = A_t dif t + B_t dif W_t.
$<eq-Itodifferential>
La forma de justificar esta "fórmula" es en términos de formas diferenciales. De manera rigurosa, diremos que se cumple @eq-Itodifferential si se cumple para todo $t$ la fórmula integral
$
  X_t = X_0 + integral_0^t A_s dif s + integral_0^t B_s dif W_s.
$<eq-Itodifferential-integral>
Por las propiedades de la integral esto nos permite escribir $X_(t + Delta t) - X_t$ como integrales en $[t, t + Delta t]$.
Ahora debemos construir estas integrales estocásticas.


Como $X_t : Omega -> RR$ y $(Omega, cal(F), PP)$ es un espacio de probabilidad, daremos por conocida la integral de Lebesgue (o Bochner), que nos permite controlar la primera integral. Llamaremos
$
  LL^2(0,T) = { (X_t)_t "no anticipativo" | EE[integral_0^T X_t^2 dif t] < oo},
$
donde no anticipativo quiere decir que $X_t$ solo depende de la información disponible hasta tiempo $t$ (es decir, de $W_s$ con $s <= t$).
Los procesos de este espacio pueden aproximarse en $LL^2$ por procesos constantes a trozos.

Construimos ahora la integral respecto del movimiento browniano.
Recordamos que si $A_t$ es constante a trozos en $[t_i, t_(i+1))$ donde $0 = t_0 < t_1 < dots.c < t_N = T$, entonces sabemos que
$
  integral_0^T A_s dif s & = sum_(i=0)^(N-1) A_(t_i) (t_(i+1) - t_i).
$
Definimos la integral de Itô
$
  integral_0^T A_s dif W_s & := sum_(i=0)^(N-1) A_(t_i) (W_(t_(i+1)) - W_(t_i)).
$
Y esta construcción puede extenderse por continuidad a todo $LL^2(0,T)$.

#exercise[][
  Sean $a,b in RR$ y $G, H in LL^2(0,T)$. Demostrar que

  + $integral_0^T (a G_t + b H_t ) dif W_t = a integral_0^T G_t dif W_t + b integral_0^T H_t dif W_t$
  + $EE[integral_0^T G_t dif W_t] = 0$
]

La elección del punto $A_(t_i)$ en la suma de Riemann es completamente intencional. También se puede construir la integral de Stratonovich
$
  integral_0^T A_s compose dif W_s & := sum_(i=0)^(N-1) (A_(t_(i+1)) + A_(t_i))/2 (W_(t_(i+1)) - W_(t_i)).
$
Veremos que son distintas.

=== El cuadrado del ruido

De manera intuitiva, podemos pensar que
$
  (dif W_t)^2 = dif t.
$
La manera de justificar esta intuición es que, por las propiedades de la normal
$
  EE[ (W_(t + Delta t) - W_(t))^2] = Delta t quad
  "y"
  quad
  EE[ (W_(t + Delta t) - W_(t))^4] = 3 (Delta t)^2
$
De esta forma, obtenemos que asintóticamente $(W_(t + Delta t) - W_(t))^2 approx Delta t$ es una cantidad determinista.

#exercise[][
  Sean $G, H in LL^2(0,T)$. Demostrar rigurosamente que

  + $EE [(integral_0^T G_t dif W_t)^2] = EE[integral_0^T G_t^2 dif t]$

  + $EE[integral_0^T G_t dif W_t integral_0^T H_t dif W_t] = EE[integral_0^T G_t H_t dif t]$

  + $integral_0^T W_t dif W_t = W_T^2 / 2 - T/2$

  + $integral_0^T W_t compose dif W_t = W_T^2/2$
]
=== Regla de la cadena

Sea $X_t$ solución de @eq-Itodifferential y $u : [0,T] times RR -> RR$ regular. Queremos ver qué ecuación satisface $Y_t = u(t, X_t)$. Usando desarrollos de Taylor escribimos
$
  Y_(t + Delta t) &= Y_t + (partial u)/(partial t)(t, X_t) (Delta t) + (partial u)/(partial x) (X_(t + Delta t) - X_t) + 1/2 (partial^2 u)/(partial x^2) (X_(t + Delta t) - X_t)^2 + O((Delta t)^(3/2))
$
Ahora escribimos
$
  X_(t + Delta t) - X_t & = integral_t^(t + Delta t) A_s dif s + integral_t^(t + Delta t) B_s dif W_s \
                        & approx A_t Delta t + B_t Delta W_t
$
De esta forma calculamos
$
  (X_(t + Delta t) - X_t)^2 & approx A_t^2 (Delta t)^2 + 2 A_t B_t (Delta t) (Delta W_t) + B_t^2 (Delta W_t)^2 \
                            & = B_t^2 (Delta W_t)^2 + O((Delta t)^(3/2)) \
                            & approx B_t^2 Delta t + O((Delta t)^(3/2)).
$
Así, deducimos que
$
  Y_(t + Delta t) - Y_t &approx ((partial u)/(partial t) + A_t (partial u)/(partial x) + 1/2 B_t^2 (partial^2 u)/(partial x^2) )(Delta t) + B_t (partial u)/(partial x) (Delta W_t) + O((Delta t)^(3/2))
$

Con un poco de trabajo, de manera similar se prueba
#theorem[Regla de cadena de Itô][
  Sea $X_t$ solución de @eq-Itodifferential
  y sea $u$ dos veces diferenciable en $x$ y una vez en $t$ con derivada continua. Sea $Y_t = u(t, X_t)$ entonces
  $
    dif Y_t = ((partial u)/(partial t) + A_t (partial u)/(partial x) + B_t^2 /2 (partial^2 u)/(partial x^2) ) dif t + B_t (partial u)/(partial x) dif W_t.
  $
]<thm-Itochainrule>

La demostración rigurosa de este resultado y todos los detalles de esta construcción pueden verse en #cite(<Evans2013>, form: "prose").

== Ecuaciones diferenciales estocásticas

Ahora es el momento de utilizar la regla de la cadena para resolver algunas ecuaciones diferenciales estocásticas.
Se puede escribir una teoría de existencia y unicidad para ecuaciones de la forma
$
  dif X_t = a(t, X_t) dif t + b(t, X_t) dif W_t
$<eq-SDE>
bajo la condición de que $a$ y $b$ sean lipschitzianas. Ver #cite(<Evans2013>, form: "prose").
Algunas de ellas admiten resolución analítica.

=== Resolución analítica

#exercise(breakable: true)[Ecuación sin _drift_][
  Considerar el problema de valor inicial
  $
    dif X_t = g(t) X_t dif W_t "para" t>0, quad X_0 = 1.
  $
  Se pide:

  + Utilizar cálculo de Itô para escribir la ecuación de $log X_t$.

  + Deducir que la solución viene dada por
  $
    X_t = exp(-1/2 integral_0^t g(s)^2 dif s + integral_0^t g(s) dif W_s)
  $
]

#exercise(breakable: true)[Movimiento browniano geométrico][
  Se llama movimiento browniano geométrico a la solución de
  $
    dif S_t = S_t (mu dif t + sigma dif W_t).
  $<eq-BlackScholes-SDE>
  Se pide:

  + Utilizar la regla de la cadena de Itô para demostrar que
    $
      dif log S_t = (mu - sigma^2/2) dif t + sigma dif W_t.
    $

  + Integrar la ecuación de $log S_t$ para deducir que
    $
      S_t = S_0 exp((mu - sigma^2/2)t + sigma W_t)
    $<eq-BlackScholes-St-P>
    es la única solución de @eq-BlackScholes-SDE.
]<ex-brownianogeometrico>

#exercise[Puente browniano][
  Un puente browniano es un ejemplo de proceso estocástico con los valores $B_0 = B_1 = 0$. Se puede obtener resolviendo la ecuación
  $
    dif B_t = - B_t / (1 -t) dif t + dif W_t, quad B_0 = 0.
  $
  Usar la regla de la cadena de Itô para deducir que
  $
    B_t = (1-t) integral_0^t 1/(1-s) dif W_s.
  $
]

=== Resolución numérica

Los paseos aleatorios pueden "representarse" de manera "rigurosa", dado que los incrementos son normales.
De manera que si tomamos $xi_1, xi_2, dots.c$ muestras de una normal $Normal(0, 1)$ entonces
$
  w_k = sqrt(Delta t) sum_(i=1)^k xi_i
$
forman una muestra de $W_(k Delta t)$. Nótese que $sqrt(Delta t) xi_k ~ Normal(0,Delta t) ~ Delta W_t = W_(t + Delta t) - W_t$

Existen múltiples métodos numéricos para la resolución de ecuaciones diferenciales de la forma @eq-SDE. Un método sencillo es el método de Euler-Maruyama, dado por
$
  X_(t + Delta t) = X_t + a(t, X_t) Delta t + b(t, X_t) xi_t sqrt(Delta t)
$
donde $xi_t$ son variables i.i.d. como $Normal(0, 1)$.

== Límite de árboles binomiales

=== Condiciones suficientes de convergencia
Vamos a empezar esta sección con el siguiente resultado:
#theorem(breakable: true)[Límite de árboles binomiales cuando $Delta t -> 0$][
  Sea $S^((Delta t))$ el proceso construido por el árbol binomial @eq-arbol, añadiendo la dependencia en tiempo como $(Delta t)$.
  Definimos la interpolación constante a trozos
  $
    S_t^((Delta t)) := S_(n Delta t)^((Delta t)) quad "si " n Delta t <= t < (n+1) Delta t.
  $
  Supongamos que se puede descomponer
  $
    log u^((Delta t)) = nu^((Delta t)) + sigma^((Delta t))
    quad "y" quad
    log d^((Delta t)) = nu^((Delta t)) - sigma^((Delta t))
  $
  de tal modo que existen los límites
  $
    nu := lim_(Delta t -> 0) nu^((Delta t)) / (Delta t) quad "y" quad sigma := lim_(Delta t -> 0) sigma^((Delta t)) / sqrt(Delta t).
  $<eq-BlackScholes-condicionud2>
  Supongamos además que la probabilidad de subida $p = p^((Delta t))$ satisface
  $
    theta := lim_(Delta t -> 0) (2 p^((Delta t)) - 1) / sqrt(Delta t) in RR
  $
  (por ejemplo, $p = 1\/2$ y $theta = 0$).
  Entonces se tiene que
  $S_t^((Delta t)) ->^d S_t$
  donde $S_t$ viene dada por @eq-BlackScholes-St-P y $W_t$ es un movimiento browniano.
]
#proof[
  Para $t in (Delta t) NN$ tenemos que
  $
    S_(t+Delta t)^((Delta t)) = S_t^((Delta t)) R_t^((Delta t)) " donde " R_t^((Delta t)) :=
    cases(
      u & "con probabilidad " p,
      d & "con probabilidad " 1-p
    )
  $
  Aplicando las propiedades del logaritmo deducimos que
  $
    log S^((Delta t))_(n Delta t) = log S_0 + sum_(k=1)^(n) log R^((Delta t))_(k Delta t)
  $
  Descomponemos $log R^((Delta t))_(k Delta t)$ en una parte determinista y un paseo aleatorio $xi_k$ sesgado
  $
    log R^((Delta t))_(k Delta t) = nu^((Delta t)) + sigma^((Delta t)) xi_k .
  $<eq-BlackScholes-condicionud1>
  Así
  $
    log S^((Delta t))_(n Delta t) & = log S_0 + n nu^((Delta t)) + sigma^((Delta t)) sum_(k=1)^(n)xi_k \
                                  & ->^d log S_0 + underbrace((nu + sigma theta), kappa) t + sigma W_t,
  $
  porque $sigma^((Delta t)) sum_(k=1)^n xi_k approx sigma sqrt(Delta t) sum_(k=1)^(t \/ Delta t) xi_k$ es un paseo aleatorio reescalado con sesgo $2p^((Delta t)) - 1 approx theta sqrt(Delta t)$, que converge a $sigma (theta t + W_t)$.
  Es decir que $S_t$ es log-normal. No solo eso, sino que para cualquier $Delta t$
  $
    log S_(t + Delta t) - log S_t = kappa Delta t + sigma (W_(t+Delta t) - W_t).
  $<eq-BlackScholes-incremento-log>
  Despejando
  $
    S_t = S_0 exp(kappa t + sigma W_t)
  $
  Tomamos la convención $kappa = mu - sigma^2 / 2$ para coincidir con la notación del @ex-brownianogeometrico.
]

=== Los modelos Cox-Ross-Rubinstein y Jarrow-Rudd

Hay dos aproximaciones clásicas para obtener @eq-BlackScholes-condicionud1 y @eq-BlackScholes-condicionud2. La más sencilla consiste en $nu^((Delta t)) = 0$ y $sigma^((Delta t)) = sigma sqrt(Delta t)$, que corresponde con
$
  u = e^(sigma sqrt(Delta t)) " y " d := e^(-sigma sqrt(Delta t)).
$
Otra posibilidad, propuesta por Jarrow-Rudd es tomar
$
  u = e^((r - sigma^2/2) Delta t + sigma sqrt(Delta t))
  quad "y" quad
  d = e^((r - sigma^2/2) Delta t - sigma sqrt(Delta t))
$
Cuando $p = 1/2$ esta fórmula lleva a la muy útil representación @eq-BlackScholes-St-Q, en la que no entraremos por ahora.

== Verificando la log-normalidad

Hasta ahora, nuestros modelos han sido puramente teóricos. Pero ahora podemos verificar si @eq-BlackScholes-St-P tiene sentido comprobando si @eq-BlackScholes-incremento-log se cumple.
Vamos a tomar datos _reales_ de mercado para el valor de un activo, y a mirar si los incrementos del log-precio parecen normalmente distribuidos.
Para esto, vamos a usar Julia.
Los activos que mejor representan este comportamiento son los índices, como el S&P500 (`SPX`, que incluye las 500 "principales" empresas americanas) o el Euro Stoxx 50 (`SX5E`).
Estudiar con el siguiente código de Julia, cuyo resultado es la @fig-BlackScholes-lognormality-of-returns:
// #code-block(
#show: codly-init.with()
#codly(languages: codly-languages)
#raw(read("../scripts/lognormality.jl"), lang: "julia", block: true)//,
// )

== Precio de una opción europea

Vamos a demostrar la siguiente fórmula de valoración de varias formas distintas
#theorem[Precio de una _call_ europea en el modelo de Black-Scholes][
  Se tiene que
  $
    C_0 = S_0 op("N")(d_1) - K e^(-r T) op("N") (d_2)
  $<eq-BlackScholes-call>
  donde $"N"$ es la función de distribución de una $Normal(0,1)$
  $
    op("N")(x) := 1 / sqrt(2 pi) integral_(-oo)^x e^(-z^2/2) dif z
  $
  y
  $
    d_1 & := ( log(S_0/K) + ( r + sigma^2/2 ) T)/ (sigma sqrt(T)) \
    d_2 & := ( log(S_0/K) + ( r - sigma^2/2 ) T)/ (sigma sqrt(T)) = d_1 - sigma sqrt(T)
  $
]
Nótese que @eq-BlackScholes-call no involucra a $mu$.

#exercise[Precio de una _call_ europea a través de la medida libre de riesgo][
  Sea $X_T := log S_T / S_0 = (r - sigma^2/2)T + sigma W_T^QQ$
  + Comprobar que $X_T$ se distribuye respecto de $QQ$ como una normal $Normal(mu_T, sigma_T^2)$ donde $mu_T = (r - sigma^2/2)T$ y $sigma_T = sigma sqrt(T)$.
  + Deducir que
    $
      C_0
      //&= e^(-r T) EE^QQ [ (S_T - K)_+ ]
      // = e^(-r T) EE^QQ [(S_0 e^(X_t)- K)_+]
      //\
        & = e^(-r T) integral_(-oo)^(oo) (S_0 e^(x)-K)_+ phi(x; mu_T, sigma_T) dif x.
    $
    donde $phi(x; mu, sigma) = 1/sqrt(2 pi sigma^2) e^(-1/2 ((x-mu)/sigma)^2)$ es la función de densidad de una normal.

  + Sea $y = log K / S_0$. Descomponer esta integral en $(-oo,y]$ e $[y,+oo)$.

  + Reordenar términos para deducir @eq-BlackScholes-call.
]<ex-blackscholes-call-riskfreemeasure>

#exercise[Precio de una _call_ europea como límite del modelo binomial][
  Vamos a deducir @eq-BlackScholes-call como límite de @eq-arbol-call siguiendo a #cite(<hsiaBINOMIALOPTIONPRICING1983>, form: "prose").

  + Sea $J ~ "Binomial"(N,p)$. Observar que
    $
      op("B")(a; N, p) = PP(J >= a) = PP((J - mu_J) / sigma_J >= (a - mu_J)/sigma_J)
    $
    Nótese que $mu_J = p N$ y $sigma_J = sqrt(N p (1-p))$.

  + Tomar $u=e^(sigma sqrt(Delta t))$ y $d=e^(-sigma sqrt(Delta t))$. Usar el teorema central del límite para deducir que si $a^((N)), q^((N)), rho^((N))$ vienen dadas por el @thm-arbol-call entonces
  $
    op("B")(a^((N)); N, rho^((N))) -> op("N")(d_1) quad "y" quad op("B")(a^((N)); N, q^((N))) -> op("N")(d_2).
  $
  //#link("https://gregorygundersen.com/blog/2023/06/03/hsia-proof-black-scholes/")
]

Otra opción para deducir esta fórmula consiste en escribir el precio de una opción _call_ europea a partir de una Ecuación en Derivadas Parciales (EDP).

#exercise(breakable: true)[Precio de una _call_ europea mediante EDPs][
  Consideremos una cartera autofinanciada de la forma $C_t = theta_t^((1)) S_t + theta_t^((2)) B_t$. Supongamos además que su precio viene descrito como
  $
    C_t = u(t, S_t).
  $

  + Pasar al límite en @eq:arbol-autofinanciacion para deducir que la condición de autofinanciación se escribe
    $
      dif C_t = theta_t^((1)) dif S_t + theta_t^((2)) dif B_t.
    $

  + Usar la regla de la cadena de Itô para deducir que si $u$ es la solución de la famosa ecuación de Black-Scholes
    $
      cases(
        display((partial u)/(partial t) + 1/2 sigma^2 s^2 (partial^2 u)/(partial s^2) + r s (partial u)/(partial s)- r u = 0)
        & "para " t in [0,T] "y" s > 0,
        u(T,s) = (s - K)_+
      )
    $<eq-BlackScholes-PDE>

  + Buscar un cambio de variable que permita escribir $u$ en función de la solución de la ecuación de calor con dato inicial, y utilizar la solución fundamental de la ecuación del calor para resolver la ecuación para obtener una expresión integral.

  + Comparar con el @ex-blackscholes-call-riskfreemeasure.
]



== Volatilidad implícita

Es habitual denotar a @eq-BlackScholes-call mediante un nombre distinguido
$
  "Call"_"BS" (sigma,S_0, K,r,T) := S_0 op("N")(d_1) - K e^(-r T) op("N") (d_2).
$
En esta función $S_0, K, r, T$ son conocidos a la hora de hacer el contrato, pero $sigma$ es desconocido.
#theorem[][
  Dados $S_0, K, r, T$ fijos, la función
  $
    (0,oo) & ->  && (0,oo) \
     sigma & |-> && "Call"_"BS" (sigma,S_0, K,r,T)
  $
  es estrictamente creciente y, además,
  $ partial / (partial sigma) "Call"_"BS" (sigma,S_0, K,r,T) = S_0 sqrt(T) op("N")'(d_1) > 0. $
  Este valor es habitualmente conocido como _vega_ (que no es una letra griega) y se denota $nu$ (nu sí es una letra griega). En algunos contextos se utiliza el nombre kappa: $kappa$.
]

Además, es fácil ver que cuando $sigma -> oo$ se tiene $d_1 -> oo$ y $d_2 -> -oo$, mientras que cuando $sigma -> 0$
$
  d_1, d_2 -> cases(
    +oo & "si" S_0 > K e^(-r T),
    -oo & "si" S_0 < K e^(-r T),
  )
$
(y $d_1, d_2 -> 0$ si $S_0 = K e^(-r T)$). Por tanto, se tiene
$
  lim_(sigma -> oo) & "Call"_"BS" (sigma,S_0, K,r,T) = S_0 \
   lim_(sigma -> 0) & "Call"_"BS" (sigma,S_0, K,r,T) = (S_0 - K e^(-r T))_+.
$<eq-BlackScholes-call-limits-sigma>


A su inversa, cuando existe, se la conoce como _volatilidad implícita_
$
  sigma_"BS" (C_0, S_0, K, r, T)
  := cases(
    "si" C_0 in ((S_0 - K e^(-r T))_+, S_0),
    "único valor" sigma in (0,oo) "tal que",
    "Call"_"BS" (sigma,S_0, K,r,T) =C_0.
  )
$<eq-BlackScholes-impliedvol>
Este problema no tiene una solución analítica sencilla, y se han desarrollado diferentes métodos para resolverlo:
- Método de la bisección
- Método de Newton
- Let's be Rational

Es posible acceder a datos de mercado de estos valores, por ejemplo a través de Yahoo Finance. Tiene una API implementada en muchos lenguajes.
#raw(read("../scripts/yfinance-option.jl"), lang: "julia", block: true)
Aunque los datos de mayor "calidad" se obtienen de proveedores de pago.

Nótese en particular que estos datos hablan de bid y ask. Volvemos sobre la idea de que los _market makers_ no compran y venden las opciones al mismo precio, sino que se quedan una diferencia como beneficio.

Si tomamos, para un vencimiento fijo $T$, los diferentes precios reales de opciones call, encontraremos una curva, que no es muy descriptiva.
En la práctica, lo que se estudia es la curva de volatilidades implícitas. Ver @fig-BlackScholes-smiles.
#figure(
  placement: auto,
  image("../figures/gatheral-smiles.pdf"),
  caption: [Sonrisas de volatilidad implícita del SPX para distintos vencimientos. Tomada de #cite(<gatheralVolatilitySurfacePractitioners2006>, form: "prose")],
)<fig-BlackScholes-smiles>

Del mismo modo, si tomamos precios reales para diferentes $K$ y $T$, obtenemos una superficie de precios, que no es muy descriptiva.
En la práctica, lo que se estudia es la superficie de volatilidad implícita, que normalmente se llama simplemente _superficie de volatilidad_. Ver @fig-BlackScholes-surface.

#figure(
  placement: auto,
  image("../figures/gatheral-surface.pdf"),
  caption: [Superficie de volatilidad implícita del SPX. Tomada de #cite(<gatheralVolatilitySurfacePractitioners2006>, form: "prose")],
)<fig-BlackScholes-surface>

== Medida libre de riesgo en tiempo continuo

Siguiendo la idea del caso discreto, busquemos escribir para algún valor $nu$
$
  S_t = S_0 exp(nu t + sigma W^QQ_t)
$
con una nueva medida $QQ$.
Si intentamos buscar una versión continua de @eq-arbol-martingala, utilizando la fórmula de la esperanza de una log-normal
$
  S_0 & = EE^QQ [tilde(S)_t] = EE^QQ [ S_0 exp(-r t + nu t + sigma W^QQ_t) ] \
      & = S_0 exp(-r t + nu t + sigma^2/2 t)
$
De modo que despejamos $nu$ y tenemos precisamente que
$
  S_t = S_0 exp((r-sigma^2/2)t + sigma W_t^QQ).
$<eq-BlackScholes-St-Q>

Para construir $QQ$ el procedimiento consiste en observar que dado @eq-BlackScholes-St-P y @eq-BlackScholes-St-Q entonces
$
  W_t^QQ = (mu - r)/sigma t + W_t .
$
En términos diferenciales se tiene
$
  dif W_t^QQ = (mu - r)/sigma dif t + dif W_t.
$

La existencia de $QQ$ con esta propiedad se sigue del teorema de Girsanov, que no estudiaremos en este curso.

#theorem[Existencia de $QQ$ en el mercado de Black-Scholes][
  Existe una medida $QQ$ tal que se cumple @eq-BlackScholes-St-Q.
]

De nuevo, bajo la medida libre de riesgo $QQ$, la ecuación solo depende de $sigma$ y $r$.
Al igual que para árboles, de la versión continua de @eq-arbol-martingala se deduce que
$
  C_0 = e^(-r T) EE^QQ [(S_T - K)_+].
$<eq-BlackScholes-call-expectvalue>
No lo demostraremos rigurosamente.

#remark[
  + En el caso continuo se dice que $X_t$ es una martingala respecto a $PP$ si
    para todo $T>=t$ se tiene
    $
      X_t = EE^PP [X_T | cal(F)_t].
    $

  + Si $X_t$ es solución de @eq-Itodifferential donde $W_t$ es un movimiento browniano respecto a $PP$
    entonces $X$ es una martingala respecto a $PP$ si y solo si $A_t = 0$.

  + Usando cálculo de Itô, @eq-BlackScholes-St-Q es equivalente a que
    $
      dif tilde(S)_t = sigma tilde(S)_t dif W_t^QQ.
    $<eq-BlackScholes-SDEriskfree>
    Es decir que $QQ$ es una medida que hace a $tilde(S)_t$ una $QQ$-martingala. Por eso en ocasiones se la llama _medida martingala_.


  + Es interesante observar que @eq-BlackScholes-PDE y @eq-BlackScholes-SDEriskfree no involucran a $mu$, al igual que pasaba en el caso de árboles.
]



== Sistemas de activos. Correlación

Al igual que en el mercado discreto en tiempo, podemos tener sistemas de activos en cuyo caso el límite satisface ecuaciones
$
  dif S_t^((i)) = mu^((i)) S_t^((i)) dif t + sigma^((i)) S_t^((i)) dif W_t^((i))
$
cuya solución es
$
  log S_t^((i)) = log S_0^((i)) + (mu^((i)) - (sigma^((i)))^2/2) t + sigma^((i)) W_t^((i))
$
Cada activo está dirigido por su propio movimiento browniano, de modo que estamos ante un movimiento browniano multidimensional $W_t = (W_t^((i)))$, cuyas componentes pueden estar correlacionadas. Podemos pensar en medir
$
  corr(W_(t + h)^((i)) - W_t^((i)), W_(t+h)^((j)) - W_t^((j)))
  &= (EE[(W_(t + h)^((i)) - W_t^((i)))( W_(t+h)^((j)) - W_t^((j)))])/sqrt(var(W_(t+h)^((i)) - W_t^((i))) var(W_(t+h)^((j)) - W_t^((j))))
  \
  &= (EE[(W_(t + h)^((i)) - W_t^((i)))( W_(t+h)^((j)) - W_t^((j)))])/(h).
$
Si seguimos una construcción como la de Cox-Ross-Rubinstein, llegaremos a que esta cantidad es constante en $h$, y la podemos llamar $rho^((i j))$.
Para un browniano multidimensional asumimos que este valor es constante, y en términos de cálculo de Itô se denota
$
  dif W_t^((i)) dot.c dif W_t^((j)) := rho^((i j)) dif t.
$
Dado que
$
  log S_(t + h)^((i)) - log S_t^((i)) = (mu^((i)) - (sigma^((i)))^2/2) h + sigma^((i)) (W_(t+h)^((i)) - W_t^((i)))
$
La primera parte nos da el valor esperado. Así, deducimos que
$
  cov(log S_(t + h)^((i)) - log S_t^((i)), log S_(t + h)^((j)) - log S_t^((j))) = sigma^((i)) sigma^((j)) rho^((i j)) h.
$
Dado que $sigma^((i)) sqrt(h) = sqrt(var(log S_(t +h)^((i)) - log S_(t)^((i))))$ obtenemos
$
  rho^((i j)) = corr(log S_(t + h)^((i)) - log S_t^((i)), log S_(t + h)^((j)) - log S_t^((j))) .
$<eq-correlation-from-market-data>

Podemos deducir estos valores de datos de mercado.

Esta cantidad nos permite construir "carteras equilibradas" en las que el riesgo de que un activo baje se compensa con la subida de otro negativamente correlacionado. Existe toda una teoría de optimización de carteras, en la que no entraremos.

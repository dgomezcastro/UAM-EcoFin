// LTeX: language=es
#import "tema.typ": *

// Función de distribución de la normal estándar (Abramowitz–Stegun 26.2.17,
// error < 1e-7) y precio de Black–Scholes, para las gráficas.
#let _densidad(x) = calc.exp(-x * x / 2) / calc.sqrt(2 * calc.pi)
#let _Ncdf(x) = {
  if x < 0 { 1 - _Ncdf(-x) } else {
    let t = 1 / (1 + 0.2316419 * x)
    let poli = t * (0.319381530 + t * (-0.356563782 + t * (1.781477937 + t * (-1.821255978 + t * 1.330274429))))
    1 - _densidad(x) * poli
  }
}
#let _call-bs(S, K, r, s, T) = {
  let d1 = (calc.ln(S / K) + (r + s * s / 2) * T) / (s * calc.sqrt(T))
  let d2 = d1 - s * calc.sqrt(T)
  S * _Ncdf(d1) - K * calc.exp(-r * T) * _Ncdf(d2)
}

// Precio de la call en el árbol CRR con N = 2, ..., 100 pasos
// (S_0 = K = 100, r = 0.05, sigma = 0.2, T = 1), calculado con Python.
#let _crr = (
  9.541, 11.044, 9.971, 10.806, 10.126, 10.704, 10.205, 10.647, 10.253, 10.611, 10.286, 10.586, 10.309, 10.568, 10.327,
  10.554, 10.340, 10.543, 10.351, 10.534, 10.360, 10.527, 10.368, 10.521, 10.374, 10.516, 10.379, 10.511, 10.384,
  10.507, 10.388, 10.504, 10.392, 10.501, 10.395, 10.498, 10.398, 10.496, 10.401, 10.493, 10.403, 10.491, 10.405,
  10.490, 10.407, 10.488, 10.409, 10.486, 10.411, 10.485, 10.412, 10.484, 10.414, 10.483, 10.415, 10.481, 10.416,
  10.480, 10.417, 10.479, 10.418, 10.478, 10.419, 10.478, 10.420, 10.477, 10.421, 10.476, 10.422, 10.475, 10.423,
  10.475, 10.424, 10.474, 10.424, 10.473, 10.425, 10.473, 10.426, 10.472, 10.426, 10.472, 10.427, 10.471, 10.427,
  10.471, 10.428, 10.470, 10.428, 10.470, 10.429, 10.469, 10.429, 10.469, 10.430, 10.469, 10.430, 10.468, 10.431,
)

// Recuadro neutro con título (para comparar métodos en columnas).
#let _caja(titulo, cuerpo, color: azul) = block(
  width: 100%,
  fill: color.lighten(93%),
  stroke: (top: 2.5pt + color),
  inset: (x: 0.7em, top: 0.55em, bottom: 0.65em),
  radius: (bottom: 3pt),
  {
    text(size: 0.85em, fill: color.darken(15%), weight: "medium", titulo)
    v(0.3em)
    set par(justify: false)
    cuerpo
  },
)

#let _nodo(j, i) = {
  let k = j - i
  let fu = if i == 0 { none } else if i == 1 { $u$ } else { $u^#i$ }
  let fd = if k == 0 { none } else if k == 1 { $d$ } else { $d^#k$ }
  $#fu #fd S_0$
}

= El modelo de Black-Scholes

#notebook("binomial-tree-call-limit.jl")[El precio de _calls_ europeas como límite del árbol binomial]

// ===========================================================================
== Del árbol binomial al tiempo continuo
// ===========================================================================

=== ¿Dónde estamos?

*Semanas 8–10.* Árbol binomial de $N$ pasos: $S_(t + Delta t) in {u S_t, d S_t}$ y
$
  C_0 = e^(-r T) EE^QQ [(S_T - K)_+].
$

*Semanas 11–13.* Movimiento browniano, cálculo de Itô y el browniano geométrico
$
  dif S_t = S_t (mu dif t + sigma dif W_t) quad ==> quad S_t = S_0 exp((mu - sigma^2 / 2) t + sigma W_t).
$

#pause

#destacado[¿Es el browniano geométrico el límite de los árboles cuando $Delta t -> 0$? \
  Y si lo es, ¿a qué converge el precio de la _call_?]

=== Árboles con paso $Delta t$

#grid(
  columns: (1fr, 1.15fr),
  gutter: 1.5em,
  align: horizon,
  arbol-binomial(3, _nodo, sube: $p$, baja: $1 - p$, dx: 2.4, dy: 1.25),
  [
    Fijamos $T$ y $N$ pasos: $Delta t = T \/ N$.

    Ahora $u = u^((Delta t))$ y $d = d^((Delta t))$ *dependen* de $Delta t$.

    Interpolación constante a trozos:
    $
      S_t^((Delta t)) := S_(n Delta t)^((Delta t)) quad "si" n Delta t <= t < (n + 1) Delta t.
    $
  ],
)

#pause

#destacado[¿Cómo deben depender $u$ y $d$ de $Delta t$ para que haya un límite no trivial?]

=== Límite de árboles binomiales

#teorema[Límite cuando $Delta t -> 0$][
  Sea $p = 1\/2$ y supongamos que podemos escribir
  $
    log u^((Delta t)) = nu^((Delta t)) + sigma^((Delta t)), quad
    log d^((Delta t)) = nu^((Delta t)) - sigma^((Delta t)),
  $
  de modo que existen los límites
  $
    nu := lim_(Delta t -> 0) nu^((Delta t)) / (Delta t), quad quad
    sigma := lim_(Delta t -> 0) sigma^((Delta t)) / sqrt(Delta t).
  $
  Entonces $S_t^((Delta t)) ->^d S_t = S_0 exp(nu t + sigma W_t)$, con $W_t$ un movimiento browniano.
]

Con la convención $nu = mu - sigma^2 \/ 2$: es el *browniano geométrico* de la semana 13.

=== Demostración (I): logaritmos

Para $t in (Delta t) NN$,
$
  S_(t + Delta t)^((Delta t)) = S_t^((Delta t)) R_t^((Delta t)), quad
  R_t^((Delta t)) = cases(u & "con probabilidad" p, d & "con probabilidad" 1 - p).
$

#pause

Tomando logaritmos, el producto se convierte en una *suma*:
$
  log S_(n Delta t)^((Delta t)) = log S_0 + sum_(k = 1)^n log R_(k Delta t)^((Delta t)).
$

#pause

Separamos una parte determinista y un paseo aleatorio:
$
  log R_(k Delta t)^((Delta t)) = nu^((Delta t)) + sigma^((Delta t)) xi_k, quad xi_k = plus.minus 1 "i.i.d."
$

=== Demostración (II): paso al límite

$
  log S_(n Delta t)^((Delta t)) = log S_0 + n nu^((Delta t)) + sigma^((Delta t)) sum_(k = 1)^n xi_k.
$

Con $t = n Delta t$ fijo y $Delta t -> 0$:
$
  n nu^((Delta t)) & = t dot nu^((Delta t)) / (Delta t) -> nu t, \
  sigma^((Delta t)) sum_(k = 1)^n xi_k & = sigma^((Delta t)) / sqrt(Delta t) dot underbrace(sqrt(Delta t) sum_(k = 1)^(t \/ Delta t) xi_k, ->^d W_t " (Donsker)") ->^d sigma W_t.
$

#pause

$
  log S_t^((Delta t)) ->^d log S_0 + nu t + sigma W_t
  quad ==> quad
  S_t = S_0 exp(nu t + sigma W_t).
$

Además $log S_(t + Delta t) - log S_t = nu Delta t + sigma (W_(t + Delta t) - W_t)$: incrementos normales e independientes.

=== ¿Y si $p != 1\/2$?

Ahora $EE[xi_k] = 2 p - 1$ y $var(xi_k) = 4 p (1 - p)$.

- Si $p != 1\/2$ es *fijo*, la media de $sigma^((Delta t)) sum_(k = 1)^n xi_k$ es
  $
    sigma^((Delta t)) / sqrt(Delta t) dot (2 p - 1) / sqrt(Delta t) dot t -> plus.minus oo.
  $
  No hay límite.

#pause

- Si $p = p^((Delta t))$ con $(2 p - 1) \/ sqrt(Delta t) -> theta$, entonces $4 p (1 - p) -> 1$ y
  $
    sigma^((Delta t)) sum_(k = 1)^n xi_k ->^d sigma theta t + sigma W_t.
  $

#destacado[$S_t = S_0 exp(kappa t + sigma W_t)$ con $kappa = nu + sigma theta$.]

=== El modelo de Cox–Ross–Rubinstein

$nu^((Delta t)) = 0$ y $sigma^((Delta t)) = sigma sqrt(Delta t)$:
#destacado[$ u = e^(sigma sqrt(Delta t)), quad quad d = e^(-sigma sqrt(Delta t)) = 1 / u. $]

- Árbol *centrado*: $u d = 1$, el nodo central vale siempre $S_0$.
- Solo se ajusta la volatilidad $sigma$; la tendencia la aporta la probabilidad.

#pause

Bajo la medida de riesgo neutro $q = (e^(r Delta t) - d) \/ (u - d)$, que *depende* de $Delta t$:
$
  q = 1 / 2 + (r - sigma^2 \/ 2) / (2 sigma) sqrt(Delta t) + O(Delta t).
$
Es el caso $p^((Delta t)) -> 1\/2$ de la diapositiva anterior.

=== Ejercicio: el árbol CRR bajo $QQ$

#ejercicio[
  Sea $u = e^(sigma sqrt(Delta t))$, $d = 1\/u$.
  + Desarrollar por Taylor el numerador y el denominador de $q$ para obtener la expresión anterior.
  + Deducir que, bajo $QQ$, el límite del árbol es $S_t = S_0 exp((r - sigma^2 \/ 2) t + sigma W_t)$.
]

#pause

*Solución.*
$
  e^(r Delta t) - e^(-sigma sqrt(Delta t)) = sigma sqrt(Delta t) + (r - sigma^2 / 2) Delta t + O((Delta t)^(3\/2)), quad
  u - d = 2 sigma sqrt(Delta t) + O((Delta t)^(3\/2)).
$
Luego $(2 q - 1) \/ sqrt(Delta t) -> theta = (r - sigma^2 \/ 2) \/ sigma$ y $kappa = 0 + sigma theta = r - sigma^2 \/ 2$.

=== El modelo de Jarrow–Rudd

$nu^((Delta t)) = (r - sigma^2 \/ 2) Delta t$ y $sigma^((Delta t)) = sigma sqrt(Delta t)$:
#destacado[$
  u = e^((r - sigma^2 \/ 2) Delta t + sigma sqrt(Delta t)), quad quad
  d = e^((r - sigma^2 \/ 2) Delta t - sigma sqrt(Delta t)).
$]

- La tendencia está en $u$ y $d$; ahora $q = 1\/2 + O((Delta t)^(3\/2))$.
- Con $p = 1\/2$ el teorema da directamente
  $
    S_t = S_0 exp((r - sigma^2 / 2) t + sigma W_t).
  $

#observacion[Esta representación, con $W_t$ un browniano *bajo* $QQ$, será la clave de la semana que viene.]

=== Ejemplo: los parámetros de los árboles

#ejemplo[$sigma = 0.2$, $r = 0.05$ (anuales). Comparamos ambos árboles.]

#align(center, table(
  columns: 7,
  align: (left, center, center, center, center, center, center),
  table.header[][$Delta t$][$u$][$d$][$q$][$e^(r Delta t)$][$1\/2 + (r - sigma^2\/2) sqrt(Delta t) \/ (2 sigma)$],
  [CRR], [$1\/12$], [$1.05943$], [$0.94390$], [$0.52171$], [$1.00418$], [$0.52165$],
  [JR], [$1\/12$], [$1.06209$], [$0.94626$], [$0.50001$], [$1.00418$], [],
  [CRR], [$0.01$], [$1.02020$], [$0.98020$], [$0.50750$], [$1.00050$], [$0.50750$],
  [JR], [$0.01$], [$1.02051$], [$0.98049$], [$0.50000$], [$1.00050$], [],
))

- En ambos casos $d < e^(r Delta t) < u$: no hay arbitraje.
- La aproximación de Taylor de $q$ en CRR es excelente ya con $Delta t = 1\/12$.

=== ¿Son log-normales los precios reales?

Si el modelo es correcto, los incrementos del log-precio
$
  X_k = log S_(t_k + Delta t) - log S_(t_k) = nu Delta t + sigma (W_(t_k + Delta t) - W_(t_k))
$
son *independientes* y con la *misma* distribución $Normal(nu Delta t, sigma^2 Delta t)$.

#pause

Lo comprobamos con datos semanales del S&P 500 ($Delta t = 1$ semana):

+ Descargar los precios de cierre $S_(t_k)$ y calcular los $X_k$.
+ Estimar $hat(mu) = 1/N sum X_k$ y $hat(sigma)^2 = 1 / (N - 1) sum (X_k - hat(mu))^2$.
+ Comparar el histograma de los $X_k$ con la densidad de $Normal(hat(mu), hat(sigma)^2)$.

La volatilidad anual se estima como $sigma approx hat(sigma) \/ sqrt(Delta t)$, con $Delta t = 1\/52$.

=== Datos del S&P 500

#grid(
  columns: (1.45fr, 1fr),
  gutter: 1em,
  align: horizon,
  image("../apuntes/figures/lognormality.pdf", height: 80%),
  [
    #set text(size: 0.85em)
    #set par(justify: false)
    - $S_t$ crece de forma aproximadamente exponencial: $log S_t$ es casi lineal más ruido.
    - Los incrementos fluctúan en torno a $0$, con amplitud parecida en todo el periodo…
    - …salvo episodios de mucha agitación.
    - El histograma se parece mucho a la normal ajustada, pero las *colas* son más pesadas: hay caídas mayores de lo que la normal predice.
  ],
)

#nota[Datos semanales del SPX (Yahoo Finance). Figura de las notas, generada con `apuntes/scripts/lognormality.jl`.]

=== El código

#text(size: 1.2em)[```julia
using YFinance, DataFrames, Plots, LaTeXStrings
prices = get_prices("^SPX", range="max", interval="1wk")
logSt = log.(prices["close"])
ΔlogSt = logSt[2:end] - logSt[1:end-1]      # incrementos X_k
μ̂ = sum(ΔlogSt) / length(ΔlogSt)
σ̂ = sqrt(sum((ΔlogSt .- μ̂) .^ 2) / (length(ΔlogSt) - 1))
histogram(ΔlogSt, normalize=:pdf)
plot!(x -> exp(-((x - μ̂) / σ̂)^2 / 2) / (sqrt(2π) * σ̂))
```]

#notebook("log-normality.jl")[Comprobando la log-normalidad en datos de mercado (semana 1)]

#v(0.3em)
*Para casa:* repetir con el Euro Stoxx 50 (`^STOXX50E`) y con $Delta t$ = 1 día y 1 mes.

=== Resumen

- Con $log u, log d = nu^((Delta t)) plus.minus sigma^((Delta t))$, $nu^((Delta t)) approx nu Delta t$ y $sigma^((Delta t)) approx sigma sqrt(Delta t)$, el árbol converge al *browniano geométrico*.
- La escala clave: la volatilidad de un paso es proporcional a $sqrt(Delta t)$.
- CRR: $u = e^(sigma sqrt(Delta t))$, $d = 1\/u$. Jarrow–Rudd: tendencia $(r - sigma^2\/2) Delta t$ en $u$ y $d$.
- Bajo $QQ$, ambos llevan a $S_t = S_0 exp((r - sigma^2 \/ 2) t + sigma W_t)$.
- Los datos reales son *aproximadamente* log-normales (colas más pesadas).

#focus-slide[
  El árbol converge al browniano geométrico. \
  ¿A qué converge el precio de la _call_? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: la fórmula de Black–Scholes.]
]

// ===========================================================================
== La fórmula de Black–Scholes
// ===========================================================================

=== Recordatorio: la _call_ en el árbol

En el árbol de $N$ pasos ($T = N Delta t$), si $u^N S_0 > K$:
$
  C_0 = S_0 op("B")(a; N, rho) - K e^(-r T) op("B")(a; N, q),
$
donde
$
  a = ceil((log(K \/ S_0) - N log d) / (log u - log d)), quad
  q = (e^(r Delta t) - d) / (u - d), quad
  rho = e^(-r Delta t) u q,
$
$
  op("B")(a; N, p) = sum_(j = a)^N binom(N, j) p^j (1 - p)^(N - j) = PP("Bin"(N, p) >= a).
$

#pause

#destacado[Una diferencia de dos probabilidades binomiales. En el límite: dos probabilidades *normales*.]

=== La fórmula de Black–Scholes

#teorema[Precio de una _call_ europea][
  $
    C_0 = S_0 op("N")(d_1) - K e^(-r T) op("N")(d_2),
  $
  donde $op("N")(x) = 1 / sqrt(2 pi) integral_(-oo)^x e^(-z^2 \/ 2) dif z$ es la distribución de $Normal(0, 1)$ y
  $
    d_1 = (log(S_0 \/ K) + (r + sigma^2 \/ 2) T) / (sigma sqrt(T)), quad quad
    d_2 = (log(S_0 \/ K) + (r - sigma^2 \/ 2) T) / (sigma sqrt(T)) = d_1 - sigma sqrt(T).
  $
]

#pause

#destacado[La fórmula *no* depende de $mu$, la tendencia real del activo.]

Como en los árboles, donde el precio no dependía de $p$.

=== Ejemplo numérico

#ejemplo[$S_0 = 100$, $K = 100$, $r = 0.05$, $sigma = 0.2$, $T = 1$ año.]

$
  d_1 = (log 1 + (0.05 + 0.02) dot 1) / (0.2 dot 1) = 0.35, quad quad
  d_2 = 0.35 - 0.2 = 0.15.
$

#pause

$
  op("N")(0.35) approx 0.6368, quad op("N")(0.15) approx 0.5596, quad K e^(-r T) = 100 e^(-0.05) approx 95.123.
$

#pause

$
  C_0 approx 100 dot 0.6368 - 95.123 dot 0.5596 approx 63.68 - 53.23 = 10.45.
$

#pause

Por la paridad _put_-_call_, $P_0 = C_0 - S_0 + K e^(-r T) approx 10.45 - 100 + 95.12 = 5.57$.

=== Tres caminos hacia la fórmula

#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 1em,
  _caja[Vía 1: riesgo neutro][
    $C_0 = e^(-r T) EE^QQ [(S_T - K)_+]$ con $S_T$ log-normal.

    Una integral gaussiana.

    #text(fill: gris)[Hoy, completa.]
  ],
  _caja(color: acento)[Vía 2: límite del árbol][
    $op("B")(a; N, rho) -> op("N")(d_1)$, $op("B")(a; N, q) -> op("N")(d_2)$.

    Teorema central del límite.

    #text(fill: gris)[Hoy, las cuentas.]
  ],
  _caja(color: verde)[Vía 3: una EDP][
    Cartera autofinanciada + Itô $=>$ EDP de Black–Scholes.

    Ecuación del calor.

    #text(fill: gris)[Hoy, esbozo.]
  ],
)

#v(0.5em)

#destacado[Tres razonamientos distintos, *el mismo* precio: señal de que el modelo es coherente.]

=== Vía 1: planteamiento

Bajo $QQ$: $S_T = S_0 e^(X_T)$ con
$
  X_T = (r - sigma^2 / 2) T + sigma W_T^QQ ~ Normal(mu_T, sigma_T^2), quad mu_T = (r - sigma^2 / 2) T, quad sigma_T = sigma sqrt(T).
$

#pause

Con $phi(x; mu, s) = 1 / sqrt(2 pi s^2) e^(-(x - mu)^2 \/ (2 s^2))$ la densidad normal:
$
  C_0 = e^(-r T) integral_(-oo)^oo (S_0 e^x - K)_+ phi(x; mu_T, sigma_T) dif x.
$

#pause

Si $y = log(K \/ S_0)$, el integrando se anula para $x <= y$:
$
  C_0 = underbrace(e^(-r T) S_0 integral_y^oo e^x phi(x; mu_T, sigma_T) dif x, I_1)
  - underbrace(e^(-r T) K integral_y^oo phi(x; mu_T, sigma_T) dif x, I_2).
$

=== Vía 1: el término en $K$

$
  integral_y^oo phi(x; mu_T, sigma_T) dif x = QQ(X_T > y) = 1 - op("N")((y - mu_T) / sigma_T) = op("N")((mu_T - y) / sigma_T).
$

#pause

Y
$
  (mu_T - y) / sigma_T = (log(S_0 \/ K) + (r - sigma^2 \/ 2) T) / (sigma sqrt(T)) = d_2.
$

#pause

#destacado[$ I_2 = K e^(-r T) op("N")(d_2), quad quad op("N")(d_2) = QQ(S_T > K). $]

$op("N")(d_2)$ es la probabilidad (de riesgo neutro) de que la _call_ se ejerza.

=== Vía 1: el término en $S_0$

Completamos el cuadrado en el exponente:
$
  x - (x - mu)^2 / (2 s^2) = mu + s^2 / 2 - (x - mu - s^2)^2 / (2 s^2)
  quad ==> quad
  e^x phi(x; mu, s) = e^(mu + s^2 \/ 2) phi(x; mu + s^2, s).
$

#pause

Como $mu_T + sigma_T^2 \/ 2 = r T$ y $mu_T + sigma_T^2 = (r + sigma^2 \/ 2) T$:
$
  I_1 = e^(-r T) S_0 e^(r T) integral_y^oo phi(x; mu_T + sigma_T^2, sigma_T) dif x
  = S_0 op("N")((mu_T + sigma_T^2 - y) / sigma_T) = S_0 op("N")(d_1).
$

#pause

#destacado[$ C_0 = I_1 - I_2 = S_0 op("N")(d_1) - K e^(-r T) op("N")(d_2). $]

=== Vía 2: límite del árbol (Hsia, 1983)

#ejercicio[
  + Si $J ~ "Bin"(N, p)$, $mu_J = N p$, $sigma_J = sqrt(N p (1 - p))$, observar que
    $
      op("B")(a; N, p) = PP(J >= a) = PP((J - mu_J) / sigma_J >= (a - mu_J) / sigma_J).
    $
  + Con $u = e^(sigma sqrt(Delta t))$, $d = e^(-sigma sqrt(Delta t))$, usar el TCL para deducir que $op("B")(a; N, rho) -> op("N")(d_1)$ y $op("B")(a; N, q) -> op("N")(d_2)$.
]

#pause

*Idea.* Por el TCL, $op("B")(a; N, p) approx 1 - op("N")((a - mu_J) \/ sigma_J) = op("N")((N p - a) \/ sigma_J)$.

Basta ver que $(N q - a) \/ sqrt(N q (1 - q)) -> d_2$ (y lo mismo con $rho$ y $d_1$).

=== Vía 2: las cuentas

Con $Delta t = T \/ N$ y $log u = -log d = sigma sqrt(Delta t)$:
$
  a = (log(K \/ S_0) + N sigma sqrt(Delta t)) / (2 sigma sqrt(Delta t)) + O(1), quad
  q = 1 / 2 + (r - sigma^2 \/ 2) / (2 sigma) sqrt(Delta t) + O(Delta t).
$

#pause

$
  N q - a = (log(S_0 \/ K) + (r - sigma^2 \/ 2) T) / (2 sigma sqrt(Delta t)) + O(1), quad
  sqrt(N q (1 - q)) approx sqrt(N) / 2 = sqrt(T) / (2 sqrt(Delta t)).
$

#pause

$
  (N q - a) / sqrt(N q (1 - q)) -> (log(S_0 \/ K) + (r - sigma^2 \/ 2) T) / (sigma sqrt(T)) = d_2.
$

Con $rho = e^(-r Delta t) u q = 1\/2 + (r + sigma^2\/2) sqrt(Delta t) \/ (2 sigma) + O(Delta t)$ sale $d_1$.

#nota[Rigurosamente: TCL para sucesiones con $p$ dependiente de $N$ (Lindeberg o Berry–Esseen).]

=== Convergencia numérica

#grid(
  columns: (1.6fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  grafica(
    width: 12.5cm,
    height: 6.5cm,
    xlabel: [$N$ (pasos)],
    ylabel: $C_0$,
    legend: (position: bottom + right),
    lq.plot(range(2, 101), _crr, mark: "o", mark-size: 2.5pt, stroke: 0.5pt, label: [CRR]),
    lq.hlines(10.4506, stroke: (paint: acento, thickness: 1.2pt, dash: "dashed"), label: [Black–Scholes]),
  ),
  [
    #set text(size: 0.85em)
    $S_0 = K = 100$, $r = 0.05$, $sigma = 0.2$, $T = 1$.
    #table(
      columns: 2,
      align: (right, right),
      table.header[$N$][$C_0^((N))$],
      [$10$], [$10.2534$],
      [$100$], [$10.4306$],
      [$1000$], [$10.4486$],
      [BS], [$10.4506$],
    )
  ],
)

El error es $O(1\/N)$, pero *oscila* entre $N$ par e impar.

#notebook("binomial-tree-call-limit.jl")[El precio de _calls_ europeas como límite del árbol binomial]

=== Vía 3: la EDP de Black–Scholes

Si el precio de la _call_ en tiempo $t$ es $C_t = u(t, S_t)$, la semana que viene veremos (cartera autofinanciada + Itô) que
$
  cases(
    display((partial u) / (partial t) + 1 / 2 sigma^2 s^2 (partial^2 u) / (partial s^2) + r s (partial u) / (partial s) - r u = 0) & quad t in [0, T] "y" s > 0,
    u(T, s) = (s - K)_+,
  )
$
y $C_0 = u(0, S_0)$.

- Es una EDP *parabólica hacia atrás*: el dato está en $t = T$.
- Tampoco aparece $mu$.

#pause

#destacado[Idea: con un cambio de variables se convierte en la *ecuación del calor*.]

=== Vía 3: cambio de variables

*Paso 1.* $x = log s$, $tau = T - t$, $U(tau, x) = u(T - tau, e^x)$. Como $s u_s = U_x$ y $s^2 u_(s s) = U_(x x) - U_x$:
$
  U_tau = sigma^2 / 2 U_(x x) + (r - sigma^2 / 2) U_x - r U, quad U(0, x) = (e^x - K)_+.
$

#pause

*Paso 2.* Quitamos el descuento y el transporte: $U(tau, x) = e^(-r tau) V(tau, x + (r - sigma^2 \/ 2) tau)$. Entonces
$
  V_tau = sigma^2 / 2 V_(y y), quad V(0, y) = (e^y - K)_+.
$

#pause

*Paso 3.* Solución fundamental de la ecuación del calor:
$
  V(tau, y) = integral_(-oo)^oo (e^z - K)_+ phi(z; y, sigma sqrt(tau)) dif z.
$

=== Vía 3: de vuelta a la vía 1

Deshaciendo los cambios, con $tau = T$:
$
  C_0 = u(0, S_0) = e^(-r T) V(T, log S_0 + mu_T)
  = e^(-r T) integral_(-oo)^oo (e^z - K)_+ phi(z; log S_0 + mu_T, sigma_T) dif z.
$

#pause

Con $z = log S_0 + x$:
$
  C_0 = e^(-r T) integral_(-oo)^oo (S_0 e^x - K)_+ phi(x; mu_T, sigma_T) dif x,
$
*exactamente* la integral de la vía 1.

#observacion[La solución fundamental del calor es la densidad de $sigma W_tau$: la EDP y la esperanza bajo $QQ$ son dos caras de la misma moneda (fórmula de Feynman–Kac).]

=== Resumen

#destacado[$ C_0 = S_0 op("N")(d_1) - K e^(-r T) op("N")(d_2), quad d_(1,2) = (log(S_0 \/ K) + (r plus.minus sigma^2 \/ 2) T) / (sigma sqrt(T)). $]

- Vía 1: esperanza bajo $QQ$ y completar el cuadrado.
- Vía 2: límite del árbol binomial por el TCL (Hsia).
- Vía 3: EDP de Black–Scholes $->$ ecuación del calor.
- El precio no depende de $mu$; $op("N")(d_2) = QQ(S_T > K)$.

#focus-slide[
  En la fórmula todo se observa en el mercado… \
  salvo $sigma$. ¿Cómo la elegimos? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: la volatilidad implícita.]
]

// ===========================================================================
== Volatilidad implícita
// ===========================================================================

=== ¿Qué se observa y qué no?

$
  "Call"_"BS" (sigma, S_0, K, r, T) := S_0 op("N")(d_1) - K e^(-r T) op("N")(d_2).
$

- $S_0$, $K$, $r$, $T$: conocidos al firmar el contrato.
- $sigma$: *desconocida*.

#pause

Dos maneras de obtener $sigma$:

+ *Volatilidad histórica:* estimarla con datos pasados, $sigma approx hat(sigma) \/ sqrt(Delta t)$ (clase 1).
+ *Volatilidad implícita:* leerla de los precios de las opciones que cotizan en el mercado.

#pause

#destacado[El mercado cotiza precios $C_0$; los operadores hablan en volatilidades $sigma$.]

=== El precio en función de $sigma$

#grid(
  columns: (1.75fr, 1fr),
  gutter: 1em,
  align: horizon,
  {
    let ss = lq.linspace(0.02, 5, num: 150)
    grafica(
      width: 11cm,
      height: 7.5cm,
      xlabel: $sigma$,
      ylabel: $"Call"_"BS"$,
      ylim: (0, 106),
      lq.plot(ss, ss.map(s => _call-bs(100, 100, 0.05, s, 1)), mark: none, stroke: 1.5pt, label: $K = 100$),
      lq.plot(ss, ss.map(s => _call-bs(100, 120, 0.05, s, 1)), mark: none, stroke: 1.5pt, label: $K = 120$),
      lq.hlines(100, stroke: (paint: gris, dash: "dashed"), label: $S_0$),
      lq.hlines(4.877, stroke: (paint: verde, dash: "dotted", thickness: 1pt), label: $S_0 - K e^(-r T)$),
    )
  },
  [
    #set text(size: 0.9em)
    $S_0 = 100$, $r = 0.05$, $T = 1$.

    - Estrictamente *creciente* en $sigma$: más volatilidad, opción más cara.
    - Tiende a $S_0$ si $sigma -> oo$.
    - Si $sigma -> 0$: a $S_0 - K e^(-r T) approx 4.88$ con $K = 100$, y a $0$ con $K = 120$.
  ],
)

=== Monotonía: la vega

#teorema[
  Fijados $S_0, K, r, T$, la función $sigma |-> "Call"_"BS" (sigma, S_0, K, r, T)$ es estrictamente creciente en $(0, oo)$:
  $
    (partial) / (partial sigma) "Call"_"BS" (sigma, S_0, K, r, T) = S_0 sqrt(T) op("N")'(d_1) > 0.
  $
]

Esta derivada se llama _vega_ (que no es una letra griega) y se denota $nu$ (que sí lo es). A veces se usa $kappa$.

#pause

#ejemplo[Con $S_0 = K = 100$, $r = 0.05$, $sigma = 0.2$, $T = 1$: $nu = 100 dot op("N")'(0.35) approx 100 dot 0.3752 = 37.52$. Subir $sigma$ un punto ($0.01$) encarece la _call_ unos $0.38$.]

=== Demostración

#lema[$S_0 op("N")'(d_1) = K e^(-r T) op("N")'(d_2)$.]

#demostracion[
  $
    (op("N")'(d_1)) / (op("N")'(d_2)) = e^(-(d_1^2 - d_2^2) \/ 2) = e^(-(d_1 - d_2)(d_1 + d_2) \/ 2)
    = e^(-log(S_0 \/ K) - r T) = (K e^(-r T)) / S_0.
  $
]

#pause

Derivando con la regla de la cadena y usando el lema:
$
  (partial C) / (partial sigma)
  = S_0 op("N")'(d_1) (partial d_1) / (partial sigma) - K e^(-r T) op("N")'(d_2) (partial d_2) / (partial sigma)
  = S_0 op("N")'(d_1) underbrace(((partial d_1) / (partial sigma) - (partial d_2) / (partial sigma)), = sqrt(T)).
$


=== Límites cuando $sigma -> 0$ y $sigma -> oo$

Si $sigma -> oo$: $d_1 -> +oo$ y $d_2 -> -oo$, luego
$
  lim_(sigma -> oo) "Call"_"BS" = S_0.
$

#pause

Si $sigma -> 0$: el signo de $d_1, d_2$ es el de $log(S_0 \/ K) + r T$, es decir, el de $S_0 - K e^(-r T)$:
$
  d_1, d_2 -> cases(+oo & "si" S_0 > K e^(-r T), -oo & "si" S_0 < K e^(-r T))
  quad ==> quad
  lim_(sigma -> 0) "Call"_"BS" = (S_0 - K e^(-r T))_+.
$

#pause

#observacion[Con $sigma = 0$ el activo es determinista, $S_T = S_0 e^(r T)$, y la _call_ vale #box($e^(-r T) (S_0 e^(r T) - K)_+ = (S_0 - K e^(-r T))_+$).]

=== Volatilidad implícita

#definicion[Volatilidad implícita][
  Si $C_0 in ((S_0 - K e^(-r T))_+, S_0)$, se define $sigma_"BS" (C_0, S_0, K, r, T)$ como el *único* $sigma in (0, oo)$ tal que
  $
    "Call"_"BS" (sigma, S_0, K, r, T) = C_0.
  $
]

#pause

- *Existe* por el teorema de Bolzano: la función es continua y recorre todo el intervalo entre sus límites.
- Es *única* porque la función es estrictamente creciente.

#pause

#destacado[$sigma_"BS"$ es la volatilidad que hay que poner en Black–Scholes para obtener el precio de mercado.]

=== Ejercicio: cotas de no arbitraje

#ejercicio[
  Demostrar que si el precio de mercado de la _call_ cumple $C_0 >= S_0$ o $C_0 <= (S_0 - K e^(-r T))_+$, hay arbitraje. Por tanto, la volatilidad implícita existe siempre que no haya arbitraje.
]

#pause

*Solución.*
- $C_0 >= S_0$: vender la _call_ y comprar la acción. Hoy $C_0 - S_0 >= 0$; en $T$, #box($S_T - (S_T - K)_+ = min(S_T, K) > 0$).
- $C_0 <= S_0 - K e^(-r T)$: comprar la _call_, vender en corto la acción y prestar $K e^(-r T)$. Hoy $>= 0$; en $T$, $(S_T - K)_+ - S_T + K = (K - S_T)_+ >= 0$, y $> 0$ si $S_T < K$.
- $C_0 <= 0$: comprar la _call_; su pago es $>= 0$, y $> 0$ con probabilidad positiva.

=== Cálculo numérico

No hay fórmula cerrada para $sigma_"BS"$: resolvemos $f(sigma) = "Call"_"BS" (sigma) - C_0 = 0$.

#grid(
  columns: (1fr, 1fr),
  gutter: 1.2em,
  _caja[Bisección][
    Partimos de $[a, b]$ con $f(a) < 0 < f(b)$. Tomamos $m = (a + b) \/ 2$ y nos quedamos con la mitad donde $f$ cambia de signo.

    Robusto pero lento: gana un bit por iteración.
  ],
  _caja(color: acento)[Newton][
    $
      sigma_(k + 1) = sigma_k - ("Call"_"BS" (sigma_k) - C_0) / nu(sigma_k).
    $
    Usa la vega. Muy rápido (convergencia cuadrática) si $sigma_0$ es razonable.
  ],
)

*Let's be Rational* (P. Jäckel): método moderno, a precisión de máquina en dos iteraciones.

=== Ejemplo: volatilidad implícita

#ejemplo[$S_0 = K = 100$, $r = 0.05$, $T = 1$. El mercado cotiza la _call_ a $C_0 = 12$. ¿Cuál es $sigma_"BS"$?]

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  [
    *Newton* desde $sigma_0 = 0.2$:
    #table(
      columns: 4,
      align: right,
      table.header[$k$][$sigma_k$][$"Call"_"BS"$][$nu$],
      [$0$], [$0.2$], [$10.4506$], [$37.52$],
      [$1$], [$0.241291$], [$12.0066$], [$37.81$],
      [$2$], [$0.241117$], [$12.0000$], [],
    )
  ],
  [
    *Bisección* en $[0.01, 1]$:
    #table(
      columns: 3,
      align: right,
      table.header[$k$][$m$][$"Call"_"BS" (m)$],
      [$0$], [$0.505$], [$21.98$],
      [$1$], [$0.2575$], [$12.62$],
      [$2$], [$0.1338$], [$8.00$],
      [$7$], [$0.2382$], [$11.89$],
    )
  ],
)

$sigma_"BS" approx 24.11 %$. Newton: 2 pasos. Bisección: tras 8 pasos, solo $sigma_"BS" in [0.238, 0.242]$.

=== Datos de mercado

Yahoo Finance ofrece los precios de opciones (con API en muchos lenguajes):

#text(size: 1.2em)[```julia
using YFinance, DataFrames
op = get_Options("^SPX")
DataFrame(op["calls"])
```]

Para cada _strike_ y vencimiento obtenemos, entre otras, las columnas `strike`, `lastPrice`, `bid`, `ask`, `impliedVolatility` y `expiration`.

#pause

- Los datos de más «calidad» se obtienen de proveedores de pago.
- En `apuntes/scripts/implied-vol-surface.jl` se dibuja la volatilidad implícita frente a $K \/ S_0$ y $T$.

=== _Bid_ y _ask_

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  [
    - *_Bid_*: precio al que el _market maker_ *compra*.
    - *_Ask_*: precio al que *vende*.
    - _Bid_ $<$ _ask_: la diferencia (_spread_) es su beneficio.

    #pause

    Rompe la hipótesis de la semana 5 («se compra y vende al mismo precio»).

    Por la monotonía, cada precio da su volatilidad: $sigma_"bid" < sigma_"ask"$.
  ],
  destacado[
    $
      C^"bid" < C^"ask"
      quad ==> \
      sigma_"BS" (C^"bid") < sigma_"BS" (C^"ask")
    $
    A menudo se usa el precio medio $(C^"bid" + C^"ask") \/ 2$.
  ],
)

=== Sonrisas de volatilidad

#grid(
  columns: (auto, 1fr),
  gutter: 1.5em,
  align: horizon,
  box(clip: true, height: 11.9cm, align(top, image("../apuntes/figures/gatheral-smiles.pdf", height: 13.6cm))),
  [
    Para cada vencimiento $T$, la curva $K |-> sigma_"BS"$ del S&P 500.

    - Si Black–Scholes fuera exacto, serían rectas *horizontales*: una sola $sigma$.
    - En la práctica: mayor $sigma_"BS"$ para $K$ bajos (_skew_): el mercado paga más por protegerse de las caídas.
    - Para $T$ largos, la curva se aplana.

    Los rombos son $sigma_"bid"$ y $sigma_"ask"$.

    #nota[Fuente: J. Gatheral, _The Volatility Surface_ (2006).]
  ],
)

=== Superficie de volatilidad

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  image("../apuntes/figures/gatheral-surface.pdf", height: 80%),
  [
    Variando $K$ y $T$ a la vez: la superficie $(K, T) |-> sigma_"BS"$.

    - La superficie de *precios* es poco descriptiva.
    - La de volatilidades implícitas es el objeto que se estudia (y se cotiza) en la práctica.

    #pause

    #destacado[Black–Scholes como *lenguaje*: un convenio para traducir precios a volatilidades.]

    #nota[SPX. Fuente: J. Gatheral, _The Volatility Surface_ (2006).]
  ],
)

=== Resumen

- $"Call"_"BS"$ es estrictamente creciente en $sigma$: la vega $S_0 sqrt(T) op("N")'(d_1) > 0$.
- Recorre $((S_0 - K e^(-r T))_+, S_0)$: el mismo intervalo que imponen las cotas de no arbitraje.
- Volatilidad implícita: invertir la fórmula (bisección, Newton).
- Datos reales: _bid_/_ask_, sonrisas y superficie de volatilidad.
- $sigma_"BS"$ no es constante: Black–Scholes es un modelo útil, no exacto.

#focus-slide[
  Hemos usado $QQ$ en tiempo continuo sin definirla. \
  ¿Qué es $QQ$? ¿Y con varios activos? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: carteras en tiempo continuo.]
]

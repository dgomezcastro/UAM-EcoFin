// LTeX: language=es
#import "tema.typ": *

= El modelo binomial de un periodo: la medida de riesgo neutro

#notebook("trinomial-riskfreemeasure.jl")[Medidas de riesgo neutro en el modelo trinomial]

// ===========================================================================
== La medida de riesgo neutro
// ===========================================================================

=== Recordatorio: el modelo binomial

#grid(
  columns: (1fr, 1.3fr),
  gutter: 1.5em,
  align: horizon,
  arbol(($S_0$, ($p$, $u S_0$), ($1-p$, $d S_0$))),
  [
    - Bono: $B_0 = 1$, $B_T = e^(r T)$.
    - No hay arbitraje $<==>$ $d < e^(r T) < u$.
    - El mercado es *completo*: todo derivado se replica.
    - Precio $=$ coste de la cartera de cobertura.
  ],
)

#ejemplo[
  $S_0 = 1$, $u = 2$, $d = 1\/2$, $r = 0$, _call_ con $K = 1$. La cobertura es $bold(theta) = (2\/3, -1\/3)$, luego
  $
    C_0 = 2 / 3 dot 1 - 1 / 3 = 1 / 3 quad "para cualquier" p in (0, 1).
  $
]

=== ¿Precio $=$ valor esperado?

Con $p = 1\/2$ en el ejemplo:
$
  e^(-r T) EE^PP [(S_T - K)_+] = 1 / 2 dot 1 + 1 / 2 dot 0 = 1 / 2 != 1 / 3 = C_0.
$

#pause

Si la _call_ se vendiera a $1\/2$: la vendemos, compramos la cobertura por $1\/3$ y ganamos $1\/6$ sin riesgo.

#pause

#destacado[¿Existe una probabilidad $QQ$ con $C_0 = e^(-r T) EE^QQ [(S_T - K)_+]$?]

Aquí $e^(-r T) EE^QQ [(S_T - K)_+] = q dot 1 + (1 - q) dot 0 = q$: bastaría $q = 1\/3$. ¿Es casualidad?

=== Medidas equivalentes

#definicion[Equivalencia de medidas][
  Dos medidas de probabilidad $PP$ y $QQ$ sobre el mismo espacio medible son *equivalentes*, y se escribe $PP ~ QQ$, si para todo conjunto medible $A$
  $
    PP(A) = 0 <==> QQ(A) = 0.
  $
]

Coinciden en lo que es *imposible* (y en lo que es *seguro*), aunque asignen probabilidades distintas.

#ejemplo[
  En el binomial $PP({"sube"}) = p in (0, 1)$. Una medida $QQ$ con $q := QQ({"sube"})$ es equivalente a $PP$ si y solo si $q in (0, 1)$.
]

=== ¿Por qué pedir $QQ ~ PP$?

#lema[Valor esperado de una oportunidad de arbitraje][
  Si $H_0 <= 0$, $H_T >= 0$, $PP(H_T > 0) > 0$ y $QQ ~ PP$, entonces $EE^QQ [H_T] > 0$.
]

#demostracion[
  Existe $omega_0$ con $PP({omega_0}) > 0$ y $H_T (omega_0) > 0$. Como $QQ ~ PP$, también $QQ({omega_0}) > 0$. Y como $H_T >= 0$,
  $
    EE^QQ [H_T] = sum_(omega in Omega) QQ({omega}) H_T (omega) >= QQ({omega_0}) H_T (omega_0) > 0.
  $
]

#observacion[
  En el otro tipo de arbitraje, $H_0 < 0$ y $H_T >= 0$, se tiene $EE^QQ [H_T] >= 0 > H_0$.
]

=== El precio descontado

Medimos los precios en unidades del bono:
$
  tilde(S)_t := S_t / B_t, quad quad tilde(S)_0 = S_0, quad tilde(S)_T = e^(-r T) S_T.
$

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1.5em,
  align: horizon,
  arbol(($S_0$, ($q$, $e^(-r T) u S_0$), ($1 - q$, $e^(-r T) d S_0$)), dx: 4.5),
  [
    $tilde(S)$ sigue otro modelo binomial.

    Bajo una nueva medida $QQ$, llamamos
    $
      q := QQ(S_T = u S_0).
    $
  ],
)

=== Medida de riesgo neutro

#definicion[Medida de riesgo neutro (o libre de riesgo, o martingala)][
  Una medida de probabilidad $QQ ~ PP$ tal que
  $
    EE^QQ [tilde(S)_T] = S_0 = tilde(S)_0.
  $
]

- Se dice que $tilde(S)$ es una *martingala* respecto de $QQ$: en media, el precio descontado no cambia. Volveremos sobre este concepto.
- Equivalentemente, $EE^QQ [S_T] = e^(r T) S_0$: bajo $QQ$ el activo con riesgo rinde *en media* lo mismo que el bono.
- Un inversor que valorase con $QQ$ sería indiferente al riesgo: «riesgo neutro».

=== Cálculo de $q$

Imponemos la definición:
$
  S_0 = EE^QQ [tilde(S)_T] = e^(-r T) (q u S_0 + (1 - q) d S_0)
  quad <==> quad
  e^(r T) = d + q (u - d).
$

#pause

#destacado[
  $
    q = (e^(r T) - d) / (u - d), quad quad 1 - q = (u - e^(r T)) / (u - d).
  $
]

#pause

- $q$ *no depende* de $p$: solo de $u$, $d$ y $r$.
- $q in (0, 1) <==> d < e^(r T) < u$: ¡la condición de no arbitraje!

=== Existencia y unicidad

#proposicion[Existencia de la medida de riesgo neutro][
  Existe una medida de riesgo neutro $QQ ~ PP$ si y solo si se cumple la condición de no arbitraje $d < e^(r T) < u$. En tal caso, es *única*.
]

#demostracion[
  Toda $QQ ~ PP$ está determinada por $q = QQ({"sube"}) in (0, 1)$. La condición $EE^QQ [tilde(S)_T] = S_0$ es una ecuación *lineal* en $q$, con solución única $q = (e^(r T) - d) \/ (u - d)$ porque $u != d$. Y esta $q$ está en $(0, 1)$ si y solo si $d < e^(r T) < u$.
]

=== Ejemplo: vuelta a la _call_

#ejemplo[$S_0 = 1$, $u = 2$, $d = 1\/2$, $r = 0$, _call_ con $K = 1$.]

#grid(
  columns: (1fr, 1.3fr),
  gutter: 1.5em,
  align: horizon,
  arbol(($C_0$, ($q = 1\/3$, $C_u = 1$), ($1 - q = 2\/3$, $C_d = 0$)), dx: 4.5),
  [
    $
      q = (1 - 1\/2) / (2 - 1\/2) = 1 / 3.
    $
    #pause
    $
      e^(-r T) EE^QQ [(S_T - K)_+] = 1 / 3 dot 1 + 2 / 3 dot 0 = 1 / 3 = C_0.
    $
  ],
)

#pause

Comprobación: $EE^QQ [S_T] = 1\/3 dot 2 + 2\/3 dot 1\/2 = 1 = S_0$. ¡Sin usar $p$!

=== ¿Es $q$ una probabilidad «real»?

#grid(
  columns: (1fr, 1fr),
  gutter: 2em,
  align: top,
  [
    *Medida real $PP$* (con $p = 1\/2$)

    - $EE^PP [S_T] = 5\/4 > 1 = e^(r T) S_0$.
    - El activo rinde *más* que el bono en media: es la *prima de riesgo* que exige quien lo compra.
  ],
  [
    *Medida de riesgo neutro $QQ$* ($q = 1\/3$)

    - $EE^QQ [S_T] = 1 = e^(r T) S_0$.
    - No es una predicción del mercado: es una herramienta de *valoración*.
  ],
)

#destacado[De $PP$ solo importa qué estados son posibles, no sus probabilidades.]

=== Los teoremas fundamentales

Dos «principios» que reaparecerán en todos los modelos del curso, discretos y continuos:

#teorema[Primer teorema fundamental de valoración (enunciado informal)][
  $
    QQ "existe" <==> "el mercado es libre de arbitraje".
  $
]

#teorema[Segundo teorema fundamental de valoración (enunciado informal)][
  $
    QQ "es única" <==> "el mercado es completo".
  $
]

En el binomial se cumplen ambos: si $d < e^(r T) < u$, hay una única $QQ$ y el mercado es completo.

=== Ejercicio

#ejercicio[
  Sea $S_0 = 100$, $u = 1.1$, $d = 0.9$ y $e^(r T) = 1.02$ (el ejemplo de la semana pasada).
  + Calcular la medida de riesgo neutro $q$.
  + Comprobar que $EE^QQ [S_T] = e^(r T) S_0$.
  + ¿Para qué valores de $e^(r T)$ existe una medida de riesgo neutro?
]

#pause

*Solución.*
+ $q = (1.02 - 0.9) \/ (1.1 - 0.9) = 0.6$.
+ $EE^QQ [S_T] = 0.6 dot 110 + 0.4 dot 90 = 102 = 1.02 dot 100$.
+ Si y solo si $0.9 < e^(r T) < 1.1$.

#focus-slide[
  En el ejemplo, $C_0 = e^(-r T) EE^QQ [C_T]$. \
  ¿Vale para *cualquier* derivado? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: valoración por riesgo neutro.]
]

// ===========================================================================
== Valoración por riesgo neutro
// ===========================================================================

=== Recordatorio

En el binomial con $d < e^(r T) < u$ hay una única medida de riesgo neutro:
$
  q = QQ(S_T = u S_0) = (e^(r T) - d) / (u - d),
  quad quad
  EE^QQ [tilde(S)_T] = S_0.
$

Si $H_0 <= 0$, $H_T >= 0$ y $PP(H_T > 0) > 0$, entonces $EE^QQ [H_T] > 0$ (lema).

#destacado[Objetivo: $H_0 = e^(-r T) EE^QQ [H_T]$ para todo derivado $H$.]

=== El valor de una cartera

#lema[Valoración de carteras por riesgo neutro][
  Si $bold(theta)$ es una cartera en el mercado ${S, B}$, entonces para $t in {0, T}$
  $
    e^(-r t) EE^QQ [V_t^(bold(theta))] = V_0^(bold(theta)).
  $
]

#demostracion[
  Por linealidad de la esperanza, con $tilde(V)_t := V_t \/ B_t$,
  $
    EE^QQ [tilde(V)_T] = theta^((1)) EE^QQ [tilde(S)_T] + theta^((2)) EE^QQ [tilde(B)_T] = theta^((1)) S_0 + theta^((2)) = V_0.
  $
]

El valor descontado de *cualquier* cartera tiene esperanza constante bajo $QQ$.

=== De la cartera al derivado

Sea $H$ un derivado y $bold(theta)$ su cartera de cobertura: $H_T = V_T^(bold(theta))$ en todos los estados.

#pause

Por la unicidad del precio (semana pasada), $H_0 = V_0^(bold(theta))$. Por el lema,
$
  H_0 = V_0^(bold(theta)) = e^(-r T) EE^QQ [V_T^(bold(theta))] = e^(-r T) EE^QQ [H_T].
$

#pause

#destacado[$ H_0 = e^(-r T) EE^QQ [H_T] $]

Ya no hace falta calcular la cartera de cobertura: basta una *esperanza*.

=== Valoración por riesgo neutro

#teorema[Valoración por riesgo neutro][
  En el modelo binomial con $d < e^(r T) < u$, para todo derivado $H$, el mercado ${S, B, H}$ es libre de arbitraje si y solo si
  $
    H_0 = e^(-r T) EE^QQ [H_T].
  $
]

*Cualquier otro precio da arbitraje* ($==>$), porque:
+ existe una cartera de cobertura (el mercado es completo);
+ su precio es el valor esperado descontado (lema anterior);
+ dos derivados con el mismo pago tienen el mismo precio, o hay arbitraje.

=== Ese precio no da arbitraje ($<==$)

#proposicion[
  Si $H_0 = e^(-r T) EE^QQ [H_T]$, el mercado ${S, B, H}$ es libre de arbitraje.
]

#demostracion[
  Sea $hat(bold(theta)) in RR^3$ una cartera en ${S, B, H}$. Por linealidad,
  $
    e^(-r T) EE^QQ [hat(V)_T]
    = hat(theta)^((1)) underbrace(e^(-r T) EE^QQ [S_T], S_0)
    + hat(theta)^((2)) underbrace(e^(-r T) EE^QQ [B_T], 1)
    + hat(theta)^((3)) underbrace(e^(-r T) EE^QQ [H_T], H_0)
    = hat(V)_0.
  $
  - Primer tipo ($hat(V)_0 <= 0$): el lema da $0 < EE^QQ [hat(V)_T] = e^(r T) hat(V)_0 <= 0$.
  - Segundo tipo ($hat(V)_0 < 0 <= hat(V)_T$): $0 <= EE^QQ [hat(V)_T] = e^(r T) hat(V)_0 < 0$.
  Ambos casos son imposibles.
]

=== Ejemplo: _call_ y _put_

#ejemplo[$S_0 = 100$, $u = 1.1$, $d = 0.9$, $e^(r T) = 1.02$, $K = 100$. Ya sabemos que $q = 0.6$.]

#grid(
  columns: (1fr, 1fr),
  gutter: 1.5em,
  align: center + horizon,
  [
    #arbol(($C_0$, ($0.6$, $10$), ($0.4$, $0$)))
    $
      C_0 = (0.6 dot 10) / 1.02 approx 5.88
    $
  ],
  [
    #arbol(($P_0$, ($0.6$, $0$), ($0.4$, $10$)))
    $
      P_0 = (0.4 dot 10) / 1.02 approx 3.92
    $
  ],
)

#pause

Coincide con el precio por replicación de la semana pasada, sin resolver ningún sistema.

=== Ejemplo: el contrato a plazo

Un contrato a plazo tiene $H_0 = 0$ y $H_T = S_T - F_0$. Por el teorema,
$
  0 = e^(-r T) EE^QQ [S_T - F_0] = underbrace(e^(-r T) EE^QQ [S_T], S_0) - e^(-r T) F_0.
$

#destacado[$ F_0 = S_0 e^(r T) $]

#observacion[
  Recuperamos el precio a plazo que ya conocíamos, sin construir ninguna estrategia de arbitraje: el no arbitraje está «escondido» en $QQ$.
]

=== Ejercicio: paridad _put-call_

#ejercicio[Paridad _put-call_][
  Una _put_ europea paga $P_T = (K - S_T)_+$. Usar la medida de riesgo neutro para demostrar que
  $
    C_0 - P_0 = S_0 - e^(-r T) K.
  $
]

#pause

*Solución.* Para todo $x in RR$, $x_+ - (-x)_+ = x$. Luego $C_T - P_T = S_T - K$ y
$
  C_0 - P_0 = e^(-r T) EE^QQ [S_T - K] = S_0 - e^(-r T) K.
$

#pause

En el ejemplo: $C_0 - P_0 approx 5.88 - 3.92 = 1.96$ y $S_0 - e^(-r T) K = 100 - 100 \/ 1.02 approx 1.96$.

=== Paridad _put-call_: interpretación

$
  C_T - P_T = S_T - K = S_T - e^(-r T) K dot B_T.
$

- Izquierda: comprar una _call_ y vender una _put_.
- Derecha: comprar una acción y pedir prestado $e^(-r T) K$ en bonos.

#v(0.3em)

- Es una igualdad entre *pagos*: no depende de $u$, $d$ ni $q$.
- Vale en cualquier modelo sin arbitraje (también en Black–Scholes).
- Conocida la _call_, la _put_ es inmediata: $P_0 = C_0 - S_0 + e^(-r T) K$.

=== Ejercicio

#ejercicio[
  En el ejemplo $S_0 = 1$, $u = 2$, $d = 1\/2$, $r = 0$ (con $q = 1\/3$):
  + Calcular el precio de la _put_ con $K = 1$.
  + Comprobar la paridad _put-call_ con $C_0 = 1\/3$.
  + Calcular el precio de un derivado que paga $H_T = S_T^2$.
]

#pause

*Solución.*
+ $P_0 = 1\/3 dot 0 + 2\/3 dot 1\/2 = 1\/3$.
+ $C_0 - P_0 = 0 = S_0 - e^(-r T) K$.
+ $H_0 = 1\/3 dot 4 + 2\/3 dot 1\/4 = 3\/2$.

=== Normalización: $S_0 = 1$

Sacando $S_0$ factor común:
$
  C_0 = e^(-r T) EE^QQ [(S_T - K)_+] = S_0 dot e^(-r T) EE^QQ [(S_T / S_0 - K / S_0)_+].
$

$S_T \/ S_0 in {u, d}$ con probabilidades $q$ y $1 - q$, que no dependen de $S_0$.

#destacado[Precio con $(S_0, K)$ $= S_0 times$ precio con $(1, K \/ S_0)$.]

Siempre podemos suponer $S_0 = 1$ y reescalar el precio de ejercicio.

=== Normalización: $r = 0$

Con $tilde(K) := e^(-r T) K$:
$
  C_0 = EE^QQ [(e^(-r T) S_T - e^(-r T) K)_+] = EE^QQ [(tilde(S)_T - tilde(K))_+].
$

- $tilde(S)$ es un binomial con $tilde(u) = e^(-r T) u$, $tilde(d) = e^(-r T) d$ y tipo de interés $0$.
- Su medida de riesgo neutro es la misma: $(1 - tilde(d)) \/ (tilde(u) - tilde(d)) = (e^(r T) - d) \/ (u - d) = q$.

#ejemplo[
  Con $S_0 = 100$, $u = 1.1$, $d = 0.9$, $e^(r T) = 1.02$, $K = 100$: $tilde(K) approx 98.04$, $tilde(u) S_0 approx 107.84$ y
  $C_0 approx 0.6 dot (107.84 - 98.04) approx 5.88$.
]

=== Resumen

- Medida de riesgo neutro: $QQ ~ PP$ con $EE^QQ [tilde(S)_T] = S_0$.
- En el binomial, $q = (e^(r T) - d) \/ (u - d)$: existe y es única si y solo si no hay arbitraje.
- Todo derivado vale $H_0 = e^(-r T) EE^QQ [H_T]$; cualquier otro precio da arbitraje.
- Paridad _put-call_: $C_0 - P_0 = S_0 - e^(-r T) K$.
- Podemos normalizar $S_0 = 1$ y $r = 0$.

#focus-slide[
  ¿Y si el activo puede *subir*, *mantenerse* o *bajar*? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: el modelo trinomial.]
]

// ===========================================================================
== El modelo trinomial
// ===========================================================================

=== Un modelo con tres estados

#grid(
  columns: (1fr, 1.3fr),
  gutter: 1.5em,
  align: horizon,
  arbol(($S_0$, ($p_u$, $u S_0$), ($p_m$, $m S_0$), ($p_d$, $d S_0$)), dx: 5, dy: 2),
  [
    - $u > m > d > 0$ y $p_u, p_m, p_d > 0$ con suma $1$.
    - El bono, como siempre: $B_0 = 1$, $B_T = e^(r T)$.
    - Es un caso «académico», pero muestra lo que pasa en modelos más realistas.
  ],
)

#v(0.5em)

Preguntas: ¿cuándo hay arbitraje? ¿Existe $QQ$? ¿Es única? ¿Se puede replicar todo?

=== Condición de no arbitraje

Cartera de coste nulo: $theta^((1)) S_0 + theta^((2)) = 0$. Su valor final es
$
  V_T = theta^((1)) S_0 dot cases(
    u - e^(r T) & "si sube",
    m - e^(r T) & "si se mantiene",
    d - e^(r T) & "si baja",
  )
$

#pause

- Si $u <= e^(r T)$: con $theta^((1)) = -1$, $V_T >= 0$ y $V_T > 0$ si baja. Arbitraje.
- Si $d >= e^(r T)$: con $theta^((1)) = 1$, $V_T >= 0$ y $V_T > 0$ si sube. Arbitraje.

#destacado[Condición de no arbitraje: $d < e^(r T) < u$. El estado intermedio no influye.]

=== Medidas de riesgo neutro

Una $QQ ~ PP$ viene dada por $q_u, q_m, q_d > 0$ con
$
  q_u + q_m + q_d = 1, quad quad
  q_u u + q_m m + q_d d = e^(r T) quad (EE^QQ [tilde(S)_T] = S_0).
$

#pause

*Dos ecuaciones y tres incógnitas.* Eliminando $q_m = 1 - q_u - q_d$:
$
  e^(r T) = q_u (u - m) + m - q_d (m - d)
  quad <==> quad
  q_d = (m - e^(r T)) / (m - d) + q_u (u - m) / (m - d).
$

Es una *recta* en el plano $(q_u, q_d)$. Hay que cortarla con el triángulo
$
  q_u > 0, quad q_d > 0, quad q_u + q_d < 1 quad (<==> q_m > 0).
$

=== Geometría de las medidas de riesgo neutro

#grid(
  columns: (1fr, 1.25fr),
  gutter: 1.5em,
  align: horizon,
  {
    let t = lq.linspace(0, 0.52, num: 2)
    grafica(
      width: 6.5cm,
      height: 6.5cm,
      xlabel: $q_u$,
      ylabel: $q_d$,
      xlim: (-0.05, 1.05),
      ylim: (-0.05, 1.05),
      lq.path((0, 0), (1, 0), (0, 1), closed: true, fill: azul.lighten(80%), stroke: 1pt + azul),
      lq.plot(t, t.map(x => 2 * x), mark: none, stroke: 1.5pt + verde),
      lq.plot((0, 1 / 3), (0, 2 / 3), mark: none, stroke: 4pt + acento),
    )
  },
  [
    Ejemplo: $S_0 = 1$, $u = 2$, $m = 1$, $d = 1\/2$, $r = 0$.
    $
      q_d = 2 q_u, quad q_m = 1 - 3 q_u.
    $
    - #text(fill: azul)[Triángulo]: $QQ$ es una probabilidad $~ PP$.
    - #text(fill: verde)[Recta]: $EE^QQ [tilde(S)_T] = S_0$.
    - #text(fill: acento)[Segmento]: riesgo neutro.

    Es decir, $0 < q_u < 1\/3$.

    #notebook("trinomial-riskfreemeasure.jl")[Mover $m$ y $r$]
  ],
)

=== Infinitas medidas de riesgo neutro

#proposicion[
  En el modelo trinomial, si $d < e^(r T) < u$, existen *infinitas* medidas de riesgo neutro.
]

#demostracion[
  Sobre la recta, las condiciones $q_d > 0$ y $q_m = 1 - q_u - q_d > 0$ equivalen a
  $
    max{0, (e^(r T) - m) / (u - m)} < q_u < (e^(r T) - d) / (u - d),
  $
  un intervalo no vacío si y solo si $d < e^(r T) < u$. Cada $q_u$ de este intervalo da una $QQ$ distinta.
]

#nota[En las notas se distinguen los casos $m >= e^(r T)$ y $m <= e^(r T)$; la conclusión es la misma.]

=== El mercado es incompleto

Replicar un derivado $H$ exige resolver
$
  mat(u S_0, e^(r T); m S_0, e^(r T); d S_0, e^(r T)) vec(theta^((1)), theta^((2)))
  = vec(H_T ("sube"), H_T ("se mantiene"), H_T ("baja")).
$
*Tres ecuaciones y dos incógnitas*: en general no hay solución.

#ejemplo[
  _Call_ con $K = 1$ en el ejemplo: pago $(1, 0, 0)$. Las dos últimas ecuaciones, #box($theta^((1)) + theta^((2)) = 0$) y $theta^((1)) \/ 2 + theta^((2)) = 0$, obligan a $bold(theta) = bold(0)$, y la primera falla.
]

El mercado ${S, B}$ es *incompleto*: no todo derivado se puede replicar.

=== Cualquier $QQ$ da un precio sin arbitraje

#proposicion[
  Sea $C$ un derivado y $C_0 = e^(-r T) EE^QQ [C_T]$ para *alguna* medida de riesgo neutro $QQ$. Entonces el mercado ${S, B, C}$ no admite arbitraje.
]

#demostracion[
  Si $hat(V) = hat(theta)^((1)) S + hat(theta)^((2)) B + hat(theta)^((3)) C$ fuese un arbitraje del primer tipo, entonces
  $
    0 < e^(-r T) EE^QQ [hat(V)_T]
    = hat(theta)^((1)) S_0 + hat(theta)^((2)) + hat(theta)^((3)) C_0
    = hat(V)_0 <= 0,
  $
  una contradicción. El caso $hat(V)_0 < 0$, $hat(V)_T >= 0$ es análogo.
]

Es el mismo argumento que en el binomial: no hace falta que $QQ$ sea única.

=== Precios de no arbitraje

#definicion[Conjunto de precios de no arbitraje][
  $
    cal(C)_0 := lr({e^(-r T) EE^QQ [C_T] : QQ "es medida de riesgo neutro para" {S, B}}, size: #150%).
  $
]

- El precio ya *no es único*: hay todo un conjunto de precios sin arbitraje.
- Las $QQ$ forman un segmento y $EE^QQ [C_T]$ depende linealmente de $(q_u, q_m, q_d)$: $cal(C)_0$ es un *intervalo*.
- El no arbitraje no decide el precio: hace falta más información (preferencias, oferta y demanda…).

=== Ejemplo: la _call_ en el trinomial

#ejemplo[$S_0 = 1$, $u = 2$, $m = 1$, $d = 1\/2$, $r = 0$, _call_ con $K = 1$: pago $(1, 0, 0)$.]

Las medidas de riesgo neutro son
$
  (q_u, q_m, q_d) = (q_u, 1 - 3 q_u, 2 q_u), quad 0 < q_u < 1 / 3.
$

#pause

$
  C_0 = 1 dot q_u + 0 dot (1 - 3 q_u) + 0 dot 2 q_u = q_u
  quad ==> quad
  cal(C)_0 = (0, 1 / 3).
$

#pause

- El extremo $1\/3$ es el precio en el binomial con $u = 2$, $d = 1\/2$ (el límite $q_m -> 0$).
- Los extremos *no* son precios válidos: corresponden a medidas no equivalentes a $PP$.

=== Ejercicio: fuera de $cal(C)_0$ hay arbitraje

#ejercicio[
  Comprobar en el ejemplo anterior que si $C_0 in.not cal(C)_0$, el mercado ${S, B, C}$ admite arbitraje.
]

#pause

*Si $C_0 >= 1\/3$:* vender la _call_ y comprar $2\/3$ de acción con $1\/3$ prestado. La cartera paga $(1, 1\/3, 0)$ en (sube, se mantiene, baja), así que
$
  hat(V)_0 = 1 / 3 - C_0 <= 0,
  quad quad
  hat(V)_T = (1, 1\/3, 0) - (1, 0, 0) = (0, 1\/3, 0).
$

#pause

*Si $C_0 <= 0$:* comprar la _call_: $hat(V)_0 = C_0 <= 0$ y $hat(V)_T = (1, 0, 0)$.

=== Superreplicación

La cartera $(2\/3, -1\/3)$ no replica la _call_, pero la *domina*:
$
  2 / 3 S_T - 1 / 3 >= (S_T - 1)_+ quad "en los tres estados".
$

- *Superreplicación*: la cartera más barata que domina el pago cuesta $sup cal(C)_0 = 1\/3$.
- *Subreplicación*: la más cara dominada por el pago cuesta $inf cal(C)_0 = 0$.

#observacion[
  En un mercado incompleto, quien vende la _call_ a un precio de $cal(C)_0$ no puede eliminar todo el riesgo: o lo asume, o paga más por cubrirse.
]

=== Binomial frente a trinomial

#align(center, table(
  columns: 3,
  align: (left, center, center),
  table.header[][Binomial][Trinomial],
  [No arbitraje], [$d < e^(r T) < u$], [$d < e^(r T) < u$],
  [Medidas de riesgo neutro], [una], [infinitas],
  [¿Mercado completo?], [sí], [no],
  [Precio de un derivado], [único], [un intervalo $cal(C)_0$],
))

#v(0.5em)

Los dos teoremas fundamentales, en acción:
- existencia de $QQ$ $<-->$ no arbitraje;
- unicidad de $QQ$ $<-->$ completitud.

#focus-slide[
  Con $N$ activos y $M$ estados, \
  ¿cuándo existe $QQ$? ¿Cuándo es única? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: el modelo matricial.]
]

// LTeX: language=es
#import "tema.typ": *

// Etiqueta del nodo con i subidas en el paso j: u^i d^(j-i) S_0.
#let _pot(b, k) = if k == 0 { none } else if k == 1 { b } else { $#b^#k$ }
#let _nodo-ud(j, i) = $#_pot($u$, i) #_pot($d$, j - i) S_0$

// Línea temporal con los intervalos en los que se mantiene cada cartera.
#let _linea-temporal = cetz.canvas({
  import cetz.draw: *
  let dx = 5.6
  let marcas = ($0$, $Delta t$, $2 Delta t$, $3 Delta t$)
  let info = ($S_0$, $S_0, S_(Delta t)$, $S_0, S_(Delta t), S_(2 Delta t)$)
  line((-0.4, 0), (3 * dx + 0.9, 0), stroke: 0.9pt + tinta, mark: (end: ">", fill: tinta))
  content((3 * dx + 1.1, 0), $t$, anchor: "west")
  for (k, m) in marcas.enumerate() {
    line((k * dx, -0.15), (k * dx, 0.15), stroke: 0.9pt + tinta)
    content((k * dx, -0.55), m)
  }
  for k in range(1, 4) {
    cetz.decorations.flat-brace(
      ((k - 1) * dx + 0.15, 0.35),
      (k * dx - 0.15, 0.35),
      amplitude: 0.35,
      stroke: 0.8pt + acento,
    )
    content(((k - 0.5) * dx, 1.25), text(fill: acento, $bold(theta)_(#marcas.at(k))$))
    content(((k - 0.5) * dx, 1.95), text(size: 0.7em, fill: gris)[se decide con #info.at(k - 1)])
  }
})

= Árboles binomiales: carteras y arbitraje

// ===========================================================================
== El árbol binomial de $N$ periodos
// ===========================================================================

=== ¿Dónde estamos?

Semanas 5–7: un *único periodo* $[0, T]$.

- Modelo binomial: $S_T in {u S_0, d S_0}$ y $B_T = e^(r T)$.
- No hay arbitraje si y solo si $d < e^(r T) < u$.
- Todo derivado se replica; su precio es $e^(-r T) EE^QQ [H_T]$.

#pause

Pero en un periodo el precio final solo puede tomar *dos* valores: poco realista.

#destacado[
  Idea: dividir $[0, T]$ en $N$ pasos de longitud $Delta t = T \/ N$ \
  y repetir el modelo binomial en cada paso.
]

=== Modelo de dos periodos

Observamos el precio en $t = 0$, $T\/2$ y $T$. Las probabilidades pueden depender del camino:

#align(center, arbol(
  (
    $S_0$,
    ($p_1$, ($s_1^((1))$, ($p_12$, $s_2^((11))$), ($1 - p_12$, $s_2^((10))$))),
    ($1 - p_1$, ($s_1^((0))$, ($p_22$, $s_2^((01))$), ($1 - p_22$, $s_2^((00))$))),
  ),
  dx: 4.5,
  dy: 1.2,
))

Árbol *no recombinante*: cuatro estados finales, que podrían coincidir o no.

=== El espacio de estados

Cada estado es un camino: $1$ = sube, $0$ = baja.
$
  Omega = {(00), (01), (10), (11)}
$
Los precios son variables aleatorias $S_0, S_(T\/2), S_T : Omega -> RR$:
$
  S_0 (omega_1 omega_2) := S_0, quad
  S_(T\/2) (omega_1 omega_2) := s_1^((omega_1)), quad
  S_T (omega_1 omega_2) := s_2^((omega_1 omega_2)).
$

#observacion[
  $S_(T\/2)$ *no depende* de $omega_2$: en $T\/2$ aún no sabemos qué ocurrirá en el segundo paso.
]

Probabilidad de un camino: producto de sus ramas, p. ej. $PP({(10)}) = p_1 (1 - p_12)$.

=== Modelo de $N$ periodos

Fijamos $0 < d < u$, $p in (0, 1)$ y los tiempos $t in {0, Delta t, 2 Delta t, dots, N Delta t = T}$:

#destacado[
  $
    PP(S_(t + Delta t) = u S_t) = p, quad
    PP(S_(t + Delta t) = d S_t) = 1 - p, quad
    PP(B_t = e^(r t)) = 1.
  $
]

- $S_0 > 0$ es conocido (determinista).
- Los mismos $u$, $d$ y $p$ en *cada paso* y en *cada nodo*.
- El bono crece de forma determinista: $B_(t + Delta t) = e^(r Delta t) B_t$.

#observacion[
  Según cómo se elijan $u$ y $d$ se habla de modelo de *Cox–Ross–Rubinstein* o de *Jarrow–Rudd* (semana 9).
]

=== El árbol recombina

#grid(
  columns: (1.1fr, 1fr),
  gutter: 1em,
  align: horizon,
  arbol-binomial(3, _nodo-ud, sube: $p$, baja: $1 - p$, dx: 2.9, dy: 1.45),
  [
    #set par(justify: false)
    Subir y bajar lleva al mismo precio que bajar y subir:
    $
      u d S_0 = d u S_0.
    $
    #pause
    - Con $N$ pasos hay $2^N$ caminos...
    - ... pero solo $N + 1$ nodos finales:
    $
      S_T in {u^j d^(N - j) S_0 : j = 0, dots, N}.
    $
  ],
)

=== ¿Con qué probabilidad se llega a cada nodo?

#grid(
  columns: (1.3fr, 1fr),
  gutter: 1.2em,
  align: horizon,
  [
    #ejercicio[
      Si $t = n Delta t$, comprobar que
      $
        PP(S_t = S_0 u^k d^(n - k)) = binom(n, k) p^k (1 - p)^(n - k).
      $
      Relacionarlo con la distribución binomial.
    ]
  ],
  [
    #align(center, arbol-binomial(4, (j, i) => $#calc.binom(j, i)$, dx: 1.6, dy: 0.95))
    #align(center, nota[Número de caminos que llegan a cada nodo.])
  ],
)

#pause

*Solución.* Cada camino con $k$ subidas tiene probabilidad $p^k (1 - p)^(n - k)$, y hay $binom(n, k)$ caminos así (elegimos qué $k$ pasos suben). El número de subidas sigue una binomial $op("B")(n, p)$.

=== Ejemplo numérico

#ejemplo[$S_0 = 100$, $u = 1.1$, $d = 0.9$, $p = 0.6$ y $N = 3$.]

#grid(
  columns: (1.2fr, 1fr),
  gutter: 1em,
  align: horizon,
  arbol-binomial(
    3,
    (j, i) => {
      let s = 100 * calc.pow(1.1, i) * calc.pow(0.9, j - i)
      $#calc.round(s, digits: 1)$
    },
    sube: $0.6$,
    baja: $0.4$,
    dx: 2.8,
    dy: 1.3,
  ),
  [
    #table(
      columns: 3,
      align: (center, center, center),
      table.header[$k$][$S_3$][$PP(S_3 = dots)$],
      [$3$], [$133.1$], [$0.216$],
      [$2$], [$108.9$], [$0.432$],
      [$1$], [$89.1$], [$0.288$],
      [$0$], [$72.9$], [$0.064$],
    )
    #pause
    $
      EE[S_3] = 106.12 = 100 dot 1.02^3.
    $
  ],
)

=== El espacio de probabilidad

#definicion[Árbol binomial de $N$ periodos][
  - $Omega = {0, 1}^N$, con $bold(omega) = (omega_(Delta t), omega_(2 Delta t), dots, omega_T)$.
  - $cal(F) = 2^Omega$, la $sigma$-álgebra de todos los subconjuntos.
  - La probabilidad de cada camino es
  $
    PP(bold(omega)) := p^a (1 - p)^(N - a), quad "donde" quad a := "número de unos en" bold(omega).
  $
]

Por ejemplo, con $N = 3$: $quad PP({(1, 0, 1)}) = p^2 (1 - p)$.

#observacion[$Omega$ tiene $2^N$ elementos: describe el *camino completo*, no solo el precio final.]

=== La medida producto

#ejercicio[
  Comprobar que $PP$ es la *única* medida de probabilidad en $Omega$ tal que
  + $PP({bold(omega) in Omega : omega_t = 1}) = p$ para cada $t$, y
  + las variables $X_t (bold(omega)) := omega_t$ son independientes.
]

#pause

*Esbozo.* Si se cumplen 1 y 2,
$
  PP({bold(omega)}) = PP(X_(Delta t) = omega_(Delta t), dots, X_T = omega_T) = product_t PP(X_t = omega_t) = p^a (1 - p)^(N - a).
$
Recíprocamente, sumando sobre los caminos con $omega_t = 1$:
$
  PP(omega_t = 1) = p dot (p + (1 - p))^(N - 1) = p.
$

=== Los retornos

Tomamos $S_0$ determinista y
$
  S_t := R_t S_(t - Delta t), quad quad
  R_t (bold(omega)) := cases(u & "si" omega_t = 1, d & "si" omega_t = 0.)
$
y, por supuesto, $B_t (bold(omega)) = e^(r t)$.

- $S_t = S_0 R_(Delta t) R_(2 Delta t) dots.c R_t$: el precio es producto de retornos.
- Ejemplo: $bold(omega) = (1, 0, 1)$ da $S_(3 Delta t) = u d u S_0 = u^2 d S_0$.

#ejercicio[Comprobar que $PP(R_t = u) = PP(omega_t = 1) = p$ y que los $R_t$ son independientes.]

=== Ejercicio: valor esperado

#ejercicio[
  + Demostrar que $EE[S_T] = S_0 (p u + (1 - p) d)^N$.
  + Comprobarlo en el ejemplo numérico anterior.
  + ¿Cuándo es $EE[S_T] > S_0 e^(r T)$? Interpretarlo.
]

#pause

*Solución.* Por independencia, $EE[S_T] = S_0 product_t EE[R_t] = S_0 (p u + (1 - p) d)^N$.

En el ejemplo: $100 dot (0.66 + 0.36)^3 = 100 dot 1.02^3 = 106.12$. #h(1fr)

$EE[S_T] > S_0 e^(r T)$ $<==>$ $p u + (1 - p) d > e^(r Delta t)$: en media, el activo con riesgo rinde más que el bono (prima de riesgo).

=== Resumen

- Árbol de $N$ pasos: en cada paso $S_(t + Delta t) = u S_t$ o $d S_t$.
- $Omega = {0, 1}^N$: cada estado es un *camino*; $PP(bold(omega)) = p^a (1 - p)^(N - a)$.
- Retornos $R_t$ independientes, $S_t = R_t S_(t - Delta t)$.
- El árbol recombina: $N + 1$ nodos finales, con probabilidades binomiales.

#focus-slide[
  Ahora podemos *recomponer la cartera* en cada nodo. \
  ¿Qué es una cartera? ¿Y un arbitraje? #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima clase: carteras autofinanciadas y replicación.]
]

// ===========================================================================
== Carteras, arbitraje y replicación
// ===========================================================================

=== Recordatorio: un periodo

- Cartera $bold(theta) = (theta^((1)), theta^((2)))$: unidades de $S$ y de $B$, fijas en $[0, T]$.
- Arbitraje: $V_0 <= 0$, $V_T >= 0$ y $PP(V_T > 0) > 0$.
- Replicación: si $V_T = H_T$, el único precio sin arbitraje es $H_0 = V_0$.

#pause

#destacado[
  En el árbol podemos *cambiar la cartera* en cada $t = k Delta t$, \
  usando lo que hemos observado hasta ese momento.
]

¿Qué cambios están permitidos? Los que no requieren meter ni sacar dinero.

=== Derivados en el árbol

#definicion[Derivado o derecho contingente][
  Un proceso $H = (H_0, H_(Delta t), dots, H_T)$ que depende de los valores *conocidos* de $S$:
  $
    H_t = h_t (S_0, S_(Delta t), dots, S_t).
  $
  La función $h_t$ puede depender de los parámetros del modelo.
]

- _Call_ europea: el pago $H_T = (S_T - K)_+$ depende solo de $S_T$.
- Opción asiática: $H_T = (overline(S) - K)_+$, con $overline(S)$ la media de $S_0, dots, S_T$. Depende de *todo el camino*.

=== Carteras en el árbol

#definicion[Cartera][
  En el mercado ${S^((1)), dots, S^((N))}$, $theta_t^((i))$ son las unidades del activo $i$ que mantenemos en el intervalo $[t - Delta t, t]$. La cartera $bold(theta)_t$ está *adaptada a la información conocida*:
  $
    bold(theta)_t = bold(F)_t (bold(S)_0, bold(S)_(Delta t), dots, bold(S)_(t - Delta t)).
  $
  Su valor es $V_t^(bold(theta)) := bold(theta)_t dot bold(S)_t$. Por convenio, $bold(theta)_0 = bold(theta)_(Delta t)$.
]

#align(center, _linea-temporal)

=== Carteras autofinanciadas

En cada $t$ liquidamos la cartera y reinvertimos *todo* el dinero en la nueva:

#destacado[
  $
    underbrace(bold(theta)_t dot bold(S)_t, "valor en" t "de la cartera" \ "construida en" t - Delta t)
    = underbrace(bold(theta)_(t + Delta t) dot bold(S)_t, "valor en" t "de la" \ "nueva cartera")
    quad "para" t = 0, dots, T - Delta t.
  $
]

Con la notación $Delta bold(S)_t := bold(S)_(t + Delta t) - bold(S)_t$ y $Delta bold(theta)_t := bold(theta)_(t + Delta t) - bold(theta)_t$:
$
  bold(S)_t dot Delta bold(theta)_t = 0.
$

Recomponer la cartera tiene *coste cero*.

=== Formulación equivalente

Desarrollando la variación del valor:
$
  Delta V_t = bold(theta)_(t + Delta t) dot bold(S)_(t + Delta t) - bold(theta)_t dot bold(S)_t
  = (Delta bold(theta)_t) dot bold(S)_t + bold(theta)_(t + Delta t) dot Delta bold(S)_t.
$

#definicion[Cartera autofinanciada][
  $
    Delta V_t^(bold(theta)) = bold(theta)_(t + Delta t) dot Delta bold(S)_t quad "para todo" t = 0, dots, T - Delta t.
  $
]

El valor solo cambia por el *movimiento de los precios*, con la cartera vigente en $[t, t + Delta t]$.

#nota[En las notas aparece $bold(theta)_t dot Delta bold(S)_t$: con el convenio de que $bold(theta)_t$ se mantiene en $[t - Delta t, t]$, la cartera que se mantiene en $[t, t + Delta t]$ es $bold(theta)_(t + Delta t)$.]

=== Ejemplo: mitad y mitad

#ejercicio[
  $S_0 = 100$, $u = 1.1$, $d = 0.9$, $r = 0$ y $V_0 = 100$. En cada paso repartimos *todo* el valor de la cartera a partes iguales entre $S$ y $B$.
  + ¿Es una cartera autofinanciada?
  + Calcular $V_(2 Delta t)$ en el camino (sube, baja) y compararlo con «comprar y mantener» el activo.
]

#pause

*Solución.* Sí: la nueva cartera se compra con el valor de la anterior. $bold(theta)_(Delta t) = (0.5, 50)$.
- Sube: $V_(Delta t) = 0.5 dot 110 + 50 = 105$; nueva cartera $(105 \/ 220, 52.5)$.
- Baja: $V_(2 Delta t) = 105 \/ 220 dot 99 + 52.5 = 99.75$.

Comprar y mantener el activo: $S_(2 Delta t) = 99$.

=== Arbitraje en tiempo discreto

Arbitraje = ganar dinero sin poner nada: ni al principio *ni después*.

#definicion[Oportunidad de arbitraje][
  Una cartera $bold(theta)$ es una oportunidad de arbitraje si
  $
    bold(theta) "es autofinanciada", quad
    V_0^(bold(theta)) <= 0, quad
    V_T^(bold(theta)) >= 0, quad
    PP(V_T^(bold(theta)) > 0) > 0.
  $
]

#observacion[
  Sin la autofinanciación la definición no tendría sentido: bastaría con *meter dinero* a mitad de camino para conseguir $V_T > 0$.
]

=== Condición de no arbitraje

#ejercicio[
  Comprobar que si falla la condición
  $
    d < e^(r Delta t) < u,
  $
  entonces existen oportunidades de arbitraje en el mercado ${S, B}$.
]

#pause

*Solución.* Si $e^(r Delta t) <= d$: en $t = 0$ pedimos prestado $S_0$ y compramos una acción. En $Delta t$ la vendemos, devolvemos el préstamo y guardamos el resto en el bono hasta $T$:
$
  V_0 = 0, quad V_(Delta t) = S_(Delta t) - S_0 e^(r Delta t) >= (d - e^(r Delta t)) S_0 >= 0, quad V_T = e^(r (T - Delta t)) V_(Delta t),
$
y $V_T > 0$ si el primer paso sube. Si $u <= e^(r Delta t)$, al revés: vendemos en corto e invertimos en el bono.

=== Valoración por replicación

¿Dos derivados con el mismo pago final valen lo mismo *en todo momento*?

#teorema[Valoración por replicación][
  Sea $V$ el valor de una cartera autofinanciada y $H$ un derivado con
  $
    V_T = H_T.
  $
  Entonces $H_t = V_t$ para todo $t in {0, Delta t, dots, T}$, o el mercado ${S, B, H}$ admite arbitraje.
]

#pause

En particular, si $H$ se puede replicar, su único precio sin arbitraje es $H_0 = V_0$.

=== Demostración (I): la cartera

Supongamos que $V_t != H_t$ para algún $t$. Sea $t_0$ el *último* tiempo con $PP(V_(t_0) != H_(t_0)) > 0$. Como $V_T = H_T$, es $t_0 < T$ y $V_t = H_t$ para $t > t_0$.

#pause

Con $s := sign(V_(t_0) - H_(t_0))$, que solo depende de lo observado hasta $t_0$:
- Hasta $t_0$ no hacemos nada.
- En $t_0$: compramos $s$ unidades de $H$, vendemos $s$ unidades de la cartera $V$ e invertimos $|V_(t_0) - H_(t_0)|$ en el bono.

Coste en $t_0$: $quad s H_(t_0) - s V_(t_0) + |V_(t_0) - H_(t_0)| = 0$.

=== Demostración (II): el arbitraje

- Es *admisible*: los pesos se deciden en $t_0$ con la información disponible.
- Es *autofinanciada*: solo cambia en $t_0$ y lo hace a coste cero.
- Su valor inicial es $hat(V)_0 = 0$ y su valor final es
$
  hat(V)_T = s (H_T - V_T) + |V_(t_0) - H_(t_0)| e^(r (T - t_0)) = |V_(t_0) - H_(t_0)| e^(r (T - t_0)) >= 0,
$
con $hat(V)_T > 0$ cuando $V_(t_0) != H_(t_0)$, que tiene probabilidad positiva. #h(1fr) $square$

#nota[Las notas usan la cartera $sign(V_(t_0) - H_(t_0)) (V_(t_0) H_t - H_(t_0) V_t)$, sin bono, cuyo valor final es $|V_(t_0) - H_(t_0)| H_T$; ese argumento requiere $H_T >= 0$.]

=== Repaso para el parcial (I)

#[
  #set par(justify: false)
  #table(
    columns: (auto, auto, 1fr),
    align: (center + horizon, left + horizon, left + horizon),
    table.header[Semana][Tema][Ideas clave],
    [1], [Mercado financiero], [activos, derivados, arbitraje, log-retornos],
    [2], [Tipos de interés], [$(1 + r \/ n)^(n t)$, $e^(r t)$, préstamos y rentas, TAE],
    [3], [Renta fija], [precio de un bono, rendimiento, curva cupón cero],
    [4], [Instrumentos], [$F_0 = S_0 e^(r T)$, _swaps_, opciones],
  )
]

#v(0.4em)

#nota[Cuota de amortización francesa: $c = p_0 r \/ (1 - (1 + r)^(-N))$. Bono de cupón fijo: $p(t) = sum_i c_i p(t, T_i) + K p(t, T_n)$.]

=== Repaso para el parcial (II)

#[
  #set par(justify: false)
  #table(
    columns: (auto, auto, 1fr),
    align: (center + horizon, left + horizon, left + horizon),
    table.header[Semana][Tema][Ideas clave],
    [5], [Binomial], [no arbitraje $<=>$ $d < e^(r T) < u$; replicación],
    [6], [Riesgo neutro], [$q = (e^(r T) - d) \/ (u - d)$; $H_0 = e^(-r T) EE^QQ [H_T]$],
    [7], [Modelo matricial], [$bold(S)_0 = D bold(psi)$; completo $<=>$ $op("rango")(D) = M$],
  )
]

#v(0.4em)

Para prepararlo: rehacer los ejercicios de las notas y los planteados en clase (p. ej., la paridad _put-call_).

#focus-slide[
  Próxima clase: *examen parcial* \
  #text(size: 0.7em)[Semanas 1–7]
]

// ===========================================================================
== Examen parcial
// ===========================================================================

=== Examen parcial

#destacado[Contenidos: semanas 1 a 7 del curso.]

- Interés y renta fija, instrumentos financieros, modelo binomial de un periodo, medida de riesgo neutro y modelo matricial.
- Repaso de los contenidos: al final de la clase anterior.
- Las normas, la duración y el material permitido se indicarán aparte.

#v(0.5em)

#observacion[Justificar cada paso: por ejemplo, comprobar la condición de no arbitraje antes de usar $q$.]

#focus-slide[
  ¡Suerte! #v(0.6em)
  #text(size: 0.6em, fill: acento-claro)[Próxima semana: la medida de riesgo neutro en el árbol y la _call_ europea.]
]

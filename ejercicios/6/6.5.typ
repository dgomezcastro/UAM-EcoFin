#let titulo = none
#let contexto = [
  Sean $s$ y $t$ fechas de la malla del árbol. El precio descontado es $tilde(S)_t=e^(-r t) S_t$. Bajo $QQ$ los factores sucesivos son independientes, con valores $u,d$ y probabilidad de subida $q$ tal que $q u+(1-q)d=e^(r Delta t)$.
]

#let enunciado = [
  Demostrar por inducción que si $t > s$ entonces
  $
    EE^QQ [tilde(S_t) | tilde(S)_s] = tilde(S)_s.
  $ <eq-arbol-martingala>
]

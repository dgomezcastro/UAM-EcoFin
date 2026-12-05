#let titulo = none
#let contexto = [
  En un árbol binomial sin arbitraje, un derivado en la fecha $t$ depende solo del historial observado hasta $t$. Para una americana con pago inmediato $phi.alt(S_t)$, la recursión parte de $V_T=phi.alt(S_T)$ y toma en cada nodo el máximo entre ejercer y continuar. Continuar vale $e^(-r Delta t) EE^QQ[V_(t+Delta t) | S_t]$.
]

#let enunciado = [
  El mercado ${S,B}$ del árbol binomial @eq-arbol es completo: en cada nodo se pueden replicar los dos valores posibles del siguiente paso.
  + Comprobar que @eq-arbol-americana es un _derivado_ en nuestro sentido riguroso.

  + Suponer que la opción americana tiene valor $H_t$, y comprobar que si $V_t != H_t$ entonces el mercado ${S,B,H}$ admite arbitraje.
    Sugerencia: considerar el máximo de los $t$ donde no coinciden y distinguir casos.
]
